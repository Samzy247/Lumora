import { randomBytes, scrypt as _scrypt, timingSafeEqual } from "crypto";
import { promisify } from "util";

const scrypt = promisify(_scrypt) as (
  pw: string,
  salt: Buffer,
  len: number
) => Promise<Buffer>;

export async function hashPin(pin: string): Promise<{ hash: string; salt: string }> {
  const salt = randomBytes(16);
  const hash = await scrypt(pin, salt, 64);
  return { hash: hash.toString("hex"), salt: salt.toString("hex") };
}

export async function checkPin(pin: string, hash: string, salt: string): Promise<boolean> {
  const derived = await scrypt(pin, Buffer.from(salt, "hex"), 64);
  const stored = Buffer.from(hash, "hex");
  return stored.length === derived.length && timingSafeEqual(stored, derived);
}

export const isValidPin = (pin: unknown): pin is string =>
  typeof pin === "string" && /^\d{4}$/.test(pin);
