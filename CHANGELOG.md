# CHANGELOG

## 3.1.3+6147

- Replaced the custom import bottom layout with the native
  `Scaffold.bottomNavigationBar` slot so mapping and review actions reserve
  viewport space and cannot create a blank lower screen.

## 3.1.2+6146

- Replaced the Historical Import Columns bottom layout with a pinned
  `Stack`/`Positioned` action surface and independent scroll clearance.
- Ambiguous numeric dates now emit review warnings rather than silent choices.

## 3.1.1+6145

- Replaced the Historical Import Columns bottom layout with a pinned
  `Stack`/`Positioned` action surface and independent scroll clearance.
- Added 1080×2340 live-size geometry coverage and a REG-044 guard.

## 3.1.0+6144

- Fixed the reproduced Historical Import Columns-screen blank lower viewport:
  pinned bottom action, independent scroll, and live-device 1080×2340 geometry
  coverage.
- Added workbook SHA-256 fingerprints and same-file commit blocking, staged
  control totals, company badges, source-sheet lineage, and historical
  8,000-write wave caps.

## 3.0.10+6143

- The monotonic pre-commit hook advanced the repository source version after
  the 3.0.9+6142 release commit. No 3.0.10 build is claimed; the installed
  release and D-010 APK-size baseline remain 3.0.9+6142.
- Audit-driven source fixes reject staged rows with no parsed date, recognize
  the `Dolab` freestanding-unit header, and synchronize the route contract.
  Formula-like invoice text is covered by an XLSX text-cell round-trip test.
  These changes have not been built or installed.

## 3.0.9+6142

- Fixed Customer Invoices' create action overlapping the floating navigation
  bar and kept Historical Import's mapping Continue action visible on compact
  screens.
- Added widget regressions for 360x640 import mapping and Customer Invoices
  action clearance against the actual AppShell bar.
- Built split-ABI APKs: arm64-v8a 44.9 MB (manifest versionCode 8142),
  armeabi-v7a 39.6 MB (7142), and x86_64 46.8 MB (10142). Web build passed.
- Installed in place on `R5GL22RGT9V`; package `com.actechs.pk` reports
  version 3.0.9/versionCode 8142 and `MainActivity` resumed. The 47,085,043-byte
  arm64 APK SHA-256 is
  `bc9b96cc6b0923f6819ebf4f4f3362cf27c13882870fbe435573375e631f218d`.
- Refreshed the D-010 baseline to the newly installed build. No Firestore rules
  or indexes changed; no Hosting or Play deployment was performed.

## 3.0.8+4141

- Customer invoices require an explicitly selected roster technician before
  issue. Issued invoices expose paid, unpaid, partial, and bad-debt actions
  without changing the legal invoice total or posting to Money.
- Historical workbook review flags formula-derived values, repeated headers,
  and values beyond detected columns, while preserving worksheet lineage.
- Strict analyzer, format, 1,211 Flutter tests, 85.92% coverage, strict feature
  matrix (42/42), and 1,084 Firestore emulator cases passed.
- Deployed the updated Firestore rules before building. Split APKs: arm64-v8a
  44.9 MB/versionCode 6141, armeabi-v7a 39.6 MB/5141, and x86_64 46.8 MB/8141.
- Installed the arm64 APK in place on `R5GL22RGT9V`; package
  `com.actechs.pk` reports version 3.0.8/versionCode 6141 and `MainActivity`
  resumed. The matching signer preserved the existing app installation.
- No Hosting or Play deployment is included.

## 3.0.7+4140

- Supersedes the unbuilt 3.0.7+2140 candidate. The connected test phone was
  verified on 2.11.6+4139, so this release uses the next higher versionCode.
- Customer invoices can be created with manual customer details and no
  ingested job, or linked to a selected job. Invoice detail can render the final
  pages as images, and Customer Invoices links directly to header/footer design.
- Full release history is discoverable in Settings. The Ingest Save action is
  positioned clear of the floating navigation bar and device safe area.
- Historical imports require a nonblank client contact while allowing the
  client name to be unavailable.
- Built split-ABI APKs: arm64-v8a 44.8 MB (manifest versionCode 6140),
  armeabi-v7a 39.5 MB (5140), and x86_64 46.7 MB (8140). The arm64 package ID
  is `com.actechs.pk`; its signing certificate matches the installed 2.11.6
  package (SHA-256 `b10d497bec21f4802c910e697215c1a1dcd79e5120f9903ec6b6c22b5edb5140`).
- The first install attempt found the phone disconnected. After it reconnected,
  `adb install -r` succeeded in place; the device reports versionName 3.0.7 and
  versionCode 6140, and MainActivity resumed. No uninstall or app-data removal
  occurred. Firestore rules/indexes were unchanged; no deployment, Hosting
  release, commit, or push was performed.

## 2.11.6+2139

- Historical Excel imports require a mapped, nonblank client contact instead
  of a client name. Blank names remain blank; missing-contact rows are held for
  review. Contact-only imported jobs can seed invoice drafts, where a name is
  still required before issuing the invoice.
- Firestore validates the imported-contact requirement on create and all job
  update paths. Fixed complete-schema selection so missing required fields are
  rejected safely before direct field validation.
- Analyzer, formatting, 1,179 Flutter tests, 86.06% application coverage,
  release checks, and 1,069 Firestore emulator assertions passed. Updated
  rules were deployed to `actechs-d415e`.
- Built split-ABI APKs: arm64-v8a 44.8 MB (versionCode 4139),
  armeabi-v7a 39.5 MB (3139), and x86_64 46.7 MB (6139). The arm64 APK signer
  matched the installed app. Installed in place on `R5GL22RGT9V`, preserving
  local app data, and copied to
  `/sdcard/Download/AcTechs-2.11.6+2139-arm64.apk`. Device and local SHA-256
  hashes match. Version 2.11.6/versionCode 4139 is running in `MainActivity`.

## 2.11.5+2138

- Moved language and appearance preferences into Profile and removed their
  redundant Settings sections.
- Fuzzy technician-name matches now require owner review; confirmed new roster
  profiles may be created without phone details and updated later.
- Built split-ABI APKs: arm64-v8a 44.8 MB, armeabi-v7a 39.5 MB, and x86_64
  46.7 MB. Package metadata is version 2.11.5/versionCode 4138. The APKs use
  the configured `AC Techs Test` signing certificate, which matched the
  previously installed app. The arm64 APK was installed after owner-approved
  uninstall under the then-current checklist; that uninstall was unnecessary
  and cleared local app data, while cloud data was not affected. The corrected
  procedure uses an in-place update when package, signer, and version checks
  pass. Play signing identity was not checked. No rules deployment, Play upload,
  Hosting deployment, commit, or push is part of this request.

## 2.11.4+2137

- Added an owner-level default phone country in Settings and applied it across
  phone fields and workbook parsing; explicit field choices and international
  prefixes continue to take precedence.
- Kept Profile release-history access and display-name-only side-menu identity.
- Improved compact phone navigation, route-return visibility, and invalid
  statement-argument handling.
- Split-ABI APKs were built and the arm64 APK was installed on the test phone
  as version 2.11.4/versionCode 4137. No Play or Hosting release is included.

## 2.11.3+138 — superseded, not built

- Kept the Profile release-history entry and display-name-only drawer header
  while carrying the candidate forward.
- Made phone-width floating navigation more compact without reducing
  destination touch targets, and restored its visibility after returning from a
  pushed screen.
- Redirected statement routes with missing or invalid arguments to the
  summary instead of silently inventing the current month.
- This is a new release candidate. It has not been built or installed.

## 2.11.2+137 — superseded, not built

- Added direct access to the expanded release history from Profile.
- Simplified the side-menu account header to show the display name only; email
  remains available on the Profile screen.
- This candidate was superseded before a build or installation.

## 2.11.1+136

- Reorganized navigation around Today, Jobs, Ingest, Money and Customer
  Invoices, with secondary destinations in the standard side menu.
- Added job-linked customer invoicing with English and Arabic together, VAT or
  non-VAT extra services, and configurable invoice headers and footers.
- Consolidated company receipt reconciliation and individual technician
  payouts in Company Payments, supporting Excel and manual matching.
- Preserved payout history across technician reassignment using owner-scoped,
  paginated history records.
- Connected once-per-build What's New to the shell, with localized
  English/Urdu/Arabic highlights and expandable release history.
- Integrated launch-time Play update checks, including sideload eligibility,
  retry/restart actions and interrupted immediate-update recovery.
- Centralized today's and historical installation/maintenance ingestion,
  improved whole-unit shared allocation across supported AC types, and added
  technician call and WhatsApp actions.
- Verification on 2026-12-09: the pre-release baseline passed 1,136 Flutter
  tests, analyzer, formatting, 85.25% coverage, Firestore lint and 1,040
  emulator cases, offline runtime, and the strict 40/40 feature matrix. The
  version/What's New edit then passed 12 focused tests, strict analyzer,
  formatting (383 files, 0 changed), and edited-file Problems checks.
  Firestore rules/indexes were deployed before the release build; split-ABI
  APKs were built and the arm64 APK was copied to and installed on the test
  phone as version 2.11.1 (versionCode 2136). The signed AAB, Play Console
  upload, and Hosting release remain outstanding.

## 2.11.0+135

- Unified manual and Excel job ingestion; installation supports solo/shared
  allocation, while maintenance calls need no installation units.
- Separated Today's Jobs with direct lifecycle actions from paginated,
  status-filtered All Jobs history.
- Removed company invoice prefixes and duplicate manual-intake forms. The
  company sheet has no Save/Cancel buttons: keyboard Done or dismissing the
  sheet saves valid input, and an untouched new form is discarded.
- Intake, claim and job now save atomically; customer geography and
  Duct/Cassette Excel columns are preserved, with complete import write estimates.

## 2.10.0+134

Global wave: worldwide phones, interconnected intake, Play-compliance pages.

- New: Global phone support — a searchable world dial-code picker on every
  phone field (defaults to Pakistan); Pakistan and Saudi numbers keep strict
  validation, all other countries use E.164 length rules.
- New: Manual daily-intake entry with the customer block (name, phone, city,
  area) and a per-type AC-unit breakdown; saving the entry creates the job in
  the same flow with solo or shared technician allotment chosen at intake.
- New: Shared-install toggle in Submit Job and an edit-shares sheet on job
  details; shares stay editable any time (up to 10 technicians).
- New: Duct and Cassette AC types (installs and uninstalls) across jobs,
  intake, install logs, Excel export and category translations.
- New: WhatsApp opens the system chooser so WhatsApp Business users can pick
  their app; phone-field labels follow the selected country.
- New: Business branding logo upload (intelligent resize to base64 ≤ 200k
  chars) shown on invoices.
- New: Legal and compliance pages — About (A3onisLabs), privacy policy and
  account-deletion info — reachable from Settings, for Play listing.
- New: AC installations screen shows a derived per-type summary from the
  period's completed jobs next to the manual share log.
- Change: What's New shows once per installed build (not just once per
  version) with an icon-led, localized changelog.
- Change: Settings shows the account name and email from the signed-in user
  when the profile document has none; company registration no longer requires
  invoice prefixes or period days.
- Removed: The Customers feature (screen, model, repository, collection,
  routes, rules and indexes) — sales documents carry inline customer fields,
  prefilled from daily intake. Removed 537 orphaned legacy localization keys.

## 2.9.0+133

Solo-model pivot (decision D-008). All production code rewritten for the solo
model; built as a release candidate pending owner sign-off for Play delivery.

- Change: Every user registers with email and password and owns a private
  account. Workspaces, roles (admin, supervisor, technician accounts,
  superadmin), approvals, transfer requests, and the settlement handshake are
  removed.
- New: Technician roster profiles (name plus Pakistan or Saudi Arabia phones)
  with a central searchable picker, call and WhatsApp shortcuts, and
  duplicate-phone warnings.
- New: Reassign a job's technician at any time, including after completion,
  with an append-only assignment history.
- New: Job lifecycle (open, completed, partial, postponed, cancelled), remaining
  units, follow-up visits, owner-entered multi-technician shares with a
  checksum, and manual payment marking per job or per month.
- New: Single five-tab shell (Today, Jobs, Invoices, Money, More) with a
  floating auto-hiding navigation bar and a shared bottom-clearance contract
  for lists, forms, and FABs. The zoom drawer and role shells are removed.
- Security: All data moves under `users/{uid}/…` with owner-only Firestore
  rules, verified-email write gate, key allow-lists, and emulator isolation
  tests. Legacy shared collections are deleted.
- New: Email verification, password reset, first-run onboarding, and in-app
  account deletion as a resumable batched wipe.
- Change: Spark budget of at most 40 reads and 15 writes per active user per
  day; bounded and paginated queries replace the 150/500 record caps.
- New: Play In-App Updates and a signed App Bundle for Play delivery.
- Change: The admin image library (Google Drive) is removed (D-005 superseded).
- Docs: README, MASTER_BLUEPRINT, plan, regression registry (keep / retire /
  replaced-by plus solo guards), testing strategy, feature matrix, Play
  metadata, privacy policy, and About page rewritten for the solo model.
- Cutover: The production database and all legacy Auth users are flushed at the
  scheduled cutover only, with no data migration; this has not run.

## 2.8.5+132

- Fix: Centralized the three-line drawer trigger and removed shell drawer/back-arrow overlap.
- Fix: Role badges now distinguish technicians, supervisors, and admins from live profile data.
- Fix: Duplicate invoice checks no longer perform unauthorized company-wide reads.
- New: Supervisors can submit jobs for registered technicians or name-only outsider technicians within their company scope.

## 2.8.4+131

- Fix: Job invoice edits now retire the previous invoice claim with a zero active count instead of deleting it, allowing technician edits under Firestore rules.
- Fix: Prevented `PERMISSION_DENIED` and generic save failures when changing an invoice number and saving the job.

## 2.8.3+130

- Unified company daily Excel intake into Daily Invoice Dispatch with six AC unit quantity columns.
- Added registered, external name-only, and mixed shared-install technician support with live job reconciliation.
- Removed the former Device Intake importer, collection rules, index, screens, and operational navigation.
- Added `docs/daily_invoice_upload_sample.xlsx` for daily invoice uploads.

## 2.8.1+128

- Release: Synchronized the daily dispatch, supervisor scope, invoice claim, web bootstrap, and navigation hardening changes across Android and Hosting.
- Quality: Full Flutter tests, analyzer, and Firestore rules validation are required before delivery.

## 2.8.0+127

- Feat: Daily dispatch now supports supervisor-scoped operations, registered or name-only technicians, structured outcomes, approval, closure, archive/restore, and audit history.
- Feat: Admins and supervisors can edit daily assignment details, reassign work, approve or return outcomes, close records, review history, and export approval/outcome fields.
- Security: Firestore rules enforce supervisor company scope, technician-only assignment visibility, approval boundaries, and append-only daily history.
- Fix: Approved invoice edits now release the old invoice claim and reserve the new claim transactionally.
- UI: Added an admin operations strip for approvals, daily dispatch, device intake, and invoice reconciliation; drawer menu icons are unified across shell screens.
- Web: Release bootstrap failures now render a visible configuration error instead of leaving the initial loading spinner indefinitely.
- Tests: Full Flutter suite passes 530 tests; analyzer and Firestore rules lint are clean.

## 2.7.10+126

- Release: Promoted the validated Android test release metadata after the pre-commit version bump.
- Security: Firestore rules and web CSP changes are included in the pushed source.

## 2.7.9+125

- Security: Deployed the optimized Firestore rules after clearing the 1,000-expression evaluator blocker.
- Quality: Consolidated duplicate authorization, approval-config, settlement, and payload validation expressions.
- Release: Built and installed the split-ABI Android test release; Hosting remains gated on the production App Check site key.

## 2.7.8+124

- UI: Drawer access now remains available across pushed technician and admin screens, with expanded desktop operational navigation.
- Security: Production APK workflows fail closed when release signing credentials are missing, and the manual APK workflow enforces governance and coverage gates.
- Quality: Added the v21 ultimate audit report with verified release evidence and explicit remaining blockers.

## 2.7.7+123

- Fix: Resolved the technician invoice-edit claim bug so edited jobs release and reserve invoice claims atomically.
- Security: Hardened the Firebase setup script to require project-scoped environment credentials instead of embedded default passwords.
- UI: Drawer access now remains available across pushed technician and admin screens, with complete operational route coverage on desktop navigation.
- Security: Production APK workflows now fail closed when release signing credentials are missing; web App Check remains required for production builds.
- Governance: Synced the release metadata and changelog with the current app version, blueprint, and runtime notes.

## 2.7.6+122

- Quality: Added scoped coverage enforcement for domain/state and presentation layers.
- Security: Added offline Firebase test isolation checks and hardened Firestore rule evaluation diagnostics.
- Fix: Technician job forms now retain invalid input and display inline validation for missing or malformed data.
- Tests: Added PDF, painter, In/Out, technician form, and month-closure regression coverage.
- Release note: Overall coverage and Firestore expression-budget remediation remain tracked for the next hardening cycle.

## 2.7.5+121

- Feat: Daily Device Intake now supports one-by-one manual invoice entry with client phone, location, device description, and date.
- Fix: Desktop admin navigation now exposes Device Intake, Daily Dispatch, and Received Invoices.
- Security: Device Intake writes validate schema, identity fields, statuses, and soft-delete behavior in Firestore rules.
- Quality: Added governance synchronization checks to detect release-document drift before future audits and releases.

## 2.7.4+120

- Security: Hardened daily invoice dispatch updates with schema, assignment, and technician lifecycle validation.
- Fix: Dispatch screens validate required assignment data and no longer expose raw provider errors.
- Quality: Added full daily dispatch audit coverage and documented remaining release risks.

## 2.7.3+119

- Fix: Jobs Excel export now includes client name, client phone, location tag, and description in dedicated columns; the previous Client column incorrectly contained the phone number.
- Feat: Job sharing now offers WhatsApp text, copy, or a rendered PNG image through the platform share sheet.
- Quality: Added regression coverage for the expanded Jobs workbook fields and synchronized English, Urdu, and Arabic labels.

## 2.7.1+117

- Feat: Invoice Settlements — pending jobs grouped by technician and month; each group header shows tri-state select-all checkbox, tech name, month, job count and SAR due
- Feat: Mark as Paid dialog shows unit breakdown (splits, windows, brackets, delivery, total due) as a summary panel before payment fields
- Fix: Reverted closed-month gate from `adminSettlementCandidatesProvider`; all pending jobs now visible regardless of month-closure status
- Fix: Removed forced month filter from pending list; jobs from multiple months all visible simultaneously
- UI: History tab unchanged; filter sheet simplified (month picker removed, company/tech/date-range remain)

## 2.7.0+116

- Feat: Invoice OCR scan — "Scan Invoice" button on Submit Job screen (Android/iOS only); on-device ML Kit Latin recognizer auto-fills invoice number, client phone and client name from camera or gallery photo; fully offline, no paid cloud service
- Feat: Al Amoudi invoice pattern recognition — `InvoiceOcrParser` learns both thermal-receipt and A4-tax-invoice formats; handles Eastern-digit normalization and 966→05 phone conversion; 13 unit tests
- Feat: Daily Devices Intake — admin uploads a company's Excel sheet of expected daily jobs; records stored under `device_intake` Firestore collection (admin-only); deterministic doc ID `{companyId}-{normalizedInvoice}`
- Feat: Intake reconciliation — `DeviceIntakeReconciler` (pure, no Firestore) matches intake rows against technician job submissions by normalized invoice; marks rows installed/pending/unsuccessful; persists matched outcomes back to Firestore so results survive reloads
- Feat: Admin dashboard card for "Daily Devices Intake" at `/admin/devices-intake`; admin can tap rows to set outcome + add remarks via a bottom sheet
- Quality: 11 reconciler + model serialization unit tests; total test count 500, all pass
- Rules: `match /device_intake/{intakeId}` block (admin-only read/write) deployed
- Index: composite `companyId ASC + intakeDate ASC` index for `device_intake` deployed

## 2.6.2+115

- Feat: Monthly Statement — a per-technician, per-month installation statement that both the technician (self-view) and admin (verification view) can open; shows install stats (unit/bracket/uninstall counts + settled amount) and every job grouped by payment / reconciliation status (Pending payment → Awaiting confirmation → Correction required → Paid → Disputed → Not yet approved)
- Feat: Tech entry point — Monthly Summary app bar now has a "View monthly statement" action
- Feat: Admin verification entry points — open any technician's statement from Invoice Settlements (per selected tech), Analytics (per selected tech), Team (per-tech menu) and the Admin dashboard (tech-picker)
- Feat: Company-level month closure — close a past/forgotten month directly from the Companies list (per-company "Close this month" with a year-first month picker), reusing the existing closure repository
- Quality: Extracted a pure `StatementBuckets.fromJobs` classifier (ignores soft-deleted jobs; sums only confirmed settlement amounts); unit-tested (6 cases)
- Reuse: Statement reads existing `monthlyJobsProvider` (tech) / `filteredAdminJobsProvider` (admin) — zero new Firestore listeners (Spark-tier safe)
- Fix: removed a duplicate `uninstalls` localization key (en/ur/ar)
- Gov: v17 audit artifact written to `docs/audits/ultimate_master_audit_report_v17.md` (chartered-accountant money-trail review)

## 2.6.1+114

- Chore: pre-commit hook auto-bumped version from 2.6.0+113 → 2.6.1+114 (monotonicity guard)
- Feat: WhatsApp job-share — long-press any job tile (tech dashboard, history, admin approvals) or tap the share action (admin all-jobs list, job details) to share full job details; share sheet offers WhatsApp or copy-to-clipboard
- Feat: Shared job message composes client name, invoice no., phone, company, technician, date and the optional location tag (`charges.deliveryNote`, with maps-link fallback from notes)
- Feat: `XlsxReader` Excel engine — resilient decode (corrupt/locked files return empty instead of crashing the isolate) and merged-cell anchor recovery (vertically-merged invoice numbers no longer lost on line-item rows)
- Improvement: Received-invoices intake now scans every sheet in a multi-tab company workbook, not just the first
- Improvement: Reconciliation and historical import wired through the resilient reader
- Feat: `ArcticRadius`/`ArcticSpacing`/`ArcticMotion` design tokens added and consumed by `ArcticCard`; `onLongPress` added to `ArcticCard`
- Quality: Universal Western-digit numeral normalization and empty-not-zero Excel export cells (carried from v16 plan)
- Gov: REG-022/REG-023/REG-024 added to REGRESSION_REGISTRY; v16 audit artifact written to `docs/audits/ultimate_master_audit_report_v16.md`
- Note: Bold modernization monolith decomposition (tech_dashboard/approvals/submit_job/settings) deliberately deferred per REG-018 large-file protocol to avoid structural corruption

## 2.5.1+112

- Chore: pre-commit hook auto-bumped version from 2.5.0+111 → 2.5.1+112 (monotonicity guard)
- Fix: SETTLE-005 — `if (!mounted) return` added after `_confirmReceipt` dialog in settlement inbox (REG-021)
- Fix: A11Y-003 — 5 remaining IconButton instances now have tooltip: menu, WhatsApp client, +/- counters, refresh
- Fix: PLAY-005 — `android:label` now references `@string/app_name` via new `strings.xml` resource
- Gov: GOV-007 — `.claude/rules/month-closure.md` created (Firestore structure, provider hierarchy, anti-patterns)
- Gov: GOV-008 — `.claude/rules/invoice-claims.md` created (normalization freeze, error handling, query limits)
- Gov: REG-021 added to REGRESSION_REGISTRY for settlement dialog mounted-check pattern
- Note: ERR-010/PERF-003/WEB-003/CI-011/CI-006 verified already fixed in prior session pass

## 2.5.0+111

- Audit: 28-domain v15 exhaustive audit (247 findings, 6 P0/P1 fixes applied)
- Fix: Sign-out state isolation — 4 missing providers added to session invalidation list (REG-019)
- Fix: `AppConstants.monthClosuresDocId` constant added; hardcoded `'month_closures'` eliminated (REG-020)
- Fix: `fetchInvoiceClaimsForCompany()` now catches FirebaseException and rethrows as JobException
- Fix: CI `flutter-version` unified to `.flutter-version` file reference in both analyse and test jobs
- Docs: Ultimate Master Audit Report v15 written to `docs/audits/ultimate_master_audit_report_v15.md`
- Docs: REG-019 and REG-020 added to REGRESSION_REGISTRY

## 2.4.0+110

- Feat: Admin monthly received-invoices intake screen compares company uploads against the invoice claim registry
- Feat: Reconciliation mismatch rows open the existing job correction flow directly (localized "Open Correction")
- Feat: Month-close notices show as unread banners per technician until first viewed
- Feat: Technician dashboard dual layout — current-month snapshot card plus year-based summaries
- Fix: Restored technician dashboard from corruption; re-applied features with verified incremental edits
- Fix: Localized hardcoded strings (received-invoices labels, tech rail nav, profile language tiles, WhatsApp tooltip)
- Governance: 50-domain master audit v14 completed (3,000+ instance findings); coverage gate unified at 80%
- Governance: whats_new dialog entry for 2.4.0 in en/ur/ar; MASTER_BLUEPRINT version synced

## 2.3.10+109

- Feat: Technician dashboard now shows a dual layout with current-month stats above year-based summaries
- Feat: Month-close notices now appear as unread banners per technician and dismiss after first view
- Feat: Admin monthly received invoices intake now compares company uploads against invoice claims
- Feat: Admin reconciliation mismatch correction now opens the existing job correction flow directly

## 2.3.8+107

- Release: Completed full sign-off sequence with analyzer, tests, Firestore rules lint/tests, web build, and APK build gates
- Fix: Auth provider loading path no longer emits silent null stream values, improving session stability behavior
- Fix: Workflow and governance sync improvements for release reliability and consistency
- Test: Verified invoice period dashboard regression coverage passes and release artifacts build successfully

## 2.3.7+106

- Feat: Technician dashboard job cards now show company-specific invoice period ranges when available
- Feat: Job Details screen now includes invoice period information for company billing windows
- Test: Added regression coverage for invoice period badge rendering on technician dashboard

## 2.3.6+105

- Fix [SEC-001]: `JobDetailsScreen` now uses `ConsumerStatefulWidget` with `SecureScreen` lifecycle — screen recording protection active for sensitive job data
- Fix [SEC-002]: `AdminDashboardScreen` now uses `SecureScreen` lifecycle — dashboard with aggregate statistics protected
- Fix [SEC-003]: `SettingsScreen` now uses `SecureScreen` lifecycle with restored helper methods — company phone and approval config protected
- Fix [SEC-004]: `TeamScreen` now uses `SecureScreen` lifecycle with restored selection and bulk action methods — technician contact information protected
- Fix [WA-002]: `WhatsAppLauncher.normalizeNumber()` NANP detection now guards with country context (only applies when dialCode='1') — eliminates false positive prepending of '1' to Pakistan numbers when default is KSA
- Fix [WA-001]: `UpdateRequiredScreen` now displays admin contact button with WhatsApp integration — users can reach support without updating
- Feat [PLAY-001/002]: Privacy policy infrastructure complete — `AppConstants.privacyPolicyUrl` added, localization strings (EN/UR/AR) for `privacyPolicy`, `contactAdminForHelp`, `about` keys
- Feat [WEB-001]: `AdminShell` desktop navigation — `NavigationDrawer` with all 11 admin routes displayed on desktop (1024px+)
- Feat [WEB-002]: `TechShell` desktop navigation — `NavigationRail` with all 8 technician routes displayed on desktop (1024px+)
- Refactor: Removed unused `_desktopSelectedIndex` field from `AdminShell` — unnecessary state variable replaced by `_currentIndex()` route-based detection
- Test: Extended `whatsapp_launcher_test.dart` with country-parameterized test cases validating NANP guard behavior

## 2.3.4+103

- Fix [WA-003]: `WhatsAppLauncher.normalizeNumber()` now detects NANP local 10-digit numbers and prepends `1` automatically; added table-driven unit tests for KSA + NANP normalization cases
- Fix [WA-004]: `TechProfileScreen` edit dialog now includes `PhoneInputField`; profile update persists both name and phone via `AuthRepository.updateOwnProfile()`
- Fix [WEB-002]: `ResponsiveBody` now wraps `TechShell` and `AdminShell` route children (`padding: EdgeInsets.zero`) to apply centered width constraints across all shell screens
- Fix [PLAY-002]: Firebase Crashlytics integrated for non-web builds (`main.dart` handlers + collection toggle + pubspec dependency)
- Fix [PLAY-001/003]: Added hosted privacy policy page scaffold (`web/privacy-policy.html`) and Play Store metadata checklist (`docs/play-store-metadata.md`)

## 2.3.3+102

- Governance: intermediate version bump during governance consolidation (within 2.3.4+103 session)

## 2.3.2+101

- Governance: version sync after pre-commit hook bump

## 2.3.1+100

- Fix [P0/REG-016]: WhatsApp always opened Business on Samsung One UI — root cause: `intent://` `package=` ignored by Samsung ActivityManagerService; fix: `MethodChannel` `Intent.setPackage()` in Kotlin `openWhatsApp` handler; `_openInPackage()` now routes through `MethodChannel` not `launchUrl()`
- Fix [P0/REG-017]: Version name collision — `2.2.10+99` and `2.3.0+99` shared versionCode=99; corrected to `2.3.1+100`
- Fix [WA-002]: submit_job_screen team notification now uses `showChooserWithMessage` instead of `openChatWithMessage` — techs get Business/Personal chooser when notifying colleagues
- Fix [SEC-001]: SecureScreen now active on `approvals_screen`, `settlement_inbox_screen`, `tech_profile_screen` — 7 screens total now protected
- Fix [WEB-001]: Admin shell now shows `NavigationRail` on desktop widths (kIsWeb + ≥1024px); ZoomDrawer still used on mobile/tablet
- Fix [WEB-001]: Admin shell body constrained via `Responsive.maxContentWidth()` — prevents full-browser-width layouts on desktop
- Fix [WEB-005]: deploy-web.yml now runs `flutter test` before building web (was missing)
- Fix [PLAY-005]: release.yml now archives ProGuard `mapping.txt` as a 365-day artifact — required for Crashlytics stack trace deobfuscation
- Governance: REG-016 (Samsung WA bug) and REG-017 (version collision) added to REGRESSION_REGISTRY

## 2.2.10+99

- Governance: version sync after pre-commit hook bump

## 2.3.0+99

- Fix [P0]: deploy-web.yml now passes `--dart-define=FIREBASE_APP_CHECK_WEB_KEY` — every live web deployment has App Check enabled (was silently disabled since deploy-web.yml was created)
- Fix [P0]: IMPLEMENTATION_PLAN.md rewritten from v2.0.6+82 to v2.2.9+98 — all current architecture, constraints, and genuine next priorities documented
- CI: IMPLEMENTATION_PLAN.md version gate added to ci.yml — fails if version drifts behind pubspec.yaml
- CI: deploy-web.yml and build-apk.yml now use `flutter-version-file: .flutter-version` (was hardcoded 3.41.6)
- CI: deploy-web.yml dead `firebase_options.dart` fallback removed
- SecureScreen (FLAG_SECURE): expanded from 1 screen to 5 — now on admin_all_jobs_screen, analytics_screen, flush_database_screen, reports_hub_screen (settlement screen was already covered)
- Settings: company phone now uses PhoneInputField (E.164 normalization, country picker) instead of plain TextFormField
- Web: viewport meta tag added to index.html (WEB-011 fix)
- Web: branded loading spinner added to index.html while Flutter initialises (WEB-010 fix)
- Web: responsive.dart now has `desktop=1024` and `desktopWide=1440` breakpoints; `maxContentWidth()` returns 900–1200px for desktop widths
- Security: normalize_invoice_data.js now refuses to run against production unless `FORCE_PRODUCTION=1` is explicitly set
- Governance: analysis_options.yaml `cancel_subscriptions` rule added

## 2.2.9+98

- Code quality: 7 new Dart lint rules in `analysis_options.yaml` — `use_string_in_part_of_directives`, `avoid_slow_async_io`, `cancel_subscriptions`, `literal_only_boolean_expressions`, `test_types_in_equals`, `throw_in_finally`, `unnecessary_statements`
- Fix: `picked_file_bytes_io.dart` — replaced async `file.exists()`/`file.delete()` with sync equivalents to comply with `avoid_slow_async_io` rule
- Docs: `docs/PRD.md` created — full product requirements document (features, user stories, NFRs, roadmap)
- Docs: `docs/ADR.md` created — 10 Architecture Decision Records (Riverpod, soft-delete, Spark tier, GoRouter, Freezed, RTL, WhatsApp MethodChannel, period lock, shared installs, FLAG_SECURE)
- Docs: `MASTER_BLUEPRINT.md` Known Limitations table separator spacing fixed (MD060)
- Docs: `SESSION_LOG.md` consecutive blank lines removed (MD012)
- Docs: `.claude/CLAUDE.md` sign-off checklist code block indentation fixed (MD029)

## 2.2.8+97

- Fix [P0]: WhatsApp chooser root cause fixed — `_isInstalled()` now uses a native `MethodChannel` calling `PackageManager.getPackageInfo()` instead of `canLaunchUrl()` which cannot distinguish between `com.whatsapp` and `com.whatsapp.w4b`; `_openInPackage()` now has correct `try/catch` fallback to `wa.me` when the intent fails; `MainActivity.kt` extended with `com.actechs.pk/packages` channel
- Fix: `_openInPackage()` falls back to `wa.me` on `PlatformException` (previously returned early without fallback)
- Updated: Flutter CI pinned to `3.44.0` (was `3.41.6`) across `ci.yml`, `release.yml`, `audit.yml`
- Updated: `firebase_app_check: ^0.4.2` (was `^0.4.1+1`)
- Updated: google-services Gradle plugin `4.4.2` (was `4.3.15`)
- Updated: 34 transitive dependency upgrades via `flutter pub upgrade`
- Updated: `environment: sdk: ^3.11.0` (comment notes upgrade to `^3.12.0` pending local Flutter upgrade to 3.44.0)
- Created: `.flutter-version` file pinned to `3.44.0` for single-source version reference
- Security: Web App Check CI gate upgraded from echo-warning to hard `exit 1` failure
- L10n: 2 new strings in en/ur/ar: `whatsappBusinessSubtitle`, `whatsappPersonalSubtitle`
- What's New dialog: `2.2.8` entry added

## 2.2.7+96

- Fix: admin bulk transfer now shows confirmation dialog before committing (BLK-004)
- Fix: filter changes in All Jobs screen clear multi-selection to prevent ghost actions (BLK-007)
- Fix: allJobsLimitNote banner only shown when 150-record cap is hit (UX-001)
- Fix: tech transfer button hidden for jobs in a locked period (UX-002)
- Fix: WhatsNew dialog skips display for phantom/governance version bumps — only shows when `_changelog` has an entry for the current version (WND-002)
- Fix: WhatsNew dialog saves seen-key AFTER showing, not before — backgrounding no longer marks dialog as shown without displaying (WND-003)
- Fix: WhatsNew dialog header uses `cs.onPrimary` instead of hardcoded `Colors.white` (WND-005)
- Fix: WhatsNew dialog shows up to 5 recent versions instead of 3 (WND-004)
- Fix: phone input strips ALL leading zeros before prepending country code (PHN-002)
- Fix: phone input adds `AutofillHints.telephoneNumber` for password manager integration (PHN-005)
- Fix: `approveJobTransferRequest()` and `rejectJobTransferRequest()` wrapped in `runTransaction()` to eliminate TOCTOU race condition (PER-003)
- Fix: `ApprovalConfig.toMap()` no longer contains `FieldValue.serverTimestamp()` — model is now Firestore-agnostic (PER-004)
- Fix: `fetchSettlementCandidates()` logs a warning when 200-record cap is hit (PER-001)
- Pre-commit hook: governance-only commits (*.md files only) no longer trigger a version bump (GOV-001 root cause / WND-002)
- CI: removed dead "Resolve firebase_options.dart" step from build-debug job (BLD-001)
- CI: added Gate — WhatsNewDialog `_changelog` has entry for current version (WND-008/BLD-002)
- CI: extended Colors.white gate to cover all of `lib/` not just presentation screens (BLD-003/WND-005)
- CI: added Gate — FIREBASE_APP_CHECK_WEB_KEY secret verification warning (SEC-001)
- Country list comment updated to reflect actual count (~100 countries) (PHN-003)

## 2.2.6+95

- Governance: MASTER_BLUEPRINT and CHANGELOG synced after pre-commit hook version bump

## 2.2.5+94

- Fix: What's New dialog `_changelog` map updated with entries for v2.2.4 and v2.2.5 — the dialog was showing stale content because new version keys were absent from the in-code map
- Fix: MASTER_BLUEPRINT.md version synced to match pubspec.yaml after pre-commit hook bump
- Rule: sign-off sequence now explicitly requires updating `whats_new_dialog.dart` `_changelog` before every build

## 2.2.4+93

- Feature: Country code picker in phone input — `PhoneInputField` widget with full 95+ country list, KSA pre-selected, E.164 normalization on output; replaces raw TextFormField in team screen add/edit dialogs
- Feature: Centralised search — `JobSearchFilter.apply()` now searches invoice number, Firestore doc ID, client name, client contact (digits-only phone match), and tech name; replaces three separate copy-pasted filter lambdas in approvals, all-jobs, and history screens
- Feature: `UserSearchFilter.apply()` for team screen — also searches phone digits
- Feature: Tech-initiated transfer UI — transfer request button + cancel button added to `JobDetailsScreen`; shows current pending target; uses `requestJobTransfer()` or direct `transferJobAsTech()` depending on approval config; `activeTechniciansForTeamProvider` imported from admin providers
- Feature: CI/CD — App Bundle (AAB) build step added to `release.yml`; both APK and AAB now produced and uploaded as artifacts on every release
- Feature: CI/CD — MASTER_BLUEPRINT version-drift gate added to `ci.yml` hygiene job; fails if `MASTER_BLUEPRINT.md` version does not match `pubspec.yaml`
- Feature: CI/CD — `FIREBASE_APP_CHECK_WEB_KEY` passed as `--dart-define` to all web build steps in `ci.yml` and `release.yml` (SEC-002 fix)
- Fix: `signOut()` now invalidates `allJobsProvider` and `pendingTransferRequestsProvider` — prevents stale job data after user switch (AUTH-003)
- Fix: `transferJobAsTech()` — field renamed from `transferredByAdminId` to `transferredByTechId` to correctly record tech-to-tech transfer audit trail (CQA-001)
- Fix: `WhatsAppLauncher.normalizeNumber()` now expands local KSA numbers (0554XXXXXX → 966554XXXXXX) and any other local format with leading 0; `defaultCountry` parameter added (WA-001)
- Fix: WhatsApp chooser bottom sheet labels localized — `whatsappAppLabel` / `whatsappBusinessLabel` ARB keys used instead of hardcoded English (WA-005)
- Fix: CI coverage threshold raised from 60% to 80% (CI-001)
- L10n: 9 new strings in en/ur/ar: `selectCountryCode`, `phoneLocalHint`, `invalidPhone`, `whatsappAppLabel`, `whatsappBusinessLabel`, `cancelTransferConfirm`, `transferRequestSent`, `jobTransferred`, `searchByTechClientInvoicePhone`
- Models: `CountryDialCode` — 95+ country list with flag emoji, dial prefix, ISO code; `PhoneDisplayExtension.toDisplayPhone()` for formatted display
- Utilities: `JobSearchFilter` + `UserSearchFilter` in `lib/core/utils/job_search_filter.dart`

## 2.2.2+91

- Feature: What's New dialog — shown once per app version for both admins and technicians; lists new features and bug fixes in English, Urdu, and Arabic; dismissed with "Got It" or the ✕ button; uses `SharedPreferences` to ensure it never repeats for the same version build
- Feature: WhatsApp chooser bottom sheet — when opening a contact's WhatsApp chat, a bottom sheet lets the user pick WhatsApp Business or regular WhatsApp if both are installed; falls back to direct open if only one is installed; falls back to `wa.me` link on web
- Feature: Phone number field added to the Add Technician dialog; saved to Firestore user document
- Feature: "Transferred" badge on job cards (tech history + admin all-jobs) and transfer details section on job detail screen — shows original tech name and transfer date
- Feature: Admin bulk job actions — long-press to enter multi-select mode, then bulk-transfer or bulk-cancel transfer requests for selected jobs; BulkActionBar shows selected count with clear and per-action buttons
- Performance: `allJobs()` stream limited to 150 most-recent documents; limit note banner shown below filters
- Repo: `bulkTransferJobs`, `bulkCancelTransferRequests`, `bulkRequestJobTransfers`, `bulkTransferJobsAsTech` added to `JobRepository`
- L10n: 9 new strings added across en/ur/ar ARBs (`bulkTransferSuccess`, `bulkTransferFailed`, `bulkCancelTransferSuccess`, `bulkCancelTransferFailed`, `bulkRequestTransferSuccess`, `allJobsLimitNote`, `longPressToSelect`, `whatsNewTitle`, `whatsNewGotIt`)
- Fix: Dangling docstring fragment in `job_repository.dart` `bulkTransferJobs` closing brace — restored `fetchStaleSharedAggregates` doc comment

## 2.2.1+90

- Fix: "Request Transfer" button shown on tech job cards even when `techTransferRequiresApproval` is false — now creates a direct transfer (no approval step) when approval is not required
- Fix: Technician job transfer dialog showed "No active technicians" — changed from `allTechniciansProvider` to `activeTechniciansForTeamProvider`
- Feature: `JobRepository.transferJobAsTech()` — tech-side direct transfer (no pending state) when approval is disabled
- Firestore: `techDirectTransferAllowed()` helper function added to rules; `jobUpdateAllowed()` tech branch updated to support direct transfer payload

## 2.1.0+87

- Security: Removed `firebase_options.dart` from git tracking (SEC-001) — file was committed despite `.gitignore` rule; rotate exposed API keys in Firebase Console
- Feature: Job transfer — admin can reassign any unpaid job to a different technician via new Transfer button in the job verification dialog; transfer tracked with audit fields (`transferredFromTechId`, `transferredFromTechName`, `transferredAt`, `transferredByAdminId`)
- Feature: Minimum build enforcement (`BIZ-001`) — router redirects techs with outdated APK builds to a new `/update-required` screen when `enforceMinimumBuild` is enabled in approval config
- Android: WhatsApp + WhatsApp Business package visibility queries added to `AndroidManifest.xml` (AND-001) — fixes silent WhatsApp share failure on Android 11+
- UX: Flush database screen — prominent export-before-flush recommendation card added to Step 1 with link to Analytics (OPS-001)
- UX: Historical import — keyword and selection validated before file picker opens (UX-002)
- UX: Historical import — locked-period pre-flight warning banner shown when parsed jobs fall before `approvalConfig.lockedBeforeDate` (UX-001)
- Code: Consolidated duplicate `SharedPreferences` / `ActionCodeSettings` constants to `AppConstants` (CQA-001, CQA-002, CQA-003); callers in `main.dart`, `auth_repository.dart`, `login_screen.dart`, `user_repository.dart` updated
- Fix: `.gitignore` duplicate `.tmp/` block removed (CQA-004)
- Fix: `archiveNonAdminUsersInChunks()` in `user_repository.dart` now queries `isActive == true && role != admin` to avoid re-archiving already-inactive users (FBR-004)
- Firestore: Added `status + isDeleted + submittedAt` composite index for `jobs` collection (FBR-001)
- Firestore: `adminJobTransferAllowed()` security function added; transfer payload limited to 6 audit fields; only permitted for `unpaid` jobs (rules layer)

## 2.0.10+86

- Pre-commit version bump from hook; no additional code changes in this build number

## 2.0.9+85

- Android: Added `android:supportsRtl="true"` to `AndroidManifest.xml` — enables proper right-to-left layout mirroring for Arabic and Urdu locales on Android
- Android: Added `android:networkSecurityConfig="@xml/network_security_config"` — explicit network security policy trusting only system CAs with cleartext traffic blocked
- Android: Added `android:dataExtractionRules="@xml/data_extraction_rules"` — Android 12+ (API 31+) data extraction rules that exclude all app data from cloud backup and device-to-device transfers
- UX: Change-password dialog in Settings — added `AutofillGroup` wrapper, `AutofillHints.password` on current-password field, `AutofillHints.newPassword` on new/confirm-password fields, and `TextInput.finishAutofillContext(shouldSave: true)` on submit to signal Android password managers to update stored credentials

## 2.0.8+84

- Fixed: `settings_screen.dart` — approval-toggle error handlers used `l.couldNotExport` (wrong string); changed to `l.genericError` for `_toggleJobApproval`, `_toggleInOutApproval`, `_toggleSharedJobApproval` (D08/ERR-002)
- Fixed: `admin_shared_installs_screen.dart` — `.when(error:)` handler exposed raw `e.toString()` to UI; replaced with `l.genericError` (D08/ERR-003)
- Fixed: `reports_hub_screen.dart` — 12 raw catch blocks exposed raw exception strings to UI; added `_reportError()` helper using `AppException.message(locale)` when available, `l.genericError` otherwise (D08/ERR-004)
- Fixed: `job_repository.dart` — `.clamp(0, 1 << 31)` web integer overflow (1 << 31 = -2147483648 in JS bitwise); changed 15 occurrences to `.clamp(0, 0x7FFFFFFF)` (D05/WEB-001)
- Fixed: `.github/workflows/release.yml` — added keystore integrity verification step (file must exist and be >100 bytes) to prevent silent debug-signing if keystore decode produces an empty or corrupted file (D02/CI-001)
- Added: `timeout-minutes` to `analyse` (15 min), `test` (20 min), and `build-debug` (30 min) CI jobs to prevent indefinitely-hanging CI runs from consuming runner minutes (D16/CI-002)
- Security: `firestore.rules` settlement temporal guards — `settlementRequestedAt`, `settlementPaidAt`, `settlementCorrectedAt` all enforce `<= request.time` in all three transition cases to prevent backdated settlements (D01/SEC-001)

## 2.0.6+82

- Fixed: "rejected" stat card on tech dashboard used `context.go('/tech/history')` — destroyed back stack; changed to `context.push('/tech/history')` (NAV-005)
- Fixed: popup menu "View History" action on tech dashboard used `context.go('/tech/history')` — destroyed back stack; changed to `context.push('/tech/history')` (NAV-006)
- Fixed: "pending jobs" mini-list on admin dashboard used `context.go('/admin/approvals')` — destroyed back stack; changed to `context.push('/admin/approvals')` (NAV-007)
- Fixed: approved shared installs error handler on admin dashboard was `const SizedBox.shrink()` — replaced with `_DashCard` showing dash value so errors don't silently swallow the card (UI-002)
- Fixed: Excel export button in `ReportsHubScreen` used hardcoded `Colors.green.shade700` — replaced with `ArcticTheme.arcticSuccess` (UI-001)
- Fixed: `ApprovalConfigRepository._mergeConfig()` catch block threw raw untyped `Exception(...)` — changed to `on FirebaseException { rethrow; }` to preserve the typed exception hierarchy (ERR-001)

## 2.0.1+77

- Fixed: 10 missing `ref.invalidate()` calls in `auth_providers.dart` `signOut()` — stale state no longer persists after sign-out for `approvedSharedInstallsProvider`, `adminJobSummaryProvider`, `adminScopedJobSummaryProvider`, `filteredAdminJobsProvider`, `techJobsByAcTypeProvider`, `technicianJobSummaryProvider`, `monthlyJobsProvider`, `monthlyTechnicianJobSummaryProvider`, `userSharedInstallStatusProvider`, `monthlyTechnicianInOutSummaryProvider`
- Security: `firestore.rules` — fixed `reviewedAt is timestamp` → `reviewedAt == request.time` in auto-approve create sections for expenses, earnings, and ac_installs to prevent client from backdating the reviewed timestamp
- Fixed: `job_repository.dart` `approvedSharedInstalls()` — added `isDeleted` filter so soft-deleted shared installs no longer appear in the approved list
- Fixed: `job_repository.dart` `resubmitForApproval()` — added `_periodLockGuard.ensureUnlockedDocument()` so techs cannot resubmit a job in a locked period
- Fixed: `job_repository.dart` `fetchStaleSharedAggregates()` — replaced magic literal `Duration(days: 30)` with `Duration(days: AppConstants.staleAggregateThresholdDays)`
- Fixed: `expense_repository.dart` `restoreExpense()` / `earning_repository.dart` `restoreEarning()` — added `on PeriodException { rethrow; }` so period lock errors surface correctly
- Fixed: `tech_dashboard_screen.dart` — 3 instances of `context.go('/tech/submit')` (empty-state button, FAB, shared install card tap) changed to `context.push('/tech/submit')` to preserve back stack
- Fixed: `company_selector_field.dart` `includeNoCompanyOption` default changed from `true` → `false` — prevents submitting jobs without a company when companies exist
- Added: `AppConstants.noCompanyKey = 'no-company'` and `AppConstants.staleAggregateThresholdDays = 30`
- Fixed: `invoice_utils.dart` — replaced `'no-company'` literal with `AppConstants.noCompanyKey`
- Governance: `analysis_options.yaml` — added 4 lint rules: `unnecessary_const`, `avoid_empty_else`, `use_build_context_synchronously`, `close_sinks`
- Fixed: `auth_repository.dart` `userStream()` — added `await controller.close()` in `onCancel` to satisfy `close_sinks` lint and properly release resources
- CI: added `timeout-minutes: 15` to `firestore-rules` CI job to prevent indefinite hang
- Version bumped from `1.5.7+65` → `2.0.0+76` then `2.0.1+77`

## 1.5.3+61

- Fixed: admin dashboard missing Brackets stat card — added `bracketCount` to `AdminJobSummary.fromJobs()` with new dashboard `_DashCard` (Bug 5)
- Fixed: admin dashboard missing Uninstalls stat card — new `_DashCard` showing `uninstallTotal` (Bug 6)
- Fixed: total/approved job counts included soft-deleted jobs — added `isDeleted` guard in `AdminJobSummary.fromJobs()` (Bug 2)
- Fixed: AC type filter screens showing blank screen on error instead of error card — added `_adminLoadError` flag + `ErrorCard` with retry in `job_type_filter_screen.dart` (Bugs 3 & 4)
- Fixed: solo install jobs not editable by admin — `adminUpdateJob()` now uses `_restoreNullableSnapshotField()` to omit `submittedAt`/`approvedBy`/`reviewedAt` from the update payload when they are absent in the existing doc, preventing Firestore PERMISSION_DENIED from the `hasOnly()` rule check (Bug 1)

## 1.5.1+59

- Fixed: proportional per-sibling share recalculation in `adminUpdateJob()` — when admin changes shared invoice totals (`sharedInvoiceSplitUnits`, etc.), each sibling job doc's `techSplitShare` / `techWindowShare` / `techFreestandingShare` / `techUninstallSplitShare` / `techUninstallWindowShare` / `techUninstallFreestandingShare` / `techBracketShare` / `charges.deliveryAmount` is recalculated proportionally inside the transaction
- Security: `adminGeneralJobUpdateAllowed()` Firestore rule now restricts which fields admin can touch on non-approved jobs via `affectedKeys().hasOnly([...])` (F-C002)
- Security: `validJobCreatePayload()` Firestore rule adds length limits — `invoiceNumber.size() <= 50` (F-C014), `clientName.size() <= 200`, `clientContact.size() <= 50` (F-C008)
- Indexes: added composite Firestore indexes for `jobs [techId + isDeleted + date]`, `jobs [status + isDeleted + date]`, `ac_installs [techId + status + date]`, `earnings [techId + status + date DESC]` (F-D001..F-D004)
- Docs: added `analyze_out.txt` to `.gitignore`

## 1.5.0+58

- Fixed: `techName` preserved on sibling docs when admin edits a shared install job — `adminUpdateJob()` reads `existing.techName` from Firestore and restores it in the update payload to prevent name corruption
- Added: fan-out of shared fields (`clientName`, `invoiceNumber`, `sharedInvoice*`, `sharedDeliveryTeamCount`, `adminEditedBy/At`) to all sibling team-member job docs when admin edits a shared install
- Added: "Admin Edited" badge in `_HistoryJobCard` when `adminEditedAt != null`

## 1.4.9+54

- Fixed: approved shared install tiles in Approvals screen now navigate to `JobDetailsScreen` (admin edit button accessible for approved+unpaid jobs)
- Fixed: history screen tab bar — Jobs/In-Out labels now have explicit color overrides for clear visibility on dark AppBar
- Added: "Approved Shared Installs" tappable stats card on admin dashboard (navigates to shared installs list screen when count > 0)
- Added: `AdminSharedInstallsScreen` — list of all approved shared install jobs; each tile taps into job details
- Added: `/admin/jobs/shared` route in GoRouter

## 1.4.8+52

- Added admin edit of approved jobs: `adminUpdateJob()` in `JobRepository`, admin edit button + admin-edited badge in `JobDetailsScreen`, admin code-path in `SubmitJobScreen`
- Added `adminEditedBy`/`adminEditedAt` fields to `JobModel`; Firestore rules `adminApprovedJobUpdate()` helper
- Fixed 12 silent error handlers (U-01..U-12): replaced `SizedBox.shrink()` with `ErrorCard` across dashboard, analytics, and team screens
- Fixed `ErrorCard` hardcoded "Try Again" string → `context.l10n.tryAgain`
- Fixed `context.go('/admin/team')` → `context.push('/admin/team')` in admin dashboard
- Added `isAdmin` guard to `pendingCollaborationAggregatesProvider`
- Added composite Firestore indexes for expenses and earnings (techId + status + date); deployed
- Added 4 new l10n keys: `tryAgain`, `adminEditJob`, `adminEditedBadge`, `adminEditedAt`

## 1.4.6+50

- Fixed reports system: replaced `ref.read(autoDispose StreamProvider).value` (returns null when unsubscribed) with one-shot `Future` Firestore fetches across all 12 report handlers
- Fixed date-range reports excluding jobs on the end date: normalize `range.end` to `23:59:59` before passing to Firestore `isLessThanOrEqualTo`
- Added `fetchMonthlyEarnings` to `EarningRepository` (one-shot get, respects `isDeleted` filter)
- Added `fetchMonthlyExpenses` to `ExpenseRepository` (one-shot get, respects `isDeleted` filter)
- Added `fetchTechJobsForPeriod` and `fetchAllTechJobs` to `JobRepository` (one-shot gets, filter `isDeleted` in Dart)
- Fixed PDF double-shaping: removed pre-`_shapeRtlForPdf` calls from data arrays that were then re-shaped inside `_shapeTableForPdf`; affects `generateJobsReport`, `generateExpensesReport` (×2), `generateEarningsReport`
- Fixed PDF empty cells showing literal `-` in In/Out report day rows and monthly totals; now renders blank
- Fixed PDF `e.note` null/empty crash: wrapped all 6 note references with `_safeTableCellText()`
- Added center alignment to all data, header, and total rows in Excel exports (`buildJobsWorkbook`, `buildEarningsWorkbook`, `buildExpensesWorkbook`, `buildInOutWorkbook`, `buildSettlementWorkbook`) via new `_centerRow` helper

## 1.4.5+49

- Fixed tech dashboard and history data loading: removed `isDeleted` filter from Firestore query and moved to Dart layer to avoid composite index requirement
- Fixed WhatsApp icon in team screen (generic icon → FontAwesome `whatsapp`)
- Added duplicate email detection: admin banner with hard-delete tool removes inactive duplicate-email users
- Added `hardDeleteUser()` to `UserRepository` (guards against deleting active users)
- Added `duplicateEmailUsersProvider` derived from `allUsersProvider` (zero extra Firestore listeners)
- Added 4 new localization keys (`duplicateEmailWarningTitle`, `duplicateEmailWarningBody`, `removeDuplicateUser`, `userPermanentlyDeleted`) across all 3 locale files

## 1.4.0+44

- Added custom zoom drawer navigation for both technician and admin shells
- Added stale shared install cleanup feature with admin dashboard card and batch archive
- Fixed AC installs Firestore rules: auto-approved edit path and soft-archive exception for auto-approved entries
- Removed 6 dead repository methods (todaysJobs, todaysExpenses, todaysWorkExpenses, todaysHomeExpenses, todaysEarnings, watchTodaysInstalls)
- Added FirebaseException error handling to ApprovalConfigRepository
- Added firebase_options.dart to .gitignore for security
- Fixed RTL compliance across 18+ files with AlignmentDirectional/EdgeInsetsDirectional
- Fixed Matrix4 deprecated member warnings in zoom drawer
- Fixed BuildContext async gap in admin dashboard stale install cleanup
- Deleted temporary artifacts (debug scripts, PDF samples, analysis output, fix plan)
- Added 25 new tests: stale aggregates, zoom drawer controller, approval config model + repository
- Total test count: 424 (up from 399)

## 1.3.5+41

- Fixed settlement PERMISSION_DENIED for locked-period jobs (REG-011)
- Added edit re-approval sub-flow: approved jobs can request correction (REG-012)
- Added admin hard delete with dual-confirm UI and emulator regression test
- Added unified history status filter with Shared as 5th chip
- Added bracket and uninstall filtered job list screens from dashboard stat cards
- Added invoice reconciliation screen: compare Excel report against DB jobs, mark matched as paid
- Hardened Firestore rules: settlement path and edit re-approval transition
- Hardened all governance docs, agent/skill files with zero-problems policy and Firestore alignment blocking rules
- Added web build parity to CI and release workflows so web and APK are validated from the same source tree
- Added governance continuity file enforcement to CI hygiene and weekly audit gates
- Updated weekly audit gates to distinguish shell-root navigation from pushed detail routes
- Added governance continuity files: blueprint, regression registry, session log, and changelog
- Fixed technician dashboard settings navigation to preserve back stack
- Made technician dashboard bracket and uninstall summary cards actionable
- Removed the global circular FAB shape override so extended FAB labels stay readable on-device
- Added a dashboard widget regression test covering settings navigation, summary-card taps, and the New Job FAB
- Replaced the last hardcoded approval-config document ID with the shared `AppConstants` constant
- Fixed BulkActionBar background color drift across themes (was hardcoded surface, now theme-aware)

## 1.3.4+40

- Fixed Daily In/Out FAB overlap with list content
- Added undo feedback helper for archive actions
- Added job soft-delete model fields and archive/restore support
- Tightened job archive Firestore rules
- Improved submit screen company loading error state
- Added CI coverage-file existence verification

## 1.3.3+39

- Previous stable baseline before the April 2026 audit remediation cycle
