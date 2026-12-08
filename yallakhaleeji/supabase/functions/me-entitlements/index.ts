import { loadAccess, serviceClient, usageTimeZone, userIdFromRequest } from "../_shared/supabase.ts";
import { createHandler } from "./handler.ts";

const db = serviceClient();

Deno.serve(createHandler({
  authenticate: (request) => userIdFromRequest(db, request),
  loadAccess: (userId, day) => loadAccess(db, userId, day),
  now: () => new Date(),
  timeZone: usageTimeZone(),
}));
