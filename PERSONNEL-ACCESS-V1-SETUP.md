# Personnel Access V1 — implementation and deployment status

This is the V2 development branch. The public production branch, `public-homepage-direction`, remains separate and unchanged.

## V1 scope

- Invitation-only individual accounts; the Founder is the only inviter.
- Participants set their own password from an invitation link and can request password resets.
- At launch, authenticated participants can access all published projects and all four sections:
  - Project information (database key: `overview`)
  - Itinerary (`itinerary`)
  - Documents (`documents`)
  - Gallery (`gallery`)
- Founder can suspend, reactivate, or deactivate participant accounts.
- No participant uploads in V1. Upload, approval, and auto-approval workflows are deliberately out of scope.
- The access model includes project-level and section-level override tables for future restrictions; no participant-specific restrictions are required at launch.

## $0 architecture and operating constraints

- Cloudflare Pages hosts the website and portal front end.
- Supabase Free provides authentication, Postgres, and potential future private file storage.
- Supabase Row Level Security (RLS), not browser-side link hiding, is the data-access boundary.
- No service-role or secret key may be placed in browser code or committed to this repository.
- No paid plan, add-on, email provider, or subscription is authorized. Keep the project on Free unless the Founder explicitly approves a change.

### Free-plan caveats checked 20 Dec 2026

Supabase Free is $0/month within its quotas, but projects may pause after one week of inactivity. The plan details and pause policy can change; check the current Supabase documentation before relying on specific limits or availability. A $0/month setup does not guarantee uninterrupted uptime.

## Supabase project and migrations

The dedicated V2 Supabase project has been created and connected to the preview. Its project URL and publishable key are configured in the public front-end configuration. The publishable key is intended for browser use; secret/service-role keys must remain server-side.

The Founder account has been created and assigned trusted `app_metadata.role = founder_admin`. The role is read from trusted app metadata, not user-editable metadata.

The following migrations have been run successfully in the V2 Supabase SQL Editor. Each returned “Success. No rows returned”:

1. `0001_personnel_access.sql` — project and section tables, access-override tables, helper functions, and RLS policies.
2. `0002_content_import_and_function_grants.sql` — transactional project-content import function and function execute grants.
3. `0003_draft_by_default.sql` — new projects and sections default to Draft.
4. `0004_safe_content_import_visibility.sql` — imported sections default to Draft and re-imports preserve existing publication settings.

With no override row, the access helper functions allow the default access path; explicit false overrides can restrict access. Participants should only see published projects and published sections permitted by RLS. Founder access is determined by the trusted role.

## Founder account-administration Edge Function

Source: `supabase/functions/founder-users/index.ts`

The `founder-users` Edge Function has been deployed to the V2 Supabase project. The Founder dashboard successfully called it to list Auth accounts, confirming that the deployed function and dashboard connection are working for that action.

Supported actions:
- `list`: list Auth accounts, with pagination.
- `invite`: generate an invitation link for the Founder to copy and send manually from the Founder's personal email account. The function does not send email.
- `suspend`: block sign-in using a long Supabase ban duration.
- `reactivate`: remove the ban.
- `deactivate`: delete the participant Auth user. This is destructive and should be used only when account removal is intended.

The function validates the caller's bearer token and checks the current Auth user for trusted `app_metadata.role = founder_admin`. It refuses to suspend, reactivate, or delete Founder administrator accounts. Supabase supplies the hosted Edge Function's `SUPABASE_URL` and `SUPABASE_SECRET_KEYS` environment values; do not copy secret keys into Git or browser code.

For the current preview deployment, the Supabase dashboard setting “Verify JWT with legacy secret” was turned off so the function can perform its own token validation. Do not change this setting without reviewing the function's authentication flow. CORS is restricted to the V2 preview origin.

The invitation redirect is configured to use:
`https://v2-development.haley-logistics-website.pages.dev/personnel-access.html?mode=invite`

The exact Personnel Access page URL must be present in Supabase Authentication > URL Configuration > Redirect URLs. The production Site URL should remain unchanged during V2 development.

## Email handling

The Founder chose to handle invitations manually from a personal email account. The dashboard generates an invitation link that can be copied into a manually composed email. No Gmail SMTP or custom SMTP integration is configured or authorized.

A password-reset email was successfully received for the Founder account, and its link opened the Personnel Access password-setting form. The password-update submission itself and reset-email delivery to an ordinary participant address have not yet been verified. Do not assume that participant reset-email delivery is reliable until it has been tested. Supabase's built-in sender may have recipient and rate limits; consult current Supabase Auth email documentation before relying on it.

## Front-end implementation

- `personnel-access.html` provides invitation-only sign-in, password recovery, invitation first-password setup, and recovery password-update forms.
- `portal-dashboard.html` checks the Supabase session and Founder role, displays projects and sections, and provides Founder-only project and participant administration.
- Founder can create and edit project information and section content, control publication, import a complete project package, and administer participant accounts.
- Participants receive read-only content; no participant upload interface is included.
- Complete project packages are imported through `import_project_content` in one database transaction. The import validates the summary and all four section values.
- New projects and sections default to Draft. Re-importing content does not silently change an existing section's publication state.

## Founder-managed Documents and Gallery content

V1 has no participant upload interface. The Founder can populate the Documents and Gallery sections by including HTTPS URLs in the section body. The Founder editor includes a live participant preview and flags lines that do not contain valid HTTPS URLs. The participant portal renders valid entries as document links or image thumbnails.

Use one item per line:

- Documents: `Document title | https://...`
- Gallery: `Image caption | https://...`
- Gallery URLs may also be pasted alone, without a caption.

Only HTTPS URLs are rendered as resources. Other text remains ordinary text. Images are loaded from their original host; they are not copied into Supabase Storage by this feature.

**Important access limitation:** the portal's project and section content is protected by Supabase RLS, but an ordinary external URL is not automatically protected by the portal. Anyone who obtains a public file URL may be able to open it outside the portal. For confidential documents, use a provider link with its own participant access controls or an expiring signed URL. Do not place sensitive material at a publicly accessible URL. Private Supabase Storage and managed file uploads are not part of this V1 implementation.

## Verification status and release gate

Confirmed:
- Founder account sign-in to the V2 preview.
- Supabase connection and trusted Founder role recognition.
- All four database migrations applied successfully.
- Founder dashboard account listing through the deployed Edge Function.
- Founder password-reset email received and link opened the password-setting form.

Not yet verified end to end:
- A participant invitation from generation through first password setup and successful sign-in.
- Password-reset submission and reset-email delivery to an ordinary participant address.
- Suspension, reactivation, and deactivation using disposable participant accounts.
- Participant-side RLS behavior, including denial of unpublished projects/sections and enforcement of explicit access overrides.

Do not place private project material in the portal or invite real participants until the participant-side access controls and required account flows have been tested. A static code review is not a substitute for these tests.

## Safety and release rules

- Work only on `v2-development` until the Founder explicitly approves promotion.
- Do not change or merge into `public-homepage-direction` as part of V2 development.
- Do not put private files or participant data in the public repository or public static assets.
- Do not claim the portal is secure or production-ready until the outstanding authentication, account-management, and RLS tests pass.
