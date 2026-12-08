import { assert, assertAlmostEquals, assertEquals } from "jsr:@std/assert@1";
import {
  bandFor,
  characterErrorRate,
  DEFAULT_SCORING,
  levenshtein,
  matchWords,
  ruleBasedScorer,
  scoreAttempt,
} from "./scoring.ts";

const chars = (s: string) => Array.from(s);

Deno.test("levenshtein", () => {
  assertEquals(levenshtein(chars("kitten"), chars("sitting")), 3);
  assertEquals(levenshtein(chars(""), chars("abc")), 3);
  assertEquals(levenshtein(chars("abc"), chars("")), 3);
  assertEquals(levenshtein(chars("same"), chars("same")), 0);
});

Deno.test("character error rate ignores spaces and can exceed 1", () => {
  assertEquals(characterErrorRate("وين الدوام", "وينالدوام"), 0);
  assertAlmostEquals(characterErrorRate("شلونك", "شلون"), 1 / 5);
  assert(characterErrorRate("لا", "شلونك اليوم") > 1);
  assertEquals(characterErrorRate("", ""), 0);
  assertEquals(characterErrorRate("", "شي"), 1);
});

Deno.test("matchWords counts each heard word once", () => {
  assertEquals(matchWords(["لا", "لا", "شكرا"], ["لا", "شكرا"]), [true, false, true]);
  assertEquals(matchWords(["وين", "الدوام"], ["الدوام", "وين"]), [true, true]);
});

Deno.test("bands: green 75+, amber 50-74, red under 50", () => {
  assertEquals(bandFor(100), "green");
  assertEquals(bandFor(75), "green");
  assertEquals(bandFor(74), "amber");
  assertEquals(bandFor(50), "amber");
  assertEquals(bandFor(49), "red");
  assertEquals(bandFor(0), "red");
});

Deno.test("thresholds come from config", () => {
  const strict = { ...DEFAULT_SCORING, greenMin: 90, amberMin: 60 };
  assertEquals(bandFor(80, strict), "amber");
  assertEquals(bandFor(55, strict), "red");
});

Deno.test("exact match scores 100, diacritics and punctuation are free", () => {
  const result = scoreAttempt({ target: "السَّلَامُ عَلَيْكُمْ", variants: [], heard: "السلام عليكم." });
  assertEquals(result, {
    score: 100,
    band: "green",
    word_feedback: [{ word_index: 0, ok: true }, { word_index: 1, ok: true }],
  });
});

Deno.test("score follows 100 × (0.6 × (1 − CER) + 0.4 × W)", () => {
  // Target has 3 words / 13 letters. One letter dropped from the last word:
  // CER = 1/13, W = 2/3 → 100 × (0.6 × 12/13 + 0.4 × 2/3) = 82.05
  const result = scoreAttempt({ target: "وين مكتب المدير", variants: [], heard: "وين مكتب المدي" });
  assertEquals(result.score, 82);
  assertEquals(result.band, "green");
  assertEquals(result.word_feedback.map((w) => w.ok), [true, true, false]);
});

Deno.test("amber marks the word that differed", () => {
  // 2 words / 8 letters, two letters dropped from the second word:
  // CER = 2/8, W = 1/2 → 100 × (0.6 × 6/8 + 0.4 × 1/2) = 65
  const result = scoreAttempt({ target: "ابي دكتور", variants: [], heard: "ابي دكت" });
  assertEquals(result.score, 65);
  assertEquals(result.band, "amber");
  assertEquals(result.word_feedback, [{ word_index: 0, ok: true }, { word_index: 1, ok: false }]);
});

Deno.test("unrelated or empty speech is red", () => {
  assertEquals(scoreAttempt({ target: "شكرا", variants: [], heard: "" }).score, 0);
  const wrong = scoreAttempt({ target: "وين الحمام", variants: [], heard: "مرحبا صديقي الكبير" });
  assertEquals(wrong.band, "red");
  assertEquals(wrong.word_feedback.every((w) => !w.ok), true);
});

Deno.test("CER is capped at 1, so the score never goes below 0", () => {
  const result = scoreAttempt({ target: "لا", variants: [], heard: "هذا كلام طويل جدا ما له علاقة" });
  assertEquals(result.score, 0);
});

Deno.test("best match across accepted variants; a winning variant clears word feedback", () => {
  const request = { target: "شلونك", variants: ["كيف حالك"], heard: "كيف حالك" };
  const withVariant = scoreAttempt(request);
  assertEquals(withVariant.score, 100);
  assertEquals(withVariant.word_feedback, [{ word_index: 0, ok: true }]);

  const withoutVariant = scoreAttempt({ ...request, variants: [] });
  assertEquals(withoutVariant.band, "red");
  assertEquals(withoutVariant.word_feedback, [{ word_index: 0, ok: false }]);
});

Deno.test("a variant never lowers the score", () => {
  const result = scoreAttempt({ target: "شكرا", variants: ["مشكور"], heard: "شكرا" });
  assertEquals(result.score, 100);
});

Deno.test("dialect spellings of the same sound score as equal", () => {
  assertEquals(scoreAttempt({ target: "شلونچ", variants: [], heard: "شلونك" }).score, 100);
});

Deno.test("ruleBasedScorer implements Scorer with its own thresholds", () => {
  const scorer = ruleBasedScorer({ ...DEFAULT_SCORING, greenMin: 90 });
  assertEquals(scorer.score({ target: "وين مكتب المدير", variants: [], heard: "وين مكتب المدي" }).band, "amber");
});
