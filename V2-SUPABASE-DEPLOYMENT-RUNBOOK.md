# V2 Supabase deployment runbook

This runbook is for the dedicated Haley Logistics V2 Supabase project only. It does not change the public website branch or production database.

Project ref: `qazmxtolwcptefahxjyr`  
V2 preview: `https://v2-development.haley-logistics-website.pages.dev`

## Current deployment status

The following setup steps have already been completed in the V2 project:

- The dedicated Supabase project is created and connected to the V2 preview.
- The Founder Auth account exists and has trusted `app_metadata.role = founder_admin`.
- The repository contains eight numbered migration files (`0001`–`0008`). The live Supabase migration-history table currently returns six timestamped entries: `private_project_file_storage`, `restrict_internal_rls_event_trigger`, `personnel_access_policy_performance`, `corporate_document_register_and_private_storage`, `restrict_participant_corporate_documents_to_issued`, and `seed_known_project_register_drafts`. The history query did **not** return entries corresponding to repository migrations `0001`–`0004`; their application state must be reconciled before any future migration replay or fresh-environment procedure is treated as authoritative.
- The `founder-users` Edge Function is deployed.
- The Founder dashboard has successfully loaded the account list through that function.
- The private `corporate-documents` bucket and `public.corporate_documents` register have been created. Five initial register rows are seeded; all are unpublished and have no files attached.
- The Corporate Documents page is implemented at `corporate-documents.html` on `v2-development`.
- The function's “Verify JWT with legacy secret” setting is OFF. The function performs its own bearer-token validation and Founder-role check.
- Manual invitation email from the Founder's personal email is the chosen V1 workflow. No SMTP integration is configured.

**Do not rerun any migration just because this runbook is opened.** The repository migration files and live migration-history records are not currently a one-to-one match. Resolve that discrepancy against the actual schema and original deployment record before attempting a replay, reset, or fresh-environment setup. The remaining application checks are listed under “Outstanding verification” below.

## Operating and security constraints

- Keep the project on the Supabase Free plan. Do not add billing, paid add-ons, or a card.
- Do not paste any secret/service-role key into GitHub, ChatGPT, browser code, or the SQL Editor.
- Do not invite real participants or add private project documents until participant access and account flows have been tested.
- Work only on GitHub branch `v2-development`; do not change the production branch `public-homepage-direction`.

## Database migration reference

The V2 repository branch contains these numbered files in `supabase/migrations/`:

1. `0001_personnel_access.sql` — project and section tables, access overrides, helper functions, and RLS policies.
2. `0002_content_import_and_function_grants.sql` — transactional content-import function and execute grants.
3. `0003_draft_by_default.sql` — new projects and sections default to Draft.
4. `0004_safe_content_import_visibility.sql` — imported sections default to Draft and re-imports preserve existing publication settings.
5. `0005_private_project_file_storage.sql` — private project file bucket and access policies.
6. `0006_corporate_document_register.sql` — corporate document register, initial five records, private corporate file bucket, and Founder/participant read policies.
7. `0007_restrict_participant_corporate_documents_to_issued.sql` — restrict participant visibility to records that are both published and Issued.
8. `0008_seed_known_project_register_drafts.sql` — seed the five known project records as unpublished drafts.
9. `0009_require_published_parent_project_for_sections.sql` — require the parent project and the section itself to be published before participant section reads.

**Live-history reconciliation required:** the current V2 database query of `supabase_migrations.schema_migrations` returned these six entries:

- `20261222185440` — `private_project_file_storage`
- `20261222193924` — `restrict_internal_rls_event_trigger`
- `20261222194107` — `personnel_access_policy_performance`
- `20261230000616` — `corporate_document_register_and_private_storage`
- `20261230001319` — `restrict_participant_corporate_documents_to_issued`
- `20261230002947` — `seed_known_project_register_drafts`

The live history does not show entries for repository files `0001`–`0004`. A read-only schema inspection on December 31, 2026 found the expected five public tables, the four core access helper functions, the Founder/participant policies, the `import_project_content` function, and the Draft defaults introduced by `0003`. The live `import_project_content` definition matches the safety-preserving implementation in `0004`; it is executable by `authenticated` and not by `anon`. The inspected project and corporate storage buckets are both private with a 25 MiB file limit. The live policy definitions also match the intended project-file and issued-corporate-document visibility rules in `0005` and `0007`. These observations establish that the relevant schema/function/policy effects are present; they do **not** establish how or when repository migrations `0001`–`0004` were applied or prove byte-for-byte migration provenance.

The six live history entries align by purpose with the repository's later work as follows: `private_project_file_storage` with `0005`; `corporate_document_register_and_private_storage` with `0006`; `restrict_participant_corporate_documents_to_issued` with `0007`; and `seed_known_project_register_drafts` with `0008`. The two additional history entries, `restrict_internal_rls_event_trigger` and `personnel_access_policy_performance`, have no corresponding numbered file in the current repository migration directory. The first-four migration-history gap remains an audit/provenance issue, not evidence that those schema changes are absent.

Do not replay migrations `0001`–`0004` against the live database. Do not insert or alter migration-history rows merely to make the lists match. Before a future migration replay, reset, or fresh-environment setup, compare the current schema and the complete migration set against the original deployment record and resolve the two additional history entries. For a new environment, create a clean dedicated V2 database and prepare a reviewed, ordered baseline that includes the effects of `0001`–`0004` plus the two additional hardening changes; test that baseline separately before applying it. Never apply V2 migrations to the production database.

**Read-only inspection snapshot (December 31, 2026):** five public application tables present; five project records; four project sections; five corporate-document register rows; both storage buckets private; `projects.is_published` and `project_sections.is_published` default to false; no custom triggers on `projects` or `project_sections`. The live corporate-document SELECT policy requires both `is_published` and `status = 'Issued'`.

### RLS simulation and remediation (December 31, 2026)

A transaction-scoped RLS simulation using the `authenticated` database role and test JWT claims exposed a policy gap: a participant could directly select a published section belonging to an unpublished project, even though the unpublished project itself was hidden. The dashboard's project list was not sufficient protection because the section table could be queried directly. This was corrected by migration `0009_require_published_parent_project_for_sections`, which adds a parent-project publication check to the participant section SELECT policy. The Founder management policy remains separate and unchanged.

After applying migration `0009`, transaction-scoped simulations returned the expected results:
- A published project and its published section are visible to a participant with no restrictive override.
- An unpublished project and its sections are hidden, including a section whose own publication flag is true.
- An unpublished section is hidden.
- A project-level `can_view = false` override hides the project and its sections.
- A section-level `can_view = false` override hides that section.
- A published Issued corporate document and its private file are visible; a published Under Review record and its private file are hidden.
- Founder claims retain access to unpublished projects, sections, and Under Review corporate records.

All fixtures were inserted inside transactions and rolled back; no test content was retained. These were database RLS simulations using JWT claim settings, **not** end-to-end browser sessions or a newly created disposable Auth account. Invitation redemption, password setup/reset, account suspension/reactivation/deactivation, and participant-side UI behavior remain unverified. Do not treat these simulations as a replacement for the outstanding real Auth-flow test.

The current Supabase security lint still reports the leaked-password protection setting as disabled and flags three authenticated-callable `SECURITY DEFINER` helper functions. The three helpers are currently used by RLS policies and the Founder UI; do not revoke their execute grants without redesigning and retesting those dependencies. Leaked-password protection remains a dashboard Auth setting to address separately.

## Authentication redirect configuration

The V2 Personnel Access page is:

`https://v2-development.haley-logistics-website.pages.dev/personnel-access.html`

In the V2 Supabase project, the redirect URL must be allowed under **Authentication → URL Configuration → Redirect URLs**. Leave the existing **Site URL** unchanged; do not change the production site URL for V2 development.

Invitation links generated by the current Edge Function redirect to the V2 Personnel Access page with `?mode=invite`. The page uses this mode to open the first-password form after the invitation code is exchanged. Recovery links use the password-recovery flow.

## Founder administration Edge Function

Source file:

`supabase/functions/founder-users/index.ts` on branch `v2-development`.

The deployed function is named `founder-users`. It supports:
- `list`: list Auth accounts, with pagination.
- `invite`: generate an invitation link for the Founder to copy and send manually.
- `suspend`: block sign-in using a long Supabase ban duration.
- `reactivate`: remove the ban.
- `deactivate`: delete the participant Auth user. This is destructive.

The function validates the caller's bearer token with Supabase Auth and checks the trusted `app_metadata.role = founder_admin` value. It refuses to modify Founder administrator accounts.

For the current implementation, **Verify JWT with legacy secret is OFF** in the Supabase Edge Function settings. The function performs its own token validation. Do not change this setting or remove the function's authentication checks without reviewing the implementation.

Supabase automatically injects `SUPABASE_URL` and `SUPABASE_SECRET_KEYS` into hosted Edge Functions. The function reads the default secret key from the injected JSON dictionary. Do not create a custom secret for these values, and never expose the secret key.

If the function needs to be redeployed after a source change, deploy the complete current contents of the GitHub file above to the existing `founder-users` function in the V2 Supabase project. Then verify the dashboard account-list call again. Do not deploy an older copy.

## Email handling and limitations

The Founder successfully received a password-reset email from Supabase's built-in sender, and the link opened the password-setting form. This confirms only the Founder-address email and link-opening path; password-update submission and delivery to ordinary participant addresses remain unverified.

The Founder will send invitations manually from a personal email account using the generated invitation link. No Gmail SMTP or custom SMTP provider is configured or authorized. Manual invitation email does not provide password-reset email delivery. Do not add a paid service or enable a subscription without explicit permission.

Supabase's built-in sender is rate-limited and may restrict recipient addresses. Check current official documentation and test delivery to a non-team participant address before relying on it:
- https://supabase.com/docs/guides/auth/testing-auth-flows
- https://supabase.com/docs/guides/auth/auth-smtp

## Private project file storage

- Bucket: `project-files` (private, not public).
- Founder-only upload, update, and delete.
- Participant reads require a published project, a published matching section, and permitted project/section access.
- Signed download URLs expire after one hour. Anyone holding a currently valid signed URL can use it until expiry; avoid forwarding those links.
- Per-file limit: 25 MB. Supabase Free storage quotas apply.
- Bucket: `corporate-documents` (private, not public).
- Founder-only upload, update, and delete. Participant reads require the corresponding document record to be published.
- The register distinguishes document status from publication visibility. The five seeded records are currently unpublished; Issued status does not automatically publish them.
- Per-file limit: 25 MB. Supabase Free storage quotas apply.

## Corporate Documents page

- Preview route: `corporate-documents.html`.
- Founder can edit title, revision, status, description, and participant visibility; upload or replace a private file.
- Participants can see only published records and access their attached file through a short-lived signed URL.
- No original corporate policy files have yet been attached. Do not publish a record until its approved source file and metadata are verified.

## Outstanding verification

Use disposable participant accounts only. Do not use real invitees or private project content for these tests.

1. Generate a participant invitation from the Founder dashboard.
2. Open the invitation link and confirm first-time password setup completes.
3. Sign in as that participant and confirm only published projects and sections are visible.
4. Confirm the participant cannot create, edit, publish, or delete projects or sections.
5. Verify unpublished content is denied by RLS, not merely hidden by the interface.
6. Verify explicit project-level and section-level access overrides are enforced by RLS.
7. Confirm the Founder can suspend the test participant and that the participant cannot sign in while suspended.
8. Confirm the Founder can reactivate the test participant.
9. Confirm the Founder can deactivate the test participant.
10. Confirm the Founder account remains unaffected.
11. Complete a password-reset submission test and verify delivery to an ordinary participant address.

Do not place private project material in the portal or invite real participants until the required account and RLS checks pass. The current successful Founder account-list call does not prove participant-side security.

## Official Supabase references

- Edge Function dashboard deployment: https://supabase.com/docs/guides/functions/quickstart-dashboard
- Edge Function secrets: https://supabase.com/docs/guides/functions/secrets
- Auth redirect URLs: https://supabase.com/docs/guides/auth/redirect-urls
- Hosted Auth email limits: https://supabase.com/docs/guides/auth/testing-auth-flows
- Auth SMTP: https://supabase.com/docs/guides/auth/auth-smtp

### Corporate-document participant publication safeguard

The live database now requires both `is_published = true` and `status = 'Issued'` for participant reads of corporate-document records and their private storage objects. `Under Review`, `Superseded`, and `Withdrawn` records remain Founder-only even if their publication flag is accidentally enabled. Founder access remains available for administration. Applied migration: `restrict_participant_corporate_documents_to_issued` (recorded in Supabase migration history).

### Project register preparation and participant landing

The live project register now contains the five known editions as unpublished drafts, in numerical display order: Project 001 — Project Inception; Project 002 — Project Jelly Roll; Project 003 — Project Offshore Assets; Project 004 — Project Tauntaun; Project 005 — Tidal Arbitrage. The register seed is tracked in migration `seed_known_project_register_drafts` / repository migration `0008_seed_known_project_register_drafts.sql`. No summaries, section content, itineraries, documents, or gallery items were fabricated. Participant RLS continues to hide all drafts. The participant dashboard now has a portal welcome panel, an explanatory empty state when no projects are published, and automatically opens the first published project when one becomes available. Founder project settings now include a display-order field.

## Source-control caution: legacy Project 004 working files

Recovered files labelled HL-PROJ-004 contain a May 16–27, 2027 Alaska itinerary and related planning for razor clamming, black bear and halibut operations. The same period is currently associated with Project 005 — Tidal Arbitrage, while Project 004 is now Project Tauntaun and the Tidal Macnab designation is retired. The Founder has confirmed that these May 2027 Alaska bear and razor-clam records belong to Project 005 — Tidal Arbitrage. They may be used as Project 005 source material, but historical booking statuses and deadlines still require current verification before being presented as confirmed. Preserve original source files unchanged; historical booking statuses are not current confirmations.

The five corporate document register rows are present, but their `file_path` values are empty. No original HL-CORP-001 through HL-CORP-005 files were located in the reviewed Library search. Do not report those documents as uploaded, stored, or participant-accessible until actual files are located or approved final versions are supplied and uploaded.

## Confirmed Project 005 source assignment

The Founder confirmed that all May 2027 Alaska trips involving bears and razor clams are Project 005 — Tidal Arbitrage. The recovered HL-PROJ-004-labelled itinerary, development tracker, reservation tracker, resource/cost schedule and open-questions document are legacy-labelled source files for Project 005. Keep the original archive files intact; do not carry their retired Project 004 / Tidal Macnab labels into new portal content. Treat reservation statuses, costs and deadlines as historical planning notes until reconfirmed.

## Project 005 — Tidal Arbitrage source assignment

The Founder confirmed that all May 2027 Alaska trip planning involving black bears and razor clams belongs to Project 005 — Tidal Arbitrage. Recovered files with legacy Project 004 / Tidal Macnab labels are source material for Project 005. Preserve the original archive files and filenames unchanged. New portal-facing material uses Project 005 — Tidal Arbitrage.

The live Project 005 record now has a working summary and unpublished draft Project Information, Itinerary, and Documents sections. The draft itinerary transcribes the working May 16–27, 2027 plan: Anchorage; Soldotna / Ninilchik and razor-clam activity; Whittier; May 20–24 boat charter for black bear and halibut objectives; then Anchorage closeout and shipping buffer. Gallery remains a placeholder. All Project 005 and section publication flags remain false. Historical reservation statuses, costs, deadlines, vendor details, tide timing, charter timings, licences and shipping arrangements require current verification. The legacy source files have not been copied into the private Project 005 bucket.

## Project 005 — Tidal Arbitrage working content

The Founder confirmed all May 2027 Alaska bear and razor-clam materials belong to Project 005. The V2 database now contains a consolidated working summary, Project Information, itinerary, and detailed Founder working register in the draft Documents section. The project and all sections remain unpublished. Original legacy-labelled archive files remain unchanged.

The register draws on the Project 005 working plan, December 17, 2026 email and attached plan, legacy trackers, and available Ninilchik Charters FareHarbor receipts. It flags contradictory Addie Camp status, Airbnb date discrepancy, approximate Gotta Fish clamming quote, unbooked Club Paris, unverified cooler rental, licensing / tags, gear packet, processing, hide sealing and shipping.

FareHarbor booking #355920137 is for two black bear hunters on May 20, 2027. The June 19, 2026 receipt lists $2,227 and $4,454 processed and $2,227 still due; the stated deadline is January 1, 2027. No later payment receipt was found in the reviewed Gmail search, so this balance requires immediate verification and is not marked paid. A 2024 Kodiak-specific hunt packet was located but is not assumed to apply to the 2027 Whittier / Kenai trip. The correct current packet remains unverified.

### Founder confirmation — Ninilchik Charters balance (December 30, 2026)

The Founder confirmed the remaining $2,227.00 on Ninilchik Charters FareHarbor booking #355920137 is still outstanding. Record this as a confirmed unpaid balance, not merely a historic amount awaiting verification. The receipt's stated deadline is January 1, 2027. Do not initiate payment or contact the charter on the Founder's behalf without explicit instruction. Project 005 remains unpublished.

## Participant suspension enforcement and browser-session handling (December 31, 2026)

The disposable participant account `haleylogisticsfounder@gmail.com` completed invitation redemption, password setup, sign-in, suspension, blocked sign-in while suspended, and reactivation. The Auth account is currently active (`banned_until IS NULL`), email-confirmed, and has a recorded sign-in. The test account is a standard participant, not a Founder administrator.

The first suspension test showed that a page with an already-issued access token could remain rendered after the Auth user was banned. New sign-in was correctly rejected. Migration `0010_enforce_active_participant_sessions.sql` was then applied to the live V2 database and committed to this branch. It adds `public.is_portal_user_active()` and applies it to participant read policies for projects, sections, access-override self-reads, corporate documents, and both private storage buckets. Founder access remains on its separate Founder policy path.

A transaction-scoped authenticated-role simulation after migration `0010` confirmed:
- A simulated suspended participant receives `is_portal_user_active() = false`.
- The same suspended participant receives zero corporate-document rows.
- A simulated active participant receives `is_portal_user_active() = true`.
- All simulated account-ban changes and fixtures were rolled back; the real disposable account remains active.

The portal dashboard and Corporate Documents page now call the active-account check on page load, every 15 seconds, and when the browser tab becomes visible. If the check returns false or cannot be completed, the page clears its rendered content, signs out the local session, and redirects to Personnel Access. The Founder dashboard's suspension confirmation text has been updated to describe the new behavior. Commits:
- `24ad392` — migration `0010_enforce_active_participant_sessions.sql`
- `d308e34` — dashboard and Corporate Documents active-session checks
- `f00c61c` — Corporate Documents active-session check
- `831fd21` — updated suspension confirmation text

These checks materially improve revocation, but a live browser test of the 15-second/visibility behavior after a real suspension has not yet been completed. Database RLS remains the enforcement boundary for new protected data requests. Previously downloaded files or signed URLs already issued before suspension cannot be recalled; signed URLs remain usable until expiry. Do not describe the system as instant revocation of already-downloaded material.

### Current Supabase advisor findings

A post-migration advisor run completed security, performance, and health checks. It reports:
- Leaked-password protection is disabled. This is an Auth dashboard setting and has not been enabled; do not change paid settings without explicit authorization.
- Four authenticated-callable `SECURITY DEFINER` helpers: `can_view_project`, `can_view_project_section`, `is_founder_admin`, and `is_portal_user_active`. These are dependencies of current RLS policies and the Founder/portal UI. Do not revoke execute privileges without moving/refactoring the policy helpers and retesting all paths.
- Existing performance warnings for repeated auth calls in the two override SELECT policies and multiple permissive policies on tables where Founder management policies coexist with participant read policies. These are not evidence of an access leak; address only with a reviewed policy refactor and regression tests.

The remaining release checks are live-browser verification of suspended-session clearing, password-reset submission/delivery to a participant inbox, and a final organized review. Keep all project and corporate records unpublished until the Founder approves release. The test participant account has been reactivated and can be reused for the final browser verification.

## Final security verification addendum (December 31, 2026)

This addendum supersedes earlier statements in this runbook that describe the invitation, suspension, reactivation, or live-session checks as still outstanding.

### Confirmed participant account lifecycle

The disposable participant account completed invitation redemption, first-password setup, sign-in, suspension, and reactivation. The Founder suspended the account while its Incognito portal session was open; the browser was observed to return to Personnel Access. A subsequent live Auth query confirmed the account is reactivated (`banned_until IS NULL`), remains email-confirmed, and retains its prior sign-in record. The account remains a standard participant, not a Founder administrator.

### Participant write-protection regression test

A transaction-scoped test used the disposable participant's Auth identity and temporary published project/section fixtures. The participant could read the published fixtures, confirming the test was exercising visible rows. The following attempts were then made under the `authenticated` role:

- Project INSERT: blocked by row-level security.
- Project UPDATE: zero rows affected.
- Project DELETE: zero rows affected.
- Section INSERT: blocked by row-level security.
- Section UPDATE: zero rows affected.
- Section DELETE: zero rows affected.

The fixture and all test operations were rolled back. No test project or section was retained. This verifies database write protection for projects and sections, not just hidden Founder controls in the interface.

### Browser session enforcement

The Founder performed a live suspension while the disposable participant's Incognito session was open and confirmed the browser was kicked back to Personnel Access. The Auth record was subsequently checked and reactivated. This confirms the deployed page-side session enforcement for the tested dashboard session. Database RLS checks remain the security boundary for protected data requests. Previously downloaded files and already-issued signed URLs cannot be recalled; a signed URL remains usable until its expiry.

### Current release blockers and limits

1. **Password reset to a participant inbox:** the Personnel Access page calls Supabase's password-reset flow, but delivery to an ordinary participant address and successful password-update submission have not been verified. The Founder-address reset email was previously received and its link opened the password-setting form; that is not a participant delivery test.
2. **Participant deactivation:** the Founder Edge Function includes a destructive deactivation action, but this has not been live-tested against a disposable account. Do not use a real participant account for this test.
3. **Leaked-password protection:** Supabase Auth's leaked-password protection remains disabled. This is an outstanding security-hardening item; it has not been enabled.
4. **Security advisor findings:** four authenticated-callable `SECURITY DEFINER` functions remain flagged: `can_view_project`, `can_view_project_section`, `is_founder_admin`, and `is_portal_user_active`. Each currently has an empty `search_path` setting and is used by RLS and/or the portal. Do not revoke execute grants without a reviewed refactor and regression testing.
5. **Performance advisor findings:** two override SELECT policies have repeated auth-call warnings, and multiple permissive policies reflect the separate Founder management and participant read paths. Treat these as optimization work, not permission to remove or merge policies without regression tests.
6. **Migration provenance:** the original mismatch between numbered migration files and live migration-history records remains an audit issue. Do not replay migrations `0001`–`0004` or edit history rows to force a match.

### Release posture

The tested participant RLS read and write boundaries, invitation/password setup, sign-in, suspension, reactivation, and live dashboard session kick-out have passed their recorded checks. This does **not** establish full release readiness. Keep the V2 preview on `v2-development`, keep the production branch and production website untouched, retain the $0/month constraint, and keep all project and corporate records unpublished until the Founder explicitly approves release. Do not invite real participants or upload private project materials until the remaining account-flow checks and security decisions above are resolved.

### Participant password-reset completion (December 31, 2026)

The Founder confirmed that the disposable participant account received and completed the password-reset flow using the Personnel Access page. The recovery link opened the password-setting form, the new password was accepted, and the flow rejected reuse of the account's previous password. This completes the participant-inbox delivery and password-update test. The password itself is intentionally not recorded in this runbook. The account's live Auth state was checked after the report; its suspension status and sign-in timestamp are recorded in the verification evidence.

### Participant account deactivation test (December 31, 2026)

The Founder confirmed deactivation of the disposable participant account through the V2 Founder dashboard. A follow-up read-only query of `auth.users` returned no row for `haleylogisticsfounder@gmail.com`, confirming the Auth user was deleted. The Founder administrator account remains present in Auth with its trusted Founder role. This verifies the destructive deactivation path against the disposable account only. Re-invitation of the same email address is the next verification step; do not mark reinvitation as tested until a new invitation is generated and redeemed.

### Participant reinvitation and sign-in completion (December 31, 2026)

After the disposable participant account was deactivated and its Auth row was confirmed absent, the Founder recreated the same email address, `haleylogisticsfounder@gmail.com`, through the V2 invitation flow. A read-only Auth query confirmed that a new account row existed, the email was confirmed, the account was not banned, and a sign-in timestamp was recorded. The Founder then confirmed that sign-in and participant portal access worked successfully.

This completes the same-address reinvitation, account recreation, and participant sign-in test. The recreated account remains a standard participant; it has no Founder administrator role. The Founder account remains separate and intact. Do not record or store participant passwords in this runbook.

The participant account lifecycle checks now include invitation redemption, password setup, sign-in, suspension, reactivation, participant password reset, deactivation, same-email reinvitation, and successful sign-in after recreation. This does not by itself clear the outstanding Supabase advisor findings or migration-provenance issue, and does not authorize publishing project or corporate content. Keep the production branch untouched and all project/corporate records unpublished pending the Founder’s explicit release approval.


## Final security and release-readiness review (December 31, 2026)

This review supersedes earlier outstanding-verification wording where the same checks have since been completed. It is based on a fresh Supabase project-health read, security/performance/health advisor run, migration-history listing, live function metadata and definitions, and live RLS policy inspection.

### Environment and migration state

- Supabase project `Haley Logistics V2` is `ACTIVE_HEALTHY` on database engine 17.
- The live migration history now contains nine entries: the six previously recorded entries, `require_published_parent_project_for_sections`, `enforce_active_participant_sessions`, and `optimize_override_policy_auth_initplans`.
- Repository migration `0011_optimize_override_policy_auth_initplans.sql` was applied to the live V2 database and committed to `v2-development` (commit `26cca02`).
- The historical provenance mismatch remains: repository migrations `0001`–`0004` do not appear in the live migration-history listing, while `restrict_internal_rls_event_trigger` and `personnel_access_policy_performance` have no matching numbered migration file in the current repository. The live schema has the expected effects of the first migrations, but that does not establish their exact application history. Do not replay `0001`–`0004`, edit migration-history rows to force a match, or attempt a reset. A separately reviewed baseline and provenance reconciliation are required before any fresh-environment rebuild.

### Advisor results after migration 0011

The Supabase security, performance, and health checks all completed. The two `auth_rls_initplan` warnings previously reported for the project- and section-override participant SELECT policies are no longer present after migration `0011`. The policy definitions now use `(select auth.uid())`, preserving the same own-row check while allowing the planner to evaluate the auth call as an initPlan.

Remaining findings:

1. **Leaked-password protection disabled (security warning).** Supabase Auth's HaveIBeenPwned password screening is still disabled. This is an Auth configuration setting, not a code or migration defect. It has not been enabled in this review. Enabling it is recommended security hardening, but must be done only after the Founder explicitly authorizes the setting change. Confirm whether the feature is available on the current plan and whether it changes cost before enabling; preserve the $0/month constraint.
2. **Four authenticated-callable SECURITY DEFINER functions (security warnings).** The live definitions of `can_view_project`, `can_view_project_section`, `is_founder_admin`, and `is_portal_user_active` all use `SET search_path = ''`; their object references are schema-qualified. The live privilege inspection confirmed that `anon` cannot execute them and `authenticated` can. Authenticated execution is currently required by RLS policies, and the helper functions provide caller-specific access decisions. Revoking execute or changing them to SECURITY INVOKER without redesigning the policy dependency would break or weaken the portal's access model. The warnings are retained as known, reviewed findings, not silently suppressed. A future hardening refactor must move policy helpers out of the exposed API surface where appropriate, preserve required RLS execution, and repeat all participant/Founder regression tests.
3. **Five multiple-permissive-policy warnings (performance).** These occur where a Founder `FOR ALL` management policy coexists with a participant SELECT policy on projects, sections, corporate documents, and access-override tables. This separation is intentional: the Founder must manage drafts and records while participants are restricted to published/issued content. Do not merge or remove policies just to silence the linter. Any optimization must preserve Founder draft access and participant restrictions, and pass the full RLS regression suite.

No critical findings were returned in the reviewed advisor result. This is not equivalent to a zero-warning security posture.

### Release decision and remaining work

The participant lifecycle checks are now recorded as completed: invitation redemption, first password setup, participant sign-in, participant password reset and rejection of password reuse, suspension, reactivation, live browser kick-out after suspension, deactivation, same-email reinvitation, and successful sign-in after recreation. RLS read restrictions, unpublished-parent safeguards, access overrides, and participant write denial have also passed the recorded database simulations. The active project status and advisor checks were freshly re-read during this review.

The V2 portal is **not yet declared ready for real participant release**. The remaining work is:
- Decide whether to authorize enabling leaked-password protection after checking plan/cost implications.
- Decide whether to commission a careful SECURITY DEFINER helper refactor; do not make a quick grant change.
- Resolve migration provenance before treating the repository as a reproducible clean-install baseline.
- Complete the final Founder-led content and interface review before publishing anything.

All project and corporate records remain unpublished and corporate document file paths remain empty unless separately updated by an approved upload. No private project material is authorized for participant release by this review. The V2 preview remains on `v2-development`; production branch and production website remain untouched; no paid service or subscription was added.


### Founder decision — leaked-password protection (December 31, 2026)

The Founder reviewed the outstanding leaked-password-protection warning and decided that enabling Supabase's HaveIBeenPwned password screening is not necessary for this humorous, invitation-only portal at this time. The setting remains disabled by deliberate choice. No configuration change was made, no paid service was enabled, and the $0/month operating-cost constraint remains in force. Retain the warning as an acknowledged security trade-off; revisit only if the portal's use, sensitivity, or risk profile materially changes.


### SECURITY DEFINER reduction and RLS regression (December 31, 2026)

The Founder approved proceeding with safe code-level hardening while retaining the accepted leaked-password-protection trade-off. Migration `0012_reduce_security_definer_policy_helpers.sql` was applied to the live V2 database and committed to `v2-development` (commit `8bf291a`).

The following helpers were changed from `SECURITY DEFINER` to `SECURITY INVOKER`:
- `public.is_founder_admin()` — reads the caller's JWT app metadata only.
- `public.can_view_project(uuid)` — reads the caller's own project override through its own-row RLS policy.
- `public.can_view_project_section(uuid,text)` — reads the caller's own section override through its own-row RLS policy and calls the project helper.

All three retain `SET search_path = ''`. The remaining `public.is_portal_user_active()` helper intentionally remains `SECURITY DEFINER`: it must inspect `auth.users.banned_until`, which ordinary authenticated participants cannot query. It also retains the empty search path and schema-qualified references. Its execute grant remains necessary for the participant RLS checks and the page-side session check.

Regression checks used transaction-scoped JWT simulations and rolled back all fixtures:
- A participant was identified as non-Founder and active; the participant saw zero draft projects and zero draft sections.
- The Founder was identified as Founder and active; the Founder retained visibility of all five project drafts and all four section drafts.
- A project-level deny override caused the helper to return false and hid the published test project and section.
- With project access allowed but a section-level deny override, the participant could see the published test project but not the denied section.
- Function privilege inspection confirmed `anon` cannot execute any of the four helpers, while `authenticated` retains execute access required by the policies and UI.
- All test fixtures were rolled back.

A fresh Supabase advisor run after migration `0012` reports only **one** authenticated-callable SECURITY DEFINER function: `is_portal_user_active()`. The three other SECURITY DEFINER findings have cleared. The two override-policy auth initPlan warnings remain cleared after migration `0011`. Five multiple-permissive-policy performance warnings remain because Founder management policies coexist with participant SELECT policies; this is intentional separation of duties and must not be removed merely to silence the linter. The leaked-password-protection warning remains by the Founder's documented decision.

This reduces the exposed elevated-function surface without changing participant/Founder visibility behavior in the regression tests. Do not revoke execute from `is_portal_user_active()` or remove the active-account checks without a replacement design and full regression testing.


### Migration 0012 application-history note

During the migration rollout, the same idempotent `reduce_security_definer_policy_helpers` SQL was submitted twice through the migration-application interface. The live migration history therefore contains two entries with that name (versions `20270101001739` and `20270101001808`). Both executions use `CREATE OR REPLACE FUNCTION` and leave the same final function definitions; the post-application privilege and RLS regression checks passed. No data rows were changed by this migration. Do not delete or rewrite either history row to make the history appear cleaner. Preserve this note for future migration reconciliation and ensure future migrations are applied only once.

### Final live-state snapshot after migration 0012

A fresh read-only query confirmed:
- Published projects: 0.
- Published project sections: 0.
- Published corporate-document records: 0.
- Corporate document file paths attached: 0.
- Private storage buckets among `project-files` and `corporate-documents`: 2.

The latest advisor run completed all security, performance, and health checks. Remaining findings are one authenticated-callable SECURITY DEFINER function (`is_portal_user_active()`), the accepted leaked-password-protection warning, and five multiple-permissive-policy performance warnings. The two override auth initPlan warnings and the three SECURITY DEFINER warnings addressed by migration 0012 are no longer reported.

A GitHub comparison of `v2-development` against `public-homepage-direction` shows the branches are divergent (V2 is 121 commits ahead and 11 behind at the time of inspection). No merge, rebase, or write was made to `public-homepage-direction`. Do not merge V2 into production as part of this work; any future production integration requires a separately reviewed change set and explicit Founder approval.


### Founder acceptance review checklist

The separate `V2-FOUNDER-ACCEPTANCE-REVIEW.md` document now provides the structured manual review for Personnel Access, participant and Founder dashboard experiences, Corporate Documents, mobile responsiveness, content accuracy, and release gates. It is a review aid only: completing it does not publish content, invite participants, or authorize production integration. Keep all records unpublished until the Founder separately approves the exact release scope.
