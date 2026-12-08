// Business seat codes (SPEC §10, §13): single-use, 8 characters, Crockford
// base32. The alphabet has no I, L, O or U, so codes survive being read aloud,
// printed on a QR sheet or retyped from a WhatsApp message.

export const SEAT_CODE_LENGTH = 8;
const ALPHABET = "0123456789ABCDEFGHJKMNPQRSTVWXYZ";
const VALID = /^[0-9A-HJKMNP-TV-Z]{8}$/;

/** A new random code: 40 bits from the platform CSPRNG. */
export function generateSeatCode(): string {
  const bytes = crypto.getRandomValues(new Uint8Array(SEAT_CODE_LENGTH));
  // 256 is a multiple of 32, so masking five bits is unbiased.
  return Array.from(bytes, (byte) => ALPHABET[byte & 31]).join("");
}

/**
 * Canonical form of what a worker typed, or null if it cannot be a seat code.
 * Case-insensitive; spaces and hyphens are ignored; I and L read as 1 and O as
 * 0 (Crockford decoding). U is not in the alphabet and is rejected.
 */
export function normalizeSeatCode(input: string): string | null {
  const code = input
    .toUpperCase()
    .replace(/[\s-]/g, "")
    .replace(/[IL]/g, "1")
    .replace(/O/g, "0");
  return VALID.test(code) ? code : null;
}

export function isSeatCode(input: string): boolean {
  return VALID.test(input);
}
