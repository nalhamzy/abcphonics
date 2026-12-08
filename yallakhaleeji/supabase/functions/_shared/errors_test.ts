import { assertEquals } from "jsr:@std/assert@1";
import { bearerToken, errorResponse, json, preflight } from "./errors.ts";

Deno.test("errorResponse has the {error: {code, message_key}} shape and status", async () => {
  const response = errorResponse("limit_reached", "error_speech_limit", { limits: { speech_checks_left: 0 } });
  assertEquals(response.status, 429);
  assertEquals(response.headers.get("Content-Type"), "application/json; charset=utf-8");
  assertEquals(response.headers.get("Access-Control-Allow-Origin"), "*");
  assertEquals(await response.json(), {
    limits: { speech_checks_left: 0 },
    error: { code: "limit_reached", message_key: "error_speech_limit" },
  });
});

Deno.test("status per code", () => {
  assertEquals(errorResponse("unauthorized", "k").status, 401);
  assertEquals(errorResponse("no_speech", "k").status, 422);
  assertEquals(errorResponse("upstream_unavailable", "k").status, 503);
});

Deno.test("json keeps non-ASCII text intact", async () => {
  const response = json({ heard: "شلونك" });
  assertEquals(response.status, 200);
  assertEquals(await response.json(), { heard: "شلونك" });
});

Deno.test("preflight answers OPTIONS only", () => {
  assertEquals(preflight(new Request("https://x.test/", { method: "OPTIONS" }))?.status, 204);
  assertEquals(preflight(new Request("https://x.test/", { method: "POST" })), null);
});

Deno.test("bearerToken", () => {
  const withAuth = (value: string) => new Request("https://x.test/", { headers: { Authorization: value } });
  assertEquals(bearerToken(withAuth("Bearer abc.def")), "abc.def");
  assertEquals(bearerToken(withAuth("bearer abc")), "abc");
  assertEquals(bearerToken(withAuth("Basic abc")), null);
  assertEquals(bearerToken(new Request("https://x.test/")), null);
});
