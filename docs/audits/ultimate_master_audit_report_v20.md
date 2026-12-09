# AC Techs Ultimate Master Audit v20

Audit date: 2026-09-18
Target source version: 2.7.5+121
Status: implementation kickoff and evidence baseline

## Scope And Truthfulness

This artifact is the current v20 implementation baseline. It is not a claim
that every screen and the full `job_repository.dart` have already been read in
this session. The full-read manifest and remaining work are maintained in the
implementation plan and must be completed before final enterprise sign-off.

The attached v19/v20 findings and governance upgrade are treated as requirements.
Copilot account chat/history synchronization is explicitly excluded: cross-account
history sharing belongs to Copilot/GitHub service infrastructure and would violate
account isolation. Project continuity is implemented through repository governance,
session logs, audit artifacts, and machine-checked metadata instead.

## Verified Implementation In This Pass

- Desktop admin navigation now exposes Device Intake, Daily Dispatch, and Received
  Invoices alongside existing operational routes.
- Device Intake now supports one-by-one manual entry for company, invoice, client
  name, client phone, location, device description, and selected intake date.
- `DeviceIntakeModel` has a first-class, backward-compatible `location` field with
  serialization and `copyWith` coverage.
- `DeviceIntakeRepository.saveManualIntake()` performs deterministic single-row
  upsert using the existing company/invoice identity contract.
- Device Intake reconciliation displays the stored location.
- Device Intake Firestore create/update rules now validate schema, identity,
  status, timestamps, and soft-delete invariants; hard delete is denied.
- Governance synchronization checker added at
  `scripts/tests/governance_sync_check.js`.
- `npm run check:governance` is available and passes for the current synchronized
  metadata.
- Governance check is wired into CI analysis and weekly audit workflows.
- Release metadata synchronized to `2.7.5+121` across pubspec, changelog,
  blueprint, session log, and localized What's New entries.
- Audit index includes v14-v17, the September enterprise audit, and this v20
  artifact.

## Verified Checks

- `flutter analyze --no-pub`: passed after the implementation slice.
- Manual Device Intake model test: 3 tests passed.
- Existing focused model/export/intake tests passed before the latest metadata
  and governance edits.
- `npm run check:governance`: passed after correcting the checker regex.
- Firestore rules strict lint passed after the Device Intake rule hardening.
- Expanded Firestore emulator suite includes daily Device Intake and Daily
  Dispatch authorization tests; the inner suite passes. Existing negative-rule
  cases still emit expression-budget warnings, so zero-tolerance release sign-off
  remains blocked until that warning policy is resolved.
- Current full Flutter suite passes 509/509, but the generated coverage artifact
  measures 15.02% line coverage (3,792/25,242), below the repository's enforced
  80% CI/audit floor. APK/Web deployment and commit/push are blocked until the
  coverage policy is satisfied or explicitly revised by the project owner.

## P0/P1 Release Blockers Still Open

1. Full v20 read of all remaining admin and technician screens, Android native
   code, and the complete `job_repository.dart` is still required.
2. Firestore emulator output has historically reported expression-budget warnings
   in negative rule cases. The inner runner may report success, but zero-tolerance
   policy requires eliminating or explicitly resolving this warning noise.
3. CI coverage policy is 80%; local coverage must be measured with `lcov` and
   either raised through meaningful tests or changed through an explicitly approved
   governance decision. It must not be silently waived.
4. Daily dispatch still needs a localized structured failure-reason picker and
   dedicated rules emulator tests for create, isolation, transitions, reason
   requirements, name-only denial, reassignment, and archive behavior.
5. Admin In/Out update branches require full schema/diff review; this remains an
   audit finding until the relevant rules and tests are read and hardened.
6. Release workflows still require review for fail-closed production signing,
   App Check consistency, artifact/version checks, and actual CI failure logs.

## Full-Read Manifest Required For Final v20

### Governance and Release

- `IMPLEMENTATION_PLAN.md`
- `REGRESSION_REGISTRY.md`
- `.claude/rules/**`
- `.github/instructions/**`
- `.github/workflows/**`
- `.github/prompts/audit.prompt.md`
- `docs/governance/ZERO_TOLERANCE_SIGNOFF.md`
- release scripts and hooks

### Routing and Shells

- `lib/routing/app_router.dart`
- `lib/features/technician/presentation/tech_shell.dart`
- `lib/features/admin/presentation/admin_shell.dart`
- `lib/core/widgets/shell_back_navigation_scope.dart`
- `lib/core/widgets/drawer_menu_content.dart`
- `lib/core/widgets/zoom_drawer.dart`
- router and shell tests

### Admin

- dashboard, approvals, analytics, companies, team, all jobs, shared installs,
  settlements, reconciliation, received invoices, flush, historical import,
  device intake, daily assignments
- all corresponding repositories, providers, import/reconciliation engines, and
  tests

### Technician

- submit job, details, history, reports, settlement inbox, dashboard, profile,
  assigned daily invoices, In/Out, AC installations, summaries, statements
- all corresponding repositories, providers, models, and tests

### Core, Security, Native, And Web

- complete `lib/features/jobs/data/job_repository.dart`
- all providers and models touching settlement/shared-install/invoice claims
- complete `firestore.rules` and `firestore.indexes.json`
- Android Kotlin MethodChannels, Gradle, manifests, App Check, web CSP/manifest
- Excel/PDF/share services and localization parity

## Required Final Deliverables

- Full-read v20 closure matrix with evidence and line anchors.
- Updated regression registry for every fixed issue.
- Scope-drift checker for router paths versus audit prompt coverage.
- Emulator tests for every new/changed Firestore rule.
- Screen-by-screen admin/technician state and accessibility matrix.
- Provider/listener/free-tier budget inventory.
- CI governance, signing, App Check, and artifact consistency gates.
- Final 25-gate release sign-off with web and APK built from the same source tree.
