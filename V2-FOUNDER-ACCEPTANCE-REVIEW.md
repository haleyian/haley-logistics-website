# Haley Logistics Co. V2 — Founder Acceptance Review

**Environment:** V2 preview only  
**Branch:** `v2-development`  
**Preview:** https://v2-development.haley-logistics-website.pages.dev/  
**Purpose:** Complete the Founder-led visual, operational, and content acceptance review before any participant release.

This checklist is intentionally separate from technical security testing. Passing it does not publish any content, invite participants, or authorize production deployment.

## 1. Review environment and boundaries

- [ ] Confirm the browser address is the V2 preview on `v2-development`.
- [ ] Confirm no review step is being performed on the production website or `public-homepage-direction`.
- [ ] Use the Founder administrator account for the Founder review.
- [ ] Keep all project and corporate-document publication controls set to Draft / Founder only during review.
- [ ] Do not upload confidential or participant-facing documents until their final versions and access scope are approved.

## 2. Personnel Access

Open: https://v2-development.haley-logistics-website.pages.dev/personnel-access.html

- [ ] Page title and Haley Logistics branding are correct.
- [ ] Sign-in form is clear and usable on desktop.
- [ ] Sign-in form remains usable on a narrow mobile viewport.
- [ ] Password reset control is easy to find and its explanatory message is clear.
- [ ] First-password setup and recovery screens are understandable.
- [ ] Invalid or expired links show a useful recovery instruction.
- [ ] No private participant details or administrative controls appear before authentication.

## 3. Project Dashboard — participant experience

Open: https://v2-development.haley-logistics-website.pages.dev/portal-dashboard.html using a disposable participant account when the Founder is ready to conduct the final participant-side review.

- [ ] The welcome panel explains that published content is read-only.
- [ ] Project Register is understandable and project labels are consistent.
- [ ] Selecting a project shows its title, summary, and available sections.
- [ ] Project Information, Itinerary, Documents, and Gallery navigation is clear.
- [ ] Long text wraps cleanly and preserves readable spacing.
- [ ] Document links open in a separate tab and are understandable.
- [ ] Gallery images have sensible proportions, captions, and fallback behavior.
- [ ] Empty states explain when content has not yet been released.
- [ ] Corporate Documents navigation is easy to locate.
- [ ] No draft project, draft section, Founder-only control, or unpublished file is visible.

## 4. Project Dashboard — Founder controls

Using the Founder administrator account:

- [ ] Project creation is clear and creates a Draft.
- [ ] Project name, number, display order, summary, and visibility controls are understandable.
- [ ] Bulk Content Import explains the required package and reports success or failure clearly.
- [ ] Each of the four section editors is labelled correctly.
- [ ] Section content preview is understandable for Documents and Gallery.
- [ ] Save controls clearly identify which project or section is being saved.
- [ ] File upload controls distinguish project documents from gallery images.
- [ ] File removal requires confirmation.
- [ ] Private file links and one-hour expiry explanation are visible to the Founder.
- [ ] Participant administration is visible only to the Founder.
- [ ] Invitation link generation, copy, account list, suspend, reactivate, and deactivate controls are understandable.
- [ ] Destructive deactivation wording is explicit and unambiguous.

## 5. Corporate Documents

Open: https://v2-development.haley-logistics-website.pages.dev/corporate-documents.html

- [ ] Register rows display document ID, title, revision, and status in a clear hierarchy.
- [ ] Founder controls are clearly separate from the participant register.
- [ ] Status options are understandable: Issued, Under Review, Superseded, Withdrawn.
- [ ] Publication options distinguish Founder-only Draft from participant publication.
- [ ] Upload and replacement behavior is understandable.
- [ ] File removal/replacement does not leave an incorrect file path attached.
- [ ] Participant presentation does not expose Under Review, Superseded, or Withdrawn documents.
- [ ] Empty file states do not imply that a document has been uploaded when no file exists.

## 6. Mobile and responsive review

Repeat the main checks at a narrow mobile width (approximately 375–390 CSS pixels) and a tablet width.

- [ ] Navigation remains usable.
- [ ] No horizontal page overflow appears.
- [ ] Project list and project workspace stack in a sensible order.
- [ ] Form controls and buttons remain large enough to use.
- [ ] Long project names, email addresses, and document titles wrap without covering controls.
- [ ] Gallery cards remain legible and images are not distorted.

## 7. Content and publication acceptance

The following live-state facts must be respected during review:

- Five project records exist, all unpublished.
- Four project section records exist, all unpublished.
- Five corporate-document register records exist, all unpublished.
- No corporate-document files are currently attached.
- Project and corporate file storage buckets are private.

Known project designations:
1. Project 001 — Project Inception
2. Project 002 — Project Jelly Roll
3. Project 003 — Project Offshore Assets
4. Project 004 — Project Tauntaun
5. Project 005 — Tidal Arbitrage

- [ ] Confirm project numbering, spelling, and naming.
- [ ] Confirm Project 005 content remains clearly marked as working material until source facts are verified.
- [ ] Confirm no historical reservation status, cost, vendor, deadline, or itinerary timing is presented as confirmed without current verification.
- [ ] Confirm corporate-document titles, revisions, status, and actual files before publication.
- [ ] Confirm which corporate documents participants may view; do not assume that all Issued records should automatically be published.
- [ ] Confirm any private files are the intended final versions and are attached to the correct project/section/document record.

## 8. Release gates — separate explicit decisions

A successful visual review is not permission to release. Before participant release, the Founder must separately approve:

- [ ] The exact project records and sections to publish.
- [ ] The exact corporate-document records and files to publish.
- [ ] The participant list and invitation timing.
- [ ] Any project- or section-specific access restrictions.
- [ ] The final participant-facing wording and content.
- [ ] Whether to proceed with V2 participant release while retaining the documented accepted security warnings.

Production integration is a separate decision. Do not merge, rebase, or deploy to the production branch as part of this acceptance review.

## 9. Review outcome

**Founder decision:**  
- [ ] Accepted for continued V2 development only.
- [ ] Accepted for a controlled participant release after the release gates above are complete.
- [ ] Revisions required before acceptance.

**Outstanding corrections / notes:**

_Add notes here before any release decision._

---

**Acceptance principle:** review first, publish deliberately, invite last.
