# Haley Logistics Co. — Private Personnel Portal Experience Blueprint

**Status:** Working design / V2 development  
**Branch:** `v2-development` only  
**Production:** `public-homepage-direction` remains untouched  
**Operating target:** $0/month; no paid services or subscriptions without the Founder's explicit approval.

## Purpose

The private portal is the working home for invited personnel. It should feel like a coherent, deliberately designed company operations environment—not an empty login page or a collection of disconnected database forms.

Participants are read-only. The Founder controls all content, publication, document uploads, gallery uploads, and account administration. The portal must never expose unpublished content or files through hidden links alone; Supabase RLS and private storage remain the access boundary.

## Participant navigation

1. **Home / Personnel Dashboard**
   - Welcome and signed-in identity.
   - Short company notice / current operational message.
   - Published project overview: project number, designation, concise summary, and status.
   - Recent or highlighted updates only when a real update record exists; do not fabricate activity.
   - Quick access to Projects, Corporate Documents, and account/sign-out.

2. **Projects**
   - A register of projects the participant is permitted to view.
   - Each project opens a dedicated workspace with four consistent sections:
     - **Project Information:** purpose, background, objectives, scope, dates/area where appropriate, participant-facing contacts and practical notes.
     - **Itinerary:** dated schedule, travel and transport arrangements, accommodation, meeting/assembly details, contingencies, and current plan. Clearly label provisional versus confirmed information in the authored content.
     - **Documents:** private downloadable project files, with useful titles, document IDs/revisions where supplied, descriptions, and file types. No participant upload controls.
     - **Gallery:** curated project photographs and approved artwork, captions, and an accessible image-viewing layout. No participant upload controls.
   - A project should not appear until published. A section should not appear until published and permitted.
   - Empty or draft sections are not shown to participants.

3. **Corporate Documents**
   - Separate from project-specific Documents.
   - A controlled register with document ID, title, revision, status, and participant download action where published.
   - Initial known register:
     - HL-CORP-001 — Corporate Operations Manual — Issued
     - HL-CORP-002 — Master Corporate Document Register — Issued
     - HL-CORP-003 — Expense Classification Policy — Under Review
     - HL-CORP-004 — Participant Guidelines — Under Review
     - HL-CORP-005 — Corporate Disclosures — Under Review
   - Status and participant visibility are separate controls. Under Review items default to Founder-only until expressly published. Issued items are not automatically visible unless the Founder publishes them.
   - Founder controls uploads, revisions, status, ordering, and publication. Participants are read-only.

4. **Account**
   - Signed-in email / identity.
   - Sign out.
   - Password recovery entry point / instructions consistent with the supported Supabase Auth flow.
   - No profile editing or participant-upload workflow in V1.

## Founder administration

The Founder experience should use the same portal shell, with a clear administration area that participants never see.

- **Project Register:** create, edit, order, draft/publish, and archive or withdraw projects without deleting historical content.
- **Project Workspace Editor:** edit the summary and all four sections; save drafts; preview participant presentation; publish each section independently; publish/unpublish the project.
- **Project Files:** Founder-only upload, replace, reorder, describe, and remove documents/gallery images in private storage. Preserve the current 25 MB per-file limit unless the platform limit changes.
- **Corporate Documents Register:** implemented at `corporate-documents.html`; seeded records, metadata/revision/status controls, private file upload/replacement, and separate publication controls. Founder-only management; participant read access is limited to published records and their private files.
- **Personnel Administration:** generate manual invitation links; list accounts; suspend/reactivate/deactivate participants.
- **Access Administration:** retain the existing future-ready project and section access override model. At launch, participants receive all published projects/sections by default unless the Founder applies an explicit restriction.
- **Portal Notices:** provide a controlled place for current notices, only if implemented with its own RLS and publication controls.

## Content and visual direction

- Preserve the existing Haley Logistics visual language: warm off-white backgrounds, industrial slate/ink typography, restrained safety-orange accents, fine rules, and corporate field-operations tone.
- Keep the experience practical and information-dense without looking like a generic SaaS admin template.
- Use a clear hierarchy: portal home → project register → project workspace → section.
- Design for desktop first but fully responsive on tablet and mobile.
- Use document rows/cards with ID/title/revision/status, rather than exposing raw storage filenames.
- Keep navigation consistent and make the participant view visibly distinct from Founder-only controls.
- Use real project material and approved imagery; do not invent trip details, contacts, schedules, or policies to fill space.

## Content inventory and known reconciliation items

- Haley Logistics Co. has completed four trips. The project register should reflect those four completed projects as historical company activity.
- Project 005 — Tidal Arbitrage is the next planned trip, scheduled for May 2027. It is currently Draft/unpublished in the V2 database and has no section records; retain that unpublished state while its participant-facing content is prepared.
- Project 004 is Project Tauntaun. Do not use the retired “The Tidal Macnab” designation in portal content, navigation, project labels, or new working documentation.
- Existing recovered Project 004 working materials may still contain the retired designation in their original filenames or historical records. Do not silently rewrite or import those records. Treat them as legacy source material and only bring forward content after checking it against the current Project 004 designation and the Founder's approved details.
- The five corporate-document entries above are known, but the complete original files for the series have not yet been verified in the Library. Do not fabricate final policy text or claim a file is saved unless verified.

## Build sequence

1. **Portal shell and navigation:** participant home, project register, project workspace navigation, Corporate Documents entry, and Founder-only admin navigation.
2. **Content model:** implemented the `corporate_documents` register and private `corporate-documents` storage bucket through migration `0006_corporate_document_register.sql`; five initial records are seeded as unpublished. Maintain the four existing project sections.
3. **Founder content tools:** corporate document metadata, revision, status, file upload/replacement, and publication controls are implemented. Remaining: ordering UI and more complete participant presentation.
4. **Participant presentation:** corporate document register page is implemented; remaining work includes a more complete participant home/dashboard and project workspace presentation.
5. **Populate content:** recover and verify existing source documents, reconcile project designations, then enter approved content.
6. **Security and release review:** verify RLS, private storage, participant read-only behavior, and unpublished-content isolation using a disposable account—not repeated ad hoc requests to a real participant.
7. **Founder review and explicit release approval:** keep everything on the V2 preview until approved.

## Non-negotiable implementation guardrails

- Work only on `v2-development`; never modify or deploy production as part of this work.
- No secret/service-role keys in browser code or Git.
- No public storage bucket for private material.
- No participant uploads or approval workflow in V1.
- No SMTP integration or paid email provider.
- No paid infrastructure without explicit approval.
- Do not mark the portal production-ready until security and account-flow checks are complete.

### Corporate-document participant publication safeguard

The live database now requires both `is_published = true` and `status = 'Issued'` for participant reads of corporate-document records and their private storage objects. `Under Review`, `Superseded`, and `Withdrawn` records remain Founder-only even if their publication flag is accidentally enabled. Founder access remains available for administration. Applied migration: `restrict_participant_corporate_documents_to_issued` (recorded in Supabase migration history).

### Project register preparation and participant landing

The live project register now contains the five known editions as unpublished drafts, in numerical display order: Project 001 — Project Inception; Project 002 — Project Jelly Roll; Project 003 — Project Offshore Assets; Project 004 — Project Tauntaun; Project 005 — Tidal Arbitrage. The register seed is tracked in migration `seed_known_project_register_drafts` / repository migration `0008_seed_known_project_register_drafts.sql`. No summaries, section content, itineraries, documents, or gallery items were fabricated. Participant RLS continues to hide all drafts. The participant dashboard now has a portal welcome panel, an explanatory empty state when no projects are published, and automatically opens the first published project when one becomes available. Founder project settings now include a display-order field.


## Legacy source reconciliation — Project 004 / Project 005

The Founder confirmed that all May 2027 Alaska trip planning involving black bears and razor clams belongs to Project 005 — Tidal Arbitrage. Recovered files carrying legacy Project 004 / Tidal Macnab labels are therefore source material for Project 005. Preserve the original archive files unchanged; use Project 005 — Tidal Arbitrage in all new portal-facing content. Historical booking statuses and deadlines in those files still require current verification before being presented as confirmed. Treat them as restricted legacy working material. In particular, their booking statuses and deadlines are historical planning statements and must not be presented as current confirmations.

No actual source files for HL-CORP-001 through HL-CORP-005 were located in the reviewed Library search. The register records exist in Supabase, but all five file paths remain empty; do not represent the corporate documents as uploaded or available to participants.


## Confirmed Project 005 source assignment

The Founder confirmed that all May 2027 Alaska trips involving bears and razor clams are Project 005 — Tidal Arbitrage. The recovered HL-PROJ-004-labelled itinerary, development tracker, reservation tracker, resource/cost schedule and open-questions document are legacy-labelled source files for Project 005. Keep the original archive files intact; do not carry their retired Project 004 / Tidal Macnab labels into new portal content. Treat reservation statuses, costs and deadlines as historical planning notes until reconfirmed.
