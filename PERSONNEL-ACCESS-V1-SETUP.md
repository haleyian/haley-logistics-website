# Personnel Access V1 — implementation notes

This branch is the development copy. The public production branch is not changed.

## V1 scope

- Invitation-only individual accounts; Founder is the only inviter.
- Participants set their password from the invitation and can request password resets.
- Authenticated participants can see all published projects and all four sections by default:
  - Project information (database key: `overview`)
  - Itinerary
  - Documents
  - Gallery
- Founder can suspend or deactivate accounts.
- No participant uploads in V1. Upload, approval, and auto-approval workflows are deliberately out of scope.

## Proposed $0 architecture

- Cloudflare Pages for the existing website and portal front end.
- Supabase Free for authentication, Postgres, and (if needed later) private file storage.
- Supabase Row Level Security (RLS) is the security boundary. Hiding links in the browser is not access control.
- No service-role/secret key may ever be placed in browser code or committed to this repository.

## Free-plan caveats verified 20 Dec 2026

- Supabase Free is $0/month within its quotas, but projects may pause after one week of inactivity.
- The Free plan currently includes 500 MB database, 1 GB file storage, 5 GB egress and 50,000 monthly active users.
- Supabase's built-in email sender only sends to addresses belonging to the Supabase organization and is limited to 2 emails/hour. Real participant invitations and password resets require custom SMTP or an Auth email hook. We will not assume that email delivery is solved merely by enabling Supabase Auth.
- No paid plan, add-on, email provider or subscription is authorized.

## Database foundation

Apply `supabase/migrations/0001_personnel_access.sql` and then `supabase/migrations/0002_content_import_and_function_grants.sql` to the dedicated V2 Supabase project after reviewing them. It creates project and section records plus optional per-user overrides. With no override row, an authenticated participant has access; an explicit false override restricts access. Founder administration is recognized only from the trusted JWT `app_metadata.role = founder_admin`, never from user-editable metadata.

This migration is a foundation, not a complete portal. It does not yet create a Founder account, send invitations, suspend users, or build the front end. Those require a server-side admin operation and a configured Supabase project. Do not deploy a client-only mock login as if it were secure.

## Setup still required

1. Create a Supabase account and a dedicated project on the Free plan.
2. Keep billing on Free; do not add a card or enable paid add-ons unless separately approved.
3. Configure a real email delivery method before inviting non-team participants.
4. Set the project URL and publishable key as public front-end configuration. Keep all secret keys server-side in Cloudflare Pages environment variables.
5. Create the Founder account and assign the trusted `founder_admin` app metadata using a server-side/admin process.
6. Apply migrations `0001_personnel_access.sql` and `0002_content_import_and_function_grants.sql`, then test RLS with a Founder account and at least two participant accounts before adding private project material.

## Safety / release rules

- Work only on `v2-development`.
- Do not change or merge into `public-homepage-direction`.
- Do not put private files or participant data in the public repository or public static assets.
- Do not claim the portal is secure or production-ready until authentication, invitation, password reset, account suspension/deactivation, and RLS tests pass.


## Founder participant administration function

Source is in `supabase/functions/founder-users/index.ts`. It is deliberately server-side because account creation, suspension, reactivation, and deletion require the Supabase service-role key.

Supported actions:
- `list`: list up to 200 accounts and basic account status.
- `invite`: generate a one-time invitation link for the Founder to copy into a manually composed email from the Founder's personal email account. The function does not send email.
- `suspend`: block sign-in using a long Supabase ban duration.
- `reactivate`: remove the ban.
- `deactivate`: delete the participant Auth user. This is destructive and should be used only when account removal is intended.

Deployment requirements (not yet completed):
1. Deploy the function as `founder-users` to the dedicated Supabase project.
2. Supabase automatically provides `SUPABASE_URL` and `SUPABASE_SECRET_KEYS` to hosted Edge Functions. The function reads the `default` secret key from that injected JSON dictionary. Do not copy a secret key into Git or browser code, and do not create a custom secret with a `SUPABASE_` prefix.
3. The invitation redirect is set to the V2 preview Personnel Access page. Add the exact URL `https://v2-development.haley-logistics-website.pages.dev/personnel-access.html` to Authentication > URL Configuration > Redirect URLs before sending a test invitation. Leave the production Site URL unchanged.
4. Keep JWT verification enabled. The function also checks the caller's current user record and trusted `app_metadata.role = founder_admin`. CORS is restricted to the V2 preview origin.
5. Test invitation, first password setup, suspension, reactivation, and deletion with disposable test accounts before use with real invitees.

The function's code is not deployed yet, and account administration has not been verified end to end. Supabase's built-in email sender is restricted to organization team addresses and a low hourly limit. Because participant self-service password resets are required, a working email delivery method is still needed for reset messages to arbitrary participant addresses. Manual Gmail invitations do not solve this. Do not claim resets are operational until delivery is configured and tested.

The source being committed does not mean the function is deployed or that participant administration is operational. The Founder-only dashboard panel is now wired to call this function. The function itself is not yet deployed, so account listing and actions will not work until deployment and testing are complete. The manual Gmail workflow for invitation links remains intentional; no SMTP provider is configured.


## Current implementation status — 20 Dec 2026

- Founder dashboard includes a gated participant-administration panel for account listing, invitation-link generation, suspension, reactivation, and deactivation.
- Invitation links are displayed for manual delivery; the portal does not send invitation email.
- The Personnel Access page now includes a first-password form for invitation links and a password-update form for recovery links.
- These flows are committed source code only. The Edge Function is not deployed and live email delivery / end-to-end account flows have not been verified.
- Password-reset email delivery still depends on a working Supabase Auth email sender. Manual invitation email does not provide password-reset email delivery. Do not invite real participants until this is resolved and tested.


## Additional implementation safeguards

- New projects created in the dashboard default to Draft so a new entry is not exposed to participants before review.
- Complete project packages are imported through the `import_project_content` database function in migration 0002. The summary and four sections update in one transaction, avoiding a partially imported project if one section fails.
- Migration 0002 limits execution of access helper functions to authenticated users.
- Participant administration now paginates through account listings and refuses to suspend, reactivate, or delete any Founder administrator account.
- Participant dashboard content is rendered as read-only text. Sections hidden by RLS are not displayed.


## Invitation first-password routing correction

The invitation generator now redirects to the V2 Personnel Access page with `?mode=invite`. This explicitly opens the first-password form after the Supabase invitation code is exchanged, including PKCE-style redirects where the URL does not contain a `type=invite` hash. The deployed Edge Function must be redeployed from the latest `v2-development` source before generating any invitations.
