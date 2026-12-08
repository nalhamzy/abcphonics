// Speech scoring (SPEC §9, "Speech scoring" steps 3–6).
//
//   score = 100 × (0.6 × (1 − min(CER, 1)) + 0.4 × W)
//
// CER is the character error rate after normalisation and W is the share of
// target words matched exactly. The attempt is compared against the target and
// every accepted variant, and the best match counts.

import { normalizeArabic, words } from "./arabic.ts";
import type { Band, Scorer, ScoreRequest, ScoreResult, WordFeedback } from "./providers.ts";

/** Weights and band thresholds. Tuned during calibration (SPEC §9 step 7). */
export interface ScoringConfig {
  cerWeight: number;
  wordWeight: number;
  /** Lowest score that is green. */
  greenMin: number;
  /** Lowest score that is amber. */
  amberMin: number;
}

export const DEFAULT_SCORING: ScoringConfig = {
  cerWeight: 0.6,
  wordWeight: 0.4,
  greenMin: 75,
  amberMin: 50,
};

/** Edit distance between two sequences. */
export function levenshtein<T>(a: readonly T[], b: readonly T[]): number {
  if (a.length === 0) return b.length;
  if (b.length === 0) return a.length;
  let previous = Array.from({ length: b.length + 1 }, (_, j) => j);
  for (let i = 1; i <= a.length; i++) {
    const current = [i];
    for (let j = 1; j <= b.length; j++) {
      const substitution = previous[j - 1] + (a[i - 1] === b[j - 1] ? 0 : 1);
      current[j] = Math.min(substitution, previous[j] + 1, current[j - 1] + 1);
    }
    previous = current;
  }
  return previous[b.length];
}

/**
 * Character error rate of `heard` against `target`, both already normalised.
 * Spaces are ignored so that a transcript which joins or splits words is
 * charged once (by W), not twice.
 */
export function characterErrorRate(target: string, heard: string): number {
  const t = Array.from(target.replaceAll(" ", ""));
  const h = Array.from(heard.replaceAll(" ", ""));
  if (t.length === 0) return h.length === 0 ? 0 : 1;
  return levenshtein(t, h) / t.length;
}

/** For each target word, whether the same word was heard (each heard word counts once). */
export function matchWords(target: readonly string[], heard: readonly string[]): boolean[] {
  const available = new Map<string, number>();
  for (const word of heard) available.set(word, (available.get(word) ?? 0) + 1);
  return target.map((word) => {
    const left = available.get(word) ?? 0;
    if (left === 0) return false;
    available.set(word, left - 1);
    return true;
  });
}

export function bandFor(score: number, config: ScoringConfig = DEFAULT_SCORING): Band {
  if (score >= config.greenMin) return "green";
  if (score >= config.amberMin) return "amber";
  return "red";
}

interface FormScore {
  score: number;
  matched: boolean[];
}

function scoreAgainst(form: string, heard: string, config: ScoringConfig): FormScore {
  const formWords = words(form);
  const matched = matchWords(formWords, words(heard));
  const w = formWords.length === 0 ? 0 : matched.filter(Boolean).length / formWords.length;
  const cer = characterErrorRate(form, heard);
  const score = 100 * (config.cerWeight * (1 - Math.min(cer, 1)) + config.wordWeight * w);
  return { score, matched };
}

/**
 * Scores one attempt.
 *
 * `word_feedback` always indexes the words of the primary target, because that
 * is the phrase the app is showing. When an accepted variant is what earned a
 * green score, every target word is marked ok: the learner said a correct form.
 */
export function scoreAttempt(
  request: ScoreRequest,
  config: ScoringConfig = DEFAULT_SCORING,
): ScoreResult {
  const heard = normalizeArabic(request.heard);
  const target = scoreAgainst(normalizeArabic(request.target), heard, config);

  let best = target.score;
  for (const variant of request.variants) {
    best = Math.max(best, scoreAgainst(normalizeArabic(variant), heard, config).score);
  }

  const score = Math.round(best);
  const band = bandFor(score, config);
  const variantWon = best > target.score && band === "green";
  const word_feedback: WordFeedback[] = target.matched.map((ok, word_index) => ({
    word_index,
    ok: ok || variantWon,
  }));
  return { score, band, word_feedback };
}

/** The rule-based scorer behind the `Scorer` interface. */
export function ruleBasedScorer(config: ScoringConfig = DEFAULT_SCORING): Scorer {
  return { score: (request) => scoreAttempt(request, config) };
}
