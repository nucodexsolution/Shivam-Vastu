// Shared helpers for Shivam Vastu Cloudflare Pages Functions (Web Crypto, zero deps)

export const SESSION_COOKIE = "sv_admin_session";
const SESSION_TTL_SECONDS = 60 * 60 * 12; // 12 hours

export function jsonResponse(data, status = 200, extraHeaders = {}) {
  return new Response(JSON.stringify(data), {
    status,
    headers: {
      "Content-Type": "application/json; charset=utf-8",
      "Cache-Control": "no-store",
      "X-Content-Type-Options": "nosniff",
      ...extraHeaders
    }
  });
}

export function cleanText(val, maxLen = 500) {
  if (val == null) return "";
  return String(val).replace(/\s+/g, " ").trim().slice(0, maxLen);
}

export function normalizePhone(val) {
  const s = String(val || "").replace(/[^0-9+]/g, "").trim();
  const digits = s.replace(/\D/g, "");
  if (digits.length < 8 || digits.length > 15) return "";
  return s;
}

export function timingSafeEqual(a, b) {
  const enc = new TextEncoder();
  const ba = enc.encode(String(a || ""));
  const bb = enc.encode(String(b || ""));
  if (ba.length !== bb.length) return false;
  let diff = 0;
  for (let i = 0; i < ba.length; i++) diff |= ba[i] ^ bb[i];
  return diff === 0;
}

function toBase64Url(buf) {
  const bytes = new Uint8Array(buf);
  let bin = "";
  for (let i = 0; i < bytes.length; i++) bin += String.fromCharCode(bytes[i]);
  return btoa(bin).replace(/\+/g, "-").replace(/\//g, "_").replace(/=+$/, "");
}

function fromBase64Url(str) {
  const padded = str.replace(/-/g, "+").replace(/_/g, "/") + "===".slice((str.length + 3) % 4);
  const bin = atob(padded);
  const bytes = new Uint8Array(bin.length);
  for (let i = 0; i < bin.length; i++) bytes[i] = bin.charCodeAt(i);
  return bytes;
}

async function hmacSign(message, secret) {
  const enc = new TextEncoder();
  const key = await crypto.subtle.importKey(
    "raw",
    enc.encode(secret),
    { name: "HMAC", hash: "SHA-256" },
    false,
    ["sign"]
  );
  const sig = await crypto.subtle.sign("HMAC", key, enc.encode(message));
  return toBase64Url(sig);
}

export async function createSessionToken(username, secret) {
  const exp = Math.floor(Date.now() / 1000) + SESSION_TTL_SECONDS;
  const payload = toBase64Url(new TextEncoder().encode(JSON.stringify({ u: username, exp })));
  const sig = await hmacSign(payload, secret);
  return `${payload}.${sig}`;
}

export function buildSessionCookie(token, maxAge = SESSION_TTL_SECONDS) {
  return `${SESSION_COOKIE}=${token}; HttpOnly; Secure; SameSite=Strict; Path=/; Max-Age=${maxAge}`;
}

export function parseCookie(request, name) {
  const raw = request.headers.get("Cookie") || "";
  const parts = raw.split(";");
  for (const part of parts) {
    const idx = part.indexOf("=");
    if (idx === -1) continue;
    if (part.slice(0, idx).trim() === name) return part.slice(idx + 1).trim();
  }
  return "";
}

export async function requireAdmin(request, env) {
  const secret = env.SESSION_SECRET;
  if (!secret) return { ok: false, response: jsonResponse({ error: "SESSION_SECRET is not configured on server." }, 500) };
  const token = parseCookie(request, SESSION_COOKIE);
  if (!token || !token.includes(".")) return { ok: false, response: jsonResponse({ error: "Unauthorized" }, 401) };
  const [payload, sig] = token.split(".");
  const expected = await hmacSign(payload, secret);
  if (!timingSafeEqual(sig, expected)) return { ok: false, response: jsonResponse({ error: "Unauthorized" }, 401) };
  try {
    const data = JSON.parse(new TextDecoder().decode(fromBase64Url(payload)));
    if (!data.exp || data.exp < Math.floor(Date.now() / 1000)) {
      return { ok: false, response: jsonResponse({ error: "Session expired" }, 401) };
    }
    return { ok: true, user: data.u };
  } catch {
    return { ok: false, response: jsonResponse({ error: "Invalid session" }, 401) };
  }
}

export async function upsertEnquiry(env, rec) {
  if (!env.DB) return false;
  const now = new Date().toISOString();
  const id = cleanText(rec.id, 80) || `${rec.source === "ai_bot" ? "bot" : "frm"}-${Date.now()}-${Math.random().toString(36).slice(2, 7)}`;
  const source = rec.source === "ai_bot" ? "ai_bot" : "contact_form";
  const name = cleanText(rec.name, 120);
  const phone = normalizePhone(rec.phone);
  const service = cleanText(rec.service, 160);
  if (!name || !phone || !service) return false;

  const city = cleanText(rec.city, 100);
  const propertyType = cleanText(rec.propertyType, 100);
  const message = cleanText(rec.message, 2000);
  const sourcePage = cleanText(rec.sourcePage, 200) || "/";
  const transcript = JSON.stringify(Array.isArray(rec.transcript) ? rec.transcript.slice(-24) : []);

  await env.DB.prepare(`
    INSERT INTO enquiries (id, created_at, updated_at, source, name, phone, city, property_type, service, message, transcript_json, source_page, status, admin_notes)
    VALUES (?1, ?2, ?3, ?4, ?5, ?6, ?7, ?8, ?9, ?10, ?11, ?12, 'new', '')
    ON CONFLICT(id) DO UPDATE SET
      updated_at = excluded.updated_at,
      name = excluded.name,
      phone = excluded.phone,
      city = CASE WHEN excluded.city != '' THEN excluded.city ELSE enquiries.city END,
      service = excluded.service,
      message = CASE WHEN excluded.message != '' THEN excluded.message ELSE enquiries.message END,
      transcript_json = excluded.transcript_json
  `)
    .bind(id, now, now, source, name, phone, city, propertyType, service, message, transcript, sourcePage)
    .run();

  return true;
}
