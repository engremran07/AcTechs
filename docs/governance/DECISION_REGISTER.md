# Architecture and Product Decision Register

This register is the index of decisions that audits and implementation plans
must preserve. The detailed technical rationale remains in [ADRs](../ADR.md);
the product baseline and SaaS transition evidence are in the [PRD](../PRD.md)
and [transition assessment](../audits/saas_transition_assessment_2026-11-11.md).

## Accepted decisions

### D-001 — Flutter and Firebase Spark remain the delivery stack

- **Status:** Accepted
- **Decision owner:** Product owner
- **Decision:** Keep Flutter, Firebase Auth, Cloud Firestore, Firebase Hosting,
  and App Check. Stay within Spark constraints; do not introduce a paid backend
  or Cloud Functions as an unapproved workaround.
- **Evidence:** SaaS transition assessment and ADR-003.
- **Guard:** Dependency, architecture, and release reviews must identify any
  feature that cannot be implemented securely within these limits and keep it
  blocked until separately approved.

### D-002 — SaaS roles and technician identity

- **Status:** Superseded by D-008 (2026-12-08); history preserved
- **Decision owner:** Product owner
- **Decision:** The target has one platform superadmin, a workspace role shown
  as “Admin,” and both requested supervisors. Technician entries are directory
  records, not Firebase Auth users. Technician names may repeat; the generated
  technician identifier is unique within its workspace, and phone numbers use
  normalized international form.
- **Evidence:** Recorded user decisions in the SaaS transition assessment.
- **Guard:** Tenant scoping, provisioning, rules, queries, reports, and migration
  must be designed and emulator-tested before a production reset.

### D-003 — Deliver P0 requirements in verified phases

- **Status:** Accepted
- **Decision owner:** Product owner
- **Decision:** P0 UX and reporting requirements are committed to the roadmap,
  but implementation is staged. Existing capabilities are not removed until
  the requirement and consumer inventory proves they are out of scope and a
  tested replacement or migration is defined.
- **Evidence:** SaaS transition assessment.
- **Guard:** Every implementation task cites requirement IDs and records
  behavior-preservation tests. Absence from the first phase is not evidence that
  a feature should be deleted.

### D-004 — Production data reset stays blocked by safety gates

- **Status:** Accepted safety policy; execution blocked
- **Decision owner:** Product owner and data owner
- **Decision:** Do not reset production until tenant isolation is implemented,
  a complete backup is exported and verified, an emulator dry run passes, and
  post-reset workspace/accounts are checked.
- **Evidence:** SaaS transition assessment and
  [zero-tolerance sign-off](ZERO_TOLERANCE_SIGNOFF.md).
- **Guard:** Audits, prompts, and automation must not run production deletes or
  deployment commands without the required explicit authorization and gates.

### D-005 — Google Drive is the admin media provider

- **Status:** Superseded by D-008 (2026-12-08); history preserved
- **Decision owner:** Product owner
- **Decision:** Use user-consented Google Drive OAuth with the `drive.file` scope
  for private, admin-managed operational images. Small company and app logos
  continue through the existing Base64 branding fields. Do not bundle or persist
  private provider credentials or access tokens.
- **Evidence:** User request and
  [admin image-storage setup](../admin-image-storage-setup.md).
- **Guard:** Files remain private to the connected account; use the same
  company-managed account on devices that need access. Changes to sharing,
  credentials, or Firebase persistence require a new decision.

### D-006 — Dependency upgrades must remain resolver- and behavior-compatible

- **Status:** Accepted
- **Decision owner:** Engineering owner
- **Decision:** Prefer current stable package versions, but do not force
  incompatible versions or rewrite unrelated consumers to satisfy a version
  number. Record resolver conflicts and upgrade the dependency family in a
  separately tested change.
- **Evidence:** Dependency modernization work and the checked-in lockfile.
- **Guard:** Review the resolved graph, platform builds, analyzer, and tests;
  never claim an ecosystem-wide latest-version state when a blocker remains.

### D-007 — Repository-wide application source coverage floor

- **Status:** Accepted requirement
- **Decision owner:** Product owner and engineering owner
- **Decision:** Maintain at least 85% aggregate line coverage across all
  handwritten production Dart source in `lib/`. Feature-specific behavior
  coverage remains independently required; Firebase behavior requires
  emulator cases.
- **Evidence:** Explicit user requirement dated 2026-11-11. This supersedes the
  former tiered 100% domain/85% presentation threshold.
- **Guard:** `scripts/coverage_scope.json` defines one complete application
  scope and excludes only generated Freezed/JSON serialization, generated
  localization glue, and FlutterFire-generated Firebase platform options.
  CI, audit, and release gates execute
  `scripts/tests/coverage_gate.js`; do not lower the threshold or omit
  handwritten code.

### D-008 — Solo, free-for-all accounts with technician roster profiles

- **Status:** Accepted direction (2026-12-08); implementation and all
  destructive steps gated by the plan's section 10
- **Decision owner:** Product owner
- **Decision:** Every email-registered user owns a private account with all
  former admin and technician features in one interface. There are no
  workspaces, roles, approvals, supervisors, or superadmin. Technicians are
  name+phone roster profiles without accounts; a job's technician can be
  reassigned at any time with an append-only history. Data lives under
  `users/{uid}/…`. Supersedes D-002 and the Drive media decision D-005
  (Cloud Storage also requires Blaze). D-006 still governs dependencies:
  latest resolver-compatible versions, blockers recorded rather than forced.
  D-001 still governs the backend: Spark remains the target until the owner
  decides on Blaze (plan gate G-1).
- **Evidence:** [Solo model plan](SOLO_MODEL_PLAN.md), 14 repository domain
  audits, and the Firebase quota review dated 2026-12-08.
- **Guard:** D-004 stays in force: no production reset, user deletion, rules or
  index deploy, or release without the verified backup, emulator dry run, and
  explicit instruction. Owner answers of 2026-12-08: no account is kept and the
  database is flushed at the scheduled cutover (D-004 migration and kept-account
  gates are waived; sequencing and backup remain), payments are manual per
  month/job, Spark free plan with strict limits, PK/KSA phones, free WhatsApp
  button. Q1-Q5 and G-1 are answered.

### D-009 — Two financial domains and a standard navigation drawer

- **Status:** Accepted by owner, 2026-12-08; implementation and verification
  tracked in the work queue.
- **Decision owner:** Product owner.
- **Evidence:** Billing, Payments, Reconciliation, Received Invoices and
  Invoice Profile were exposed as separate destinations, obscuring two actual
  workflows. The owner also reported an oversized floating bar and Settings
  overlapping it.
- **Decision:** Customer Invoices selects an ingested job and invoices its
  extra services with VAT or without VAT. Every customer invoice contains
  English and Arabic together, including configurable header/footer.
  Company Payments reconciles company payment Excel or individual manual
  matches, then records payouts independently for each assigned technician.
  A shared job is paid out only after every assigned technician is paid.
  Job lifecycle remains independent of both company receipt and payout.
- **Navigation amendment to D-008:** Replace More with a standard side drawer;
  the owner explicitly approved this amendment and chose Customer Invoices
  as the freed fifth bottom tab. Tabs are Today, All Jobs, Ingest, Money and
  Customer Invoices. Keep floating, compact auto-hide behavior. Do not restore
  roles, multi-account teams, separate shells or a zoom drawer.
- **Impact and migration:** Change navigation and payment meaning consistently
  across models, repositories, rules, reports, localization and tests.
  Preserve existing issued documents and payout evidence; do not delete
  production data as part of consolidation. New receipt/payout fields must
  have documented legacy defaults. No paid backend or new external service.
- **Payout-history implementation amendment (owner-approved):** Keep only
  bounded current-assignee payout state on each job. Store departed-technician
  history as owner-scoped payout-history records so long histories cannot
  exceed Firestore's 1000-expression rules limit. Existing embedded payout
  maps remain readable and preserved as legacy compatibility data; this schema
  change does not authorize a production backfill or deletion.
- **Rollback:** Restore the previous route presentation if needed without
  deleting records. Reverting the client must preserve newer receipt/payout
  fields; do not deploy older key allow-lists over newer stored records.
- **Guard:** Company-scoped Excel matching, separate receipt/payout
  tests, shared-job all-technicians-paid tests, reassignment tests, positive
  and negative owner-isolation emulator cases, bilingual PDF tests, drawer
  navigation/back tests and compact-bar/last-item geometry in en/ur/ar.

### D-010 — APK size is measured against the latest verified installed baseline

- **Status:** Accepted by owner, 2026-12-11.
- **Decision owner:** Product owner.
- **Evidence:** The fixed v2.8.5+132 APK artifact and release tag are unavailable.
  The latest installed Android build was independently measured on device
  `R5GL22RGT9V`: AC Techs 3.0.8, arm64 manifest versionCode 6141, 47,085,043
  bytes. The 3.0.9+6142 arm64 APK matched that size and signer, was installed
  in place, and verified on the same device. The installed APK's SHA-256 is
  `bc9b96cc6b0923f6819ebf4f4f3362cf27c13882870fbe435573375e631f218d`.
- **Decision:** Replace the unreproducible v2.8.5 size ceiling with a
  reproducible ceiling equal to the immediately preceding owner-approved,
  installed arm64 APK. Compare the same split-ABI artifact type. The current
  baseline was the installed 3.0.8+4141 build (manifest versionCode 6141,
  47,085,043 bytes). It has now been refreshed to installed 3.0.9+6142
  (arm64 manifest versionCode 8142, 47,085,043 bytes, SHA-256
  `bc9b96cc6b0923f6819ebf4f4f3362cf27c13882870fbe435573375e631f218d`).
  After each future candidate is installed and verified, refresh the recorded
  baseline to that exact APK's versionName, manifest versionCode, byte size,
  and SHA-256 before the next release.
- **Installed refresh (2026-12-12):** `3.0.10+6143` was installed in place on
  device `R5GL22RGT9V` from the arm64 split APK. Manifest versionCode is
  `8143`, exact size is `47,085,043` bytes, and SHA-256 is
  `183000f15061f6914bfa6c0ce6e9c483bd72b9b6892d971331bd4877b02e8960`.
- **Impact and rollback:** This changes only the release size comparison; it
  does not alter product behavior, data, backend, or package identity. A
  candidate larger than the recorded baseline remains blocked. Rollback is to
  restore the last verified baseline record and gate wording; do not install
  while the comparison is unresolved.
- **Guard:** `ZERO_TOLERANCE_SIGNOFF.md` records the baseline; the release
  policy test asserts its version and byte size; every installed release
  refreshes the baseline from the installed APK and records its SHA-256 in
  `SESSION_LOG.md`.

### D-011 — Historical workbook data uses data-minimized review defaults

- **Status:** Accepted implementation policy, 2026-12-12.
- **Decision owner:** Product owner.
- **Evidence:** Audit reports 02, 04 and 07, current staging/rules behavior,
  and the Company-A-style missing-name layout.
- **Decision:** Historical rows require a valid client contact. A missing
  customer name is represented only as a synthetic company-name and final-
  four-contact label marked `syntheticClientLabel`; it must not infer or
  reconstruct a real customer name. Real customer names remain source data
  only when an explicit name column is mapped and the owner confirms the PII
  policy. Payment meaning remains separate from job lifecycle.
- **Guard:** `ImportStagingService` emits a synthetic label, never an invented
  identity, and stores source lineage in `importMeta`. Firestore rules continue
  to require contact for imported jobs. Export and log paths must not add
  customer data beyond the approved owner policy.

### D-012 — Workbook ambiguity is resolved before commit

- **Status:** Accepted implementation policy, 2026-12-12.
- **Decision owner:** Product owner.
- **Evidence:** Audit reports 01, 02, 05 and 08; the current workbook reader
  and staged-row issue model preserve source values and block unsafe cells.
- **Decision:** Auto-apply only reversible normalization and deterministic
  mappings. Future-year dates, missing required dates, formulas, repeated
  headers, extra unmapped values and unresolved technician matches block or
  warn for owner review. Never silently infer a customer name, technician
  merge, paid payment status or duplicate disposition.
- **Guard:** Row issues and source-sheet lineage remain attached to staged
  rows; historical commit preserves the source sheet/row; tests cover missing
  dates, future dates, formula cells, extra values and exact duplicate guards.

### D-013 — Historical waves use a bounded 8,000-write cap

- **Status:** Accepted implementation policy, 2026-12-12.
- **Decision owner:** Product owner.
- **Evidence:** Audit report 04 and the existing 20,000-project-write Spark
  quota/400-operation batch limits.
- **Decision:** Historical imports use 2 writes per job (job plus claim),
  never the daily-invoice intake document. A wave estimate above 8,000 writes
  is blocked; batches remain at 400 operations and commit checkpoints remain
  bounded by existing constants.
- **Guard:** `ImportWriteBudget` calculates job, claim and optional intake
  writes independently and rejects historical estimates above the cap.
  `ImportCommitService` receives `recordIntake: true` only for today's daily
  intake and `false` for historical staging.

## Decision change protocol

Accepted decisions are not reopened merely because an audit runs again. An
audit that finds contrary evidence must cite the decision ID and submit a
change request containing:

1. The new, reproducible evidence and the existing guard it invalidates.
2. User-visible, data, security, cost, and release-surface impact.
3. The proposed replacement, migration/rollback path, and required tests.
4. The accountable decision owner and explicit approval.

Until that request is accepted, plans and audits reference the existing decision
and do not substitute another solution. Keep prior decisions in this register
as superseded rather than rewriting their history.
