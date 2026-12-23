import { env } from "./env";

const baseUrl = () => env("MONNIFY_BASE_URL", "https://sandbox.monnify.com");
let cached: { token: string; expiresAt: number } | null = null;

export async function getToken(): Promise<string> {
  if (cached && cached.expiresAt > Date.now() + 30_000) return cached.token;

  const basic = Buffer.from(`${env("MONNIFY_API_KEY")}:${env("MONNIFY_SECRET_KEY")}`).toString("base64");
  const res = await fetch(`${baseUrl()}/api/v1/auth/login`, {
    method: "POST",
    headers: { Authorization: `Basic ${basic}` },
  });
  const json: any = await res.json();
  if (!res.ok || !json.requestSuccessful) {
    throw new Error(`Monnify login failed: ${json.responseMessage ?? res.status}`);
  }
  cached = {
    token: json.responseBody.accessToken,
    expiresAt: Date.now() + (json.responseBody.expiresIn ?? 3000) * 1000,
  };
  return cached.token;
}

export interface ReservedAccountInput {
  accountReference: string;
  accountName: string;
  customerName: string;
  customerEmail: string;
  bvn?: string;
  nin?: string;
  contractCode: string;
}

export async function reserveAccount(input: ReservedAccountInput): Promise<any> {
  const token = await getToken();
  const res = await fetch(`${baseUrl()}/api/v2/bank-transfer/reserved-accounts`, {
    method: "POST",
    headers: { Authorization: `Bearer ${token}`, "Content-Type": "application/json" },
    body: JSON.stringify({ ...input, currencyCode: "NGN", getAllAvailableBanks: false }),
  });
  const json: any = await res.json();
  if (!json.requestSuccessful) {
    const err: any = new Error(json.responseMessage ?? "Monnify error");
    err.code = json.responseCode;
    throw err;
  }
  return json.responseBody;
}

export async function getReservedAccount(accountReference: string): Promise<any> {
  const token = await getToken();
  const res = await fetch(
    `${baseUrl()}/api/v2/bank-transfer/reserved-accounts/${encodeURIComponent(accountReference)}`,
    { headers: { Authorization: `Bearer ${token}` } }
  );
  const json: any = await res.json();
  return json.requestSuccessful ? json.responseBody : null;
}
