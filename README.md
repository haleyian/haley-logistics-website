# Haley Logistics Co. — Public Website

The public-facing Haley Logistics Co. website is a lightweight static site hosted on Cloudflare Pages.

## Production

- Production branch: `public-homepage-direction`
- Public domain: https://haleylogistics.com
- Hosting: Cloudflare Pages
- Build command: none
- Build output directory: repository root

## Public pages

- `index.html` — homepage and completed-project archive
- `projects.html` — public Project Register
- `reports.html` — Field Reports access notice
- `information.html` — Corporate Information
- `about-founder.html` — The Founder
- `participant-application.html` — invitation information
- `personnel-access.html` and `portal-dashboard.html` — personnel sign-in and portal interface

## Development branches

- `public-homepage-direction` is the live production branch.
- `v2-development` is the separate personnel-portal development branch and public preview.
- Do not merge or promote V2 changes to production without explicit approval.

## Content and security boundaries

This repository is public. Do not commit private participant information, unredacted identities, confidential itineraries, private documents, credentials, or Supabase secret/service-role keys. The public Project Register is intentionally limited; restricted participant content belongs behind the authenticated portal and its database access policies.

The browser-side Supabase publishable key is intended for public use. Database security must be enforced by Supabase Row Level Security and server-side controls; a publishable key is not an access-control mechanism.

## Maintenance

The site uses plain HTML, CSS, static assets, and browser-side JavaScript where required. Keep the production branch stable and verify page links and responsive layouts before deploying changes.
