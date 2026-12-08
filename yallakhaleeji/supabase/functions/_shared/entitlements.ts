// Access and daily limits (SPEC §10). Access is decided only on the server:
// these pure functions are the single definition of "full access" and of the
// free and paid limit matrix, shared by every Edge Function that spends money.

export type EntitlementKind = "lifetime" | "week_pass" | "org_seat";

/** A row of `entitlements`. Timestamps are ISO strings as PostgREST returns them. */
export interface Entitlement {
  kind: EntitlementKind;
  starts_at: string;
  /** null = no end. For org_seat this is the end of the seat batch. */
  ends_at: string | null;
}

/** A row of `usage_counters` for one day (all zero when the row does not exist). */
export interface UsageCounters {
  speech_checks: number;
  translations: number;
  ad_rewards: number;
}

export const NO_USAGE: UsageCounters = { speech_checks: 0, translations: 0, ad_rewards: 0 };

/** SPEC §10 capability table. */
export const LIMITS = {
  free: {
    speechChecks: 15,
    speechChecksPerAd: 15,
    translations: 10,
    translationsPerAd: 5,
    /** Rewarded ads that count per day. */
    maxAdRewards: 2,
  },
  full: {
    /** "Unlimited" within fair use. */
    speechChecks: 300,
    translations: 100,
  },
} as const;

/** The shape returned as `limits` by /me/entitlements, /speech/check and /translate (SPEC §8). */
export interface DailyLimits {
  speech_checks_left: number;
  translations_left: number;
  ad_rewards_left: number;
}

export interface Access {
  full_access: boolean;
  /** The entitlement granting access, or "free". */
  kind: EntitlementKind | "free";
  /** When full access ends; null for lifetime and for free users. */
  ends_at: string | null;
}

/**
 * lifetime: active from starts_at (an ends_at, set on refund, ends it).
 * week_pass: needs a future ends_at.
 * org_seat: inside its batch dates, i.e. between starts_at and ends_at.
 */
export function isActive(entitlement: Entitlement, now: Date): boolean {
  const t = now.getTime();
  if (Date.parse(entitlement.starts_at) > t) return false;
  if (entitlement.ends_at === null) return entitlement.kind === "lifetime";
  return Date.parse(entitlement.ends_at) > t;
}

const PRECEDENCE: Record<EntitlementKind, number> = { lifetime: 0, org_seat: 1, week_pass: 2 };

/** Full access if any entitlement is active. Reports the strongest one. */
export function resolveAccess(entitlements: readonly Entitlement[], now: Date): Access {
  const active = entitlements.filter((e) => isActive(e, now));
  if (active.length === 0) return { full_access: false, kind: "free", ends_at: null };

  if (active.some((e) => e.kind === "lifetime" && e.ends_at === null)) {
    return { full_access: true, kind: "lifetime", ends_at: null };
  }
  // Otherwise access lasts until the latest end among the active entitlements.
  const best = active.reduce((a, b) => {
    const byEnd = Date.parse(b.ends_at!) - Date.parse(a.ends_at!);
    if (byEnd !== 0) return byEnd > 0 ? b : a;
    return PRECEDENCE[b.kind] < PRECEDENCE[a.kind] ? b : a;
  });
  return { full_access: true, kind: best.kind, ends_at: best.ends_at };
}

export interface DailyCaps {
  speech_checks: number;
  translations: number;
}

/** Today's ceilings, before subtracting what was used. */
export function dailyCaps(fullAccess: boolean, adRewards: number): DailyCaps {
  if (fullAccess) {
    return { speech_checks: LIMITS.full.speechChecks, translations: LIMITS.full.translations };
  }
  const ads = Math.min(Math.max(adRewards, 0), LIMITS.free.maxAdRewards);
  return {
    speech_checks: LIMITS.free.speechChecks + ads * LIMITS.free.speechChecksPerAd,
    translations: LIMITS.free.translations + ads * LIMITS.free.translationsPerAd,
  };
}

/** What is left today. Paid users see no ad rewards: they are never shown ads. */
export function dailyLimits(fullAccess: boolean, usage: UsageCounters): DailyLimits {
  const caps = dailyCaps(fullAccess, usage.ad_rewards);
  return {
    speech_checks_left: Math.max(caps.speech_checks - usage.speech_checks, 0),
    translations_left: Math.max(caps.translations - usage.translations, 0),
    ad_rewards_left: fullAccess ? 0 : Math.max(LIMITS.free.maxAdRewards - usage.ad_rewards, 0),
  };
}

/**
 * The calendar day a request counts against (usage_counters.day), in the
 * given IANA time zone, as YYYY-MM-DD.
 */
export function usageDay(now: Date, timeZone: string): string {
  return new Intl.DateTimeFormat("en-CA", {
    timeZone,
    year: "numeric",
    month: "2-digit",
    day: "2-digit",
  }).format(now);
}
