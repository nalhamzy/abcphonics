// GET /me/entitlements — current access and the limits remaining today
// (SPEC §8). The app caches the answer for 24 hours so it can work offline
// (SPEC §10).

import { dailyLimits, resolveAccess, usageDay } from "../_shared/entitlements.ts";
import { errorResponse, json, preflight } from "../_shared/errors.ts";
import type { AccessRows } from "../_shared/supabase.ts";

export interface Deps {
  authenticate(request: Request): Promise<string | null>;
  loadAccess(userId: string, day: string): Promise<AccessRows>;
  now(): Date;
  timeZone: string;
}

export function createHandler(deps: Deps): (request: Request) => Promise<Response> {
  return async (request) => {
    const options = preflight(request);
    if (options) return options;
    if (request.method !== "GET") return errorResponse("method_not_allowed", "error_generic");

    const userId = await deps.authenticate(request);
    if (!userId) return errorResponse("unauthorized", "error_sign_in");

    const now = deps.now();
    const day = usageDay(now, deps.timeZone);
    const { entitlements, usage } = await deps.loadAccess(userId, day);
    const access = resolveAccess(entitlements, now);

    return json({
      full_access: access.full_access,
      entitlement: access.kind,
      ends_at: access.ends_at,
      day,
      limits: dailyLimits(access.full_access, usage),
    });
  };
}
