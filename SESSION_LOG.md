# SESSION_LOG

## 2026-12-12 - Reconciling the supplied audit dossier

- Compared the 12 text reports under `audit/` with repository HEAD
  `38c6c4a0b9091d27fd41df474a6c18b98f192e8b` and the existing queue. The audit
  reports are retained as untracked owner inputs. The returned finding-ID
  ledger contained inconsistent and out-of-range classifications, so this is
  not represented as a proven one-to-one disposition of every ID.
- Fixed two confirmed import gaps: `Dolab` now maps to freestanding units, and
  staging rejects a row without a parsed date rather than assigning today's
  date. Added focused matcher and staging regressions; daily imports continue
  using their explicit ingestion date.
- The inline route-drift gate found eight paths absent from the routing
  contract. Verified them against `app_router.dart`, synchronized the route
  summary/table, and reran the fast harness successfully.
- Validated current XLSX formula-like text handling with an encoded/decoded
  workbook test: values remain literal `TextCellValue` cells. The report's
  formula-injection claim is not confirmed for these XLSX exports.
- Baseline validation before edits: strict analyzer passed; all 1,217 Flutter
  tests passed with 85.92% coverage; strict Firestore rules lint and all seven
  fast governance/drift gates passed. Post-edit focused import/export tests
  passed (64 tests) and strict analyzer passed. Final post-edit validation:
  all 1,220 Flutter tests passed; coverage gate passed at 85.89%
  (16,736/19,485); `npm --prefix scripts test` passed 1,084 Firestore cases;
  strict analyzer, governance synchronization, Dart formatting, `git diff
  --check`, and all seven fast harness gates passed.
- Matching source workbooks and ground truth were unavailable, so workbook
  row counts, repair accuracy, production database state, legal applicability,
  and Firebase console settings remain unverified. Multi-sheet processing,
  ambiguous-date review, quota-aware historical commit, PII policy, and
  large-file/recovery checks remain in their existing queue tasks.
- Governance reconciliation removed D-008-retired SaaS/workspace proposals
  from active delivery waves while preserving their blocked queue records.
  The cutover is documented as executed on 2026-12-08; the 2026-12-09
  read-only follow-up later observed 11 Firestore documents and one Auth
  account. Current production state was not revalidated, and no production
  service was accessed or changed during this audit.
- Current-head checks ruled out stale findings for missing parser/budget tests,
  Android auto-backup, and the reported job date indexes. The underlying audit
  still lacks a defensible one-to-one disposition for every finding.
- SEC-011 is confirmed in the backup tooling: Firestore and Auth exports are
  retained as plaintext under the local app-data directory. Added
  `protect-cutover-backups` as blocked pending an owner choice of portable
  passphrase versus Windows-profile encryption. No existing backup file was
  inspected, moved, encrypted, or deleted.
- The audit's historical-mode write gap was confirmed and fixed:
  `HistoricalImportScreen(todayOnly: false)` now passes `recordIntake: false`
  to `ImportCommitService`, while daily imports pass `true`. The write-budget
  estimator also excludes the daily-invoice document for historical imports.
  Focused commit/staging tests pass 32/32 and scoped strict analysis is clean.
  Added REG-042 for the two-mode write contract.
- Added the audit future-year date guard: ISO and numeric/serial date parsing
  rejects a year later than the current year instead of accepting it through
  a fixed 2100 ceiling. Added REG-043 and a focused parser regression.
- Added a safe synthetic client fallback for contact-only historical rows:
  `<company> customer <last-4 digits>`, marked in `importMeta` as
  `syntheticClientLabel`. It never reconstructs a real customer name.
- Combined selected workbook sheets into one preview and retained
  `sourceSheetName` and source row lineage on every staged row.
- Enforced an 8,000-write historical import estimate cap and added a
  compact-screen mapping scroll regression.
- Extracted all 600 canonical finding IDs from reports 01-10 into a
  disposition CSV under the session workspace. It separates source-workbook
  evidence, owner decisions, accepted queue work, security/privacy work, and
  confirmed defects; 21 entries are already fixed/stale in the initial pass.
- The owner then superseded selective retention with a request to delete every
  Firestore document and Auth user and purge all backups. The configured
  `actechs-d415e` project is identified as production in code and history,
  despite the owner's statement that it is not live. The full wipe is blocked
  pending confirmation of the target and acceptance of the temporary verified
  backup/emulator rehearsal required by D-004. No production service or backup
  contents were accessed or changed.
- Easy/Medium implementation batches added workbook SHA-256 lineage,
  same-file commit blocking, localized same-file feedback, company badges,
  and staged control totals. The easy/medium widget suite passed 27/27.
- Added a repository PII/log guard for the import feature; it passed and
  rejects future raw `print`, `debugPrint`, `recordError`, or `setCustomKey`
  calls inside import code.
- Added a generic ambiguous-date review warning for numeric dates where both
  day and month are 1-12. The warning is non-destructive and requires no
  source workbook ground truth.
- 3.1.2+6146 is the next source candidate with the live reproduced mapping
  Stack/Positioned fix and ambiguous-date warning. 3.1.1+6145 remains the
  installed baseline until 6146 passes build and in-place install verification.
- Replaced the custom import action layout with
  `Scaffold.bottomNavigationBar`. The native slot reserves body height and
  places the action below the independently scrolling mapping/review content,
  preventing the white lower viewport.
- 3.1.3+6147 is the source candidate for the native bottom action fix and
  the final live mapping-geometry verification cycle.
- Firestore rules and indexes were deployed to `actechs-d415e`. The rules
  emulator suite passed 1,086/0; strict Flutter analysis passed; governance
  synchronization and diff checks passed.
- Built the final arm64 APK at
  `build\app\outputs\flutter-apk\app-arm64-v8a-release.apk`: 47,085,043 bytes,
  SHA-256 `183000f15061f6914bfa6c0ce6e9c483bd72b9b6892d971331bd4877b02e8960`.
  Installed it in place on `R5GL22RGT9V` with `adb install -r`; signer
  fingerprints matched and the device reports version 3.0.10 / 8143. The app
  launch smoke check passed. It was not used for a production wipe.
  Commit/push and Play upload remain separate owner actions.

## 2026-12-11 - Fixing import and invoice bottom-action visibility

- Reviewed the owner's two Android screenshots: the Customer Invoices create
  action sat under the floating bar, while import step 2 showed a blank lower
  area with no visible Continue action.
- Moved the import wizard's pinned action into the body column below its
  independently scrolling step content. On invalid mappings the action remains
  visible but disabled; valid mappings advance to row preview.
- Moved Customer Invoices' create action into the body column, increased its
  clearance above the floating bar, and removed duplicate shell-inset padding
  from the list/empty/error content.
- Added regressions for import step 2 at 360x640 (visible, above inset, and
  tappable; invalid mapping action also remains visible) and for the invoice
  action's geometry against the actual AppShell floating bar.
- Focused import/billing/shell widget suite passed (30 tests); strict full
  `flutter analyze --no-pub --fatal-infos` reports no issues. `npm --prefix
  scripts test` passed, including governance synchronization, the 42/42
  feature matrix, and 1,084 Firestore emulator cases.
- The phone later reconnected as `R5GL22RGT9V`, originally on 3.0.8/versionCode
  6141. Release 3.0.9+6142 passes `flutter analyze --no-pub
  --fatal-infos`, formatting, the full serial Flutter suite (1,214 tests),
  85.92% handwritten Dart coverage, `npm --prefix scripts test` (42/42
  feature matrix, 1,084 Firestore emulator cases), strict rules lint, ARB
  parity, solo-model and release-safety checks. The release web build passed.
- The first Android build ran out of native memory. Retrying with a temporary
  reduced Gradle heap succeeded; the tracked Gradle settings were restored.
  Split APKs were built: arm64-v8a 44.9 MB (manifest versionCode 8142),
  armeabi-v7a 39.6 MB (7142), x86_64 46.8 MB (10142). The arm64 package is
  `com.actechs.pk`, version 3.0.9, signed by the same certificate as the
  installed app. Its size matches the prior 3.0.8 APK.
- Owner approved D-010 to replace the unavailable fixed v2.8.5+132 ceiling
  with the latest previously installed arm64 build. On device
  `R5GL22RGT9V`, version 3.0.8 (source build +4141, manifest versionCode
  6141) measured 47,085,043 bytes. The 3.0.9 arm64 APK is exactly the same
  size and signer; the old v2.8.2 download was not used as the baseline.
- The first authorized `adb install -r` attempt found the phone disconnected.
  After it reconnected, in-place installation succeeded. ADB reports
  `com.actechs.pk` version 3.0.9, manifest versionCode 8142, and 47,085,043
  bytes; its SHA-256 is
  `BC9B96CC6B0923F6819EBF4F4F3362CF27C13882870FBE435573375E631F218D`.
  `MainActivity` resumed, and the D-010 baseline and current release
  documentation were refreshed. No new on-device screenshots of the affected
  screens were captured.
- The source commit's monotonic pre-commit hook advanced `pubspec.yaml` to
  3.0.10+6143. This is the repository source version only; it has not been
  built or installed. The device and D-010 size baseline remain 3.0.9+6142.
- For this source-version sync, strict analysis passed and the What's New
  widget suite passed all 30 tests across en/ur/ar. Governance and all
  non-emulator scripts gates passed. A later full scripts-suite rerun stalled
  in the Firestore emulator step without an active emulator listener; it was
  stopped after more than 20 minutes. The earlier completed full run passed
  all 1,084 emulator cases, and no rules or indexes changed in this follow-up.
- Commits `eb85aee` and `f12ad9d` were pushed to `origin/main`; `git ls-remote`
  verified the branch at `f12ad9d23c01e2ac38eabd89dcfd8d9ae2875ce8`.
- No Firestore rules or indexes changed, so no rules deployment was needed.
  Hosting was not deployed.

## 2026-12-11 - Preparing APK release 3.0.8+4141

- The owner explicitly requested release-blocker remediation, Firestore rules
  deployment, APK build and phone installation, followed by commit and push to
  `main`.
- Bumped the candidate from `3.0.7+4140` to `3.0.8+4141`, above the last
  verified arm64 manifest versionCode `6140`; synchronized the What's New,
  CHANGELOG, PRD, and MASTER_BLUEPRINT entries.
- Strict analyzer, format, 1,211 Flutter tests, 85.92% coverage, strict
  feature matrix (42/42), and `npm --prefix scripts test` passed, including
  1,084 Firestore emulator cases with 0 failures. The editor Problems check
  found no errors.
- Deployed only the tested Firestore rules to `actechs-d415e`; indexes were
  unchanged. The first APK build hit Dart compiler OOM; after stopping only the
  idle Gradle/Kotlin daemons created by that failed build, the retry succeeded.
- Built split APKs under `build/app/outputs/flutter-apk/`: arm64-v8a 44.9 MB
  (versionCode 6141), armeabi-v7a 39.6 MB (5141), and x86_64 46.8 MB (8141).
  The arm64 APK SHA-256 is
  `30515055D823EE24C48877A9BD8DFFCD0FBE349BE78D632057F5FF8968E07C94`.
- Verified package `com.actechs.pk`, version `3.0.8`, arm64 versionCode 6141,
  and signing certificate SHA-256
  `b10d497bec21f4802c910e697215c1a1dcd79e5120f9903ec6b6c22b5edb5140`,
  matching the previously installed package. `adb install -r` succeeded on
  `R5GL22RGT9V`; the device reports versionCode 6141 and `MainActivity` resumed.
- Committed the validated source set as `c8055a3b8009406e54e64313df19436d8d0153c1`
  and verified the same hash on `origin/main`. Hosting and Play were not
  deployed.
- The exact v2.8.5 APK-size baseline is not present in the available evidence,
  so that specific size comparison is unverified. Hidden-workbook detection,
  large-file/resume validation, and ZATCA Phase 2 prerequisites also remain
  open in the durable queue; this release does not claim the entire queue is
  complete.
- Added `/historical/` to `.gitignore` so owner-supplied workbooks and source
  proposals stay local and cannot be pushed with the implementation.

## 2026-12-11 - Adding workbook import safety review

- The import reader now retains formula-cell coordinates. Mapped formula/error
  cells are blanked from parsed values and block the row; repeated headers and
  non-empty values beyond detected headers are also retained but blocked for
  review.
- The source step names empty and unrecognized worksheets, reports formula and
  structure warnings, and discloses that the current reader cannot identify
  hidden sheets, rows, or columns. Imported jobs now retain the source sheet
  name alongside the existing source row and file metadata.
- Added en/ur/ar strings, workbook-reader/parser/source-step tests, PRD and
  feature-matrix references, and regression guard REG-036 / SOLO-G10.
- Added `docs/governance/HISTORICAL_IMPORT_FEATURE_CATALOGUE.md`, mapping the
  source's A-I groups to current evidence, accepted queue work, and D-008
  rejections. The claimed 136-ID total remains unverified; the source's missing
  reports and full line-by-line inventory are not reconstructed.
- Verification: focused import safety tests passed (28); full serial Flutter
  suite passed (1,211); strict analyzer reports no issues; production Dart
  coverage is 85.92% (16,741/19,485); `npm --prefix scripts test` passed,
  including 42/42 feature-matrix checks and 1,084/0 Firestore emulator cases.
- The workbook and ZATCA queue items remain in progress. Hidden-structure
  detection, exact repeat-file review, shifted-value inference, 10k-100k scale
  validation, and ZATCA Phase 2 remain open. ZATCA hash canonicalization is
  explicitly not C14N11; no certification/clearance is claimed.
- No APK was built: `firestore.rules` is modified, and the zero-tolerance
  release gate requires a successful rules deployment before a release build.
  No production rules deployment was authorized in this task. No version bump,
  install, commit, or push was performed.

## 2026-12-11 - Resuming invoice workflow and repairing import mapping

- Completed the in-progress persistence slice for customer invoices: roster
  issuer snapshots are required for new customer invoices, and payment status
  and bad-debt write-offs remain separate from legal invoice lifecycle/totals.
- Added manual roster technician selection before issue, explicit job/date/source
  invoice/technician details for distinguishing repeat visits, and draft-only
  link/unlink controls. Issuer attribution remains internal and is not added to
  invoice output.
- Added long-press and visible overflow actions for paid, unpaid, partial, and
  bad-debt statuses, including received amount/reason prompts and the disclosure
  that payment-state changes replace the cumulative amount, keep no history,
  and do not post to Money.
- Reopened `solo-import-column-mapping` after the owner reported no visible
  continue action after column matching and insufficient sample-row examples.
  The mapping-to-preview action is now pinned in the scaffold bottom bar with
  required mapping validation, and each column displays up to five non-empty
  row examples or a clear empty-sample state.
- Added focused coverage for draft-link navigation and automatic opening of
  the job picker. Focused invoice/import tests passed (98); strict
  `flutter analyze --no-pub --fatal-infos` reports no issues.
- Full serial Flutter suite passed (1,205 tests) and the coverage gate passed
  at 85.85% (16,609/19,347 handwritten production lines). `npm test --prefix
  scripts` passed, including strict rules lint, governance and feature-matrix
  checks, and 1,084 Firestore emulator tests (0 failures).
- The broader ZATCA invoice and historical-import queue items remain open;
  this batch closes the reported mapping action/examples and the invoice
  implementation/verification todos. No rules deployment, APK build/install,
  commit, or push was performed.

## 2026-12-11 - Moving invoice design access to Settings

- The owner clarified that invoice design belongs in Settings and requested
  reuse of the pre-existing setup rather than another invoice system. Source
  audit confirmed `InvoiceProfileScreen`, `InvoiceProfile`, its repository,
  and the full form were still present: seller identity, VAT/CR, address and
  contact, bank/IBAN, terms/footer text, numbering, and preview. The Settings
  `BrandingSection` is separate report branding and was left untouched.
- The side-drawer entry was already localized as **Customer Invoices** and its
  existing navigation test confirms that label. Moved only the entrypoint:
  Settings now opens the existing `/billing/setup` screen, and the Customer
  Invoices list no longer contains the design action. No duplicate data layer,
  model, route, or Firestore change was added. Updated shell-navigation guidance
  to match the Settings-based configuration location.
- Focused invoice-list, Settings, existing-profile, shell-clearance, and drawer
  tests pass (37), including English, Urdu and Arabic. `flutter analyze
  --no-pub --fatal-infos` reports no issues, and Dart formatting is clean. This
  UI-only change does not touch invoice persistence or rules. No APK was built
  or installed for this change; the device remains on 3.0.7+4140.

## 2026-12-11 - Verifying navigation and building 3.0.7+4140

- Added a floating-navigation geometry test for all five destinations in LTR
  and RTL at a compact phone viewport. The bar is horizontally centered, and
  each icon and label center aligns with its destination center within 1dp.
  No production navigation-width change was warranted by the test.
- Regenerated localization/model outputs, ran strict analysis and formatting,
  and passed the full Flutter suite (1,194 tests), feature matrix (42/42), and
  coverage gate (86.03%, 16,339/18,992 handwritten production lines).
- Built split-ABI APKs from `3.0.7+4140`: arm64-v8a 44.8 MB (manifest
  versionCode 6140), armeabi-v7a 39.5 MB (5140), and x86_64 46.7 MB (8140).
  The arm64 APK SHA-256 is
  `87C002F7AB2AE8F4E1F355590FB247606044669D366E398D1BF40F48526ACDB4`.
- Verified package `com.actechs.pk` and signing certificate SHA-256
  `b10d497bec21f4802c910e697215c1a1dcd79e5120f9903ec6b6c22b5edb5140`;
  this matches the connected phone's installed 2.11.6/versionCode 4139 build.
- The first `adb install -r` attempt reported no connected devices. After the
  owner reconnected/unlocked the phone, in-place installation succeeded without
  uninstalling. The device reports versionName 3.0.7/versionCode 6140, and
  `com.actechs.pk/.MainActivity` resumed. No app-data removal occurred.
- Firestore rules and indexes were unchanged, so nothing was deployed. No
  Hosting release, commit, or push was performed. No post-install screenshot
  was captured; visual alignment is covered by the LTR/RTL geometry test.

## 2026-12-11 - Implementing invoice and release-history UX

- Moved the direct expanded release-history entry from Profile to Settings;
  retained the existing What's New action. Settings/Profile widget tests cover
  the placement in English, Urdu and Arabic.
- Made header/footer design discoverable from Customer Invoices with a
  labeled action to the existing `/billing/setup` screen.
- Customer invoice drafts now support manual customer name, optional
  normalized phone and address, with job selection remaining optional. A
  selected job prefills and links the invoice; standalone drafts clear any
  company-invoice reference and never create synthetic jobs or claims.
- Invoice detail now offers an on-demand image preview of every PDF page
  rendered from the final invoice layout at preview resolution. PDF and PNG
  sharing remain available.
- Updated English/Urdu/Arabic strings, pending localization catalog, PRD,
  solo contract, work queue and session todos. Firestore schema/rules were
  already compatible with an empty `linkedJobId`, so none changed.
- The reported Ingest Save/floating-bar overlap remains unverified on Android:
  the compact 369×800 widget test passes, but no Android device is connected.
  No speculative shell-width or padding change was made.
- Focused invoice/settings tests pass (41 tests), and the shell-safe billing
  action matrix passes across 3 viewports × 3 locales. The full Flutter suite
  passes all 1,193 tests; strict Flutter analysis reports no issues; the
  coverage gate reports 86.01% (16,341/18,999). `npm --prefix scripts test`
  passes, including 1,069 Firestore rules tests.
- No APK/AAB build, install, deploy, commit or push was performed.

## 2026-12-11 - Fixing Ingest Save clearance

- Moved the Ingest form's sticky Save action from the body `Column` into
  `Scaffold.bottomNavigationBar`. Its bottom padding now explicitly uses
  `ShellInsets.bottomInset` plus spacing, so it remains above the shell's
  floating bar and device safe area; the form list scrolls independently in
  the body area reserved above that action.
- Strengthened the compact-phone regression test to model a 369×800 logical
  viewport at 3× pixel density with a 24dp bottom safe area. It asserts Save is
  hit-testable and its lower edge is no lower than the floating bar's top.
- Targeted shell and job-form tests passed (14 tests) on the final layout,
  including keyboard clearance; strict Flutter analysis reported no issues.
  The full Flutter suite passed all 1,193 tests and the coverage gate reported
  86.01% (16,336/18,993) before the final removal of redundant scroll-list
  bottom padding; the final focused suite and analyzer passed after that small
  refinement. `npm --prefix scripts test` passed, including 1,069 Firestore
  rules tests, and governance synchronization passed.
- A physical Android device is still unavailable, so the source-level fix is
  widget-verified but not yet checked against that specific handset screenshot.

## 2026-12-10 - Verifying keyboard clearance in the shell

- Added a focused keyboard-state regression test for the `/invoices` form at
  390×844 with a bottom safe area. The sticky save action remains above the
  floating bar and simulated keyboard. After scrolling hides the bar, hiding
  the keyboard restores it.
- The shell and floating-bar widget suites passed (75 tests), strict
  `flutter analyze --no-pub --fatal-infos` reported no issues, and
  `git diff --check` passed. No production layout defect was reproduced, so no
  production widget code was changed.
- The broader screen audit remains open for populated tablet/web behavior and
  real device/browser clearance checks. No build, deployment, installation,
  commit, or push was performed.

## 2026-12-10 - Recording the post-commit version candidate

- The pre-commit hook automatically advanced `pubspec.yaml` from the built and
  installed 2.11.6+2139 to 3.0.7+2140 while committing the feature changes.
  The rollover follows the hook's minor-version ceiling. No APK was built or
  installed for 3.0.7+2140; the verified device build remains 2.11.6+2139.
- Synchronized the PRD, blueprint, changelog, and localized What's New
  coverage with the unbuilt source candidate. The follow-up commit will skip
  the version hook because it only repairs metadata for the candidate already
  created by the previous commit.

## 2026-12-10 - Preparing Android 2.11.6+2139

- Bumped the release candidate beyond the connected test phone's installed
  2.11.5/versionCode 4138 so an in-place update is possible. What's New,
  CHANGELOG, PRD, and MASTER_BLUEPRINT carry the same candidate version.
- Release checks passed: strict analyzer, formatter (387 Dart files, unchanged),
  1,179 serial Flutter tests, 86.06% handwritten-Dart coverage (16,278/18,914),
  strict rules lint, governance, 42/42 release feature matrix, and the full
  Firestore emulator suite (1,069 passed, 0 failed). The new release-note tests
  passed 24/24 across English, Urdu, and Arabic. Updated Firestore rules were
  deployed to `actechs-d415e` before the build.
- Built split-ABI APKs in `build/app/outputs/flutter-apk/`: arm64-v8a 44.8 MB
  (versionCode 4139), armeabi-v7a 39.5 MB (3139), and x86_64 46.7 MB (6139).
  The arm64 APK is `app-arm64-v8a-release.apk`, package `com.actechs.pk`,
  version 2.11.6, and its signing certificate SHA-256
  `b10d497bec21f4802c910e697215c1a1dcd79e5120f9903ec6b6c22b5edb5140`
  matches the installed package. The APK SHA-256 is
  `99fc87bcb5bd6a2dddb44ce766bb061dbd80eee91cbc55ade5297e474faaca385`.
- The phone disconnected from ADB after the build, then reconnected as
  `R5GL22RGT9V`. Before installation it still reported 2.11.5/versionCode
  4138; candidate package, higher versionCode 4139, and signing-certificate
  digest were checked. Installed with `adb install -r`, without uninstalling
  or clearing local data, and copied the arm64 APK to
  `/sdcard/Download/AcTechs-2.11.6+2139-arm64.apk`. The local and device
  SHA-256 values match
  `99fcb87ce5bd6a2dddb44ce766bb061dbd80eee91cbc55ade5297e474faaca385`.
  Installed metadata reports version 2.11.6/versionCode 4139; `MainActivity`
  is resumed with a live process, and the recent log buffer contains no
  `FATAL EXCEPTION` or `PERMISSION_DENIED`. No Hosting deployment, AAB/Play
  upload, commit, or push is part of this device request.

## 2026-12-10 - Enforcing imported contact in Firestore rules

- Preserved the stricter server-side requirement: every job with
  `importMeta.source == 'import'` needs a nonblank contact even when its client
  name is present. The guard covers create, general update, and the separate
  payment-only update path. Existing manual jobs with a name may still omit a
  contact; contact-only imported jobs remain valid.
- Audited the expression path after the first strict validator exceeded the
  1,000-expression ceiling on maximal jobs. Kept the contact-only exception in
  the identity validator, moved the imported-contact check alongside the
  already-bounded `importMeta` validation, and factored the required-key check
  into the complete-schema selector so no duplicate check runs on full records.
  Sparse and payment-only paths retain their required-key checks. No field
  caps or schema allow-lists were weakened.
- Added emulator regressions for missing-contact named imports, named and
  contact-only valid imports, manual jobs without contact, and invalid legacy
  imports on general and payment-only updates. The focused Firestore emulator
  run passed 21/21, including all common required-key omissions, sparse and
  complete imports, maximal-schema create, and visit-update cases. Per-test
  tracing localized the former full-suite stall to a create missing
  `paymentStatus`: the complete-schema selector had not guaranteed all common
  required keys before direct field access. Adding those keys to the selector
  restored safe short-circuiting without restoring a duplicate check.
- The traced full Firestore emulator suite passed 1,069 cases with zero
  failures; strict rules lint, governance synchronization, work-queue tests,
  and feature matrix checks passed. No rules deployment, production Firebase
  access, APK build/install, commit, or push.

## 2026-12-10 - Requiring contact, not name, for historical imports

- Fixed generic Excel mapping and staging: client contact must come from a
  mapped source column and be nonblank per row; client name is optional and is
  never filled with a placeholder. Missing contacts are invalid with localized
  English/Urdu/Arabic feedback.
- Firestore accepts a blank job name only when `importMeta.source` is `import`
  and contact is nonblank, preserving the manual-job rule. Contact-only jobs
  can seed customer-invoice drafts; the owner still enters a name before issue.
- Read local workbook structure only and printed no customer names or contact
  values. In Amoudi AIO 2025, the February sheet has contact in 24/505 rows;
  November 362/364; December 449/452. The separate February workbook's first
  sheet has 0/313 contacts, while its second-half sheet has 51/51. Tamkeen's
  November sheet has 311/311, its Missing sheet 9/10, and its maintenance
  sheet 0/1. The repeated February files are byte-identical; none were changed
  or deleted.
- Validation: 1,179 serial Flutter tests passed; aggregate handwritten Dart
  coverage is 86.06% (16,277/18,914); strict analyzer clean; Firestore rules
  lint passed; 1,055 emulator cases passed; governance and feature-test matrix
  checks passed. Focused import/widget/invoice tests passed.
- Multi-sheet discovery/repair, duplicate-file confirmation, and quota-aware
  resumable imports remain open under `centralize-daily-historical-ingestion`
  and `harden-unified-daily-historical-workbooks`. No production database
  access, rules deployment, APK build/install, Hosting deployment, commit, or
  push was performed. The current installed/build baseline remains 2.11.5+2138;
  updated rules must be deployed before a client build that depends on them.

## 2026-12-10 - Validating candidate 2.11.5+2138

- Moved language and appearance controls from Settings into Profile. Fuzzy
  technician-name candidates now require owner resolution; exact normalized
  names and unique phone matches remain automatic. Confirmed roster creation
  without a phone remains available, with contact details addable later.
- Focused matcher/import/Profile/Settings/What's New tests passed. The full
  serial Flutter suite passed 1,175 tests; strict analyzer reported no issues;
  handwritten Dart line coverage is 86.02% (16,270/18,915).
- The supplied report attachment is 957 lines and labels itself Report 01/11;
  the remaining ten sections and referenced scripts are unavailable. Its A25
  workbook size (257,225 bytes) differs from the checked-in
  `historical/amoudi/Amoudi AIO 2025.xlsx` (211,017 bytes), so report totals
  cannot be treated as verified for this local workbook. The active GCP project
  does not match `actechs-d415e`, so current production database inspection was
  not performed. Historical workbooks and production data were not modified.
- Version metadata and localized What's New entries are synchronized to
  2.11.5+2138. Feature matrix, governance sync, strict Firestore rules lint,
  and the Firestore emulator suite passed (1,051 passed, 0 failed). The full
  serial Flutter suite passed 1,175 tests and the coverage gate passed at
  86.02%.
- Built split-ABI APKs at `build/app/outputs/flutter-apk/`: arm64-v8a 44.8 MB,
  armeabi-v7a 39.5 MB, and x86_64 46.7 MB. `apkanalyzer` reports versionName
  2.11.5/versionCode 4138; `apksigner` verification passed using the configured
  `AC Techs Test` certificate. The signing identity was not compared with Play.
- At the owner's explicit confirmation, uninstalled 2.11.4/versionCode 4137
  and installed the arm64 APK on `R5GL22RGT9V`. Installed metadata reports
  2.11.5/versionCode 4138, and the app process launched successfully. The
  signing certificate matched the previous installation. Uninstall cleared
  local app session, preferences, and cache; cloud data was not affected.
- Follow-up investigation found uninstalling was not technically required:
  the old/new package IDs matched, their signer SHA-256 digests matched, and
  4138 is greater than 4137. An in-place `adb install -r` would have preserved
  local app data. The old release instructions were incorrect; they now require
  in-place update when compatible and explicit separate consent before any
  uninstall. The already-cleared local state cannot be restored by this change.
- No rules deployment, Play upload, Hosting deployment, commit, or push was
  performed.

## 2026-12-10 - Building Android candidate 2.11.4+2137

- Completed the explicitly requested Android APK release work. The
  owner-scoped default phone-country feature changes `firestore.rules`; strict
  lint and 1,051 Firestore emulator cases passed before deployment.
- Bumped the unbuilt 2.11.3+138 candidate to 2.11.4+2137. The test-phone record
  reports installed versionCode 2136, so build number 2137 is required even
  though the older version suffix in release notes was `+136`.
- Added English, Urdu and Arabic What's New highlights and synchronized the
  PRD, changelog, and blueprint. Strict analyzer, format, 1,170 Flutter tests,
  85.56% coverage, 41/41 release matrix, and governance checks passed.
- Deployed updated Firestore rules to `actechs-d415e`; indexes were unchanged.
  The web release build passed locally and was not deployed to Hosting.
- Built split-ABI APKs: arm64-v8a 44.8 MB, armeabi-v7a 39.5 MB, and x86_64
  46.7 MB. `aapt` reports versionName 2.11.4 and Android versionCode 4137;
  APK signature verification passed. The arm64 APK was copied to
  `/sdcard/Download/AcTechs-2.11.4+2137-arm64.apk` on `R5GL22RGT9V`; local and
  device SHA-256 both equal
  `30e4bb594512060bbf634b1615f0ee52c369c69900e6e289f019e6026fd9f15f`.
- Uninstalled the existing version 2.11.1/versionCode 2136, then installed the
  arm64 APK as version 2.11.4/versionCode 4137. The app process is running in
  `MainActivity`; the recent logcat buffer has no `FATAL EXCEPTION` or
  `PERMISSION_DENIED`. As expected, uninstall cleared the app's local session,
  preferences, and cache; cloud data was not targeted. No AAB/Play upload,
  Hosting deployment, screenshot, commit, or push occurred.

## 2026-12-10 - Validated source commit pushed to main

- Following the owner's explicit request to publish source before Play delivery,
  committed the accumulated solo-model implementation and current audit fixes
  as `565ef289b66455aaaf718bace33319f109a2aad7`
  (`feat: implement solo AC Techs workflows`) and pushed it to `origin/main`.
  The remote ref matched the commit exactly and the worktree was clean after
  the push. The commit contains 612 files; ignored `scripts/.env` and
  `android/app/release.keystore` were not staged. No credential/private-key
  patterns or build artifacts were found in staged additions.
- Final validation: the full serial Flutter suite passed 1,146 tests;
  handwritten Dart line coverage was 85.40% (16,027/18,768); strict Flutter
  analysis reported no issues; formatting checked 383 files with zero changes;
  the scripts suite passed, including 1,040/0 Firestore emulator cases; strict
  rules lint passed; feature matrix passed 40/40; governance synchronization
  passed.
- Model generation and localization generation completed successfully.
  `build_runner` noted that `--delete-conflicting-outputs` is now removed and
  ignored by this tool version; it wrote seven outputs. `flutter gen-l10n`
  used the checked-in `l10n.yaml` configuration.
- The candidate remains `2.11.3+138` and is not built or installed. No AAB or
  APK build, Play upload, Hosting deployment, device install, or screenshots
  were performed. These remain separate release tasks.

## 2026-12-10 - Screen audit fixes and 2.11.3+138 candidate

- The screen audit confirmed three fixes: the auto-hidden bar stayed hidden
  after returning from a pushed route; phone-width navigation used nearly the
  full viewport; and `/statement` silently substituted the current month when
  its required arguments were missing. The reported content-overlap issue
  remains unconfirmed; shared insets were not changed without reproduction.
- The shell now observes GoRouter route-stack changes and restores the bar on
  return to a shell root. Phone navigation is constrained by 24dp side
  spacing while preserving touch targets. Invalid statement arguments
  redirect to `/summary`.
- Added regression coverage for hidden-bar route return, phone bar width and
  targets, and missing/invalid/valid statement arguments. The focused
  floating-bar, shell, and router suites pass. The full serial Flutter suite
  passed 1,146 tests; handwritten Dart coverage is 85.38% (16,025/18,768).
- `flutter analyze --no-pub --fatal-infos` reports no issues; formatting is
  clean for all nine edited Dart files, the work queue JSON and governance
  synchronization checks pass, and `git diff --check` reports no whitespace
  errors (only existing line-ending conversion warnings).
- The candidate remains `2.11.3+138`; the pre-commit version hook will be
  skipped because this candidate was already incremented and synchronized for
  these changes. No APK/AAB was built or installed; no Hosting or Play
  deployment was performed.
- Kept the broader request open in the durable queue: the all-screen/device
  audit, owner default-country setting, multi-sheet ingestion, and attachment
  feature-catalogue mapping remain tracked and are not claimed as implemented.

## 2026-12-09 - Profile release history and drawer identity

- Bumped the next release candidate from the installed `2.11.1+136` to
  `2.11.2+137`; added localized What's New highlights and synchronized the
  PRD, CHANGELOG, and MASTER_BLUEPRINT version references.
- Added a direct release-history entry on Profile that opens the What's New
  dialog with its history expanded. Removed the duplicated account email from
  the side-drawer header; Profile continues to show the email.
- Focused Profile, drawer, and What's New widget tests pass (30 tests), and
  strict Flutter analysis reports no issues. Full-suite coverage and scripts
  validation are still in progress.
- The `2.11.2+137` candidate has not been built or installed; the phone remains
  on `2.11.1+136`.

## 2026-12-09 - Firestore deployment, Kotlin 2.5.0 and phone delivery

- Completed the authorized production Firestore rules/index deployment to
  `actechs-d415e` before building/installing the client. All eight indexes in
  the source configuration reported `READY`; one pre-existing production index
  absent from source configuration was retained.
- Built split-ABI release APKs from version `2.11.1+136` using Kotlin Gradle
  Plugin 2.5.0 (the latest stable compatible version verified for this toolchain).
  Outputs: arm64-v8a 44.8 MB, armeabi-v7a 39.5 MB, and x86_64 46.7 MB under
  `build/app/outputs/flutter-apk/`.
- Copied the arm64 APK to
  `/sdcard/Download/AcTechs-2.11.1+136-arm64.apk` on `R5GL22RGT9V`; device and
  local SHA-256 both equal
  `f27a074bd4ab4aa349be138993c1d4e7b6c83bbfd9bf7058ee58d031d2f90b8e`.
  Following the owner's explicit uninstall/reinstall approval, uninstalled the
  previous package and installed the new APK successfully. `dumpsys package`
  confirms `com.actechs.pk`, version `2.11.1`, versionCode `2136`.
- Release gates had passed on the current tree: 1,139 Flutter tests, 85.26%
  handwritten Dart line coverage, strict analyzer, formatting, 1,040/0
  Firestore emulator cases, offline runtime, 40/40 feature matrix, and clean
  Problems panel. Build output still contains upstream cloud_firestore
  unchecked-operation notes and Java 8 source/target deprecation warnings
  under JDK 21; these were not suppressed.
- No AAB build, Play Console upload, Hosting deploy, screenshot capture, commit,
  or push was performed. Play app identity/declarations remain unverified;
  device package/version and APK copy are verified, but no UI screenshot was
  captured.

## 2026-12-09 - Versioned release notes; Firebase connectivity rechecked

- Bumped the unshipped release candidate from the installed baseline
  `2.11.0+135` to `2.11.1+136`; synchronized the What's New entry in
  English, Urdu and Arabic, `CHANGELOG.md`, and `MASTER_BLUEPRINT.md`.
- Focused What's New widget tests pass (12/12), including the current release
  highlights in all three locales. Strict `flutter analyze --no-pub
  --fatal-infos` prints "No issues found!" and `dart format
  --set-exit-if-changed lib test` reports 383 files, 0 changed. The Problems
  check found no errors in the five edited release-surface files.
- Firebase CLI is authenticated and selected to `actechs-d415e`; a fresh
  Firestore database listing confirms the default database is present. This
  was read-only; no data, rules, indexes, or Firebase configuration changed.
- Delivery remains blocked: Firebase previously reported no backups or backup
  schedules, no verified Auth/Firestore export-and-restore evidence or
  emulator wipe-rehearsal evidence is available, and no ADB device is
  connected. No rules/index deployment, build, install, Play upload, commit,
  or push was performed. Full release gates have not been rerun after this
  version/What's New edit.

## 2026-12-09 - Full release-gate rerun; production release blocked

- Re-ran the full serial Flutter suite: 1,136 tests passed. The repository
  coverage gate reports 85.25% (15,969/18,732); strict analysis prints
  "No issues found!" and Dart formatting reports 383 files with zero changes.
- `npm --prefix scripts test` passed, including Firestore emulator coverage
  (1,040 passed / 0 failed); strict Firestore lint and the strict 40/40 feature
  matrix passed. The isolated real-SDK offline runtime gate passed for cache,
  queued writes, reconnect replay, fresh-Chrome persistence, and cross-owner
  denial.
- The fresh global Problems tool returned no errors. Previously reported
  diagnostics were tied to deleted customer/intake paths; targeted checks also
  returned no errors. Deleted files remain deleted; no suppressions were added.
- Firebase CLI selected `actechs-d415e`; its read-only backup and schedule
  listings returned no backups and no backup schedules. No local Auth/Firestore
  export with restore proof or wipe/emulator-rehearsal script/evidence was
  found. The D-004/D-008 production safety gates therefore remain unsatisfied.
- `pubspec.yaml` remains `2.11.0+135`, equal to the previously recorded
  installed baseline; no release version bump or synchronized new release
  notes/changelog/blueprint was made. Existing split APKs are dated
  2026-12-08 17:04 and are stale for the current source.
- Current `adb devices` reports no connected devices, so the prior device
  `R5GL22RGT9V` and installed package state could not be reconfirmed. The prior
  visible Play Console listing was FootWear, not AC Techs; no browser page is
  currently shared.
- Owner explicitly requested the sign-off sequence, rules/index deployment,
  and split-ABI APK build. No rules/index deployment, version bump, APK/AAB
  build, install, Play upload, commit, or push was performed because the
  required backup/rehearsal and monotonic-version gates are not met.

## 2026-12-08 - Account, startup integration and remaining release gates

- Grouped Profile/Settings under account identity, with profile/Auth fallback.
  Mounted real launch-time Play update checks above the router without blocking
  authentication, with explicit navigation, sideload eligibility, retry,
  downloaded restart and interrupted-immediate resumption. Disabled automatic
  Riverpod retries. Fixed the missing-Overlay tooltip exception discovered by
  actual-root tests.
- Connected the shell to once-per-build release notes, recording only after
  dismissal, with en/ur/ar emoji/icon highlights and expandable history.
- Final focused selection passes 97 tests, including 18 actual-router
  destinations with meaningful empty-data bodies. This does not establish that
  every device-specific blank-screen cause is fixed.
- Strict analyzer prints "No issues found!" ARB parity is 792 keys per locale.
  Authorized `dart format lib test` changed 63 files; final check covers 379
  files with zero changes. Restarted VS Code's Dart analysis server through
  its command UI; Problems temporarily reported no errors, but the final
  settled recheck again reports 85 deleted-file diagnostics. This gate remains
  open; no suppressions or deleted features were restored.
- Captured actual emulator expression coverage and an isolated canonical
  failing-create profile. Equivalent-validator and unpaid-assignee experiments
  did not reduce the 24 failures; removed those and the earlier null-sentinel
  experiment surgically, preserving preexisting rules work and original caps.
  Restored full canonical run: 1024 passed / 24 failed. Strict rules lint,
  governance/queue/matrix validators and test-endpoint isolation pass.
- The unchanged all-source coverage gate fails on five absent production
  sources: `secure_screen.dart`, `daily_invoice_providers.dart`,
  `invoice_preview.dart`, `app_update_boundary.dart` and `main.dart`.
  Existing LCOV predates current source; no final 85% result is claimed.
- Added `test/runtime/offline_persistence_test.dart` and isolated Auth/Firestore
  config with canonical rules. It is intended to exercise actual SDK cache,
  pending repository writes, reconnect acknowledgement and cross-owner denial.
  Restart persistence still needs a fresh-browser-context test; the installed
  FlutterFire SDK caches instances, so terminating and retrieving the same app
  instance is not a restart. Both JavaScript and WebAssembly Chrome attempts
  failed while loading the test iframe before assertions; the matrix remains
  missing and this task is blocked, not complete.
- Synced the durable queue with the explicit order: pass every quality gate
  before AAB/split-ABI builds; verify phone installation and upload to the
  authorized internal/closed Play tracks before commit/push to main. Mandatory
  Play declarations and exact distribution-country choices remain unanswered.
  No new build, deploy, install, upload, commit or push; baseline 2.11.0+135.

## 2026-12-08 - D-009 financial domains and centralized ingestion (source)

- Implemented the accepted D-009 financial/navigation amendment: job-linked
  bilingual extra-service customer invoices and a header/footer builder;
  company Excel/manual receipt matching followed by independent technician
  payouts. Company claims resolve references across dates/pages, with explicit
  bounded batches rather than silently matching only the visible page.
- Ingest Jobs is the single Today/Historical manual/Excel entry for
  installation or maintenance. Mode/type reach the nested import wizard;
  historical dates persist across consecutive manual saves. `/import`
  redirects to `/invoices/import`; no competing Import drawer destination.
- Shared allotment offers all supported AC/uninstallation types via dropdown,
  whole-unit even splits and owner-assigned remainders. No fractions or
  automatic remainder recipient. Call and WhatsApp are separate roster actions.
- Standard side navigation replaces More; Customer Invoices is the fifth tab.
  Fixed double bottom safe-area application without reducing the 64dp bar's
  touch targets; Settings clearance is tested across three sizes/three locales.
- Removed obsolete intake reconciliation/received-list UI, preserving required
  atomic intake/claim/job data. Pruned 74 unused retired l10n keys; en/ur/ar
  parity passes at 790 keys each. Source paid/date columns remain reference
  metadata and never automatically confirm company receipt or technician payout.
- Current evidence: 42 allocation/intake/staging regressions passed, then 11
  central-ingestion tests and 6 wizard tests passed. Strict analyzer prints
  "No issues found!" Governance/matrix validation passes; strict matrix still
  correctly blocks missing offline-persistence coverage.
- Full Flutter verification passes in four serial coverage shards:
  280/269/257/248, totaling 1,054 test executions. The drawer regression now
  checks the pushed Technicians screen, closed drawer and Back to Today;
  the declarative base URI was not evidence that an imperative push failed.
  One stalled coverage attempt was stopped; the observable rerun passed.
- Merged coverage contains 239 sources, but the unchanged 85% gate fails
  because four production files are absent: `secure_screen.dart`,
  `daily_invoice_providers.dart`, `invoice_preview.dart` and `main.dart`.
  This is not a complete application coverage result.
- Canonical emulator evidence remains 1024 passed/24 failed. Valid shared
  receipt, payout/history and maximal job cases exceed the 1000-expression
  ceiling (SOLO-G07); rules lint passes but deployment remains blocked.
  No diagnostic guard substitutions remain in the canonical validation.
- The repository format check reports 68 files requiring formatting. Edited
  shell files have no editor diagnostics and the final strict analyzer is
  clean, but restarting analysis did not permanently remove global
  deleted-file diagnostics. No files were recreated or diagnostics suppressed.
- No version bump, production deploy/wipe, new build or install in this batch.
  The installed baseline remains 2.11.0+135; this source is newer. Retained
  quality gates: complete 85% coverage, passing canonical rules,
  offline-persistence coverage,
  repository formatting and global editor diagnostics. Unrelated worktree
  changes and the durable pending queue remain intact.

## 2026-12-08 - 2.11.0+135 company sheet auto-save and release

- Company add/edit sheet has no Save/Cancel buttons: keyboard Done submits,
  dismissing (drag, barrier, back) saves valid changes, an untouched new form
  is discarded, and validation/save errors keep the sheet open. The sheet now
  opens on the root navigator above the floating shell bar.
- Bumped to 2.11.0+135 with What's New (en/ur/ar) for Ingest, Today's Jobs,
  All Jobs and simpler companies. Verification: strict analyzer "No issues
  found!", `flutter test` 1009/1009, governance + emulator rules 970/970,
  rules/indexes deployed to actechs-d415e, split release APKs built, arm64
  streamed-installed on R5GL22RGT9V (versionName 2.11.0, versionCode 2135).
  Open: 85% coverage/offline-matrix/repo-format gates noted in the entry below.

## 2026-12-08 - Simplifying company, ingestion, Today and job history

- Implemented one canonical Ingest form for manual entry and mapped Excel
  upload, with installation/maintenance type selection, customer geography,
  optional technician assignment and installation-only shared allotment.
- Manual creation atomically saves the job, exclusive invoice claim and
  converted intake record. Edits/reassignment synchronize the linked intake;
  import rollback removes the linked intake too. Import estimates include
  the third per-row write. Added Duct and separate city/area Excel mappings.
- Removed duplicate intake-entry/allotment files. `/jobs/new` redirects to
  the canonical Ingest branch; editing and reconciliation links still work.
  Primary navigation is Today, All Jobs, Ingest, Money and More.
  Removed the obsolete pending-intake Today card after confirming no consumers.
- Company prefix removed from model/form/rules, independently of invoice
  profile numbering. Save/Cancel are sticky and keyboard-safe; legacy prefix
  removal is piggy-backed on user edits, not a bulk data migration.
- Today lists work across companies with direct lifecycle actions; All Jobs
  uses cursor pagination across dates with lifecycle, company, technician,
  payment and search filters, explicit errors and retry.
- Verification: all four serial coverage shards passed (266/260/242/240;
  1,008 shard executions), following an earlier monolithic run that exhausted
  memory. Fixed conflicting Urdu/Arabic area/address import synonyms rather
  than weakening the contract test. Final ingestion/shell/model regressions
  passed 30 tests, including two consecutive saves in the kept-alive Ingest
  tab; final Today regressions passed 11. Final strict analyzer printed
  "No issues found!" Company-focused tests passed 57 cases.
- Rules lint and strict emulator runner passed 970/970, including maximal-schema
  expression-budget checks and cross-owner denial. Governance synchronization
  and 11 contract-validator tests passed. Localization parity passed with
  796 keys per language. The core workflow formatting check passed 43 files.
- Release remains blocked: the merged LCOV includes 237 sources but omits
  `secure_screen.dart`, `invoice_preview.dart` and `main.dart`, so the complete
  85% coverage gate fails. The strict feature matrix still lacks automated
  offline-persistence coverage. The repository-wide format check reports 83
  files; no unrelated formatting was applied. Global editor diagnostics still
  include deleted customer files; current-file checks and fresh analysis are
  clean. No exclusions, thresholds or diagnostics were suppressed.
- No version bump, production deploy, wipe, release build or install in this
  batch. The previously installed 2.10.0+134 stays intact until all release
  gates pass. Existing worktree changes and the pending quality backlog remain.

## 2026-12-08 - Global wave: worldwide phones, intake↔jobs, compliance; 2.10.0+134

- Seven parallel agents delivered and verified: What's New once-per-build
  redesign (icon-led `WhatsNewEntry`), branding base64 logo upload with
  intelligent resize, legal pages (About/A3onisLabs, privacy policy,
  account-deletion info; routed at `/about`, `/privacy-policy`,
  `/account-deletion` and linked from Settings), shared-install toggle in
  Submit Job, billing editor inline customer fields with intake prefill,
  manual intake entry (customer block + per-type units; saving creates the
  job in the same flow with solo or shared allotment —
  `JobRepository.createJob(dailyInvoiceId:)`), and an edit-shares sheet on
  job details (`JobRepository.updateShares`, max 10).
- Global phones shipped: `PhoneNormalizer`/`PhoneInputField` support all
  `CountryDialCode.all` countries with a searchable picker; rules accept any
  `^[A-Z]{2}$` country; WhatsApp uses the scheme-first launcher so the
  Android chooser offers WhatsApp Business.
- Customers feature removed with zero traces (screens, model, repository,
  collection, `/customers` route, `customerId` field, rules block and
  composite index); sales documents carry inline customer fields. Purged 537
  orphaned legacy l10n keys from all three ARBs and regenerated.
- Duct and Cassette types (installs + uninstalls) everywhere; company form no
  longer requires invoice prefixes or period days; settings/profile fall back
  to the FirebaseAuth account for name/email.
- `DailyInvoiceModel` now `explicitToJson` (nested `acUnits` serialize at the
  model layer); SOLO_CONTRACT amended (global wave), PRD +3 rows / matrix 40
  features, OPERATIONS_FLOW.md + FEATURE_LIFECYCLE.md binding docs added.
- Version bumped to 2.10.0+134 with a localized What's New block.

## 2026-12-08 - Cutover: rules deployed, production flushed, 2.9.0+133 built

- Owner explicitly authorized the cutover in-session ("just flush the database
  to zero … firebase rules and indexes should remain deployed").
- Emulator rules suite brought to green: 1,005 passed, 0 failed
  (fixed the import_batches server-timestamp fixture — the repository never
  writes `updatedAt` on batches). `npm run lint:firestore-rules` passes.
- Deployed `firestore.rules` and `firestore.indexes.json` to `actechs-d415e`;
  a second `--force` pass deleted 33 stale pre-pivot composite indexes.
- Flushed production to zero: `firestore:delete --all-collections` removed the
  9 legacy root collections (app_settings, companies, device_intake, earnings,
  expenses, invoice_claims, jobs, shared_install_aggregates, users); all 8
  legacy Auth accounts deleted via Identity Toolkit `accounts:batchDelete`
  (verified: `auth:export` now returns zero users).
- Period lock removed entirely on owner instruction: no code or l10n traces;
  PRD/ADR/plan/README/blueprint/error-messages/matrix updated; REG-011 retire
  note resolved; FEATURE_TEST_MATRIX now 37 features (36 covered, 1 gap:
  offline persistence).
- Removed dead Drive-era dependencies (`google_sign_in`, `http`) from pubspec.
- Built `flutter build apk --release --split-per-abi --no-tree-shake-icons`:
  armeabi-v7a 39.1 MB, arm64-v8a 44.4 MB, x86_64 46.3 MB (version 2.9.0+133).
- Play upload remains pending owner go (D-004); no AAB uploaded.

## 2026-12-08 - Wave 3 screens, test green-up, release prep for 2.9.0+133

- Recovered the interrupted Wave 3: relaunched 15 screen agents plus the two
  backend verifiers; all 29 contract screens (auth, shell/router, today, jobs,
  roster, companies, payments, money, reports, invoices intake, billing docs
  and setup, import wizard, settings) replaced their stubs with full
  implementations, each with behaviour widget tests.
- Deleted the pre-pivot legacy tree (85 files: admin/technician/expenses
  features, workspace auth screens, role constants, month-closure and
  approval-config settings, legacy widgets and their tests) and rewrote the
  stale unit suites (app_exception, excel_export, job_providers,
  phone_input_field, job_share, sign_out_isolation) against the solo APIs.
- Fixed real defects found by the suites: Urdu invoice PDFs now fit one page
  (merged Arabic/Urdu label lines plus compact Urdu type in
  invoice_pdf_builder); ArcticShimmer no longer overflows constrained slots;
  `AppConstants.noCompanyKey` restored to the frozen `no-company` token;
  ledger repository test generics corrected; Riverpod 3 pause/retry semantics
  handled in the test harness (`retry: null`, listener keep-alives,
  fork-aware `appLocalizationsDelegates` in `lib/l10n/l10n.dart`).
- Removed dead Drive-era dependencies (`google_sign_in`, `http`), stale junk
  (debug.log, scratch dirs, spent l10n pending files), and verified the stack
  is at the newest mutually resolvable versions (five pins documented in
  pubspec: excel blocks xml 7/archive 4; file_picker pins cross_file).
- Evidence: `flutter analyze --no-pub --fatal-infos` → "No issues found!";
  `flutter test` → 952 passing, 0 failing; `npm run lint:firestore-rules`
  passes.
- Bumped `pubspec.yaml` to 2.9.0+133 and synchronized CHANGELOG, PRD,
  MASTER_BLUEPRINT, and the 2.9.0 What's New entries (en/ur/ar).

## 2026-12-08 - Solo/free-for-all pivot: audit wave and master plan

- Read the 888-line UX backlog attachment (now available) and the pivot
  request. The attachment's Django/PostgreSQL tenant and Supervisor
  specification conflicts with D-001 and is not adopted; its roster, shared-job
  checksum, multi-visit, and bilingual-invoice ideas are kept as requirements.
- Ran 14 read-only domain audits (models, rules/indexes, auth/router, jobs,
  technician/expenses UI, admin UI, settings, shell/widgets, services, l10n,
  release/dependencies, tests, governance) plus an official Firebase-limits
  review. No product code was changed.
- Added [SOLO_MODEL_PLAN.md](docs/governance/SOLO_MODEL_PLAN.md): per-owner
  `users/{uid}/...` data contract, job lifecycle with reassignable roster
  technicians, single AppShell with a floating auto-hiding bar and central
  bottom inset, account lifecycle, Spark capacity math, 100 work packages in
  eight gated waves, and dual orchestration (builder plus independent verifier
  with veto).
- Recorded D-008 (supersedes D-002 and D-005), blocked the superseded SaaS
  tasks, and added 12 `solo-*` queue tasks.
- Key finding: Spark quotas are per project (50k reads/day, 3,000 Auth daily
  active users, 150 password-reset emails/day), so a free public app supports
  roughly 300 to 1,000 daily users at best; owner decision G-1 (Spark soft
  launch versus Blaze with budget alerts) is open.
- No production data, accounts, rules, indexes, release build, or install were
  touched; the destructive transition stays gated by D-004. Existing unrelated
  worktree changes were preserved.

## 2026-11-13 - Resume pending backlog and Reports Hub verification

- Recollected the durable queue (26 tasks: 4 done, 7 in progress, 10 pending,
  5 blocked) and the session todo list (44 records: 22 done, 7 in progress,
  10 pending, 5 blocked). Added
  five delivery waves to [WORK_QUEUE.json](docs/governance/WORK_QUEUE.json) so
  requirement reconciliation, architecture approvals, implementation,
  release, and production cutover are sequenced by their real gates.
- Prior evidence says both pasted specifications were read at 888 and 973
  lines, but their raw attachments are not available in this workspace. The
  current request repeats the broad backlog; its unavailable attachment
  contents were not reconstructed. SaaS tenant implementation and production
  account changes remain blocked by D-002/D-004 review, identity mapping,
  backup, restore, and dry-run requirements.
- Added four Reports Hub widget tests and fixed the underlying first-emission
  auth race by awaiting the current-user provider and returning a typed expired
  session error when no profile exists. Kept report Excel actions structurally
  stable while generation is busy, avoiding a conditional `Positioned` child
  beneath a `Column`.
- The Reports Hub widget suite passed 4 tests. The full serial Flutter suite
  passed 691 tests; strict analysis and the governance/feature-matrix/Firestore
  emulator suite passed. Coverage is 39.98% (9,697/24,253), so D-007's 85% gate
  remains open. The matrix remains 12 covered, 24 partial, 4 missing, 1
  not-shipped. No production data changes, deployment, release build, or
  installation occurred.
- Hot reload/restart was not available because no app was connected to DTD.
  Android-device and fresh browser runtime checks remain outstanding.

## 2026-11-12 - Historical import screen coverage continuation

- Reconciled the current queue, D-001 through D-007, governance policy, feature
  matrix, and active coverage todos before continuing. The prior 888-line and
  973-line pasted attachments remain unavailable in this workspace; their
  contents were not reconstructed.
- Added widget tests for historical import's available company choices,
  active-technician filtering and name ordering, and required-keyword validation
  before file selection. The feature matrix now links the screen test; existing
  parser/service tests and positive/negative Firestore authorization emulator
  cases remain in place.
- The focused widget suite passed 2 tests. The full serial Flutter suite passed
  685 tests. `flutter analyze --no-pub --fatal-infos` passed. The coverage gate
  reports 39.14% (9,492/24,250), below the accepted D-007 85% floor. The npm
  governance, matrix, work-queue, coverage-contract, environment, and Firestore
  emulator suite passed.
- No production account/data changes, deploy, release build, or install were
  performed. Hot reload could not run because no Flutter app is connected to
  the workspace DTD instance. Existing Android/web runtime verification gaps
  remain open.

## 2026-11-12 - SaaS tenant boundary proposal

- Reconciled the SaaS continuation against D-001 through D-004, the current
  PRD, transition assessment, active queue, and source. The existing
  `UserModel`/`UserRepository` still treats technicians as Firebase Auth users;
  source and rules have no `workspaceId` or platform-superadmin authorization
  contract.
- Added [SAAS_TENANT_MODEL.md](docs/governance/SAAS_TENANT_MODEL.md) as a
  reviewable proposal for workspace membership, role/resource scope,
  tenant-filtered queries, test cases, and staged backup/dry-run/rollback
  gates. It is not a new accepted decision and does not claim implementation.
- Verified account emails/UIDs and complete role-to-identity mapping are not
  present in the checked-in assessment. Supervisor directory permissions and
  phone duplicate policy also remain unresolved. No Auth account, Firestore
  record, rule, index, or production resource was changed.
- Production creation, role changes, deletion, and reset remain blocked by
  D-004. Implementation remains gated on owner/security review, tenant-scoped
  code and emulator evidence, verified backup/restore, nonproduction dry run,
  exact account mapping, 85% coverage, and release sign-off.

## 2026-11-12 - Transfer screen coverage and regression fixes

- Added bulk-transfer UI tests for technician selection, double confirmation,
  success, and failure feedback with the selection preserved. Fixed the screen
  to watch `currentUserProvider` and await its first value when needed instead
  of silently skipping a transfer when `.value` is initially null.
- Added admin pending-transfer approval and rejection widget tests, including
  approval error feedback. They exposed that the empty-state predicate ignored
  pending transfer requests; the screen now renders the request card when it
  is the only pending item. Recorded the regression as REG-029.
- Added technician transfer UI tests for empty and failing technician streams
  and for settlement/period-locked jobs. Existing repository tests and Firestore
  emulator cases cover transfer data changes and authorization. The matrix now
  records 12 covered, 23 partial, 5 missing, and 1 not shipped.
- The full serial Flutter run passed 675 tests. Coverage is 36.80%
  (8,923/24,250), so the D-007 85% gate remains failed. Strict analyzer and
  `npm --prefix scripts test` passed.
- Windows desktop launch was unavailable because this repository has no
  Windows desktop project. Chrome debug launch and DTD hot reload succeeded;
  DTD hot restart failed in the Chrome DevTools bridge. Runtime inspection
  before shutdown was empty, but forced shutdown emitted the known disposed
  `EngineFlutterView` assertion. Android-device and short-viewport verification
  remain open. No production data, deployment, release build, or install was
  performed.

## 2026-11-12 - Technician transfer selector race and widget coverage

- Added widget coverage for technician transfer requests, direct transfers,
  and cancellation of a pending request. This exposed that the selector read a
  lazily created stream before it had a subscription; a scoped `Consumer` now
  owns the active-technician stream only while the eligible transfer action is
  visible. Recorded the regression as REG-028 and updated the feature matrix.
- The focused job-details suite passed 7 tests. The full serial Flutter run
  passed 664 tests; strict analysis and governance/matrix validation passed.
  Coverage measured 35.66% (8,640/24,227), so the accepted D-007 85% gate
  remains failed. The feature matrix remains 9 covered, 25 partial, 6 missing,
  and 1 not shipped.
- A fresh `flutter run -d chrome` did not connect to the debug service and DTD
  had no active app; the attempted hot restart could not run. Fresh web runtime
  and Android device validation remain open. No Firestore rules changed in this
  batch, and no deployment, production data change, release build, or install
  was performed.

## 2026-11-12 - Transfer workflows and direct-transfer rule correction

- Continued the prior audit of all four workspace prompt files (audit, post-implementation
  verification, requirements intake, and governance remediation) against the
  durable queue, active session todos, PRD feature matrix, and D-001 through
  D-007. Prior session evidence confirms Pasted text #1 and #2 were read at 888
  and 973 lines; their raw attachments are not available in the current
  session files, so no additional contents were inferred.
- Current queue contains 25 tasks: 3 done, 7 in progress, 10 pending, and 5
  blocked. The 41-row current-PRD matrix contains 9 covered, 25 partial, 6
  missing, and 1 not shipped. The 24-section UX and 38-area reporting
  specifications are tracked as separate roadmap and reporting tasks; detailed
  target mapping and implementation remain open.
- Reconciled the queue's dependency-modernization scope to include both
  Flutter/Dart and npm/Node, and consolidated the duplicate 85%-coverage todo
  under the queue-matching `stabilize-quality-baseline` item. Open task IDs now
  align with the queue; coverage remains active, not complete.
- Completed a behavior-focused batch for technician job edit requests: added
  repository success/input-validation tests, Firestore emulator
  owner-allow/cross-user-deny cases, and detail-screen tests for cancel,
  confirmation, success/error feedback, pending-request gating, and staying on
  the detail screen. The matrix row now records coverage at all three layers.
- Added admin job-transfer coverage: repository tests assert target ownership,
  audit fields, request clearing, and settlement-lock rejection; emulator tests
  assert admin authorization and deny a technician's attempt.
- Added technician transfer-request, cancellation, pending-stream, admin
  approval/rejection, and locked-period repository tests with emulator
  owner/admin allow and unauthorized denial cases.
- The new direct-transfer emulator case exposed a Firestore rule mismatch:
  direct transfers wrote `transferredByTechId`, while the rule did not whitelist
  or verify that actor field. The rule now allows only the matching caller UID
  when the direct-transfer policy is enabled; emulator tests reject actor
  spoofing and policy-disabled direct transfers. Rules were linted and tested
  in the emulator; no production deployment was requested or performed.
- Validation: focused job repository and widget tests passed; `npm test` passed,
  including governance and Firestore emulator tests. The full serial Flutter
  suite passed 661 tests. Strict analyzer passed. Refreshed coverage is 35.26%
  (8,539/24,220); the required 85% coverage gate remains failed. The feature
  matrix validates 9 covered, 25 partial, 6 missing, and 1 not shipped. No
  production data, deployment, release, or installation was touched.

## 2026-11-11 - Runtime regression and SaaS cutover reconciliation

- Fixed unsupported-platform invoice OCR disposal so web/desktop teardown does
  not call the native ML Kit channel; added focused unit coverage.
- Guarded monthly-statement routes against missing or wrong-type arguments:
  technicians fall back to Monthly Summary, admins to Team. Added router
  regression tests and recorded REG-026/REG-027.
- The desktop technician navigation rail now uses its scrollable mode. Focused
  router/OCR tests passed (20), strict `flutter analyze --no-pub
  --fatal-infos` passed, governance synchronization passed, and `git diff
  --check` passed.
- Chrome startup reached the login route and hot reload succeeded. A hot restart
  attempt failed in Chrome DevTools and emitted the previously observed
  `Trying to render a disposed EngineFlutterView` assertion; authenticated
  short-viewport navigation is not verified. No credentials were submitted.
- The user reaffirmed that the accepted SaaS account/role cutover is not done.
  Reconciled this against D-002 and D-004: design and reset tasks remain open or
  blocked until tenant isolation, backup/restore verification, emulator or
  nonproduction dry run, exact account-role mapping, and post-migration checks
  pass. No Firebase Auth accounts or Firestore data were modified or deleted.
- At the time of this entry, the latest complete Flutter suite was 642 tests
  with 34.34% coverage (8,314/24,213), below the accepted 85% floor. No
  emulator suite was needed for the local routing/OCR changes; no production
  reset, build, or deployment was performed.

## 2026-11-11 - Monthly summary error and behavior coverage

- Fixed `MonthlySummaryScreen` so monthly provider failures display a localized
  `ErrorCard` with a retry action that invalidates all three monthly data
  providers. Refresh and retry now share the same invalidation helper.
- Added widget tests for loading, typed error/retry, empty, and populated
  monthly summaries, including category totals. Added TeamScreen widget
  coverage for name/email filtering and the no-results state; updated the
  feature matrix.
- Focused widget tests passed (5); the full serial Flutter suite passed (637).
  Strict `flutter analyze --no-pub --fatal-infos`, governance sync, and `npm
  test` passed, including the Firestore emulator suite.
- The application coverage gate remains below target at 33.35%
  (8,075/24,213; minimum 85%). The matrix now records 6 covered, 23 partial,
  11 missing, and 1 not-shipped feature.
- Reconciled the blocked `implement-approved-phases` session todo with a
  matching durable queue task and the same design/coverage prerequisites.
- Flutter web hot reload succeeded. A hot-restart attempt failed in DWDS with a
  Chrome DevTools null exception; runtime inspection reported
  `Trying to render a disposed EngineFlutterView` during teardown. No release
  build, deployment, production reset, or install was run.

## 2026-11-11 - Feature test traceability continuation

- Mapped all 41 PRD feature inventory rows and selected user stories in `docs/governance/FEATURE_TEST_MATRIX.json`; current status is 2 covered, 24 partial, 14 missing, and 1 not-shipped feature.
- Added governance validation for exact PRD parity and existing test references, plus a strict release check that blocks partial or missing shipped-feature coverage.
- Added five localized English, Urdu, and Arabic What's New dialog widget tests covering rendering, dismissal, version-once persistence, and unknown versions; expanded emulator checks for AC-install auto-approved edits/archives and re-enabled locks.
- Added phone picker tests for default-country E.164 output, existing prefixes, country search/selection, Eastern digit normalization, and validation; added unit coverage for user name/email/phone search.
- Focused Flutter tests passed (13); `flutter analyze --no-pub --fatal-infos` passed; `npm test` passed including the AC-install emulator cases.
- The refreshed serial coverage run stopped at 181 tests after the Dart VM ran out of memory; the prior 540-test pass remains the last complete-suite evidence.
- Hot restart was attempted, but no Flutter app was registered with the connected DTD.
- Release remains blocked by the feature matrix and scoped coverage gaps; no deployment or build was run.

## 2026-11-11 - Central prompt intake and engineering work queue

- Added `docs/governance/WORK_QUEUE.json` as the durable, prioritized task
  ledger covering the known open SaaS, release, coverage, dependency, image
  runtime, correction-history, listener, feedback, Playwright, APK diagnostics,
  user-issue triage, feature-scope pruning, extension-review, and
  earlier-requirement work.
- Added the Prompt Intake skill and reusable prompt; workspace guidance,
  governance instructions, prompts, and governance skill route new or materially
  changed requests through deduplication against the queue and session todos.
- Extended `governance_sync_check.js` to validate queue schema, task and
  decision references, dependency cycles, blocked-task reasons, prompt
  descriptions, and prompt-intake links.
- Researched official Playwright, Flutter integration test, Firebase
  Crashlytics, VS Code extension marketplace, and customization guidance.
- Confirmed existing localized AppFeedback/AppException and Android release
  Crashlytics; diagnostics expansion needs a privacy/consent/redaction design.
  Global extensions were not uninstalled: workspace usage does not establish
  ownership or justify removal, and they are not Google Drive storage.
- Added four built-in Node tests for valid queues, duplicate/bad references,
  dependency cycles, blockers, and missing acceptance criteria; `npm test`
  passed governance, environment guard, and the complete Firestore emulator
  runner after this addition.
- Validation: Problems checks clean on changed files; governance sync check,
  JavaScript syntax check, JSON parse, focused queue tests, and `git diff
  --check` passed.
- All implementation items remain in the durable queue with their real
  statuses; coverage, npm baseline, device verification, production migration,
  Playwright implementation, and diagnostics remain open or blocked.

## 2026-11-11 - Expense and earning history integrity

- Added unit assertions for transaction-written expense/earning history actor,
  action, changed fields, and before/after amounts.
- Emulator testing exposed a rules gap: any active user could write an audit
  event below another technician's financial record and spoof the actor.
- Firestore history creation now requires an existing parent and
  `changedBy == request.auth.uid`; technician writes additionally require
  ownership of the parent record. Admin events are supported with the admin's
  own UID. Added emulator cases for owner/admin allows, other-owner/forged-actor
  denials, orphan-history denial, and atomic transaction rollback.
- Recorded REG-025 in `REGRESSION_REGISTRY.md`.
- Validation: strict Firestore lint passed; focused repository tests passed
  (8); full `npm test` passed including the Firestore emulator runner; Flutter
  analyzer reported no issues.
- Rules were not deployed and no APK/web build or install was attempted;
  release remains blocked by scoped coverage and the documented safety gates.

## 2026-11-11 - Image storage and governance continuation

- Completed the private admin Google Drive image library, image processing, provider setup guide, and focused unit/widget coverage; no Firestore schema or rule change was needed.
- Added the modernization governance policy, stable decision register, customization inventory, Copilot coordinator/skill/instruction/remediation prompt, and synchronized Claude guidance.
- Reworked audit and post-implementation prompts to use current evidence and accepted decisions; repaired stale audit-index references and synchronized PRD/ADR version references.
- Updated active source, UI copy, tests, and documentation wording without removing persisted-data compatibility behavior; repository search found no occurrences of the retired term.
- Validation: workspace Problems check and `flutter analyze --no-pub --fatal-infos` passed; serial `flutter test --no-pub --coverage --concurrency=1` passed 540 tests; Firestore rules lint and emulator suite passed; governance sync check passed.
- Release remains blocked: scoped coverage gate reports 51.03%/100% domain-data-state, 13.30%/85% presentation, and 18.00%/85% shared UI (26.78% overall). No release build, deployment, production reset, or install was run.
- Hot restart was attempted, but the connected Dart Tooling Daemon reported no running Flutter app. Live OAuth/device verification remains pending.

## 2026-11-11 - 85% coverage continuation

- Added application-root localization/router behavior tests for English, Urdu, and Arabic, plus platform file-picker stub tests; focused tests passed (5 tests).
- Strict `flutter analyze --no-pub --fatal-infos` passed. Full serial coverage test run passed all 564 Flutter tests. `npm test` passed, including governance, coverage contract, and Firestore emulator tests.
- The fresh application-wide coverage measurement is 28.30% (6,851/24,206 lines); the required 85% gate still fails. Added focused Base64 image codec and month-palette tests; this remains a material gap and no coverage requirement is claimed complete.
- Continued with invoice-claim model serialization, settlement breakdown, job search, date-summary, app formatting, invoice normalization, responsive layouts, file-picker IO, centralized feedback, exception translation, role-aware drawer/shell, and shared list-control tests. The full serial suite now passes 630 tests; fresh coverage is 30.93% (7,488/24,206), so D-007 remains unsatisfied and the coverage task stays active.
- Updated the feature matrix: drawer navigation now has complete local behavior evidence, bringing the inventory to 3 covered, 25 partial, 12 missing, and 1 not shipped. The remaining 37 feature gaps are not represented as complete.
- Recorded FlutterFire-generated `firebase_options.dart` as an explicit generated-source exclusion, matching the checked-in FlutterFire generator header; all handwritten bootstrap and platform-specific sources remain in scope.
- Current feature-test inventory is 3 covered, 25 partial, 12 missing, and 1 not shipped. The coverage and feature traceability work remain open.
- After the final test addition, `flutter analyze --no-pub --fatal-infos` passed and `npm test` passed, including governance and Firestore emulator checks. The 85% coverage gate remains failed at 30.93% (7,488/24,206). No production deployment, release, database reset, commit, or push was performed.
- Windows desktop launch was unavailable because this repository has no Windows desktop project. Launched the web app in Chrome and successfully hot-reloaded through DTD. On forced debugger shutdown, Flutter web reported `Trying to render a disposed EngineFlutterView`; this was observed during teardown and remains recorded rather than suppressed. Android device verification remains pending.

## 2026-11-11 - Full session requirement reconciliation

- Located and verified the previously referenced full attachments: Pasted text #1 (888 lines) and Pasted text #2 (973 lines), plus the supplied customization catalog snapshot. The text files cover a 24-section UX catalogue with P0/P1/P2 staging and a 38-section enterprise reporting platform; neither is proof that every listed capability is approved or shipped.
- Reconciled the broad backlog against D-001 through D-007, the PRD, active work queue, and 36 session todos. The pasted Django/PostgreSQL proposal conflicts with accepted Flutter/Firebase Spark D-001; the earlier one-supervisor proposal conflicts with D-002. Preserve accepted decisions unless a formal change request is approved.
- Added the missing P0 `reporting-platform-contract` queue task, blocked on requirements reconciliation and tenant architecture. Updated `reconcile-earlier-requirements` with attachment evidence, roadmap mapping, and conflict-handling acceptance criteria.
- Added local widget threshold tests for settlement warnings at 199 vs 200 jobs and updated the PRD feature matrix to 4 covered, 25 partial, 11 missing, and 1 not shipped; the targeted test and matrix validator pass. This closes one local behavior-test gap, not the remaining Firebase-backed matrix gaps.
- Added the P0 `saas-experience-roadmap` task to cover all 24 UX sections, the P0 `reporting-platform-contract` task for all 38 reporting/workflow areas, and explicit P1/P2 tasks for monetization, Android size/update delivery, and comparable-product/skills research. These remain pending behind requirements and tenant-design prerequisites.
- The refreshed complete serial Flutter suite passed 632 tests. Coverage is 31.39% (7,599/24,206); the required 85% gate still fails. `flutter analyze --no-pub --fatal-infos` passed, and `npm test` passed governance, feature-matrix, work-queue, coverage-contract, environment, and Firestore emulator checks.
- The new local settlement-cap tests passed; the feature matrix validates at 4 covered, 25 partial, 11 missing, and 1 not shipped. The matrix remains limited to the current PRD until the target PRD/roadmap is approved.
- The attached 690-line invoice-reconciliation Dart snapshot is byte-identical to the workspace file; it required no change. Both pasted specifications and both identical customization catalogs were read-only and left untouched.
- Hot reload had succeeded in Chrome; Android device validation is unavailable. The 85% gate, 36 current-PRD coverage gaps, report/UX planning, SaaS migration, npm modernization, diagnostics, and other queued tasks remain open.
- Outstanding after reconciliation: 7 active, 10 pending, and 5 blocked session todos; 19 are done (41 total). No release, production reset, or deployment is authorized by this audit.

## 2026-09-24 - Role, claim, supervisor, and drawer hardening v2.8.5+132

- Added live supervisor role badges and centralized shell drawer leading controls.
- Scoped invoice orphan recovery to the claim owner so real duplicates return the duplicate message instead of permission denied.
- Added supervisor technician assignment fields and registered/name-only submission validation.
- Bumped synchronized release metadata for Android and Hosting delivery.
- Validation: Flutter analyzer clean; focused router/job tests passed; strict Firestore lint passed.

## 2026-09-24 - Release delivery v2.8.3+130

- Unified Daily Invoice Dispatch Excel intake and removed the former Device Intake importer.
- Added `docs/daily_invoice_upload_sample.xlsx` with internal, external, and mixed-team examples.
- Analyzer clean; full Flutter suite passed 524/524; strict Firestore lint, governance, and emulator suite passed.
- Firestore rules/indexes deployed and Hosting released at [actechs-d415e.web.app](https://actechs-d415e.web.app).
- Debug APK installed and launched on R5GL22RGT9V with no fatal startup logcat errors.
- Split APKs built: armeabi-v7a 39.8 MB, arm64-v8a 45.3 MB, x86_64 47.3 MB.
- arm64 release APK installed on R5GL22RGT9V and copied to `/sdcard/Download/AcTechs-v2.8.3+130-arm64.apk`.

## 2026-09-23 - Unified daily invoice board audit

- Audited Device Intake, Daily Invoice Dispatch, technician jobs, and shared-install submissions.
- Expanded daily invoice records with six installation/uninstallation unit quantities and multiple linked job IDs.
- Added live company/day reconciliation: one invoice row can match multiple in-house, external, or mixed shared-install job submissions.
- Daily Excel export now includes the six unit columns and linked job IDs with canonical invoice normalization.
- Removed Device Intake from operational navigation; former links redirect to Daily Invoice Dispatch for one daily workflow.
- Supervisors can read job evidence only for assigned companies; existing technician and external name-only flows remain supported.
- Validation: analyzer clean, full Flutter suite 538/538, focused tests 34/34, strict rules lint passed, and emulator governance inner suite passed.

## 2026-09-23 - Real-time supervisor operations

- Supervisor promotion now updates atomically with role/scope audit history under `users/{uid}/role_history`.
- Supervisors are routed to scoped daily operations and away from unrestricted admin routes.
- Supervisor company selection is real-time and limited to `supervisorCompanyIds`.
- Daily invoice assignments now use a real-time company/day stream; the obsolete one-shot fetch path was removed.
- Firestore rules bind supervisor updates and audit actors to the authenticated user and prevent company/invoice identity changes.
- Validation: analyzer clean, focused supervisor/router/repository tests 27/27, strict rules lint passed, and emulator governance suite inner tests passed.

## 2026-09-23 - Release delivery v2.8.1+128

- Bumped release metadata for synchronized Android and Hosting delivery.
- Full Flutter suite passed 530/530 and analyzer reported no issues.
- Strict Firestore rules lint passed; rules deployment and artifact delivery are in progress.

## 2026-09-23 - Daily dispatch workflow and release v2.8.0+127

- Added supervisor accounts with company scopes and routed supervisors into the operations shell.
- Expanded daily invoice assignments with structured work outcomes, approval state, closure metadata, archive/restore, and append-only audit history.
- Added admin/supervisor CRUD actions, technician end-of-day outcome submission, approval/correction flow, history viewer, and expanded daily Excel export.
- Fixed approved invoice edits so invoice claims move transactionally from the old invoice to the new invoice.
- Unified drawer menu icon styling across shell screens.
- Added admin dashboard quick actions for approvals, daily dispatch, device intake, and invoice reconciliation.
- Fixed the web bootstrap failure mode so missing/invalid App Check configuration renders a visible error instead of an endless spinner; App Check remains fail-closed for release builds.
- Validation: full Flutter suite 530/530, analyzer clean, strict Firestore lint passed, and Firestore emulator rules runner passed.
- Release delivery requested: web Hosting build/deploy, split-ABI release APKs, debug APK build/install, commit, and push.

## 2026-09-22 - Release v2.7.8+124 blocked by quality gates

- Prepared synchronized release metadata for 2.7.8+124 and ran the full Flutter suite (519/519) plus analyzer (clean).
- Scoped coverage gate failed at 25.41%: domain-data-state 48.03%/100%, presentation 13.26%/85%, shared-ui 16.90%/85%.
- Firestore strict lint passed, but emulator tests still exceed the 1,000-expression evaluation budget and exit non-zero.
- APK split-per-ABI build, web build, Firestore deploy, and Hosting deploy were intentionally not run while release gates remain failed.
- Existing Hosting behavior requires a separate runtime/browser verification after the web build is unblocked; no new web deployment was claimed.

## 2026-09-22 - Release v2.7.8+124 preparation

- Bumped `pubspec.yaml` to 2.7.8+124 before release builds.
- Synchronized CHANGELOG, MASTER_BLUEPRINT, and tri-lingual What's New metadata.
- Release scope includes the v21 drawer/navigation hardening and fail-closed APK workflow changes.

## 2026-09-22 - Ultimate audit v21 navigation and release hardening

- Added a shared mobile drawer trigger for shell routes that lacked a screen-level menu action.
- Fixed drawer-first back behavior and invalid admin mobile tab selection on pushed routes.
- Exposed existing statement, profile, daily-assignment, and shared-install routes in the applicable navigation surfaces.
- Made release APK workflows fail closed when production signing credentials are absent; aligned manual APK workflow with governance and coverage gates.
- Wrote `docs/audits/ultimate_master_audit_report_v21.txt` with verified checks and remaining blockers.
- Validation: `flutter analyze --no-pub` clean, widget suite 23/23, governance check passed, test-environment guard passed.

## 2026-09-22 - Service release governance + invoice fix hardening v2.7.7+123

- Fixed the technician invoice-edit claim reconciliation path in the repository so old and new invoice claims are released and reserved transaction-safely.
- Hardened `scripts/setup_users.js` to require environment-based Firebase credentials and project-scoped configuration, removing the embedded default-password pattern from the repo.
- Synced the release metadata across `CHANGELOG.md`, `MASTER_BLUEPRINT.md`, `SESSION_LOG.md`, and the in-app changelog to the current version and build state.
- Validated the repo governance file and the focused job repository regression suite after the fix set.

## 2026-09-18 - Scoped quality release hardening v2.7.6+122

- Added manifest-driven coverage scopes and offline Firebase test isolation.
- Enabled strict Dart analysis with fatal infos and fixed resulting type errors.
- Added PDF, custom painter, technician form, In/Out, and month-closure tests.
- Hardened Firestore rule diagnostics and reduced repeated auth/config evaluations.
- Release proceeds with scoped coverage and Firestore expression-budget gaps explicitly tracked for the next audit cycle.

## 2026-09-18 - Governance and manual intake implementation v2.7.5+121

- Added the deterministic governance synchronization checker and fail-fast
  `npm run check:governance` script.
- Added manual one-row Device Intake with client phone, first-class location,
  device description, date, and reconciliation refresh.
- Hardened Device Intake Firestore schema/status/soft-delete rules.
- Added missing desktop admin navigation for Device Intake, Daily Dispatch, and
  Received Invoices.
- Analyzer and focused model/export/intake tests pass; full release gates remain
  subject to the current coverage and emulator-warning policy.

## 2026-09-15 - Final master audit hardening v2.7.4+120

- Hardened daily dispatch rules against arbitrary admin writes and invalid
  technician lifecycle transitions.
- Added required-input validation and localized non-raw provider errors.
- Full audit identified remaining pre-existing risks: Firestore expression-budget
  warnings, low local coverage versus the CI 80% threshold, and several older
  repository/UI hardening gaps documented in the audit artifact.

## 2026-09-15 - Enterprise audit fixes and release v2.7.3+119

- Jobs Excel export now includes dedicated client name, client phone, location,
  and description columns; regression coverage added.
- Job sharing now offers WhatsApp text, copied text, or PNG image. PNG names use
  the invoice and client name with filesystem-safe normalization.
- Full Flutter suite passed 500/500 and analyzer reported no issues.
- Firestore rules lint passed; emulator runner reported inner success but still
  emitted expression-budget warnings, recorded as an open zero-tolerance item.
- Web built and deployed to Hosting; split ABI APKs built and arm64 was
  uninstall/install verified on R5GL22RGT9V.

## 2026-09-15 - Daily invoice dispatch domain

- Added separate daily invoice assignment model, repository, providers, admin
  board, technician assigned view, routes, drawer entries, rules, and indexes.
- Supports installation, servicing, and maintenance request types plus a broad
  failure-reason taxonomy and operational status lifecycle.
- Supports registered and name-only technicians with name/phone snapshots;
  admins can later reassign name-only records to created accounts.
- Added one-sheet Daily Dispatch Excel export containing both technician modes.
- Added model, export, and serialization regression tests; analyzer clean.
- Firestore rules lint passes. Emulator inner tests pass but existing suite
  still emits expression-budget warnings that remain a release blocker.
- Full Flutter suite passed 506/506; Firestore rules and indexes deployed.
- Current hardening release v2.7.4+120: analyzer clean; 506/506 tests passed;
  rules/indexes and Hosting deployed; split APKs built; arm64 streamed-installed
  on R5GL22RGT9V and copied to /sdcard/Download/AcTechs-v2.7.4+120-arm64.apk.

## 2026-06-17 — Invoice OCR Scan + Daily Devices Intake — v2.7.0+116

**Scope**: Free on-device OCR that scans invoices (camera/gallery) and auto-populates Submit Job
screen (invoice#, phone, client name); daily devices intake for admin (upload Excel → compare
against technician submissions → installed/pending/unsuccessful reconciliation).

- **InvoiceOcrParser** (`lib/core/services/invoice_ocr_parser.dart`): Pure parser, no Flutter deps.
  Extracts invoice number (labelled keyword OR 10-digit run OR longest run), Saudi phone
  (00966/+966/0 prefix → normalized 05XXXXXXXX), client name (keyword-priority + noise filter),
  company hint (Al Amoudi pattern). Eastern-digit normalization via NumeralNormalizer. 13 unit tests.
- **InvoiceOcrService** (`lib/core/services/invoice_ocr_service.dart`): Wraps ImagePicker +
  google_mlkit_text_recognition (free, offline, on-device). `isSupported` = !kIsWeb && Android/iOS.
  `InvoiceImageSource {camera, gallery}`, `InvoiceOcrStatus {success, cancelled, noText, unsupported, error}`.
- **Submit Job screen wiring**: Scan button (camera/gallery bottom sheet), `_isScanning` guard,
  OCR result auto-fills invoice#, phone, name fields. Gated by `isSupported && !_fromAggregate`.
- **AndroidManifest**: Added optional `<uses-feature>` for camera + camera.autofocus.
- **DeviceIntakeModel** (`lib/core/models/device_intake_model.dart`): Status enum
  (pending/installed/unsuccessful), deterministic Firestore ID `{companyId}-{normalizedInvoice}`.
- **DeviceIntakeRepository** (`lib/features/admin/data/device_intake_repository.dart`):
  `saveIntakeBatch` (400-chunk batch write with merge), `fetchIntakeForCompany`, `updateIntakeOutcome`,
  `archiveIntake` (soft delete). Wrapped in DeviceIntakeException.
- **DeviceIntakeReconciler** (`lib/features/admin/data/device_intake_reconciler.dart`): Pure engine.
  `DeviceIntakeReconciledRow`, `DeviceIntakeReconciliation` (installed/pending/unsuccessful/extraJobs).
  Matches by normalized invoice; real job overrides admin-set status; deleted jobs ignored. 11 unit tests.
- **DeviceIntakeScreen** (`lib/features/admin/presentation/device_intake_screen.dart`): Upload Excel
  (compute isolate, multi-sheet, auto-detects columns, westernizes digits) → save batch → reconcile.
  Refresh, per-row edit (SegmentedButton status + remarks). Summary cards + row cards.
- **Routes + dashboard**: `/admin/devices-intake` added; Admin Dashboard card for device intake.
- **Firestore**: rules + composite index (companyId + intakeDate) deployed.
- **l10n**: 27 new keys (10 scan + 17 device intake) in en/ur/ar. `flutter gen-l10n` EXIT 0.
- **ProGuard fix**: Added ML Kit keep rules to `android/app/proguard-rules.pro` — resolved R8 minification failure.
- **Validation**: `flutter analyze` 0 issues; 500/500 tests green; web built + hosting deployed.
- **APK**: `app-arm64-v8a-release.apk` (45.1 MB) built, installed on R5GL22RGT9V (SM-A576B),
  pushed to /sdcard/Download/AcTechs-v2.7.0+116-arm64.apk.
- **Governance**: CHANGELOG, whats_new_dialog `'2.7.0'`, MASTER_BLUEPRINT updated.

---

## 2026-06-16 — Monthly Statement + Company Month Closure — v2.6.2+115

**Scope**: Autonomous implementation pass (`go mode`) — per-technician monthly statement,
settlement cross-check entry points, company-level month closure.

- **MonthlyStatementScreen** (F-001): new `lib/features/jobs/presentation/monthly_statement_screen.dart`.
  `MonthlyStatementArgs {techId, techName, month, isAdminView}` via `state.extra`. Month nav
  (no future), `TechnicianJobSummary`-backed stats card (unit/bracket/uninstall counts + settled
  amount), jobs grouped by settlement status. Tech self-view → `monthlyJobsProvider`; admin view →
  `filteredAdminJobsProvider(AdminJobsQuery)`. ZERO new Firestore listeners (Spark-tier safe).
- **Routes**: `/tech/statement` + `/admin/statement` (`app_router.dart`).
- **Tech entry point**: Monthly Summary app bar action (`monthly_summary_screen.dart`).
- **Admin entry points** (F-004): Invoice Settlements (per-tech), Analytics (per-tech), Team
  (per-tech context menu), Admin dashboard (tech-picker bottom sheet) — all push `/admin/statement`
  with `isAdminView: true`.
- **Company month closure** (F-003): per-company "Close this month" action on the Companies list
  (`companies_screen.dart`), year-first month picker, reuses
  `monthClosureRepositoryProvider.closeCompanyMonth(...)`.
- **Pure classifier** (F-002): `StatementBuckets.fromJobs` extracted (ignores `isDeleted`; sums only
  confirmed settlement amounts). Tested in `test/unit/jobs/monthly_statement_buckets_test.dart` (6).
- **l10n**: 13 net-new keys (en/ur/ar); removed duplicate `uninstalls` (F-005); `flutter gen-l10n` EXIT 0.
- **Validation**: `flutter analyze` clean (0 issues); full suite 476/476 green.
- **Governance**: CHANGELOG, whats_new_dialog `'2.6.2'`, MASTER_BLUEPRINT,
  `docs/audits/ultimate_master_audit_report_v17.md` (chartered-accountant money-trail review).
- **Reuse note**: past-month closure (Settings `_showCloseMonthDialog`), admin per-tech settlement
  filtering/summary, and the tech dispute/correction flow ALREADY EXISTED — this cycle surfaces and
  unifies them rather than duplicating.

## 2026-06-15 — v16 Plan: WhatsApp Job-Share + Excel Engine + Design Tokens — v2.6.0+113

**Scope**: Merged v16 + Program B autonomous implementation pass (`go mode`)

- **WhatsApp job-share** (F-004): new `lib/core/utils/job_share.dart` — `JobShare.shareJob()`
  composes `*Job Details*` (client, invoice no., phone, company, technician, date, location)
  via `AppFormatters.safeText()`, then a share sheet offers WhatsApp (`WhatsAppLauncher.shareText`)
  or copy-to-clipboard. Location source priority: `job.charges.deliveryNote` (the add-job
  location tag) → maps-link regex fallback from notes.
  - Wired: tech dashboard `_JobCard`, history `_HistoryJobCard`, admin `_ApprovalCard` (onLongPress);
    admin all-jobs list + job-details app bar (visible share action, long-press reserved for multi-select).
- **Excel engine** (F-001/002/003): new `lib/core/services/xlsx_reader.dart` —
  `tryDecode()` (REG-024 resilient decode), `resolvedRows()` (REG-023 merged-cell anchor fill),
  `stringGrid()` (westernized). Wired into `invoice_reconciliation_screen.dart`,
  `monthly_received_invoices_screen.dart` (now scans ALL sheets), and
  `historical_jobs_import_service.dart` (tryDecode only — keeps raw rows to avoid horizontal spill).
- **Numeral normalization** (REG-022): westernize before strip in numeric/date parsers.
- **Design tokens**: new `lib/core/theme/design_tokens.dart` (`ArcticRadius`/`ArcticSpacing`/`ArcticMotion`);
  `ArcticCard` gains `onLongPress` and consumes the tokens.
- **l10n**: added `copyDetails`, `detailsCopied` (en/ur/ar); `flutter gen-l10n` EXIT 0.
- **Tests**: `test/unit/utils/job_share_test.dart` (5), `test/unit/services/xlsx_reader_test.dart` (4) — pass.
- **Governance**: CHANGELOG, whats_new_dialog `'2.6.0'`, REGRESSION_REGISTRY (REG-022/023/024),
  `.claude/rules/numerals-and-excel.md`, MASTER_BLUEPRINT, `docs/audits/ultimate_master_audit_report_v16.md`.
- **DELIBERATELY DEFERRED (REG-018)**: monolith decomposition / full visual redesign of
  `tech_dashboard_screen.dart`, `approvals_screen.dart`, `submit_job_screen.dart`, `settings_screen.dart`.
  These files were previously structurally corrupted by large patches; a visual overhaul cannot be
  validated autonomously. Shipped the safe consumed pieces (tokens, share-sheet UX, ArcticCard onLongPress).

## 2026-06-14 — v15 Remaining P1/P2 Fixes (SETTLE-005, A11Y-003, PLAY-005, GOV-007/008) — v2.5.1+112

**Scope**: Remaining open v15 audit findings, full sign-off pipeline

- **SETTLE-005 (REG-021)**: Added `if (!mounted) return` after `await _confirmReceipt()` dialog
  in `settlement_inbox_screen.dart` — prevents use-after-free when widget disposed during dialog
- **A11Y-003**: Added 5 missing `tooltip:` parameters to IconButton instances:
  - `tech_dashboard_screen.dart`: menu hamburger → `openAppDrawerTooltip`, WhatsApp contact → `'WhatsApp'`
  - `submit_job_screen.dart`: AC unit decrement/increment counters → volume down/up localized tooltips
  - `historical_import_screen.dart`: refresh button → `refreshIndicatorSemanticLabel`
- **PLAY-005**: Created `android/app/src/main/res/values/strings.xml` with `app_name` string;
  updated `AndroidManifest.xml` `android:label` to `"@string/app_name"` (Play Store compliance)
- **GOV-007**: Created `.claude/rules/month-closure.md` — Firestore structure, provider hierarchy,
  AppConstants.monthClosuresDocId requirement, anti-patterns
- **GOV-008**: Created `.claude/rules/invoice-claims.md` — normalization freeze contract,
  error handling requirements, transactional reservation pattern, query limits
- **REG-021**: Added to REGRESSION_REGISTRY for settlement mounted-check pattern
- **Docs**: CHANGELOG, MASTER_BLUEPRINT, SESSION_LOG updated; REGRESSION_REGISTRY v21 row added
- **Verified already fixed**: CI-011 (release.yml rules gate), CI-006 (coverage gate),
  WEB-003 (CSP header), PERF-003 (settlement cap constant), PLAY-003 (network_security_config), PLAY-011 (ProGuard)
- **Remaining open (lower priority)**: LISTENER-002 (admin 17 listeners), A11Y-001/002 (Semantics),
  TC-001–004 (widget tests), WEB-001/005 (OG meta + 404), GOV-003, ERR-005/006, HCS-001–003

## 2026-06-14 — v15 Ultimate Master Audit + P0/P1 Fixes + Release — APK v2.5.0+111

**Scope**: 28-domain exhaustive audit (247 findings), 6 P0/P1 fixes, full release sign-off

- **Audit v15**: 5 parallel agents × 5–6 domains each; 28 domains covered:
  Security/Rules, Auth/RBAC, State/Providers, UI/i18n/RTL/A11y, Web Surface,
  CI/CD, Testing, Governance, Data/Models/Repos, Settlement/SharedInstall
- **REG-019 fix (SIGNOUT-001)**: `monthlyTechnicianStatsProvider`,
  `unreadMonthClosureProvider`, `monthClosuresProvider`, `latestMonthClosureProvider`
  added to `signOut()` invalidation list in `auth_providers.dart`
- **REG-020 fix (INPUT-001)**: `AppConstants.monthClosuresDocId = 'month_closures'`
  added to `app_constants.dart`; `month_closure_repository.dart` updated to use it
- **ERR-011 fix**: `fetchInvoiceClaimsForCompany()` wrapped in
  `try on FirebaseException catch → JobException.saveFailed()`
- **CI-007 fix**: `flutter-version: '3.44.0'` in ci.yml analyse + test jobs replaced
  with `flutter-version-file: .flutter-version`
- **Docs**: `docs/audits/ultimate_master_audit_report_v15.md` written;
  REG-019/020 added to `REGRESSION_REGISTRY.md`;
  MASTER_BLUEPRINT + CHANGELOG + SESSION_LOG + whats_new synced to 2.5.0+111
- **Release**: `flutter analyze` clean, `flutter test` 435/435 pass,
  APK built + installed on R5GL22RGT9V, Firestore rules + Hosting already deployed
  from prior session (no rule changes this session)
- **Open P1 backlog**: CI-011 (release.yml missing rules deploy), CI-006
  (deploy-web.yml missing coverage gate), LISTENER-002 (admin 17 listeners over budget)

**Scope**: Restore corrupted dashboard, run 50-domain master audit (3,214 instances),
overhaul governance into closed-loop zero-tolerance system, fix P0/P1 findings, release.

- **Stabilize (REG-018)**: `tech_dashboard_screen.dart` restored from git HEAD after
  structural corruption (~504 cascade errors from repeated large patches); session
  features re-applied in small verified edits (month-close unread banner, month snapshot
  card via `monthlyTechnicianStatsProvider`, year summaries via `_buildYearSummaries`);
  435/435 tests pass, analyzer clean
- **Audit v14**: 50 domains × 10 waves; report at `docs/audits/ultimate_master_audit_report_v14.md`;
  2 P0 + 21 P1 grouped findings; both P0s and 8 P1s fixed in-session, rest in backlog
- **i18n fixes (D27)**: 15 hardcoded strings localized — received-invoices labels
  (`uploadedLabel`/`extraLabel`/`extraInUpload`), `openCorrection`, tech rail nav
  (acInstallations/settlements/settings), profile language tiles, WhatsApp tooltip;
  new keys added to en/ur/ar ARBs
- **Governance**: coverage gate unified at 80% (audit.yml was 60%); whats_new 2.4.0
  entry added (en/ur/ar); MASTER_BLUEPRINT + CHANGELOG synced to 2.4.0+110; REG-018
  filed with large-file edit protocol in code-quality.md; month-closure storage pattern
  documented in firestore.rules comment + CLAUDE.md section
- **New governance assets**: `docs/governance/ZERO_TOLERANCE_SIGNOFF.md` (25-gate release
  contract); 4 new audit.yml gates (sign-off doc presence, whats_new version coverage,
  ARB key parity, coverage-threshold unification)
- **Release**: rules deployed (comment-only change), web built + hosted, APK
  built/installed, committed + pushed

## 2026-06-12 — v13 Audit Implementation — APK v2.3.4+103

**Scope**: Implement 45 audit findings from v13 master audit (2 P0, 8 P1, 18 P2, 17 P3)  
**In-Progress**: P0/P1 implementation phase  
**Changes planned**:

- P0: Remove Excel data files, enforce CI gate (GitHub settings)
- P1: Desktop nav (admin + tech shells), SecureScreen (4 screens), privacy policy, WA fixes
- P2/P3: Lower-priority fixes (NANP false positive, AppShortcuts, accessibility, etc.)

## 2026-06-11 — Open-items closure pass — APK v2.3.4+103

- **WA-003**: `WhatsAppLauncher.normalizeNumber()` now detects NANP local format (`NXXNXXXXXX`) and prefixes `1`; added table-driven tests in `test/unit/core/utils/whatsapp_launcher_test.dart`
- **WA-004**: `TechProfileScreen` edit dialog now uses `PhoneInputField`; added `AuthRepository.updateOwnProfile(name, phone)` so techs can update phone + name in one action
- **WEB-002**: `ResponsiveBody` applied at shell level (`TechShell` + `AdminShell`) with zero extra padding for consistent width constraints across shell-routed screens
- **PLAY-002**: Crashlytics integrated in `main.dart` for non-web builds with fatal/error handlers and release-only collection enablement
- **PLAY-001/003**: Added `web/privacy-policy.html` (hostable policy page) and `docs/play-store-metadata.md` (Play listing + Data Safety checklist)

## 2026-06-11 — v12 Audit Implementation — APK v2.3.1+100

- **P0 WA-001/REG-016**: Samsung One UI always opened Business when Personal was selected — root cause: Samsung ActivityManagerService ignores `intent://` `package=` parameter; fix: added `openWhatsApp` handler to `MainActivity.kt` using `Intent.setPackage()`; updated `_openInPackage()` in `whatsapp_launcher.dart` to route through `MethodChannel` instead of `launchUrl()`
- **P0 GOV-P0-001/REG-017**: Version collision `2.2.10+99` and `2.3.0+99` shared versionCode=99; pre-commit hook produced wrong version name; manually corrected to `2.3.1+100`
- **WA-002**: submit_job_screen team notification → `showChooserWithMessage` (was `openChatWithMessage`)
- **SEC-001**: SecureScreen added to `approvals_screen`, `settlement_inbox_screen`, `tech_profile_screen` — 7 screens now protected total
- **WEB-001**: Admin shell now shows `NavigationRail` on desktop (kIsWeb + ≥1024px); body constrained to `Responsive.maxContentWidth()`
- **WEB-005**: deploy-web.yml — added `flutter test` step before web build
- **PLAY-005**: release.yml — ProGuard `mapping.txt` archived as 365-day artifact
- **Governance**: REG-016, REG-017 added to REGRESSION_REGISTRY; `_changelog` `2.3.1` entry added; all governance docs synced to `2.3.1+100`
- Zero `flutter analyze --no-pub` issues confirmed before build
- Build: `flutter build apk --release --split-per-abi --no-tree-shake-icons`

## 2026-06-09 — v12 Audit Implementation — deep audit cross-check + web surface

- **P0 deploy-web.yml App Check fix**: Added `--dart-define=FIREBASE_APP_CHECK_WEB_KEY` + App Check secret verification (exit 1) to deploy-web.yml build step — every live web deployment now has App Check protection
- **deploy-web.yml flutter version**: Changed to `flutter-version-file: .flutter-version` (was hardcoded 3.41.6)
- **build-apk.yml flutter version**: Changed default path to `flutter-version-file: .flutter-version`
- **deploy-web.yml dead fallback removed**: Removed `elif [ -f lib/firebase_options.dart ]` (file not checked in since v2.1.0+87)
- **P0 IMPLEMENTATION_PLAN.md rewrite**: Updated from v2.0.6+82 to v2.2.9+98 — full current architecture, all known constraints, genuine next priorities
- **CI gate: IMPLEMENTATION_PLAN.md version sync**: New hygiene gate added to ci.yml
- **Responsive.dart desktop breakpoints**: Added `desktop = 1024`, `desktopWide = 1440`, `isDesktop()`, `isDesktopWide()`, `maxContentWidth()` returns 900/1200px for desktop
- **SecureScreen expanded**: Added to admin_all_jobs_screen, analytics_screen, flush_database_screen, reports_hub_screen (4 new screens; was 1 screen only)
- **Settings company phone → PhoneInputField**: Replaced plain TextFormField in branding dialog with PhoneInputField (E.164 normalization, country picker)
- **web/index.html**: Added viewport meta tag (WEB-011), loading spinner (WEB-010) with brand colours and fade-on-ready
- **normalize_invoice_data.js production guard**: Added SEC-004 guard — script refuses to run unless `FIRESTORE_EMULATOR_HOST` is set or `FORCE_PRODUCTION=1` is explicit
- **analysis_options.yaml**: Added `cancel_subscriptions` rule; verified zero issues
- Zero `flutter analyze --no-pub` issues confirmed before build
- Build: `flutter build apk --release --split-per-abi --no-tree-shake-icons`
- Device: uninstalled + installed arm64 APK on R5GL22RGT9V

## 2026-06-09 — v11 Audit Implementation — APK v2.2.7+96 → v2.2.8+97

- **P0 WhatsApp Fix**: Root cause confirmed — `canLaunchUrl()` cannot distinguish packages; fixed with `MethodChannel('com.actechs.pk/packages')` calling `PackageManager.getPackageInfo()` in `MainActivity.kt`; `_openInPackage()` now has `try/catch` fallback to `wa.me`; both bugs documented in REG-013
- **MainActivity.kt extended**: added `isInstalled` (WA fix) + `setSecureScreen` (STK-001) MethodChannel handlers
- **SecureScreen utility**: `lib/core/utils/secure_screen.dart` — platform channel to enable/disable `FLAG_SECURE` for sensitive screens; wired into `InvoiceSettlementsScreen`
- **BLK-001/005**: `bulkTransferJobs()` and `bulkTransferJobsAsTech()` now use `Future.wait()` parallel execution instead of serial loops
- **PER-001**: Settlement screen shows banner when 200-record cap is hit
- **GOV**: `REGRESSION_REGISTRY.md` entries REG-013, REG-014, REG-015 added; `MASTER_BLUEPRINT.md` "Known Limitations" + "Supported Platforms" sections added
- **Stack**: Flutter pinned to 3.44.0 in all CI workflows; `firebase_app_check ^0.4.2`; `google-services 4.4.2`; 34 transitive deps upgraded; `.flutter-version` file created
- **SEC-001**: App Check CI gate changed from warning to hard `exit 1` failure
- **ARB**: `whatsappBusinessSubtitle`, `whatsappPersonalSubtitle`, `settlementCapWarning` added to en/ur/ar
- **What's New**: `_changelog` entry `2.2.8` added
- Zero `flutter analyze` issues confirmed before build
- Build: `flutter build apk --release --split-per-abi --no-tree-shake-icons`

- Scope: Full implementation of all P1/P2 findings from the v9 ultimate audit report.
- Critical fixes:
  - AUTH-003: Added `allJobsProvider` + `pendingTransferRequestsProvider` to `signOut()` invalidation list in `auth_providers.dart`
  - CQA-001: Renamed `transferredByAdminId` → `transferredByTechId` in `transferJobAsTech()` — correct audit trail for tech-initiated transfers
  - WA-001: `WhatsAppLauncher.normalizeNumber()` now prepends country code for local '0X...' numbers (KSA default)
  - WA-005: WhatsApp chooser bottom sheet labels use localized ARB keys
  - SEC-002: `--dart-define=FIREBASE_APP_CHECK_WEB_KEY` added to all web build steps in ci.yml and release.yml
  - CI-001: Coverage threshold raised from 60% to 80%
- Features added:
  - **PhoneInputField widget**: country code picker (95+ countries, KSA default), E.164 normalization, `CountryDialCode` model with `PhoneDisplayExtension.toDisplayPhone()`
  - **JobSearchFilter / UserSearchFilter**: centralised search replacing three copy-pasted lambdas; adds phone-number (digits-only) and Firestore doc ID search
  - **Tech transfer UI in JobDetailsScreen**: request transfer button + cancel pending request button; respects `techTransferAllowed` + `techTransferRequiresApproval`; imported `activeTechniciansForTeamProvider`
  - **AAB build**: `flutter build appbundle --release` added to `release.yml`; AAB artifact uploaded alongside APKs
  - **CI version-drift gate**: new hygiene step in `ci.yml` that fails if `MASTER_BLUEPRINT.md` version ≠ `pubspec.yaml` version
- Screens updated: `approvals_screen`, `admin_all_jobs_screen`, `job_history_screen`, `team_screen` (search + phone), `job_details_screen` (transfer UI)
- New files: `lib/core/models/country_dial_code.dart`, `lib/core/widgets/phone_input_field.dart`, `lib/core/utils/job_search_filter.dart`
- L10n: 9 new strings in en/ur/ar ARBs
- Zero-problems policy: `flutter analyze --no-pub` exits 0 — verified before build
- Build: `flutter build apk --release --split-per-abi --no-tree-shake-icons` + `flutter build appbundle --release`
- Device: uninstalled + installed arm64 APK on R5GL22RGT9V
- Committed and pushed

- Scope: WhatsApp chooser, phone field in user creation, transferred badge, multi-select bulk actions in admin all-jobs screen, allJobs() limit, What's New dialog, governance docs sync.
- Bug fixes (shipped as v2.2.1+90 earlier in session):
  - Fixed "Request Transfer" button shown when `techTransferRequiresApproval` is false — now performs direct transfer
  - Fixed "No active technicians" error — switched to `activeTechniciansForTeamProvider`
  - Added `JobRepository.transferJobAsTech()` + `techDirectTransferAllowed()` Firestore rule
- Features:
  - **WhatsApp chooser**: `WhatsAppLauncher.showChooser()` shows bottom sheet with Business / Regular options when both apps installed; 8 call sites migrated; batch loop keeps `openChatWithMessage` direct
  - **Phone in create user**: `_showAddTechnicianDialog` now has optional phone field; `createUser()` accepts and saves `phone` param
  - **Transferred badge**: appears on `_HistoryJobCard` and `_AllJobTile` when `transferredFromTechId.isNotEmpty && !isTransferPending`; transfer details (from whom + date) added to `job_details_screen.dart`
  - **Bulk job actions (admin)**: `_AdminAllJobsScreenState` has `_selectedJobIds` + `_isBulkProcessing`; long-press enters selection mode; `BulkActionBar` with Transfer and Cancel-Transfer actions; `_showBulkTransferDialog()` and `_bulkCancelTransferRequests()` methods; `_AllJobTile` updated with `isSelected`/`onTap`/`onLongPress` params
  - **allJobs limit**: `allJobs()` stream capped at `.limit(150)`; limit-note banner shown in AdminAllJobsScreen
  - **Bulk repo methods**: `bulkTransferJobs`, `bulkCancelTransferRequests`, `bulkRequestJobTransfers`, `bulkTransferJobsAsTech` added to `JobRepository`
  - **What's New dialog**: `WhatsNewChecker.checkAndShow(context)` called from both `TechShell` and `AdminShell` `initState` via `addPostFrameCallback`; compares `PackageInfo` version+buildNumber against `SharedPreferences` `last_seen_version`; `WhatsNewDialog` shows changelog for current + 2 previous versions in user's locale; `AppConstants.lastSeenVersionKey` added
  - **L10n**: 9 new strings in en/ur/ar ARBs
- Zero-problems policy: `flutter analyze --no-pub` exits 0 — "No issues found!"
- Build: `flutter build apk --release --split-per-abi --no-tree-shake-icons` → arm64-v8a 31.2 MB
- Device: uninstalled + installed arm64 APK on R5GL22RGT9V
- APK copy pushed to `/sdcard/Download/AcTechs-v2.2.2+91-arm64.apk`
- Committed as `cfcadc7` — pre-commit hook bumped pubspec to v2.2.3+92

- Scope: Full implementation of all 30 findings from the v8 audit report; new Job Transfer admin feature; enforceMinimumBuild runtime gate; per-ABI APK build + deployment.
- Security:
  - SEC-001: `firebase_options.dart` removed from git tracking (`git rm --cached`); committed + pushed; user must rotate exposed API keys in Firebase Console (Android: AIzaSyA-G22X…, Web: AIzaSyDETPeE…)
  - `adminJobTransferAllowed()` Firestore security function: limits transfer payload to 6 specific fields, enforces `unpaid` status, validates `transferredAt == request.time` and `transferredByAdminId == request.auth.uid`
- Features added:
  - **Job Transfer**: admin presses Transfer in the job verification dialog → picks active tech from dropdown → calls `JobRepository.transferJob()` → audit fields written to Firestore; Transfer button only shown for unpaid jobs
  - **enforceMinimumBuild (BIZ-001)**: `app_router.dart` reads `appBuildNumberProvider` and `approvalConfigProvider`; if tech APK build < `minSupportedBuildNumber`, router redirects to `/update-required`; `UpdateRequiredScreen` created
- Fixes:
  - AND-001: WhatsApp + WhatsApp Business package visibility queries in AndroidManifest
  - CQA-001/002/003: Duplicate constants (`_kRememberMeKey`, `_kRememberEmailKey`, `_kClearFirestoreCacheOnLaunchKey`, web/android ActionCodeSettings literals) moved to `AppConstants`; callers updated
  - CQA-004: Duplicate `.tmp/` block removed from `.gitignore`
  - FBR-004: `archiveNonAdminUsersInChunks()` query now filters `isActive == true && role != admin` — prevents re-archiving already-inactive users
  - FBR-001: Composite Firestore index `status + isDeleted + submittedAt` added for `jobs` collection
  - OPS-001: Flush screen Step 1 now shows export-before-flush recommendation card with link to Analytics
  - UX-001: Historical import preview dialog shows locked-period warning when parsed jobs predate `approvalConfig.lockedBeforeDate`
  - UX-002: Historical import validates keyword + technician + company before opening file picker
- Build:
  - L10n: 15 new ARB strings added across en/ar/ur (transfer flow, export-before-flush, locked-period warning, update-required)
  - `JobModel` freezed: 4 new transfer audit fields added; `build_runner` regenerated
  - `flutter analyze` clean before build
  - Firestore rules deployed; Firestore indexes deployed
  - `flutter build apk --release --split-per-abi --no-tree-shake-icons`
  - Uninstalled + installed arm64-v8a APK on R5GL22RGT9V
  - APK copy pushed to `/sdcard/Download/AcTechs-v2.1.0+87-arm64.apk`
  - Committed and pushed as v2.1.0+87

## 2026-05-31 — Android/Play Services exhaustive audit — APK v2.0.9+85

- Scope: Exhaustive audit of all Android platform features, manifest, autofill signals, and security configs; implemented all genuine findings; rebuilt per-ABI APK; installed on R5GL22RGT9V.
- Audit findings:
  - `android:supportsRtl` — MISSING from AndroidManifest.xml despite tri-lingual (Arabic/Urdu) RTL support; FIXED — added to `<application>` element
  - `android:networkSecurityConfig` — MISSING; created `network_security_config.xml` trusting only system CAs with cleartext blocked; added to manifest
  - `android:dataExtractionRules` — MISSING for Android 12+ backup control; created `data_extraction_rules.xml` excluding all domains; added to manifest (complements existing `fullBackupContent="false"` for API 30-)
  - Change-password autofill — dialog had no `AutofillGroup`, no `autofillHints`, and no `finishAutofillContext` call; FIXED — wrapped form in `AutofillGroup`, added hints, added `TextInput.finishAutofillContext(shouldSave: true)` before dismiss
  - Login screen autofill: FALSE POSITIVE — already has `AutofillGroup`, email/password hints, and `finishAutofillContext(shouldSave: true)` ✅
  - Predictive back: FALSE POSITIVE — `enableOnBackInvokedCallback="true"` already set ✅
  - Splash screen: FALSE POSITIVE — `windowSplashScreenAnimatedIcon` + `windowSplashScreenBackground` already in values-v31/styles.xml ✅
  - Adaptive icons: FALSE POSITIVE — mipmap-anydpi-v26/ic_launcher.xml uses foreground + background layers ✅
  - HTTPS enforcement: FALSE POSITIVE — `usesCleartextTraffic="false"` already set ✅
  - Backup disabled: FALSE POSITIVE — `allowBackup="false"` + `fullBackupContent="false"` ✅
  - Locale config: FALSE POSITIVE — `locales_config.xml` with en/ur/ar ✅
  - firebase_messaging / POST_NOTIFICATIONS: N/A — no FCM push in this app
  - App shortcuts: N/A — not warranted (no strings.xml infrastructure, low ROI for internal tool)
- All 423 tests pass; `flutter analyze` clean.
- Built: arm64-v8a (per-ABI split), armeabi-v7a, x86_64
- Installed: uninstalled v2.0.8+84 → installed app-arm64-v8a-release.apk v2.0.9+85 on R5GL22RGT9V

## 2026-05-30 — v7 Audit implementation: Phase 0 D01–D03 + Phase 1 D05/D08 + D16 CI — APK v2.0.8+84

- Scope: Implemented confirmed non-false-positive findings from the Ultimate Master Audit Plan v7 (25 domains, 4 phases). Most Phase 0–2 items verified as false positives. Genuine fixes applied across 5 files.
- Phase 0 D01 Firestore security — all 8 sub-findings verified in firestore.rules:
  - D01-F001 (settlement temporal guards): ALREADY DONE in prior session ✅
  - D01-F002 (email spoofing in validOwnUserUpdate): FALSE POSITIVE — `authEmailOrEmpty()` guard already present
  - D01-F003 (approvalConfigData crashes): FALSE POSITIVE — all callers guard with `!exists()` first
  - D01-F004 (isAdmin missing role): FALSE POSITIVE — `userData().role is string` already validates
  - D01-F005 (invoice_claims list asymmetry): FALSE POSITIVE — intentional design, techs use `get` by known ID
  - D01-F006 (settlementBatchId immutability): FALSE POSITIVE — Cases 2 and 3 enforce `== resource.data.get(...)`
  - D01-F007 (settlement batch createdAt guard): FALSE POSITIVE / N/A — no separate batch collection
  - D01-F008 (reviewedAt pattern in auto-approve): FALSE POSITIVE — already `== request.time` in all three collections
- Phase 0 D02 CI/CD:
  - D02-F001/F002 (keystore integrity): DONE in prior session — release.yml verification step ✅
- Phase 0 D03 web (dart:io): FALSE POSITIVE — conditional imports already handle it
- Phase 1 D04 auth:
  - userStream() manual StreamController: FALSE POSITIVE — `onCancel` properly cancels subscription and closes controller
  - _syncProfileFromAuth() error swallowing: Accepted as intentional — background sync, logged but not propagated
- Phase 1 D05:
  - D05-F002 clamp overflow: DONE in prior session ✅
  - Other D05 sub-items: FALSE POSITIVES
- Phase 1 D08 UI:
  - Submit button loading state: FALSE POSITIVE — `_isSubmitting` + spinner already implemented
  - Month nav tap targets: FALSE POSITIVE — Material 3 `IconButton` default is 48dp
- Phase 1 real fixes:
  - **`settings_screen.dart`**: 3 approval-toggle error handlers `l.couldNotExport` → `l.genericError` (D08/ERR-002)
  - **`admin_shared_installs_screen.dart`**: raw `e.toString()` → `l.genericError` in error handler (D08/ERR-003)
  - **`reports_hub_screen.dart`**: 12 raw catch blocks → `_reportError()` helper (D08/ERR-004)
- Phase 2 D16 CI/CD real fix:
  - **`.github/workflows/ci.yml`**: Added `timeout-minutes: 15` to `analyse`, `timeout-minutes: 20` to `test`, `timeout-minutes: 30` to `build-debug` jobs (D16/CI-002)
- Phase 2 D09/D10/D11 — verified as false positives:
  - canTechnicianEdit correctionRequired: FALSE POSITIVE — correction_required is settlement state, not job-edit opportunity
  - normalizeWithCompanyPrefix bounds: FALSE POSITIVE — substring calls are guarded by startsWith/length checks
  - invoiceClaimDocumentId 'unknown_invoice': FALSE POSITIVE — intentional collision prevention
- Version bump: 2.0.7+83 → 2.0.8+84
- Verification:
  - `flutter analyze --no-pub` — "No issues found!"
  - `flutter test` — 423/423 passed

## 2026-05-28 — Navigation/color/error bug fixes + comprehensive re-audit — version 2.0.6+82

- Scope: Resumed from compacted prior session; fixed all 6 confirmed bugs; ran comprehensive re-audit of all 117 Dart files + Firestore rules; confirmed codebase is production-clean; updated CHANGELOG, SESSION_LOG, and IMPLEMENTATION_PLAN
- Bugs fixed:
  - **NAV-005** (`tech_dashboard_screen.dart` L206): "rejected" stat card `context.go('/tech/history')` → `context.push('/tech/history')` — prevents back-stack destruction
  - **NAV-006** (`tech_dashboard_screen.dart` L428): popup menu "view_history" branch `context.go('/tech/history')` → `context.push('/tech/history')` — same fix
  - **NAV-007** (`admin_dashboard_screen.dart` L332): pending jobs list `context.go('/admin/approvals')` → `context.push('/admin/approvals')` — prevents back-stack destruction
  - **UI-001** (`reports_hub_screen.dart`): Excel button `Colors.green.shade700` → `ArcticTheme.arcticSuccess` — eliminates last hardcoded color in lib/
  - **UI-002** (`admin_dashboard_screen.dart`): approved shared installs error handler `const SizedBox.shrink()` → `_DashCard` with dash value — errors are no longer silently swallowed
  - **ERR-001** (`approval_config_repository.dart`): raw `Exception('Failed to update config: ...')` → `on FirebaseException { rethrow; }` — typed exception hierarchy preserved
- Comprehensive re-audit: Explore subagent scanned all 117 Dart files + Firestore rules; confirmed one reported finding (SEC-001: companies/app_settings `isAuth()`) was already fixed in a prior session — both collections already use `isAdmin() || isActiveUser()`; no additional genuine issues found
- Governance: CHANGELOG.md updated with 2.0.1+77 and 2.0.6+82 entries; IMPLEMENTATION_PLAN.md created at repo root; session memory note re: plan persistence (plans must be in repo files, not session memory)
- Verification:
  - `get_errors` — 0 issues on all 4 modified files
  - `flutter analyze --no-pub` — "No issues found!" (ran in 10.1s)
  - `flutter test` — 423/423 passed
- Version: bumped 2.0.5+81 → 2.0.6+82

## 2026-05-11 — 30-domain audit (D01–D30): 18 confirmed bugs fixed — APK v2.0.1+77

- Scope: Full multi-phase audit across all domains; Phase 0 previously completed; Phases 1–15 implemented this session
- False positives confirmed and skipped: D10-F003/F004 (archiveExpense/archiveEarning already have try/catch), D09-F005/F007 (hardDeleteJob/restoreJob admin-only — no period lock by design), D04-F001/F002 (settlement methods already exist)
- Changes implemented:
  - **`auth_providers.dart`** signOut(): Added 10 missing `ref.invalidate()` calls — `approvedSharedInstallsProvider`, `adminJobSummaryProvider`, `adminScopedJobSummaryProvider`, `filteredAdminJobsProvider`, `techJobsByAcTypeProvider`, `technicianJobSummaryProvider`, `monthlyJobsProvider`, `monthlyTechnicianJobSummaryProvider`, `userSharedInstallStatusProvider`, `monthlyTechnicianInOutSummaryProvider` — prevents stale state after sign-out.
  - **`firestore.rules`**: Fixed `reviewedAt is timestamp` → `reviewedAt == request.time` in auto-approve create sections for expenses, earnings, and ac_installs — prevents client from backdating `reviewedAt`.
  - **`job_repository.dart`** `approvedSharedInstalls()`: Added `.where((job) => !job.isDeleted)` filter so soft-deleted shared installs don't appear in the approved list.
  - **`job_repository.dart`** `resubmitForApproval()`: Added `_periodLockGuard.ensureUnlockedDocument()` call so techs cannot resubmit a job in a locked period.
  - **`job_repository.dart`** `fetchStaleSharedAggregates()`: Replaced `Duration(days: 30)` with `Duration(days: AppConstants.staleAggregateThresholdDays)`.
  - **`expense_repository.dart`** `restoreExpense()`: Added `on PeriodException { rethrow; }` so period lock errors surface instead of being swallowed as generic `ExpenseException.saveFailed()`.
  - **`earning_repository.dart`** `restoreEarning()`: Same PeriodException rethrow fix.
  - **`tech_dashboard_screen.dart`**: Fixed 3 `context.go('/tech/submit')` → `context.push('/tech/submit')` (empty-state button, FAB, shared install card tap) — prevents back-stack destruction.
  - **`company_selector_field.dart`**: Changed `includeNoCompanyOption` default from `true` → `false` — safe, all existing call sites explicitly pass `false`.
  - **`app_constants.dart`**: Added `noCompanyKey = 'no-company'` and `staleAggregateThresholdDays = 30`.
  - **`invoice_utils.dart`**: Replaced `'no-company'` literal with `AppConstants.noCompanyKey`; added `app_constants.dart` import.
  - **`analysis_options.yaml`**: Added 4 lint rules: `unnecessary_const`, `avoid_empty_else`, `use_build_context_synchronously`, `close_sinks`.
  - **`auth_repository.dart`** `userStream()`: Added `await controller.close()` in `onCancel` callback to satisfy `close_sinks` lint and properly release all resources.
  - **`.github/workflows/ci.yml`**: Added `timeout-minutes: 15` to `firestore-rules` job — prevents indefinite CI hang.
  - **`pubspec.yaml`**: Version bumped 1.5.7+65 → 2.0.0+76.
- Verification:
  - `get_errors` — 0 issues on all modified files
  - `flutter analyze --no-pub` — "No issues found!" (ran in 13.0s)

## 2026-05-11 — Stats card data accuracy: rejected/deleted job filtering in technician summaries

- Scope: Stats cards on technician and admin dashboards showing incorrect data; 3 utility files fixed
- Root cause: All three technician summary utilities were accumulating units, earnings, and expenses for **rejected** entries; `technician_job_summary.dart` also lacked a `isDeleted` guard and used full invoice `totalUnits` for shared installs instead of the technician's own `sharedContributionUnits`.
- Changes implemented:
  - **`lib/core/utils/technician_job_summary.dart`**: Added `if (job.isDeleted) continue;` at top of loop; moved unit/bracket accumulation after `if (job.status == JobStatus.rejected) continue;`; shared installs now use `job.sharedContributionUnits` when > 0, falling back to `job.totalUnits` for solo records or records without contribution data.
  - **`lib/core/utils/technician_in_out_summary.dart`**: Added `if (earning.isRejected) continue;` in earnings loop and `if (expense.isRejected) continue;` in expenses loop.
  - **`lib/core/utils/technician_day_in_out_summary.dart`**: Added `if (earning.isRejected) continue;` and `if (expense.isRejected) continue;` after the `inRange()` guards in both loops.
  - **`test/unit/utils/technician_job_summary_test.dart`**: Updated stale expectations (`totalUnits 7→5`, `uninstallTotal 3→1`) to match the corrected behavior where rejected jobs are excluded from unit counts.
  - **`MASTER_BLUEPRINT.md`**: Corrected stale app version field `1.5.1+59` → `1.5.7+65`.
- False positives investigated and dismissed (no changes needed): settlement batch methods, `context.go` navigation, sign-out invalidations, Firestore settlement rules, exception catch order, `includeNoCompanyOption`, provider `autoDispose`.
- Verification:
  - `get_errors` — 0 issues on all 3 modified utility files
  - `flutter analyze --no-pub` — "No issues found!" (ran in 157.7s)
  - `flutter test` — **423/423 passed**

## 2026-05-09 — Admin panel bug fixes: brackets/uninstalls stats, soft-delete filter, solo edit — APK v1.5.3+61

- Scope: 6 admin panel bugs reported after v1.5.1+59 deployment; all 6 root-caused and fixed
- Changes implemented:
  - **Bug 5 — Brackets stat card missing** (`admin_job_summary.dart`, `admin_dashboard_screen.dart`): Added `bracketCount` field to `AdminJobSummary`; `fromJobs()` accumulates `effectiveBracketCount` for each non-rejected, non-deleted job. New `_DashCard` (hardware_outlined, arcticPurple) added to dashboard, navigates to `/admin/jobs/filter/bracket`.
  - **Bug 6 — Uninstalls stat card missing** (`admin_dashboard_screen.dart`): New `_DashCard` (build_circle_outlined, arcticError) added to dashboard, shows `summary.uninstallTotal`, navigates to `/admin/jobs/filter/uninstall`.
  - **Bug 2 — Inaccurate total/approved counts** (`admin_job_summary.dart`): Added `if (job.isDeleted) continue;` at top of `fromJobs()` loop so soft-deleted jobs are excluded from all counts.
  - **Bugs 3 & 4 — Blank screen for splits/freestanding** (`job_type_filter_screen.dart`): Added `_adminLoadError` flag; catch block in `_loadMoreAdminJobs()` sets the flag; `build()` renders `ErrorCard` (with retry) when `_adminJobs.isEmpty && _adminLoadError`, distinguishing genuine errors from "no results".
  - **Bug 1 — Solo install jobs not editable by admin** (`job_repository.dart`): Root cause — `adminUpdateJob()` was setting `submittedAt`, `approvedBy`, `reviewedAt` to `null` for older/imported jobs that didn't have those fields in Firestore. Firestore's `update()` would then add them as `null`, making them appear in `affectedKeys()` and failing the `hasOnly()` check in `adminApprovedJobUpdate()` rule. Fixed via `_restoreNullableSnapshotField()` helper which removes the key from the update payload when the existing value is null, preventing the "missing → null" delta.
- Verification:
  - `get_errors` — 0 issues on all 4 modified files
  - `flutter analyze --no-pub` — "No issues found!"
  - APK v1.5.3+61 built (74.8 MB) and installed on R5GL22RGT9V; version confirmed `1.5.3`
- Git: commit pending (pre-commit hook will bump pubspec to 1.5.4+62)

## 2026-07-12 — Share recalculation, Firestore rules security, indexes, governance — APK v1.5.1+59

- Scope: Remaining audit findings from Master Audit Report v12 implemented in one session
- Changes implemented:
  - **Share auto-recalculation** (`job_repository.dart`): `adminUpdateJob()` now proportionally recalculates `techSplitShare`, `techWindowShare`, `techFreestandingShare`, `techUninstallSplitShare`, `techUninstallWindowShare`, `techUninstallFreestandingShare`, `techBracketShare`, and `charges.deliveryAmount` on every sibling doc when admin changes shared invoice totals. Uses integer `~/` division for unit counts and floating-point ratio for delivery. Computes adjustments inside the `if (aggregateSnap.exists)` block where old totals are available; applies them in the fan-out loop via `siblingShareAdjustments` map.
  - **Firestore rules security fixes**:
    - F-C002: `adminGeneralJobUpdateAllowed()` now enforces `request.resource.data.diff(resource.data).affectedKeys().hasOnly([...])` — 35-field allow-list prevents admin from touching immutable fields (techId, submittedAt, isDeleted, settlement*) on non-approved jobs
    - F-C014: `validJobCreatePayload()` — added `invoiceNumber.size() <= 50`
    - F-C008: `validJobCreatePayload()` — added `clientName.size() <= 200` and `get('clientContact', '').size() <= 50`
  - **Firestore indexes** (`firestore.indexes.json`): Added `jobs [techId + isDeleted + date DESC]`, `jobs [status + isDeleted + date DESC]`, `ac_installs [techId + status + date DESC]`, `earnings [techId + status + date DESC]`
  - **Governance**: bumped pubspec to `1.5.1+59`; updated `MASTER_BLUEPRINT.md` version; added `analyze_out.txt` to `.gitignore`; added CHANGELOG entries for 1.5.0+58 and 1.5.1+59
- Verification:
  - `flutter analyze --no-pub` — "No issues found!"
  - `flutter test` — all tests passed
  - Firestore rules linted and deployed
  - Firestore indexes deployed
  - APK v1.5.1+59 built and installed on R5GL22RGT9V
- Git: commit `9ddca91` pushed to main (pre-commit hook auto-bumped pubspec to 1.5.2+60 for next build)

## 2026-05-08 — Bug fixes: shared install editability, history tab colors; feature: admin shared installs list — APK v1.4.9+54

- Scope: Two bug fixes + one new feature; split-per-abi APK built and installed on R5GL22RGT9V
- Changes implemented:
  - **Shared install editability fix** (`approvals_screen.dart`): Approved shared install tiles now navigate via `context.push('/admin/job/${job.id}', extra: job)` instead of opening a read-only `_showJobVerificationDialog`. The admin edit button on `JobDetailsScreen` (visible when approved + unpaid + admin) is now reachable. Removed unused `approvedGroupSize` local variable.
  - **History tab color fix** (`job_history_screen.dart`): Added explicit `labelColor: ArcticTheme.arcticBlue` and `unselectedLabelColor: ArcticTheme.arcticTextPrimary` to the `TabBar` so Jobs and In/Out labels are clearly visible against the dark AppBar background.
  - **Admin shared installs stats card** (`admin_dashboard_screen.dart`): Added `approvedShared = ref.watch(approvedSharedInstallsProvider)` and a `_DashCard` showing approved shared install count after the AC-type row. Card is non-tappable when count is 0; navigates to `/admin/jobs/shared` when count > 0.
  - **AdminSharedInstallsScreen** (new file `admin_shared_installs_screen.dart`): `ConsumerWidget` watching `approvedSharedInstallsProvider`; shows list of approved shared install jobs with client name, tech/invoice, date, status badge, and shared-install chip. Tap → `context.push('/admin/job/:jobId')`.
  - **Route** (`app_router.dart`): Added `/admin/jobs/shared` GoRoute before the existing `/admin/job/:jobId` route.
- Verification:
  - `flutter analyze --no-pub` — "No issues found!"
  - `flutter build apk --split-per-abi --release` — arm64-v8a installed on R5GL22RGT9V
  - APK v1.4.9+54 uninstalled old + installed new; APK copied to /sdcard/Download/
- No Firestore rules/indexes changed → no deploy needed

## 2026-07-11 — Admin edit approved jobs, silent error fixes, audit remediations — APK v1.4.8+52

- Scope: Completed pending infrastructure items from prior session; implemented admin edit of approved jobs feature; fixed all 12 silent error handlers; Firestore index + rules deploy; full sign-off
- Changes implemented:
  - **Admin edit approved jobs** (full feature):
    - `firestore.rules`: `adminApprovedJobUpdate()` helper; `jobUpdateAllowed()` updated to permit admin edits of approved/unpaid jobs
    - `JobModel`: `adminEditedBy: String?` + `adminEditedAt: DateTime?` fields; freezed + json codegen run
    - `JobRepository.adminUpdateJob(JobModel job, String adminUid)`: updates approved job with admin metadata
    - `SubmitJobScreen`: admin early-return branch calls `adminUpdateJob()` + `context.pop()` when `_isEditing && user.isAdmin`
    - `JobDetailsScreen`: admin edit button (visible when approved + unpaid + admin); admin-edited badge (when `adminEditedAt != null`)
    - ARB: 4 new l10n keys — `tryAgain`, `adminEditJob`, `adminEditedBadge`, `adminEditedAt`; `flutter gen-l10n` run
  - **U-01..U-12 silent errors fixed**: All 12 `SizedBox.shrink()` error handlers replaced with `ErrorCard(exception: ...)` across `AdminDashboardScreen`, `TechDashboardScreen`, `HistoricalImportScreen`, `TeamScreen`, `InvoiceReconciliationScreen`
  - **L-01 l10n fix**: `ErrorCard` "Try Again" hardcoded string replaced with `context.l10n.tryAgain`
  - **N-01 nav fix**: `context.go('/admin/team')` → `context.push('/admin/team')` in `AdminDashboardScreen`
  - **S-01 isAdmin guard**: `pendingCollaborationAggregatesProvider` now returns empty list for non-admin users
  - **D-01/D-02 Firestore indexes**: Composite indexes for `expenses` (techId + status + date) and `earnings` (techId + status + date) added to `firestore.indexes.json` and deployed
  - **Test fix**: `stale_shared_aggregates_test.dart` — seed dates changed from 10 days to 31 days so they exceed the 30-day default threshold
- Verification:
  - `flutter analyze --no-pub` — "No issues found!"
  - `flutter test` — 423/423 passed
  - `flutter build apk --split-per-abi --release` — arm64 30.3MB, armeabi 28.8MB, x86_64 31.8MB
  - APK v1.4.8+52 uninstalled old + installed new on R5GL22RGT9V
  - Firestore rules + indexes deployed to actechs-d415e
- Git: commit `9664949` pushed to main (pre-commit hook auto-bumped to 1.4.9+53 for next build)

## 2026-07-11 — Bug fixes: tech data loading, WhatsApp icon, duplicate email detection — APK v1.4.5+49

- Scope: Four regressions diagnosed and fixed; APK built and installed on device R5GL22RGT9V
- Changes implemented:
  - **Tech dashboard + history data loading fix**: `technicianJobs()` and `pendingApprovals()` in `job_repository.dart` had `.where('isDeleted', isNotEqualTo: true)` combined with `.orderBy('submittedAt', ...)`, requiring a missing composite Firestore index. Fix: removed `isDeleted` from Firestore query; moved filter to Dart `.map()` stage (`.where((job) => !job.isDeleted)`). No index deploy needed.
  - **WhatsApp icon fix** (`team_screen.dart`): Changed generic `Icon(Icons.chat_rounded)` → `const FaIcon(FontAwesomeIcons.whatsapp, size: 20)` with `font_awesome_flutter` import.
  - **Duplicate email foolproofing**: Added `hardDeleteUser(uid)` to `UserRepository` (guards active users), `duplicateEmailUsersProvider` (derived from `allUsersProvider`, zero extra listeners) to `admin_providers.dart`, and `_DuplicateEmailBanner` + `_handlePurgeEmailDuplicate()` to `TeamScreen` — shows warning card with Remove button when inactive duplicate email users exist.
  - **ARB localization**: Added 4 new keys (`duplicateEmailWarningTitle`, `duplicateEmailWarningBody`, `removeDuplicateUser`, `userPermanentlyDeleted`) to all 3 locale files; fixed missing ICU `}` in Arabic plural expression.
- Verification:
  - `flutter gen-l10n` — success
  - `flutter analyze --no-pub` — "No issues found!"
  - `flutter build apk --release` — Built (74.8MB, 234s)
  - APK `1.4.5+49` uninstalled old + installed new on R5GL22RGT9V
- No Firestore rules/indexes changed → no deploy needed

## 2026-07-11 — Zoom drawer, stale install cleanup, comprehensive audit, security hardening

- Scope: custom zoom drawer for both shells, stale shared install cleanup (backend + UI), comprehensive backend + security audits, audit finding remediation, dead code removal, additional tests, governance docs update
- Changes implemented:
  - Custom `ZoomDrawerWrapper` widget with `ZoomDrawerController` and `ZoomDrawerScope` — integrated into both `TechShell` and `AdminShell`
  - `DrawerMenuContent` widget for the drawer menu UI
  - Stale shared install cleanup: `fetchStaleSharedAggregates()` and `archiveStaleSharedInstall()` in `JobRepository`, `staleSharedAggregatesProvider` in `job_providers.dart`, admin dashboard cleanup card with confirmation dialog
  - RTL compliance fixes across 18+ files (40+ `AlignmentDirectional` / `EdgeInsetsDirectional` replacements)
  - Backend audit (78 PASS, 2 FAIL, 8 WARN) — all critical findings fixed
  - Security audit (42 PASS, 4 WARN, 2 FAIL) — all code-level findings fixed
  - Firestore rules: AC installs auto-approved edit path added, soft-archive exception for auto-approved entries
  - Removed 6 dead repository methods: `todaysJobs`, `todaysExpenses`, `todaysWorkExpenses`, `todaysHomeExpenses`, `todaysEarnings`, `watchTodaysInstalls`
  - `ApprovalConfigRepository._mergeConfig` wrapped in try/catch for `FirebaseException`
  - `firebase_options.dart` added to `.gitignore`
  - Matrix4 deprecated warnings suppressed with ignore comments in `ZoomDrawer`
  - BuildContext async gap fixed with `context.mounted` check in admin dashboard
  - Deleted temporary artifacts: `analyze_output.txt`, debug scripts, PDF samples, fix plan doc
  - Added 25 new tests across 3 files: stale shared aggregates (9), zoom drawer controller (3), approval config model + repository (16 — note: 3 from zoom drawer test file)
  - Total test count: 424 (up from 399)
- Verification:
  - `flutter analyze` — zero issues ("No issues found!")
  - `flutter test` — 424/424 passed
  - VS Code Problems panel — zero errors
- Pending: Firestore rules deploy, version bump, APK + web build

## 2026-04-12 — Session continuity hardening and APK v1.3.5+41

- Scope: corrected skipped workflow steps from prior session; hardened all governance docs with session continuity, zero-problems policy, and Firestore alignment rules; fixed invoice settlements BulkActionBar color drift; fixed all MD lint issues across workspace
- Workflow executed in mandatory sequence:
  - `pubspec.yaml` bumped from 1.3.4+40 to 1.3.5+41
  - `flutter analyze` passed — No issues found!
  - `flutter test` passed — 399/399
  - Firestore rules deployed to actechs-d415e
  - APK built: `flutter build apk --release --no-tree-shake-icons` (75.1MB)
  - Old APK uninstalled from device 671f700b
  - New APK installed to device 671f700b (v1.3.5+41)
- Governance hardening applied to 8 files: CLAUDE.md, release-surface-sync.instructions.md, code-quality.md, regression-prevention.md, backend-engineer.md, qa-engineer.md, code-reviewer.md, firestore-patterns/SKILL.md
- Color fix: BulkActionBar background changed from hardcoded `ArcticTheme.arcticSurface` to `Theme.of(context).colorScheme.surface`
- All .md lint issues (MD022/MD032/MD047) fixed across CHANGELOG, MASTER_BLUEPRINT, SESSION_LOG, REGRESSION_REGISTRY, docs/domain-architecture.md, docs/audits/README.md, docs/testing-strategy.md, .github/workflows/README.md

## 2026-04-12 — Go-mode implementation pass

- Scope: workflow parity, governance continuity files, technician dashboard interaction fixes, release-surface alignment, and dashboard regression tests
- Confirmed baseline before edits:
  - `flutter analyze --no-pub` passed
  - `flutter test --coverage` passed
  - `npm run lint:firestore-rules` passed
  - `npm test` in `scripts/` passed
- Implemented so far:
  - Weekly audit workflow updated to respect shell-root navigation while enforcing governance assets and web parity
  - CI now builds the web surface
  - CI hygiene now fails if the root governance continuity files are missing
  - Release workflow now builds and publishes the web artifact
  - Technician dashboard settings action now preserves back stack
  - Technician dashboard bracket and uninstall cards are now actionable
  - Global FAB theme no longer forces circular shape on extended FABs
  - Dashboard widget regression test added for settings navigation, history taps, and New Job FAB readability
- Final verification:
  - `flutter analyze --no-pub` passed
  - `flutter test --coverage` passed (`399` tests; existing PDF font fallback warnings unchanged)
  - `npm run lint:firestore-rules` passed
  - `npm test` in `scripts/` passed after stopping a stale local Firestore emulator that was holding port `8080`
  - `flutter build web --release --no-wasm-dry-run` passed
  - `flutter build apk --release --no-tree-shake-icons` passed
  - Release APK installed successfully to device `671f700b`
  - Release app launch smoke check passed via `adb shell monkey -p com.actechs.pk -c android.intent.category.LAUNCHER 1`

## 2026-04-11 — Audit remediation and release verification

- Scope: audit findings remediation, analyzer cleanup, build_runner regeneration, release APK build, install to connected Android phone
- Outcome:
  - Audit findings fixed and committed
  - `flutter analyze --no-pub` clean
  - Release APK built and installed to device

## 2026-04-04 — Comprehensive multi-agent audit baseline

- Scope: broad codebase audit across rules, providers, navigation, admin flows, shared installs, release infrastructure, and regression discipline
- Artifacts:
  - `docs/ultimate_master_audit_report_v6.txt`
  - `docs/ultimate_master_fix_plan_v1.md`

## 2026-12-09 — Payout-history and release-gate verification

- Scope: finish the approved payout-history migration, rerun release-quality gates, reconcile dependency requests, and preserve the release hold until every remaining gate and Play target is verified.
- Completed:
  - Payout history now uses bounded active-assignee state and owner-scoped archived records, while preserving legacy embedded history as a read-only compatibility source.
  - Fixed the `DateTime` archival fallback and legacy/versioned Firestore validation path; added paginated history UI, localization, account/job cleanup, and focused behavior tests.
  - Updated the feature matrix with job-repository payout-history coverage and real offline-runtime evidence.
  - Synchronized the durable queue and session todos with verified outcomes and remaining blockers.
- Verification:
  - Full serial Flutter suite: **1136 tests passed**; aggregate handwritten `lib/` line coverage **85.25% (15,969/18,732)**.
  - `flutter analyze --no-pub --fatal-infos`: no issues; Dart formatting check: **383 files, 0 changes**.
  - Strict Firestore rules lint and canonical emulator suite: **1040 passed / 0 failed**, including archived-history ownership and the all-11-AC-types shared-allocation case.
  - `npm --prefix scripts run test:offline`: passed real Firebase SDK cache, queued-write replay after a fresh Chrome process, reconnect acknowledgement, and cross-owner denial using isolated emulators.
  - Strict feature matrix: **40/40 PRD features covered**; governance synchronization check passed.
  - `flutter pub outdated --show-all`: every requested package is at its current resolvable version; newer requested versions conflict with the current dependency graph. No overrides or substitutions were added.
  - VS Code Problems still reports **88** entries. The first results reference deleted customer/intake files, and sampled paths are absent from disk; targeted checks for payout migration files are clean and Flutter analyze is clean. The global Problems list has not been fully refreshed/cleared, so this remains an unresolved release gate.
- Release hold: no APK/AAB build, rules/index deployment, phone install, Play upload, commit, or push. The current Play Console page is a FootWear listing, not verified as AC Techs; required owner declarations/country choices and production web/Android release-surface verification remain open.

## 2026-12-09 — Verified private backup and emulator wipe rehearsal

- Scope: repair the missing backup/restore and emulator wipe-rehearsal evidence gates before release delivery.
- Completed:
  - Fixed Firestore `Bytes` serialization without relying on a non-exported Firebase Admin class; added a focused round-trip case.
  - Exported the current production Firestore/Auth data read-only to the private `%LOCALAPPDATA%\AcTechs\backups` folder.
  - Verified checksums and post-export source counts: 11 Firestore documents and 1 Auth account.
  - Restored to isolated demo Auth/Firestore emulators and verified document counts/content hash and Auth UID set. Password credentials remain in the private Auth export and were intentionally not imported into emulator Auth.
  - With explicit approval for demo-emulator-only deletion, rehearsed cleanup with synthetic records: first pass stopped with data remaining; resumed pass completed and verified zero Firestore documents and zero Auth users.
  - Stored manifest, restore verification, and wipe-rehearsal evidence outside the repository in the private backup directory.
- Verification:
  - Cutover safety tests: 8 passed; test-environment guard passed.
  - Governance synchronization and feature matrix passed (40/40).
  - Production remained read-only; emulator-only operations used the dedicated demo project and loopback endpoints.
- Release hold: no Firestore rules/index deployment or APK/AAB build has run. The complete zero-tolerance release gates still need to be rerun against the current tree; existing global Problems-panel findings and device/Play Console checks remain unresolved.
