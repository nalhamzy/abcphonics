import { assertEquals } from "jsr:@std/assert@1";
import { normalizeArabic, words } from "./arabic.ts";

Deno.test("strips diacritics, superscript alef and tatweel", () => {
  assertEquals(normalizeArabic("السَّلَامُ عَلَيْكُمْ"), "السلام عليكم");
  assertEquals(normalizeArabic("شـــكـــراً"), "شكرا");
  assertEquals(normalizeArabic("هٰذا"), "هذا");
});

Deno.test("unifies alef forms", () => {
  assertEquals(normalizeArabic("أنا إنت آسف ٱسم"), "انا انت اسف اسم");
});

Deno.test("alef maqsura and teh marbuta", () => {
  assertEquals(normalizeArabic("مستشفى"), "مستشفي");
  assertEquals(normalizeArabic("سيارة"), "سياره");
});

Deno.test("Farsi yeh and keheh fold to Arabic letters", () => {
  assertEquals(normalizeArabic("کیف"), normalizeArabic("كيف"));
});

Deno.test("punctuation, invisible marks and extra spaces collapse", () => {
  assertEquals(normalizeArabic("  وين   الدوام؟!  "), "وين الدوام");
  assertEquals(normalizeArabic("نعم،‏ لا."), "نعم لا");
  assertEquals(normalizeArabic("؟!"), "");
});

Deno.test("presentation forms fold to base letters", () => {
  assertEquals(normalizeArabic("ﺷﻜﺮﺍ"), "شكرا");
});

Deno.test("dialect equivalents: kaf/cheh, qaf/gaf, jim/yeh", () => {
  assertEquals(normalizeArabic("شلونچ"), normalizeArabic("شلونك"));
  assertEquals(normalizeArabic("گال"), normalizeArabic("قال"));
  assertEquals(normalizeArabic("دجاج"), normalizeArabic("دياي"));
});

Deno.test("dialect table can be overridden", () => {
  assertEquals(normalizeArabic("دجاج", { dialect: [] }), "دجاج");
  assertEquals(normalizeArabic("ابغى", { dialect: [["ابغي", "ابي"]] }), "ابي");
});

Deno.test("normalisation is idempotent", () => {
  const once = normalizeArabic("أَبْغَى أَرُوحْ الْمُسْتَشْفَى، لَوْ سَمَحْتْ!");
  assertEquals(normalizeArabic(once), once);
});

Deno.test("words", () => {
  assertEquals(words(""), []);
  assertEquals(words("وين الدوام"), ["وين", "الدوام"]);
});
