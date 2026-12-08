// Vendor-neutral interfaces for the three AI jobs (SPEC §9). Edge Functions
// depend only on these types, so a vendor can be swapped without app changes.
// Types only: implementations live next to the function that wires them.

export type LearnerLang = "ur" | "hi" | "bn" | "en";
export type Voice = "male" | "female";
export type Band = "green" | "amber" | "red";

// --- Speech-to-text ---------------------------------------------------------

export interface SttRequest {
  audio: Uint8Array;
  mimeType: string;
  /** "ar" for speech checks; the learner's language for Say it for me voice input. */
  language: "ar" | LearnerLang;
  /** Initial prompt that biases the model towards the expected words. */
  prompt?: string;
}

export interface SttResult {
  text: string;
  /** Length of the decoded clip. */
  durationMs: number;
  /** False when voice-activity detection found no speech. */
  hasSpeech: boolean;
}

export interface Stt {
  transcribe(request: SttRequest): Promise<SttResult>;
}

// --- Speech scoring ---------------------------------------------------------

export interface WordFeedback {
  word_index: number;
  ok: boolean;
}

export interface ScoreRequest {
  /** The phrase as authored (phrases.arabic). */
  target: string;
  /** Other accepted forms (phrase_variants.arabic). */
  variants: readonly string[];
  /** What the speech-to-text model heard. */
  heard: string;
}

export interface ScoreResult {
  /** 0–100, integer. */
  score: number;
  band: Band;
  /** One entry per word of the target, in order. */
  word_feedback: WordFeedback[];
}

export interface Scorer {
  score(request: ScoreRequest): ScoreResult;
}

// --- Translation (Say it for me) ---------------------------------------------

export interface TranslateRequest {
  text: string;
  lang: LearnerLang;
  addressee: "m" | "f";
  country?: string;
}

export interface Translation {
  arabic: string;
  pronunciation: string;
  latin: string;
  back_translation: string;
  safety_note_key?: string;
}

export type TranslateResult = Translation | { refused: true };

export interface Translator {
  translate(request: TranslateRequest): Promise<TranslateResult>;
}

// --- Text-to-speech -----------------------------------------------------------

export interface TtsResult {
  audio: Uint8Array;
  mimeType: string;
}

export interface Tts {
  synthesize(arabic: string, voice: Voice): Promise<TtsResult>;
}
