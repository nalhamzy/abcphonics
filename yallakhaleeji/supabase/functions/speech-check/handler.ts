// POST /speech/check — score a spoken attempt against a phrase (SPEC §8, §9).
//
// Request (multipart): audio = one clip of at most 6 s, phrase_id.
// Response: {score, band, heard, word_feedback, limits: {speech_checks_left}}.
//
// The clip is held in memory for the length of the request and is never
// written anywhere (SPEC F5). Only the score and band are recorded.

import { dailyCaps, dailyLimits, resolveAccess, usageDay } from "../_shared/entitlements.ts";
import { errorResponse, json, preflight } from "../_shared/errors.ts";
import type { Band, Scorer, Stt } from "../_shared/providers.ts";
import type { AccessRows } from "../_shared/supabase.ts";

/** A 6 s clip is about 15 KB as Opus and under 200 KB as 16 kHz PCM. */
export const MAX_AUDIO_BYTES = 256 * 1024;
/** SPEC §9 step 1: shorter clips are rejected. */
export const MIN_SPEECH_MS = 400;

export interface PhraseTarget {
  arabic: string;
  variants: string[];
}

export interface Deps {
  authenticate(request: Request): Promise<string | null>;
  loadAccess(userId: string, day: string): Promise<AccessRows>;
  /** A published phrase and its accepted variants, or null. */
  loadPhrase(phraseId: string): Promise<PhraseTarget | null>;
  /** Atomically takes one speech check; returns today's new count, or null at the limit. */
  consumeSpeechCheck(userId: string, day: string, limit: number): Promise<number | null>;
  recordAttempt(userId: string, phraseId: string, score: number, band: Band): Promise<void>;
  stt: Stt;
  scorer: Scorer;
  now(): Date;
  timeZone: string;
}

const limitReached = (limits: unknown) => errorResponse("limit_reached", "error_speech_limit", { limits });

export function createHandler(deps: Deps): (request: Request) => Promise<Response> {
  return async (request) => {
    const options = preflight(request);
    if (options) return options;
    if (request.method !== "POST") return errorResponse("method_not_allowed", "error_generic");

    const userId = await deps.authenticate(request);
    if (!userId) return errorResponse("unauthorized", "error_sign_in");

    if (Number(request.headers.get("Content-Length") ?? 0) > 2 * MAX_AUDIO_BYTES) {
      return errorResponse("payload_too_large", "error_recording_too_long");
    }
    let form: FormData;
    try {
      form = await request.formData();
    } catch {
      return errorResponse("bad_request", "error_generic");
    }
    const audio = form.get("audio");
    const phraseId = form.get("phrase_id");
    if (!(audio instanceof File) || audio.size === 0 || typeof phraseId !== "string" || phraseId === "") {
      return errorResponse("bad_request", "error_generic");
    }
    if (audio.size > MAX_AUDIO_BYTES) return errorResponse("payload_too_large", "error_recording_too_long");

    const day = usageDay(deps.now(), deps.timeZone);
    const { entitlements, usage } = await deps.loadAccess(userId, day);
    const { full_access } = resolveAccess(entitlements, deps.now());
    const cap = dailyCaps(full_access, usage.ad_rewards).speech_checks;
    // Cheap refusal before any money is spent; the atomic take below is the real gate.
    if (usage.speech_checks >= cap) return limitReached(dailyLimits(full_access, usage));

    const phrase = await deps.loadPhrase(phraseId);
    if (!phrase) return errorResponse("not_found", "error_generic");

    let heard;
    try {
      heard = await deps.stt.transcribe({
        audio: new Uint8Array(await audio.arrayBuffer()),
        mimeType: audio.type || "audio/ogg",
        language: "ar",
        prompt: phrase.arabic,
      });
    } catch {
      return errorResponse("upstream_unavailable", "error_try_again");
    }
    // An unusable clip does not use up one of the day's checks.
    if (!heard.hasSpeech || heard.durationMs < MIN_SPEECH_MS) {
      return errorResponse("no_speech", "error_speech_not_heard");
    }

    const used = await deps.consumeSpeechCheck(userId, day, cap);
    if (used === null) return limitReached(dailyLimits(full_access, { ...usage, speech_checks: cap }));

    const result = deps.scorer.score({ target: phrase.arabic, variants: phrase.variants, heard: heard.text });
    await deps.recordAttempt(userId, phraseId, result.score, result.band);

    return json({
      score: result.score,
      band: result.band,
      heard: heard.text,
      word_feedback: result.word_feedback,
      limits: { speech_checks_left: Math.max(cap - used, 0) },
    });
  };
}
