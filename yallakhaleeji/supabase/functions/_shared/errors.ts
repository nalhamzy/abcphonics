// HTTP helpers shared by every Edge Function. Errors always have the SPEC §8
// shape {error: {code, message_key}}: `code` is for the app's logic and
// `message_key` names an ARB string, so the user is told in their own language.

export type ErrorCode =
  | "bad_request"
  | "unauthorized"
  | "forbidden"
  | "not_found"
  | "method_not_allowed"
  | "payload_too_large"
  | "limit_reached"
  | "no_speech"
  | "upstream_unavailable"
  | "internal";

const STATUS: Record<ErrorCode, number> = {
  bad_request: 400,
  unauthorized: 401,
  forbidden: 403,
  not_found: 404,
  method_not_allowed: 405,
  payload_too_large: 413,
  limit_reached: 429,
  no_speech: 422,
  upstream_unavailable: 503,
  internal: 500,
};

export const CORS_HEADERS: Record<string, string> = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Headers": "authorization, x-client-info, apikey, content-type",
  "Access-Control-Allow-Methods": "GET, POST, OPTIONS",
};

export function json(body: unknown, status = 200, headers: Record<string, string> = {}): Response {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...CORS_HEADERS, "Content-Type": "application/json; charset=utf-8", ...headers },
  });
}

/** `extra` is merged next to `error`, e.g. the remaining `limits`. */
export function errorResponse(
  code: ErrorCode,
  messageKey: string,
  extra: Record<string, unknown> = {},
): Response {
  return json({ ...extra, error: { code, message_key: messageKey } }, STATUS[code]);
}

/** Answers a CORS preflight; returns null for any other request. */
export function preflight(request: Request): Response | null {
  return request.method === "OPTIONS" ? new Response(null, { status: 204, headers: CORS_HEADERS }) : null;
}

/** The bearer token of a request, or null. */
export function bearerToken(request: Request): string | null {
  const match = /^Bearer\s+(.+)$/i.exec(request.headers.get("Authorization") ?? "");
  return match ? match[1] : null;
}
