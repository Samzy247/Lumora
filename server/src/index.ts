import express, { NextFunction, Request, Response } from "express";
import { cert, initializeApp } from "firebase-admin/app";
import { getAuth } from "firebase-admin/auth";
import { FieldValue, getFirestore } from "firebase-admin/firestore";
import { createHmac, timingSafeEqual } from "crypto";
import { env } from "./env";
import { checkPin, hashPin, isValidPin } from "./pin";
import { getReservedAccount, reserveAccount } from "./monnify";

// ---- Firebase Admin (works on the free Spark plan) -------------------------
const serviceAccount = JSON.parse(Buffer.from(env("FIREBASE_SERVICE_ACCOUNT_B64"), "base64").toString("utf8"));
initializeApp({ credential: cert(serviceAccount) });
const db = getFirestore();

const MAX_ATTEMPTS = 5;
const LOCK_MINUTES = 15;

class HttpError extends Error {
  constructor(public status: number, message: string) {
    super(message);
  }
}

interface AuthedRequest extends Request {
  uid: string;
  phone?: string;
}

const app = express();
app.set("trust proxy", 1);

app.get("/health", (_req, res) => res.json({ ok: true }));

// ---- Monnify webhook (needs the RAW body for the signature check) ----------
app.post("/webhooks/monnify", express.raw({ type: "*/*", limit: "1mb" }), async (req, res) => {
  const raw: Buffer = Buffer.isBuffer(req.body) ? req.body : Buffer.from("");
  const signature = String(req.get("monnify-signature") ?? "");
  const expected = createHmac("sha512", env("MONNIFY_SECRET_KEY")).update(raw).digest("hex");
  const a = Buffer.from(signature);
  const b = Buffer.from(expected);
  if (a.length !== b.length || !timingSafeEqual(a, b)) {
    console.warn("Invalid Monnify signature");
    res.status(401).send("Invalid signature");
    return;
  }

  let body: any;
  try {
    body = JSON.parse(raw.toString("utf8"));
  } catch {
    res.status(400).send("Bad JSON");
    return;
  }
  const { eventType, eventData } = body ?? {};
  if (eventType !== "SUCCESSFUL_TRANSACTION" || eventData?.paymentStatus !== "PAID") {
    res.status(200).send("Ignored");
    return;
  }

  const uid: string | undefined = eventData.product?.reference;
  const txRef: string | undefined = eventData.transactionReference;
  const naira = Number(eventData.amountPaid);
  if (!uid || !txRef || !Number.isFinite(naira) || naira <= 0) {
    res.status(400).send("Bad payload");
    return;
  }
  const amountKobo = Math.round(naira * 100);

  try {
    await db.runTransaction(async (t) => {
      const txDoc = db.doc(`transactions/${txRef.replace(/\//g, "_")}`);
      const walletRef = db.doc(`wallets/${uid}`);
      const [txSnap, walletSnap] = await Promise.all([t.get(txDoc), t.get(walletRef)]);

      if (txSnap.exists) return; // duplicate webhook: already credited
      if (!walletSnap.exists) throw new Error(`No wallet for ${uid}`);

      const before = walletSnap.data()!.balanceKobo ?? 0;
      t.set(txDoc, {
        uid,
        type: "credit",
        category: "wallet_funding",
        status: "success",
        amountKobo,
        balanceAfterKobo: before + amountKobo,
        narration: `Wallet funding from ${eventData.paymentSourceInformation?.[0]?.accountName ?? "bank transfer"}`,
        reference: txRef,
        createdAt: FieldValue.serverTimestamp(),
      });
      t.update(walletRef, { balanceKobo: FieldValue.increment(amountKobo) });
    });
    res.status(200).send("OK");
  } catch (e) {
    console.error("Webhook processing failed", e);
    res.status(500).send("Retry"); // Monnify retries on non-200
  }
});

// ---- Authenticated JSON API -------------------------------------------------
app.use(express.json({ limit: "10kb" }));

async function requireAuth(req: Request, _res: Response, next: NextFunction) {
  const m = /^Bearer (.+)$/.exec(req.get("authorization") ?? "");
  if (!m) return next(new HttpError(401, "Please sign in first."));
  try {
    const decoded = await getAuth().verifyIdToken(m[1]);
    (req as AuthedRequest).uid = decoded.uid;
    (req as AuthedRequest).phone = decoded.phone_number;
    next();
  } catch {
    next(new HttpError(401, "Session expired. Please sign in again."));
  }
}

const route =
  (fn: (req: AuthedRequest) => Promise<unknown>) =>
  async (req: Request, res: Response, next: NextFunction) => {
    try {
      res.json(await fn(req as AuthedRequest));
    } catch (e) {
      next(e);
    }
  };

// Save profile, hash the PIN, create the wallet.
app.post(
  "/api/onboarding",
  requireAuth,
  route(async (req) => {
    const { uid } = req;
    const { fullName, email, pin } = req.body ?? {};

    if (typeof fullName !== "string" || fullName.trim().length < 3)
      throw new HttpError(400, "Enter your full name.");
    if (typeof email !== "string" || !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))
      throw new HttpError(400, "Enter a valid email address.");
    if (!isValidPin(pin)) throw new HttpError(400, "PIN must be exactly 4 digits.");

    const userRef = db.doc(`users/${uid}`);
    const existing = await userRef.get();
    if (existing.exists && existing.data()?.hasPin) throw new HttpError(409, "Account already set up.");

    const { hash, salt } = await hashPin(pin);
    const batch = db.batch();
    batch.set(userRef, {
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      phone: req.phone ?? null,
      hasPin: true,
      kycStatus: "none",
      status: "active",
      createdAt: FieldValue.serverTimestamp(),
    });
    batch.set(db.doc(`userSecrets/${uid}`), { pinHash: hash, pinSalt: salt, failedAttempts: 0, lockedUntil: null });
    batch.set(
      db.doc(`wallets/${uid}`),
      { balanceKobo: 0, currency: "NGN", account: null, createdAt: FieldValue.serverTimestamp() },
      { merge: true }
    );
    await batch.commit();
    return { ok: true };
  })
);

// Server-side PIN check with attempt limiting.
app.post(
  "/api/verify-pin",
  requireAuth,
  route(async (req) => {
    const { uid } = req;
    const { pin } = req.body ?? {};
    if (!isValidPin(pin)) throw new HttpError(400, "PIN must be 4 digits.");

    const ref = db.doc(`userSecrets/${uid}`);
    const snap = await ref.get();
    if (!snap.exists) throw new HttpError(412, "No PIN set.");
    const s = snap.data()!;

    const lockedUntil: number | null = s.lockedUntil?.toMillis?.() ?? null;
    if (lockedUntil && lockedUntil > Date.now()) {
      const mins = Math.ceil((lockedUntil - Date.now()) / 60000);
      throw new HttpError(429, `Too many attempts. Try again in ${mins} min.`);
    }

    if (await checkPin(pin, s.pinHash, s.pinSalt)) {
      await ref.update({ failedAttempts: 0, lockedUntil: null });
      return { ok: true };
    }

    const attempts = (s.failedAttempts ?? 0) + 1;
    if (attempts >= MAX_ATTEMPTS) {
      await ref.update({ failedAttempts: 0, lockedUntil: new Date(Date.now() + LOCK_MINUTES * 60000) });
      throw new HttpError(429, `Too many attempts. Locked for ${LOCK_MINUTES} min.`);
    }
    await ref.update({ failedAttempts: attempts });
    throw new HttpError(403, `Wrong PIN. ${MAX_ATTEMPTS - attempts} attempt(s) left.`);
  })
);

// Create the user's Monnify virtual account. BVN/NIN is forwarded, never stored.
app.post(
  "/api/reserved-account",
  requireAuth,
  route(async (req) => {
    const { uid } = req;
    const { bvn, nin } = req.body ?? {};

    const walletRef = db.doc(`wallets/${uid}`);
    const [userSnap, walletSnap] = await Promise.all([db.doc(`users/${uid}`).get(), walletRef.get()]);
    if (!userSnap.exists) throw new HttpError(412, "Finish onboarding first.");
    if (walletSnap.data()?.account) return { account: walletSnap.data()!.account };

    const idOk = (v: unknown) => typeof v === "string" && /^\d{11}$/.test(v);
    if (!idOk(bvn) && !idOk(nin)) throw new HttpError(400, "Enter a valid 11-digit BVN or NIN.");

    const user = userSnap.data()!;
    try {
      let body: any;
      try {
        body = await reserveAccount({
          accountReference: uid,
          accountName: user.fullName,
          customerName: user.fullName,
          customerEmail: user.email,
          contractCode: env("MONNIFY_CONTRACT_CODE"),
          ...(idOk(bvn) ? { bvn } : { nin }),
        });
      } catch (e) {
        // Reference may already exist (an earlier call timed out): fetch it instead.
        body = await getReservedAccount(uid);
        if (!body) throw e;
      }

      const first = body.accounts?.[0];
      if (!first) throw new Error("Monnify returned no account.");
      const account = {
        accountNumber: first.accountNumber,
        bankName: first.bankName,
        bankCode: first.bankCode,
        accountName: first.accountName ?? user.fullName,
        reference: uid,
      };
      await walletRef.set({ account }, { merge: true });
      await db.doc(`users/${uid}`).update({
        idLast4: String(idOk(bvn) ? bvn : nin).slice(-4),
        idType: idOk(bvn) ? "BVN" : "NIN",
      });
      return { account };
    } catch (e: any) {
      console.error("reserved-account failed", e?.message, e?.code);
      throw new HttpError(502, e?.message ?? "Could not create account number.");
    }
  })
);

// ---- Errors -----------------------------------------------------------------
app.use((err: unknown, _req: Request, res: Response, _next: NextFunction) => {
  if (err instanceof HttpError) {
    res.status(err.status).json({ error: err.message });
    return;
  }
  console.error(err);
  res.status(500).json({ error: "Something went wrong. Please try again." });
});

const port = Number(process.env.PORT ?? 3000);
app.listen(port, () => console.log(`Lumora API listening on ${port}`));
