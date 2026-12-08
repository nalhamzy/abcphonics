import { assertEquals } from "jsr:@std/assert@1";
import { NO_USAGE } from "../_shared/entitlements.ts";
import { createHandler, type Deps } from "./handler.ts";

const base: Deps = {
  authenticate: () => Promise.resolve("user-1"),
  loadAccess: () => Promise.resolve({ entitlements: [], usage: NO_USAGE }),
  now: () => new Date("2027-05-03T21:30:00Z"),
  timeZone: "Asia/Dubai",
};
const get = (deps: Partial<Deps> = {}, method = "GET") =>
  createHandler({ ...base, ...deps })(new Request("https://x.test/me-entitlements", { method }));

Deno.test("free user: free limits, day in the configured zone", async () => {
  const response = await get();
  assertEquals(response.status, 200);
  assertEquals(await response.json(), {
    full_access: false,
    entitlement: "free",
    ends_at: null,
    day: "2027-05-04",
    limits: { speech_checks_left: 15, translations_left: 10, ad_rewards_left: 2 },
  });
});

Deno.test("week pass: full access with its end date and paid limits", async () => {
  const ends_at = "2027-05-09T00:00:00Z";
  const response = await get({
    loadAccess: (_user, day) => {
      assertEquals(day, "2027-05-04");
      return Promise.resolve({
        entitlements: [{ kind: "week_pass", starts_at: "2027-05-02T00:00:00Z", ends_at }],
        usage: { speech_checks: 20, translations: 5, ad_rewards: 0 },
      });
    },
  });
  assertEquals(await response.json(), {
    full_access: true,
    entitlement: "week_pass",
    ends_at,
    day: "2027-05-04",
    limits: { speech_checks_left: 280, translations_left: 95, ad_rewards_left: 0 },
  });
});

Deno.test("no valid token: 401 in the error shape", async () => {
  const response = await get({ authenticate: () => Promise.resolve(null) });
  assertEquals(response.status, 401);
  assertEquals(await response.json(), { error: { code: "unauthorized", message_key: "error_sign_in" } });
});

Deno.test("only GET (and the CORS preflight) is served", async () => {
  assertEquals((await get({}, "POST")).status, 405);
  assertEquals((await get({}, "OPTIONS")).status, 204);
});
