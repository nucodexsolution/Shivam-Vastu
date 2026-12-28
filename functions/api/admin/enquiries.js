// GET / PATCH / DELETE /api/admin/enquiries — Protected date-wise enquiries management

import { jsonResponse, requireAdmin, cleanText } from "../_lib.js";

const VALID_STATUSES = ["new", "contacted", "booked", "closed"];

export async function onRequestGet(context) {
  const { request, env } = context;
  const auth = await requireAdmin(request, env);
  if (!auth.ok) return auth.response;
  if (!env.DB) return jsonResponse({ error: "DB binding missing." }, 503);

  const url = new URL(request.url);
  const status = url.searchParams.get("status") || "";
  const source = url.searchParams.get("source") || "";
  const fromDate = url.searchParams.get("from") || "";
  const toDate = url.searchParams.get("to") || "";
  const q = cleanText(url.searchParams.get("q") || "", 80).toLowerCase();

  const clauses = [];
  const params = [];

  if (VALID_STATUSES.includes(status)) {
    clauses.push("status = ?");
    params.push(status);
  }
  if (source === "ai_bot" || source === "contact_form") {
    clauses.push("source = ?");
    params.push(source);
  }
  if (/^\d{4}-\d{2}-\d{2}$/.test(fromDate)) {
    clauses.push("date(created_at, '+330 minutes') >= ?");
    params.push(fromDate);
  }
  if (/^\d{4}-\d{2}-\d{2}$/.test(toDate)) {
    clauses.push("date(created_at, '+330 minutes') <= ?");
    params.push(toDate);
  }
  if (q) {
    clauses.push("(lower(name) LIKE ? OR lower(phone) LIKE ? OR lower(city) LIKE ? OR lower(service) LIKE ?)");
    const like = `%${q}%`;
    params.push(like, like, like, like);
  }

  const where = clauses.length ? `WHERE ${clauses.join(" AND ")}` : "";
  const stmt = env.DB.prepare(`SELECT * FROM enquiries ${where} ORDER BY created_at DESC LIMIT 500`);
  const res = params.length ? await stmt.bind(...params).all() : await stmt.all();

  const items = (res.results || []).map((row) => ({
    id: row.id,
    createdAt: row.created_at,
    updatedAt: row.updated_at,
    source: row.source,
    name: row.name,
    phone: row.phone,
    city: row.city,
    propertyType: row.property_type,
    service: row.service,
    message: row.message,
    transcript: safeParseJson(row.transcript_json),
    sourcePage: row.source_page,
    status: row.status,
    adminNotes: row.admin_notes || ""
  }));

  return jsonResponse({ enquiries: items });
}

export async function onRequestPatch(context) {
  const { request, env } = context;
  const auth = await requireAdmin(request, env);
  if (!auth.ok) return auth.response;

  let body;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "Invalid JSON" }, 400);
  }

  const id = cleanText(body.id, 80);
  if (!id) return jsonResponse({ error: "Missing enquiry id" }, 400);

  const status = VALID_STATUSES.includes(body.status) ? body.status : null;
  const adminNotes = typeof body.adminNotes === "string" ? body.adminNotes.slice(0, 2000) : null;
  const now = new Date().toISOString();

  if (status && adminNotes !== null) {
    await env.DB.prepare("UPDATE enquiries SET status = ?, admin_notes = ?, updated_at = ? WHERE id = ?")
      .bind(status, adminNotes, now, id).run();
  } else if (status) {
    await env.DB.prepare("UPDATE enquiries SET status = ?, updated_at = ? WHERE id = ?")
      .bind(status, now, id).run();
  } else if (adminNotes !== null) {
    await env.DB.prepare("UPDATE enquiries SET admin_notes = ?, updated_at = ? WHERE id = ?")
      .bind(adminNotes, now, id).run();
  }

  return jsonResponse({ ok: true });
}

export async function onRequestDelete(context) {
  const { request, env } = context;
  const auth = await requireAdmin(request, env);
  if (!auth.ok) return auth.response;

  const url = new URL(request.url);
  const id = cleanText(url.searchParams.get("id") || "", 80);
  if (!id) return jsonResponse({ error: "Missing enquiry id" }, 400);

  await env.DB.prepare("DELETE FROM enquiries WHERE id = ?").bind(id).run();
  return jsonResponse({ ok: true });
}

function safeParseJson(str) {
  try {
    const v = JSON.parse(str || "[]");
    return Array.isArray(v) ? v : [];
  } catch {
    return [];
  }
}
