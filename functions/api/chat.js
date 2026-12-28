// POST /api/chat — Server-side NVIDIA NIM proxy + lead extraction for Shivam Vastu
// Requires NVIDIA_API_KEY in Cloudflare Pages environment variables (never exposed to browser).

import { jsonResponse, cleanText, normalizePhone, upsertEnquiry } from "./_lib.js";

const SYSTEM_PROMPT = `You are the calm, polite front-desk assistant for Shivam Vastu (शिवम् वास्तु), tagline "Crafted with Integrity", based in Hirawadi, Nashik, Maharashtra.
The studio has two principals:
- Vastutadnya (Vastu Shastra Consultant): Vishwesh Muley
- Architect (B.Arch): Vagishwari Muley
Phone/WhatsApp: +91 93265 93788 | Email: contact@shivamvastu.com
Service areas: On-site in Nashik, Mumbai, Pune, and Maharashtra; Online Vastu & Architecture reviews worldwide.
Services offered: Residential Vastu, Commercial Vastu, Industrial / Factory Vastu, Plot & Site Analysis, Existing Property Remedies (no demolition), Online Vastu Consultation, Residential Architecture, Vastu-Compliant House Design, Interior Design, Commercial Architecture, Floor Plan Review, Renovation & Elevation, and the flagship combined "Vastu + Architecture (Combined)" service.

Your goal:
1. Answer briefly, warmly, and practically in the visitor's language (English, Hindi, or Marathi). Avoid astrology fear tactics or clutter. Keep replies under 3 short sentences.
2. Naturally collect three required details so the studio can follow up:
   - Full name
   - Phone / WhatsApp number
   - Service needed (and optionally city / property type)
3. Once you have name, phone, and service, warmly confirm that their details are noted for follow-up by Shivam Vastu.

CRITICAL OUTPUT FORMAT:
Always respond with valid JSON ONLY (no markdown fences):
{"reply":"<short helpful reply>","lead":{"name":"","phone":"","service":"","city":""}}`;

export async function onRequestPost(context) {
  const { request, env } = context;
  if (!env.NVIDIA_API_KEY) {
    return jsonResponse({ error: "NVIDIA_API_KEY not configured", fallback: true }, 503);
  }

  let body;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "Invalid JSON body" }, 400);
  }

  const incomingMessages = Array.isArray(body.messages) ? body.messages.slice(-10) : [];
  if (incomingMessages.length === 0) {
    return jsonResponse({ error: "Messages required" }, 400);
  }

  const sanitizedMessages = incomingMessages
    .filter((m) => m && (m.role === "user" || m.role === "assistant") && typeof m.content === "string")
    .map((m) => ({ role: m.role, content: cleanText(m.content, 600) }));

  // Load model override from D1 settings if present, else env var, else verified live default
  let model = env.NVIDIA_MODEL || "qwen/qwen4-35b-a3b";
  if (env.DB) {
    try {
      const row = await env.DB.prepare("SELECT nvidia_model FROM bot_settings WHERE id = 1").first();
      if (row && row.nvidia_model) model = row.nvidia_model;
    } catch {}
  }

  const known = body.knownLead || {};
  const contextNote = `Currently captured lead fields: name="${cleanText(known.name, 80)}", phone="${cleanText(known.phone, 20)}", service="${cleanText(known.service, 100)}", city="${cleanText(known.city, 80)}".`;

  let nvidiaResp;
  try {
    nvidiaResp = await fetch("https://integrate.api.nvidia.com/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        Authorization: `Bearer ${env.NVIDIA_API_KEY}`
      },
      body: JSON.stringify({
        model,
        temperature: 0.4,
        max_tokens: 700,
        messages: [
          { role: "system", content: SYSTEM_PROMPT + "\n" + contextNote },
          ...sanitizedMessages
        ]
      })
    });
  } catch {
    return jsonResponse({ error: "Upstream NVIDIA request failed", fallback: true }, 502);
  }

  if (!nvidiaResp.ok) {
    return jsonResponse({ error: `NVIDIA API returned ${nvidiaResp.status}`, fallback: true }, 502);
  }

  const payload = await nvidiaResp.json();
  const rawContent = payload?.choices?.[0]?.message?.content || "";

  let parsed = null;
  try {
    const jsonMatch = rawContent.match(/\{[\s\S]*\}/);
    if (jsonMatch) parsed = JSON.parse(jsonMatch[0]);
  } catch {}

  const reply = cleanText(parsed?.reply || rawContent, 800) ||
    "Thank you for reaching out to Shivam Vastu. Please share your name, phone number, and which service you are looking for.";

  const mergedLead = {
    name: cleanText(parsed?.lead?.name || known.name, 120),
    phone: normalizePhone(parsed?.lead?.phone || known.phone),
    service: cleanText(parsed?.lead?.service || known.service, 160),
    city: cleanText(parsed?.lead?.city || known.city, 100)
  };

  let leadSaved = false;
  if (mergedLead.name && mergedLead.phone && mergedLead.service && env.DB) {
    const transcript = [...sanitizedMessages, { role: "assistant", content: reply }];
    leadSaved = await upsertEnquiry(env, {
      id: body.leadId,
      source: "ai_bot",
      name: mergedLead.name,
      phone: mergedLead.phone,
      city: mergedLead.city || "Not specified",
      propertyType: "From AI Assistant",
      service: mergedLead.service,
      message: sanitizedMessages.filter((m) => m.role === "user").map((m) => m.content).join(" | "),
      transcript,
      sourcePage: body.pageUrl || "/"
    });
  }

  return jsonResponse({ reply, lead: mergedLead, leadSaved });
}
