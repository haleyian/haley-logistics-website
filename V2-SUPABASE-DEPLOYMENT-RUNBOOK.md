# V2 Supabase deployment runbook

This runbook is for the dedicated Haley Logistics V2 Supabase project only. It does not change the public website branch or production database.

Project ref: `qazmxtolwcptefahxjyr`  
V2 preview: `https://v2-development.haley-logistics-website.pages.dev`

## Before starting

- Confirm the selected Supabase project is the V2 project with ref `qazmxtolwcptefahxjyr`.
- Keep the project on the Free plan. Do not add billing, paid add-ons, or a card.
- Do not paste any secret/service-role key into GitHub, ChatGPT, browser code, or the SQL Editor.
- Do not invite real participants or add private project documents yet.

## Step 1 — Apply the second database migration

1. Open the V2 project in the Supabase Dashboard.
2. Open **SQL Editor** and choose a new query.
3. In GitHub, open `supabase/migrations/0002_content_import_and_function_grants.sql` on branch `v2-development`.
4. Copy the entire file contents into the SQL Editor.
5. Review that the selected project is the V2 project ref above, then run the query.
6. Confirm Supabase reports success. The migration creates one transactional content-import function and tightens execute grants on the access helper functions.

Do not rerun the first migration. The second migration is intended to follow the already-applied `0001_personnel_access.sql`.

A third small hardening migration has since been added: `supabase/migrations/0003_draft_by_default.sql`. After 0002 succeeds, apply 0003 the same way. It changes only the default visibility of newly inserted projects and sections to Draft; it does not change the visibility of existing rows.

A fourth hardening migration has since been added: `supabase/migrations/0004_safe_content_import_visibility.sql`. Apply it after 0003. It makes newly imported sections Draft and preserves the existing publication state when content is re-imported, preventing an import from publishing section content accidentally.

## Step 2 — Allow the V2 authentication redirect

1. In the V2 Supabase project, open **Authentication → URL Configuration**.
2. Leave the existing **Site URL** unchanged. Do not change the production site URL for this task.
3. Under **Redirect URLs**, add this exact URL:

   `https://v2-development.haley-logistics-website.pages.dev/personnel-access.html`

4. Save the change.

This allows invitation and password-recovery links to return to the V2 preview instead of production.

## Step 3 — Deploy the Founder administration function

The function source is in GitHub at:

`supabase/functions/founder-users/index.ts` on branch `v2-development`.

1. In the V2 Supabase project, open **Edge Functions**.
2. Choose **Deploy a new function → Via Editor**.
3. Name the function exactly `founder-users`.
4. Replace the starter code with the complete contents of the GitHub file above.
5. Deploy the function.
6. For the current function implementation, turn **Verify JWT with legacy secret** OFF and save. The function validates the bearer token itself with Supabase Auth and checks the trusted `app_metadata.role` value. Do not turn off the function's own authentication checks or remove the Founder-role check.

The function uses the project URL and secret-key environment values automatically injected by Supabase Edge Functions. It reads the `default` key from `SUPABASE_SECRET_KEYS`. Do not create or paste a custom secret for these values. Never expose the secret key.

Supabase currently documents dashboard-based Edge Function deployment here:
https://supabase.com/docs/guides/functions/quickstart-dashboard

## Step 4 — Confirm the function is deployed

The deployed function should be named `founder-users`. Do not test by entering a secret key into the browser or sharing one in chat.

Once deployed, sign in to the V2 preview as the Founder and refresh the dashboard. The Personnel Administration panel should attempt to load the account list. If it shows an error, stop and report the exact error text; do not invite anyone yet.

## Step 5 — Email limitation to resolve before real use

The Founder successfully received a password-reset email from Supabase's built-in sender during the V2 preview test, and the link opened the password-setting screen. This confirms the flow for the Founder address only; it does not prove reliable delivery to all invited participants. Supabase's built-in hosted email service is rate-limited and intended for testing, so test delivery to a non-team participant address before relying on it for real participants.

Manual Gmail remains the approved method for sending invitation links. No custom SMTP provider is configured or authorized. Do not add a paid service or enable a subscription without explicit permission.

Supabase email limits:
https://supabase.com/docs/guides/auth/testing-auth-flows

## Test sequence after deployment

Use disposable test participant accounts only:

1. Founder can load the participant account list.
2. Founder generates an invitation link for a test address.
3. The test invitation link opens the V2 Personnel Access page and permits first-time password setup.
4. The test participant can sign in and see only published projects and sections.
5. The participant cannot create, edit, publish, or delete projects or sections.
6. Founder can suspend the test participant; the participant cannot sign in while suspended.
7. Founder can reactivate the participant.
8. Founder can deactivate the test participant.
9. The Founder account remains unaffected throughout.

Do not put private material into the portal until these checks, the reset-email delivery test, and the RLS checks have passed.

## Official Supabase references

- Edge Function dashboard deployment: https://supabase.com/docs/guides/functions/quickstart-dashboard
- Edge Function secrets: https://supabase.com/docs/guides/functions/secrets
- Auth redirect URLs: https://supabase.com/docs/guides/auth/redirect-urls
- Hosted Auth email limits: https://supabase.com/docs/guides/auth/testing-auth-flows
