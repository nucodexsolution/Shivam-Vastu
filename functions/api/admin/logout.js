// POST /api/admin/logout — Clears admin session cookie

import { jsonResponse, buildSessionCookie } from "../_lib.js";

export async function onRequestPost() {
  return jsonResponse({ ok: true }, 200, { "Set-Cookie": buildSessionCookie("", 0) });
}
