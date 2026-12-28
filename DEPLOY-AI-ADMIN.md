# Deploying Shivam Vastu AI Bot (NVIDIA Key) & Admin Panel

This website runs in **two clean modes**:

1. **Local Preview Mode (right now on `http://localhost:8765/`):**
   - Floating WhatsApp button works immediately.
   - AI Greeting Bot captures **Name, Phone, Service, City** smoothly using guided fallback mode.
   - Contact Form & AI Bot enquiries save to browser storage and appear **date-wise** at `http://localhost:8765/admin/` (click **Open Local Preview**).
2. **Live Production Mode (Cloudflare Pages + D1 + NVIDIA NIM API):**
   - Keeps your **`NVIDIA_API_KEY`**, **`ADMIN_PASSWORD`**, and **`SESSION_SECRET`** strictly inside server-side environment variables (never exposed in browser JS).
   - Stores every **AI Bot** and **Contact Form** lead permanently in Cloudflare D1 SQLite.

## One-Time Setup on Cloudflare Pages

1. Push `C:\Users\NULL\OneDrive\Desktop\Shivam Vastu` to a GitHub repo and connect it to **Cloudflare Pages** (Framework preset: *None*, Build command: *blank*, Output directory: `.`).
2. Create the D1 database and apply `db/schema.sql`:
   ```bash
   npx wrangler d1 create shivam-vastu-db
   # Copy the returned database_id into wrangler.toml
   npx wrangler d1 execute shivam-vastu-db --remote --file=./db/schema.sql
   ```
3. In **Cloudflare Dashboard → Pages → Settings → Functions → D1 database bindings**, bind:
   - Variable name: `DB`
   - Database: `shivam-vastu-db`
4. In **Cloudflare Dashboard → Pages → Settings → Environment variables**, add these **Secrets**:
   - `NVIDIA_API_KEY` → your `nvapi-...` key from NVIDIA Build
   - `ADMIN_USERNAME` → e.g. `admin`
   - `ADMIN_PASSWORD` → strong password for `/admin/`
   - `SESSION_SECRET` → random 64-character secret string
   - `NVIDIA_MODEL` → optional (`qwen/qwen4-35b-a3b` by default — tested live with JSON lead extraction)
5. Trigger a redeploy. Visit `https://shivamvastu.com/admin/` to manage all date-wise enquiries, view AI chat transcripts, export CSV, and check your NVIDIA API connection status.
