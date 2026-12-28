// GET / PUT /api/admin/settings — Protected AI Bot configuration (never returns secret key)

import { jsonResponse, requireAdmin, cleanText } from "../_lib.js";

export async function onRequestGet(context) {
  const { request, env } = context;
  const auth = await requireAdmin(request, env);
  if (!auth.ok) return auth.response;

  let settings = {
    autoOpen: true,
    delaySeconds: 4,
    welcomeMessage: "Namaste! Welcome to Shivam Vastu (शिवम् वास्तु). May I know your name and which service you are looking for?",
    nvidiaModel: env.NVIDIA_MODEL || "qwen/qwen4-35b-a3b"
  };

  if (env.DB) {
    const row = await env.DB.prepare("SELECT * FROM bot_settings WHERE id = 1").first();
    if (row) {
      settings = {
        autoOpen: Boolean(row.auto_open),
        delaySeconds: Number(row.delay_seconds) || 4,
        welcomeMessage: row.welcome_message,
        nvidiaModel: row.nvidia_model || settings.nvidiaModel
      };
    }
  }

  return jsonResponse({
    settings,
    nvidiaKeyConfigured: Boolean(env.NVIDIA_API_KEY),
    databaseConfigured: Boolean(env.DB)
  });
}

export async function onRequestPut(context) {
  const { request, env } = context;
  const auth = await requireAdmin(request, env);
  if (!auth.ok) return auth.response;
  if (!env.DB) return jsonResponse({ error: "DB binding missing." }, 503);

  let body;
  try {
    body = await request.json();
  } catch {
    return jsonResponse({ error: "Invalid JSON" }, 400);
  }

  const autoOpen = body.autoOpen ? 1 : 0;
  const delaySeconds = Math.max(0, Math.min(30, parseInt(body.delaySeconds, 10) || 4));
  const welcomeMessage = cleanText(body.welcomeMessage, 400) || "Namaste! Welcome to Shivam Vastu.";
  const nvidiaModel = cleanText(body.nvidiaModel, 120) || "qwen/qwen4-35b-a3b";
  const now = new Date().toISOString();

  await env.DB.prepare(`
    UPDATE bot_settings
    SET auto_open = ?, delay_seconds = ?, welcome_message = ?, nvidia_model = ?, updated_at = ?
    WHERE id = 1
  `).bind(autoOpen, delaySeconds, welcomeMessage, nvidiaModel, now).run();

  return jsonResponse({ ok: true });
}
