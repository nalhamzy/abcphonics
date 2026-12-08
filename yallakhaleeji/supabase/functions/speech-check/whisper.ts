// `Stt` backed by the self-hosted Whisper service (SPEC §7: whisper-large-v3-turbo
// on a GPU host behind an internal HTTPS endpoint). The service decodes the clip
// to 16 kHz mono PCM, runs voice-activity detection and transcribes.
//
// Contract with that service:
//   POST {WHISPER_URL}  multipart: file, language, prompt   Authorization: Bearer {WHISPER_TOKEN}
//   200 → {"text": string, "duration_ms": number, "has_speech": boolean}

import type { Stt } from "../_shared/providers.ts";

/** Leaves room for scoring inside the 2.5 s p90 budget (SPEC F5). */
const TIMEOUT_MS = 8000;

export function whisperStt(url: string, token: string): Stt {
  return {
    async transcribe({ audio, mimeType, language, prompt }) {
      const form = new FormData();
      form.set("file", new Blob([audio.slice()], { type: mimeType }), "clip");
      form.set("language", language);
      if (prompt) form.set("prompt", prompt);

      const response = await fetch(url, {
        method: "POST",
        headers: { Authorization: `Bearer ${token}` },
        body: form,
        signal: AbortSignal.timeout(TIMEOUT_MS),
      });
      if (!response.ok) throw new Error(`whisper service answered ${response.status}`);
      const body = await response.json();
      return {
        text: String(body.text ?? ""),
        durationMs: Number(body.duration_ms ?? 0),
        hasSpeech: body.has_speech === true,
      };
    },
  };
}
