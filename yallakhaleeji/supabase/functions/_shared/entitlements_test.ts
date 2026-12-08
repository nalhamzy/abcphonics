import { assertEquals } from "jsr:@std/assert@1";
import {
  dailyCaps,
  dailyLimits,
  type Entitlement,
  isActive,
  NO_USAGE,
  resolveAccess,
  usageDay,
} from "./entitlements.ts";

const now = new Date("2027-05-03T12:00:00Z");
const past = "2027-04-01T00:00:00Z";
const soon = "2027-05-05T00:00:00Z";
const later = "2027-08-01T00:00:00Z";
const ent = (kind: Entitlement["kind"], starts_at: string, ends_at: string | null): Entitlement => ({
  kind,
  starts_at,
  ends_at,
});

Deno.test("lifetime is active with no end", () => {
  assertEquals(isActive(ent("lifetime", past, null), now), true);
});

Deno.test("refunded lifetime (ends_at in the past) is inactive", () => {
  assertEquals(isActive(ent("lifetime", past, past), now), false);
});

Deno.test("week pass needs a future ends_at", () => {
  assertEquals(isActive(ent("week_pass", past, soon), now), true);
  assertEquals(isActive(ent("week_pass", past, past), now), false);
  assertEquals(isActive(ent("week_pass", past, now.toISOString()), now), false);
  assertEquals(isActive(ent("week_pass", past, null), now), false);
});

Deno.test("org seat is active only inside its batch dates", () => {
  assertEquals(isActive(ent("org_seat", past, later), now), true);
  assertEquals(isActive(ent("org_seat", soon, later), now), false);
  assertEquals(isActive(ent("org_seat", past, past), now), false);
  assertEquals(isActive(ent("org_seat", past, null), now), false);
});

Deno.test("no entitlements means free", () => {
  assertEquals(resolveAccess([], now), { full_access: false, kind: "free", ends_at: null });
  assertEquals(resolveAccess([ent("week_pass", past, past)], now).full_access, false);
});

Deno.test("any active entitlement grants full access; lifetime wins", () => {
  const access = resolveAccess([ent("week_pass", past, soon), ent("lifetime", past, null)], now);
  assertEquals(access, { full_access: true, kind: "lifetime", ends_at: null });
});

Deno.test("without lifetime, access runs to the latest end", () => {
  const access = resolveAccess([ent("week_pass", past, soon), ent("org_seat", past, later)], now);
  assertEquals(access, { full_access: true, kind: "org_seat", ends_at: later });
});

Deno.test("free caps: 15 checks and 10 translations, plus rewards for up to 2 ads", () => {
  assertEquals(dailyCaps(false, 0), { speech_checks: 15, translations: 10 });
  assertEquals(dailyCaps(false, 1), { speech_checks: 30, translations: 15 });
  assertEquals(dailyCaps(false, 2), { speech_checks: 45, translations: 20 });
  assertEquals(dailyCaps(false, 9), { speech_checks: 45, translations: 20 });
});

Deno.test("full-access caps: 300 fair-use checks, 100 translations, ads irrelevant", () => {
  assertEquals(dailyCaps(true, 0), { speech_checks: 300, translations: 100 });
  assertEquals(dailyCaps(true, 2), { speech_checks: 300, translations: 100 });
});

Deno.test("limits left today", () => {
  assertEquals(dailyLimits(false, NO_USAGE), {
    speech_checks_left: 15,
    translations_left: 10,
    ad_rewards_left: 2,
  });
  assertEquals(dailyLimits(false, { speech_checks: 4, translations: 1, ad_rewards: 0 }), {
    speech_checks_left: 11,
    translations_left: 9,
    ad_rewards_left: 2,
  });
  assertEquals(dailyLimits(false, { speech_checks: 30, translations: 3, ad_rewards: 1 }), {
    speech_checks_left: 0,
    translations_left: 12,
    ad_rewards_left: 1,
  });
  assertEquals(dailyLimits(true, { speech_checks: 120, translations: 100, ad_rewards: 0 }), {
    speech_checks_left: 180,
    translations_left: 0,
    ad_rewards_left: 0,
  });
});

Deno.test("limits never go negative", () => {
  const limits = dailyLimits(false, { speech_checks: 99, translations: 99, ad_rewards: 5 });
  assertEquals(limits, { speech_checks_left: 0, translations_left: 0, ad_rewards_left: 0 });
});

Deno.test("usage day follows the configured time zone", () => {
  const lateUtc = new Date("2027-05-03T21:30:00Z");
  assertEquals(usageDay(lateUtc, "UTC"), "2027-05-03");
  assertEquals(usageDay(lateUtc, "Asia/Dubai"), "2027-05-04");
});
