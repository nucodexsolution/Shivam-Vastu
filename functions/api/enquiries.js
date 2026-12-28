// POST /api/enquiries — Public endpoint saving Contact Form & fallback AI Bot leads to D1

import { jsonResponse, cleanText, normalizePhone, upsertEnquiry } from "./_lib.js";

export async function onRequestPost(context) {
  const { request, env } = context;
  let body;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "Invalid JSON payload." }, 400);
  }

  const name = cleanText(body.name, 120);
  const phone = normalizePhone(body.phone);
  const service = cleanText(body.service, 160);

  if (name.length < 2) return jsonResponse({ error: "Valid name is required." }, 400);
  if (!phone) return jsonResponse({ error: "Valid phone number is required." }, 400);
  if (!service) return jsonResponse({ error: "Service selection is required." }, 400);

  if (!env.DB) {
    return jsonResponse({ error: "Database binding DB is not configured." }, 503);
  }

  const ok = await upsertEnquiry(env, {
    id: body.id,
    source: body.source === "ai_bot" ? "ai_bot" : "contact_form",
    name,
    phone,
    city: body.city,
    propertyType: body.propertyType,
    service,
    message: body.message,
    transcript: body.transcript,
    sourcePage: body.sourcePage || "/"
  });

  if (!ok) return jsonResponse({ error: "Unable to save enquiry." }, 500);
  return jsonResponse({ ok: true }, 201);
}
