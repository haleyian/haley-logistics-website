# Haley Logistics Co. Website

A lightweight static website for Haley Logistics Co., hosted with Cloudflare Pages.

## Site structure

- `index.html` — public homepage and company overview
- `projects.html` — limited public project register
- `reports.html` — restricted field-records landing page
- `information.html` — corporate information
- `about-founder.html` — Founder profile page
- `participant-application.html` — invitation-only participation notice
- `personnel-access.html` — Supabase sign-in, invitation password setup, and password recovery
- `portal-dashboard.html` — authenticated project portal
- `styles.css` — shared responsive styling
- `assets/` — approved brand and project artwork
- `supabase/` — V2 database migrations and Founder administration Edge Function

## Deployment

Cloudflare Pages serves the static files directly; no build command is required.

- Production branch: `public-homepage-direction`
- V2 development branch: `v2-development`
- V2 public preview: `https://v2-development.haley-logistics-website.pages.dev/`

Keep V2 work on `v2-development`. Do not merge or deploy V2 changes to production without the Founder's explicit approval. The V2 portal uses the dedicated Supabase project documented in `PERSONNEL-ACCESS-V1-SETUP.md` and `V2-SUPABASE-DEPLOYMENT-RUNBOOK.md`.

## Security and content handling

- Public pages contain only information approved for public disclosure.
- Private participant content belongs in the authenticated portal and must be protected by Supabase Row Level Security.
- Never commit Supabase secret/service-role keys, passwords, private participant information, or private project documents.
- The browser-side Supabase publishable key is public by design; it is not a substitute for Row Level Security.
- Do not treat a hidden page, an unlinked URL, or `noindex` metadata as access control.
- Do not describe the portal as production-ready until participant invitation, account-management, and participant-side RLS tests have passed.
