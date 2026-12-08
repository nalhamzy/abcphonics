import { assert, assertEquals } from "jsr:@std/assert@1";
import { generateSeatCode, isSeatCode, normalizeSeatCode } from "./seat_codes.ts";

Deno.test("generated codes are 8 Crockford characters and canonical", () => {
  const codes = new Set<string>();
  for (let i = 0; i < 2000; i++) {
    const code = generateSeatCode();
    assert(isSeatCode(code), code);
    assertEquals(normalizeSeatCode(code), code);
    codes.add(code);
  }
  assertEquals(codes.size, 2000);
});

Deno.test("generated codes use the whole alphabet and never I, L, O or U", () => {
  const seen = new Set(Array.from({ length: 500 }, generateSeatCode).join(""));
  assertEquals(seen.size, 32);
  for (const excluded of "ILOU") assert(!seen.has(excluded));
});

Deno.test("normalise: case, spaces and hyphens", () => {
  assertEquals(normalizeSeatCode("ab12-cd34"), "AB12CD34");
  assertEquals(normalizeSeatCode("  7k9m 2q4x "), "7K9M2Q4X");
});

Deno.test("normalise: I and L read as 1, O reads as 0", () => {
  assertEquals(normalizeSeatCode("OIL0ilAB"), "011011AB");
  assertEquals(normalizeSeatCode("oooollll"), "00001111");
});

Deno.test("reject U, wrong length and other characters", () => {
  assertEquals(normalizeSeatCode("ABCDEFGU"), null);
  assertEquals(normalizeSeatCode("ABCDEFG"), null);
  assertEquals(normalizeSeatCode("ABCDEFGHJ"), null);
  assertEquals(normalizeSeatCode("ABCD*FGH"), null);
  assertEquals(normalizeSeatCode("ابجدهوزح"), null);
  assertEquals(normalizeSeatCode(""), null);
});

Deno.test("isSeatCode accepts only the canonical form", () => {
  assertEquals(isSeatCode("AB12CD34"), true);
  assertEquals(isSeatCode("ab12cd34"), false);
  assertEquals(isSeatCode("AB12CD3I"), false);
});
