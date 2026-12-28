// POST /api/admin/login — Authenticates admin and issues HttpOnly HMAC session cookie

import { jsonResponse, timingSafeEqual, createSessionToken, buildSessionCookie } from "../_lib.js";

export async function onRequestPost(context) {
  const { request, env } = context;
  const expectedUser = env.ADMIN_USERNAME || "admin";
  const expectedPass = env.ADMIN_PASSWORD;
  const secret = env.SESSION_SECRET;

  if (!expectedPass || !secret) {
    return jsonResponse({ error: "Admin credentials or SESSION_SECRET are not configured on server." }, 500);
  }

  let body;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "Invalid request." }, 400);
  }

  const userOk = timingSafeEqual(String(body.username || "").trim(), expectedUser);
  const passOk = timingSafeEqual(String(body.password || ""), expectedPass);
  if (!userOk || !passOk) {
    return jsonResponse({ error: "Invalid username or password." }, 401);
  }

  const token = await createSessionToken(expectedUser, secret);
  return jsonResponse({ ok: true, user: expectedUser }, 200, { "Set-Cookie": buildSessionCookie(token) });
}
