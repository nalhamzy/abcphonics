// Supabase access for Edge Functions. The service-role key exists only here,
// inside the function runtime (SPEC §13): it is injected by the platform as an
// environment variable and never ships in the app.

import { createClient, type SupabaseClient } from "jsr:@supabase/supabase-js@2";
import { type Entitlement, NO_USAGE, type UsageCounters } from "./entitlements.ts";
import { bearerToken } from "./errors.ts";

function env(name: string): string {
  const value = Deno.env.get(name);
  if (!value) throw new Error(`missing environment variable ${name}`);
  return value;
}

/** Time zone that decides when the daily limits reset. */
export function usageTimeZone(): string {
  return Deno.env.get("USAGE_DAY_TZ") ?? "Asia/Dubai";
}

export function serviceClient(): SupabaseClient {
  return createClient(env("SUPABASE_URL"), env("SUPABASE_SERVICE_ROLE_KEY"), {
    auth: { persistSession: false, autoRefreshToken: false },
  });
}

/** The signed-in user of a request (anonymous accounts included), or null. */
export async function userIdFromRequest(db: SupabaseClient, request: Request): Promise<string | null> {
  const token = bearerToken(request);
  if (!token) return null;
  const { data, error } = await db.auth.getUser(token);
  return error ? null : data.user?.id ?? null;
}

export interface AccessRows {
  entitlements: Entitlement[];
  usage: UsageCounters;
}

/** A user's entitlements and their usage counters for `day` (YYYY-MM-DD). */
export async function loadAccess(db: SupabaseClient, userId: string, day: string): Promise<AccessRows> {
  const [entitlements, usage] = await Promise.all([
    db.from("entitlements").select("kind, starts_at, ends_at").eq("user_id", userId),
    db.from("usage_counters")
      .select("speech_checks, translations, ad_rewards")
      .eq("user_id", userId)
      .eq("day", day)
      .maybeSingle(),
  ]);
  if (entitlements.error) throw entitlements.error;
  if (usage.error) throw usage.error;
  return {
    entitlements: entitlements.data as Entitlement[],
    usage: (usage.data as UsageCounters | null) ?? NO_USAGE,
  };
}
