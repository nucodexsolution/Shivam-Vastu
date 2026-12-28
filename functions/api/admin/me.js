// GET /api/admin/me — Verifies active admin session

import { jsonResponse, requireAdmin } from "../_lib.js";

export async function onRequestGet(context) {
  const auth = await requireAdmin(context.request, context.env);
  if (!auth.ok) return auth.response;
  return jsonResponse({ ok: true, user: auth.user });
}
