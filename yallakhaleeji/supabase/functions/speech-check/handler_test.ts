import { assertEquals } from "jsr:@std/assert@1";
import { NO_USAGE, type UsageCounters } from "../_shared/entitlements.ts";
import type { SttRequest } from "../_shared/providers.ts";
import { ruleBasedScorer } from "../_shared/scoring.ts";
import { createHandler, type Deps, MAX_AUDIO_BYTES } from "./handler.ts";

interface World {
  usage: UsageCounters;
  attempts: unknown[];
  sttCalls: SttRequest[];
}

function setup(overrides: Partial<Deps> = {}, usage: UsageCounters = NO_USAGE) {
  const world: World = { usage: { ...usage }, attempts: [], sttCalls: [] };
  const deps: Deps = {
    authenticate: () => Promise.resolve("user-1"),
    loadAccess: () => Promise.resolve({ entitlements: [], usage: { ...world.usage } }),
    loadPhrase: (id) => Promise.resolve(id === "ph_0412" ? { arabic: "شلونك", variants: ["كيف حالك"] } : null),
    consumeSpeechCheck: (_user, _day, limit) => {
      if (world.usage.speech_checks >= limit) return Promise.resolve(null);
      world.usage.speech_checks += 1;
      return Promise.resolve(world.usage.speech_checks);
    },
    recordAttempt: (...row) => {
      world.attempts.push(row);
      return Promise.resolve();
    },
    stt: {
      transcribe: (request) => {
        world.sttCalls.push(request);
        return Promise.resolve({ text: "شلونك", durationMs: 1200, hasSpeech: true });
      },
    },
    scorer: ruleBasedScorer(),
    now: () => new Date("2027-05-03T09:00:00Z"),
    timeZone: "Asia/Dubai",
    ...overrides,
  };
  return { world, handle: createHandler(deps) };
}

function post(fields: Record<string, string | Blob> = {}): Request {
  const form = new FormData();
  const all = {
    audio: new Blob([new Uint8Array(1500)], { type: "audio/ogg" }),
    phrase_id: "ph_0412",
    lang: "bn",
    ...fields,
  };
  for (const [key, value] of Object.entries(all)) {
    if (value instanceof Blob) form.set(key, value, "clip.ogg");
    else form.set(key, value);
  }
  return new Request("https://x.test/speech-check", { method: "POST", body: form });
}

Deno.test("scores the attempt and answers in the SPEC §8 shape", async () => {
  const { world, handle } = setup({}, { speech_checks: 3, translations: 0, ad_rewards: 0 });
  const response = await handle(post());
  assertEquals(response.status, 200);
  assertEquals(await response.json(), {
    score: 100,
    band: "green",
    heard: "شلونك",
    word_feedback: [{ word_index: 0, ok: true }],
    limits: { speech_checks_left: 11 },
  });
  assertEquals(world.attempts, [["user-1", "ph_0412", 100, "green"]]);
});

Deno.test("transcribes as Arabic with the target phrase as the prompt", async () => {
  const { world, handle } = setup();
  await handle(post());
  assertEquals(world.sttCalls.length, 1);
  assertEquals(world.sttCalls[0].language, "ar");
  assertEquals(world.sttCalls[0].prompt, "شلونك");
  assertEquals(world.sttCalls[0].mimeType, "audio/ogg");
  assertEquals(world.sttCalls[0].audio.byteLength, 1500);
});

Deno.test("a poor attempt is recorded with its band and word feedback", async () => {
  const { world, handle } = setup({
    stt: { transcribe: () => Promise.resolve({ text: "مرحبا", durationMs: 900, hasSpeech: true }) },
  });
  const body = await (await handle(post())).json();
  assertEquals(body.band, "red");
  assertEquals(body.word_feedback, [{ word_index: 0, ok: false }]);
  assertEquals(world.attempts.length, 1);
});

Deno.test("free user at the daily limit: 429 before any speech-to-text call", async () => {
  const { world, handle } = setup({}, { speech_checks: 15, translations: 0, ad_rewards: 0 });
  const response = await handle(post());
  assertEquals(response.status, 429);
  assertEquals(await response.json(), {
    limits: { speech_checks_left: 0, translations_left: 10, ad_rewards_left: 2 },
    error: { code: "limit_reached", message_key: "error_speech_limit" },
  });
  assertEquals(world.sttCalls.length, 0);
  assertEquals(world.attempts.length, 0);
});

Deno.test("a rewarded ad raises the free limit", async () => {
  const { handle } = setup({}, { speech_checks: 15, translations: 0, ad_rewards: 1 });
  const response = await handle(post());
  assertEquals(response.status, 200);
  assertEquals((await response.json()).limits, { speech_checks_left: 14 });
});

Deno.test("full access uses the fair-use limit", async () => {
  const { handle } = setup({
    loadAccess: () =>
      Promise.resolve({
        entitlements: [{ kind: "lifetime", starts_at: "2027-01-01T00:00:00Z", ends_at: null }],
        usage: { speech_checks: 40, translations: 0, ad_rewards: 0 },
      }),
    consumeSpeechCheck: (_user, _day, limit) => Promise.resolve(limit === 300 ? 41 : null),
  });
  assertEquals((await (await handle(post())).json()).limits, { speech_checks_left: 259 });
});

Deno.test("losing the race for the last check is still a 429 and records nothing", async () => {
  const { world, handle } = setup({ consumeSpeechCheck: () => Promise.resolve(null) });
  const response = await handle(post());
  assertEquals(response.status, 429);
  assertEquals((await response.json()).limits.speech_checks_left, 0);
  assertEquals(world.attempts.length, 0);
});

Deno.test("silence or a clip under 0.4 s: 422 and no check is used", async () => {
  for (
    const heard of [
      { text: "", durationMs: 2000, hasSpeech: false },
      { text: "ش", durationMs: 300, hasSpeech: true },
    ]
  ) {
    const { world, handle } = setup({ stt: { transcribe: () => Promise.resolve(heard) } });
    const response = await handle(post());
    assertEquals(response.status, 422);
    assertEquals(await response.json(), { error: { code: "no_speech", message_key: "error_speech_not_heard" } });
    assertEquals(world.usage.speech_checks, 0);
    assertEquals(world.attempts.length, 0);
  }
});

Deno.test("speech service down: 503 and no check is used", async () => {
  const { world, handle } = setup({ stt: { transcribe: () => Promise.reject(new Error("timeout")) } });
  const response = await handle(post());
  assertEquals(response.status, 503);
  assertEquals((await response.json()).error.code, "upstream_unavailable");
  assertEquals(world.usage.speech_checks, 0);
});

Deno.test("unknown or unpublished phrase: 404", async () => {
  const { handle } = setup();
  assertEquals((await handle(post({ phrase_id: "ph_draft" }))).status, 404);
});

Deno.test("bad requests", async () => {
  const { handle } = setup();
  assertEquals((await handle(post({ phrase_id: "" }))).status, 400);
  assertEquals((await handle(post({ audio: "not a file" }))).status, 400);
  assertEquals((await handle(post({ audio: new Blob([]) }))).status, 400);
  const notMultipart = new Request("https://x.test/", {
    method: "POST",
    body: "{}",
    headers: { "Content-Type": "application/json" },
  });
  assertEquals((await handle(notMultipart)).status, 400);
  const tooBig = post({ audio: new Blob([new Uint8Array(MAX_AUDIO_BYTES + 1)]) });
  assertEquals((await handle(tooBig)).status, 413);
});

Deno.test("auth and method", async () => {
  const { handle } = setup({ authenticate: () => Promise.resolve(null) });
  assertEquals((await handle(post())).status, 401);
  assertEquals((await setup().handle(new Request("https://x.test/", { method: "GET" }))).status, 405);
  assertEquals((await setup().handle(new Request("https://x.test/", { method: "OPTIONS" }))).status, 204);
});
