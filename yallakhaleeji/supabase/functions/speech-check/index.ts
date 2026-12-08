import { ruleBasedScorer } from "../_shared/scoring.ts";
import { loadAccess, serviceClient, usageTimeZone, userIdFromRequest } from "../_shared/supabase.ts";
import { createHandler } from "./handler.ts";
import { whisperStt } from "./whisper.ts";

const db = serviceClient();

function env(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`missing environment variable ${name}`);
  return value;
}

Deno.serve(createHandler({
  authenticate: (request) => userIdFromRequest(db, request),
  loadAccess: (userId, day) => loadAccess(db, userId, day),

  async loadPhrase(phraseId) {
    const { data, error } = await db
      .from("phrases")
      .select("arabic, phrase_variants(arabic)")
      .eq("id", phraseId)
      .eq("status", "published")
      .maybeSingle();
    if (error) throw error;
    if (!data) return null;
    const variants = data.phrase_variants as { arabic: string }[];
    return { arabic: data.arabic as string, variants: variants.map((v) => v.arabic) };
  },

  async consumeSpeechCheck(userId, day, limit) {
    const { data, error } = await db.rpc("consume_usage", {
      p_user: userId,
      p_day: day,
      p_kind: "speech_checks",
      p_limit: limit,
    });
    if (error) throw error;
    return data as number | null;
  },

  async recordAttempt(userId, phraseId, score, band) {
    const { error } = await db
      .from("speech_attempts")
      .insert({ user_id: userId, phrase_id: phraseId, score, band });
    if (error) throw error;
  },

  stt: whisperStt(env("WHISPER_URL"), env("WHISPER_TOKEN")),
  scorer: ruleBasedScorer(),
  now: () => new Date(),
  timeZone: usageTimeZone(),
}));
