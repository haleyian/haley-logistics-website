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
- Project 005 — Tidal Arbitrage is the next planned trip, scheduled for May 2027. It remains Draft/unpublished in the V2 database. Its working project summary and draft Project Information, Itinerary, and Documents sections have now been populated from recovered source material; Gallery remains a draft placeholder. All sections remain unpublished.
- Project 004 is Project Tauntaun. Do not use the retired “The Tidal Macnab” designation in portal content, navigation, project labels, or new working documentation.
- Recovered working materials originally labelled Project 004 / Tidal Macnab have been confirmed by the Founder as source material for Project 005 — Tidal Arbitrage. Preserve original archive files and filenames unchanged; new portal-facing content must use Project 005 — Tidal Arbitrage. Treat historical booking statuses, prices, and deadlines as unverified until checked against current records.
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

The live project register contains five known editions as unpublished drafts, in numerical display order: Project 001 — Project Inception; Project 002 — Project Jelly Roll; Project 003 — Project Offshore Assets; Project 004 — Project Tauntaun; Project 005 — Tidal Arbitrage. Project 005 now has a working summary and draft Project Information, Itinerary, and Documents content transcribed from the recovered legacy-labelled source material; the Gallery remains a draft placeholder. All remain unpublished and hidden from participants. The participant dashboard has a portal welcome panel, an explanatory empty state, and automatically opens the first published project when one becomes available. Founder project settings include a display-order field.


## Confirmed Project 005 source assignment and draft content

The Founder confirmed that all May 2027 Alaska trips involving bears and razor clams belong to Project 005 — Tidal Arbitrage. The recovered HL-PROJ-004-labelled itinerary, development tracker, reservation tracker, resource/cost schedules and open-questions document are legacy-labelled source files for Project 005. Preserve the original archive files and filenames unchanged; use Project 005 — Tidal Arbitrage in all new portal-facing content.

The V2 database now contains a working Project 005 summary and unpublished draft sections:
- **Project Information:** project period, Alaska locations, razor-clam, black bear and halibut objectives, operating concept, source-control note and status caveat.
- **Itinerary:** working May 16–27, 2027 sequence, including Anchorage, Soldotna / Ninilchik, May 18 razor-clam activity, Whittier charter period May 20–24, and post-charter processing / shipping buffer.
- **Documents:** Founder working-document inventory and current-verification checklist. The five original archive files have not been copied into the Project 005 private storage bucket.
- **Gallery:** remains a draft placeholder; no approved images have been added.

All Project 005 content remains unpublished and participant-invisible. Source booking statuses, costs, deadlines, vendors, tide details, charter timings, licences, shipping arrangements and lodging must be verified against current records before any participant release. The draft itinerary is a transcription of working notes, not a confirmed reservation schedule.

No actual source files for HL-CORP-001 through HL-CORP-005 were located in the reviewed Library search. The corporate register records exist in Supabase, but all five file paths remain empty; do not represent the corporate documents as uploaded or available to participants.


### Project 005 source reconciliation and Founder working register

The Founder confirmed all May 2027 Alaska bear and razor-clam material belongs to Project 005 — Tidal Arbitrage. The V2 database now contains a consolidated Project 005 summary, Project Information, working itinerary, and a detailed Founder working register in the draft Documents section. All remain unpublished; Gallery remains a placeholder. Original legacy-labelled archive files are unchanged.

The consolidated register incorporates the recovered Project_005_Tidal_Arbitrage_Working_Plan.docx, the December 17, 2026 email and attached Project Tidal Arbitrage.docx, the legacy Project 004 trackers and open-questions document, and available Ninilchik Charters FareHarbor receipts. It distinguishes reported bookings, recorded payments, estimates and unresolved items. Key reconciliation points: the December 17 email says all hotels and clamming are booked; the working plan records Addie Camp as booked in one place and unbooked in another; Anchorage Airbnb dates differ (May 24–27 versus May 24–26); Club Paris remains unbooked in the reviewed plan; and the Gotta Fish clamming quote remains approximate.

Ninilchik Charters FareHarbor booking #355920137 is supported by the June 16, 2026 rebooking notice and June 19, 2026 payment receipt. The booking is for two black bear hunters on May 20, 2027. The June 19 receipt lists $2,227 and $4,454 payments processed and $2,227 still due, with payment due January 1 of the hunt year. No later payment receipt was found in the reviewed Gmail search. The outstanding amount is therefore flagged for immediate verification, not assumed paid. The correct current 2027 Whittier / Kenai hunt packet has not been located; a 2024 Kodiak-specific packet is not to be treated as applicable.


### Founder confirmation — Ninilchik Charters balance (December 30, 2026)

The Founder confirmed the remaining $2,227.00 on Ninilchik Charters FareHarbor booking #355920137 is still outstanding. Record this as a confirmed unpaid balance, not merely a historic amount awaiting verification. The receipt's stated deadline is January 1, 2027. Do not initiate payment or contact the charter on the Founder's behalf without explicit instruction. Project 005 remains unpublished.
