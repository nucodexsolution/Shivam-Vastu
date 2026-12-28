# Shivam Vastu (शिवम् वास्तु) — Brand Website

> *Crafted with Integrity* — Integrated Vastu Shastra Consultancy & B.Arch Architecture Studio.

Zero-dependency static multi-page website built with semantic HTML5, three-layer CSS design tokens (`assets/css/tokens.css`), mobile-first responsive CSS (`assets/css/main.css`), and vanilla JavaScript (`assets/js/main.js`).

## Quick Editing (Single Source of Truth)

All brand details, contact numbers, placeholders, cities, services, projects, and blog articles live in `config/`:

1. **`config/site-config.json`** — Brand name, phone, WhatsApp number, email, address, founder bio/B.Arch/COA placeholders, configurable enquiry form endpoint, SEO defaults, and social links.
2. **`config/cities.json`** — Add or edit cities to auto-generate `/vastu-consultant-in/<city-slug>/` SEO landing pages.
3. **`config/content.json`** — Edit the 6 Vastu services, 6 Architecture services, projects portfolio, blog posts, testimonials, and process steps.

After editing any JSON file, regenerate all static pages, `assets/js/site-config.js`, `sitemap.xml`, and `robots.txt` with:

```powershell
powershell -ExecutionPolicy Bypass -File .\build.ps1
```

## Activating the Live Enquiry Form

Open `config/site-config.json` and replace:

```json
"endpoint": "https://formspree.io/f/REPLACE_WITH_YOUR_FORM_ID"
```

with your live Formspree, Web3Forms, or custom API endpoint URL, then re-run `build.ps1`. Until replaced, the form validates all inputs cleanly and saves submissions locally in demo mode with a direct WhatsApp handoff link.

## Placeholders to Verify Before Launch

- Studio phone number, WhatsApp number, email, and street address (`config/site-config.json`)
- Founder name, B.Arch university/year, and Council of Architecture (COA) registration number (`config/site-config.json`)
- Google Maps `mapEmbedUrl` (`config/site-config.json`)
- Completed project photos & descriptions (`config/content.json`)
- Verified client testimonials (`config/content.json`)

## Deployment

Upload the project folder directly to **Netlify**, **Cloudflare Pages**, **Vercel**, **GitHub Pages**, or any static web host — no Node.js or build step required on the server.
