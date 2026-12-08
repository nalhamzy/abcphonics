// Arabic text normalisation for speech scoring (SPEC §9, "Speech scoring" step 3).
//
// Both the target phrase and the Whisper transcript go through `normalizeArabic`
// before they are compared, so differences that a listener would not hear
// (diacritics, alef spelling, tatweel, punctuation) never cost the learner points.

/** Tashkeel, Quranic marks and the superscript alef. */
const DIACRITICS = /[ؐ-ًؚ-ٰٟۖ-ۜ۟-۪ۤۧۨ-ۭ]/g;
const TATWEEL = /ـ/g;
/** Zero-width joiners, direction marks and the BOM. */
const INVISIBLE = /[​-‏‪-‮⁦-⁩﻿]/g;
/** Anything that is not a letter, a combining mark or a digit becomes a word break. */
const NON_WORD = /[^\p{L}\p{M}\p{N}]+/gu;

/** Letter-form unification: [from, to]. Applied character by character. */
const LETTER_FORMS: ReadonlyArray<readonly [string, string]> = [
  ["أ", "ا"],
  ["إ", "ا"],
  ["آ", "ا"],
  ["ٱ", "ا"],
  ["ى", "ي"],
  ["ی", "ي"], // Farsi yeh, common in Urdu-keyboard and ASR output
  ["ة", "ه"],
  ["ک", "ك"], // keheh
];

/**
 * Dialect equivalence map, maintained by the content lead (SPEC §9).
 *
 * Each row is [variant, canonical]: spellings on the left are treated as the
 * same sound as the spelling on the right, in both the target and the
 * transcript. Rows are applied in order and may be single letters or whole
 * words. Keep canonical forms out of later rows' left-hand side unless the
 * chain is intended.
 */
export const DIALECT_EQUIVALENTS: ReadonlyArray<readonly [string, string]> = [
  ["چ", "ك"], // Gulf "ch" for kaf: چلب / كلب, شلونچ / شلونك
  ["گ", "ق"], // Gulf "g" for qaf: گال / قال
  ["ج", "ي"], // Gulf "y" for jim: دياي / دجاج, ريال / رجال
];

function replaceAll(text: string, table: ReadonlyArray<readonly [string, string]>): string {
  let out = text;
  for (const [from, to] of table) out = out.split(from).join(to);
  return out;
}

export interface NormalizeOptions {
  /** Override the dialect table (tests, per-country packs later). */
  dialect?: ReadonlyArray<readonly [string, string]>;
}

/** Normalised form used for every comparison: single-spaced words, no marks. */
export function normalizeArabic(text: string, options: NormalizeOptions = {}): string {
  const cleaned = text
    .normalize("NFKC") // folds Arabic presentation forms to base letters
    .replace(DIACRITICS, "")
    .replace(TATWEEL, "")
    .replace(INVISIBLE, "");
  const unified = replaceAll(cleaned, LETTER_FORMS);
  const dialect = replaceAll(unified, options.dialect ?? DIALECT_EQUIVALENTS);
  return dialect.replace(NON_WORD, " ").trim();
}

/** Words of an already-normalised string. */
export function words(normalized: string): string[] {
  return normalized === "" ? [] : normalized.split(" ");
}
