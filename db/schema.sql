-- Shivam Vastu — Cloudflare D1 (SQLite) Schema
-- Apply with: npx wrangler d1 execute shivam-vastu-db --file=./db/schema.sql

CREATE TABLE IF NOT EXISTS enquiries (
  id              TEXT PRIMARY KEY,
  created_at      TEXT NOT NULL,              -- ISO-8601 UTC timestamp
  updated_at      TEXT NOT NULL,
  source          TEXT NOT NULL CHECK (source IN ('ai_bot', 'contact_form')),
  name            TEXT NOT NULL,
  phone           TEXT NOT NULL,
  city            TEXT DEFAULT '',
  property_type   TEXT DEFAULT '',
  service         TEXT NOT NULL,
  message         TEXT DEFAULT '',
  transcript_json TEXT DEFAULT '[]',
  source_page     TEXT DEFAULT '/',
  status          TEXT NOT NULL DEFAULT 'new' CHECK (status IN ('new', 'contacted', 'booked', 'closed')),
  admin_notes     TEXT DEFAULT ''
);

CREATE INDEX IF NOT EXISTS idx_enquiries_created_at ON enquiries (created_at DESC);
CREATE INDEX IF NOT EXISTS idx_enquiries_status ON enquiries (status);
CREATE INDEX IF NOT EXISTS idx_enquiries_source ON enquiries (source);

CREATE TABLE IF NOT EXISTS bot_settings (
  id              INTEGER PRIMARY KEY CHECK (id = 1),
  auto_open       INTEGER NOT NULL DEFAULT 1,
  delay_seconds   INTEGER NOT NULL DEFAULT 4,
  welcome_message TEXT NOT NULL,
  nvidia_model    TEXT NOT NULL DEFAULT 'qwen/qwen4-35b-a3b',
  updated_at      TEXT NOT NULL
);

INSERT OR IGNORE INTO bot_settings (id, auto_open, delay_seconds, welcome_message, nvidia_model, updated_at)
VALUES (
  1,
  1,
  4,
  'Namaste! Welcome to Shivam Vastu (शिवम् वास्तु). I can guide you on Vastu Shastra, B.Arch Architecture, or both combined. May I know your name and which service you are looking for?',
  'qwen/qwen4-35b-a3b',
  datetime('now')
);
