# AC Techs - Master Continuation Plan

Last updated: 2026-09-22
Current source version: 2.7.8+124
Repository: d:\AcTechs
Firebase project: actechs-d415e
Package: com.actechs.pk
Release surfaces: Android split-ABI APK + Flutter Web Hosting

## Purpose

This file is the handoff source of truth for the next AI/account. It consolidates
pending implementation work, current todo state, verified results, release
blockers, architecture decisions, and exact next actions. Do not assume that a
passing Flutter test run means the Firestore release is safe: the rules emulator
must also pass without expression-budget failures.

## Current Executive Status

Status: IMPLEMENTATION IN PROGRESS - NOT RELEASE SIGNED OFF.

The app has substantial completed work, but the final APK/web/rules release is
blocked by two hard gates:

1. Scoped coverage is far below the checked-in contract.
2. Firestore rules still exceed the fixed 1,000-expression evaluator limit on
   realistic denied writes.

Do not deploy the current rules, build an APK against them, or claim Hosting and
APK synchronization until both gates are resolved or an explicitly approved
release-policy change is made by the project owner.

## Current Todo State

- [ ] Inventory current rules and auth architecture
- [ ] Implement low-complexity rules branches
- [x] Add correction audit persistence - expense and earning repositories now use transactions and append history
- [ ] Reduce listener and quota pressure
- [ ] Run full validation and coverage
- [ ] Build deploy and sign off
- [ ] Commit and push verified changes

## Verified Current Checks

Passed:

- `flutter analyze --no-pub` - clean, no issues found.
- Expense-domain tests - 27/27 passed after Auth injection fix.
- Focused job/shared-install regression suite - 17/17 passed in the prior pass.
- Widget suite - 23/23 passed in the prior pass.
- Full Flutter suite before the latest correction-history slice - 519/519 passed.
- `node scripts/tests/governance_sync_check.js` - passed.
- `node scripts/tests/test_environment_guard.js` - passed.
- `scripts/.env` is ignored and is not tracked.
- Strict Firestore lint - passed.
- Hosted privacy policy endpoint responded successfully.
- Web App Check release path now fails closed when the key is missing.
- Release APK workflows now reject missing production signing credentials.

Failed or incomplete:

- `node scripts/coverage_gate.js` - failed at 25.41% scoped coverage:
  - domain-data-state: 48.03% / required 100%
  - presentation: 13.26% / required 85%
  - shared-ui: 16.90% / required 85%
- `Set-Location scripts; npm test` - strict runner exits non-zero because the
  Firestore evaluator reaches the fixed maximum of 1,000 expressions.
- Firestore rules functional scenarios reach `Daily operations rules tests
  passed`, but the strict runner correctly rejects the expression-budget output.
- No new APK or web build has been produced for v2.7.8+124.
- No Firestore rules or Hosting deployment was made for the current unapproved
  rules state.
- No commit or push was made.
- Full mobile/browser screenshot verification of all screens/locales has not
  been completed.

## Important Firestore Facts

The free Spark quota and rules evaluator limits are different:

- Spark daily free quota: 50,000 reads, 20,000 writes, 20,000 deletes.
- Spark storage: 1 GiB.
- Spark outbound transfer: 10 GiB/month.
- Security Rules maximum expressions per request: 1,000.
- Security Rules document access calls: 10 per single request/query and 20 for
  multi-operation requests, with the per-operation limit still applying.

The 1,000-expression limit is not a daily quota and cannot be increased. It is
not solved by waiting, enabling a larger free-tier quota, or increasing a daily
limit. The permanent solution is a smaller rules decision tree and bounded
listener/query usage.

Official references:

- [Firestore quotas](https://firebase.google.com/docs/firestore/quotas)
- [Firestore security rules conditions](https://firebase.google.com/docs/firestore/security/rules-conditions)

## Changes Already Implemented In This Workstream

### Navigation and frontend

Files:

- `lib/core/widgets/zoom_drawer.dart`
- `lib/core/widgets/shell_back_navigation_scope.dart`
- `lib/core/widgets/drawer_menu_content.dart`
- `lib/features/admin/presentation/admin_shell.dart`
- `lib/features/technician/presentation/tech_shell.dart`

Implemented:

- Shared mobile drawer trigger for shell routes without a screen-level AppBar
  menu button.
- Drawer-first back behavior: an open drawer closes before a pushed route pops.
- Mutable ZoomDrawerController because `didUpdateWidget` can replace the
  external controller.
- Admin mobile NavigationBar selection is clamped to its four valid tabs.
- Technician desktop rail exposes statement, profile, and daily assignments.
- Admin desktop drawer exposes shared-install and statement routes.
- Mobile drawer exposes technician statement/profile and admin shared-install /
  statement routes.

### Release/security workflow hardening

Files:

- `.github/workflows/build-apk.yml`
- `.github/workflows/release.yml`
- `lib/main.dart`

Implemented:

- Production web builds fail closed if `FIREBASE_APP_CHECK_WEB_KEY` is missing.
- Release APK workflows fail closed if the production keystore is missing.
- Manual APK workflow includes governance and scoped coverage gates.
- Version metadata was bumped to `2.7.8+124` before release preparation.
- CHANGELOG, MASTER_BLUEPRINT, SESSION_LOG, and tri-lingual What's New were
  synchronized for 2.7.8.

### Job invoice correction

File:

- `lib/features/jobs/data/job_repository.dart`

Implemented:

- Technician invoice edit reconciliation releases the old claim and reserves
  the new claim transactionally.
- Focused shared-install/job tests cover this behavior.

### Expense and earning correction audit persistence

Files:

- `lib/features/expenses/data/expense_repository.dart`
- `lib/features/expenses/data/earning_repository.dart`
- `firestore.rules`

Implemented in the latest pass:

- `updateExpense()` reads the prior document and updates the document plus a
  history event in one Firestore transaction.
- `updateEarning()` does the same.
- History records include `changedBy`, `changedAt`, `action`, `changedFields`,
  `previousValues`, and `newValues`.
- Firebase Auth is optional-injected in repositories so fake-Firestore tests do
  not require Firebase initialization; production providers inject real Auth.
- Expense and earning history rules allow only admins or active authenticated
  owners to create bounded audit records.
- Expense-domain tests pass 27/27.

Still required for this slice:

- Add explicit repository tests that inspect the created history event.
- Add emulator tests for owner history write, other-tech history denial, admin
  correction history, and atomic failure behavior.
- Decide whether corrections need a localized reason field and add it to the
  model/rules/history if product requirements confirm it.

## Root Cause Of The Firestore Rules Failure

`firestore.rules` has large OR trees combining:

- admin updates
- technician pending edits
- auto-approved edits
- soft archive
- admin restore
- date/period locking
- approval-config lookups
- repeated user-document authorization checks
- repeated full payload and field-diff validation

Current helper families involved:

- `isAdmin()` / `isActiveUser()` near the top of `firestore.rules`
- `approvalConfigData()`
- `inOutApprovalRequired()`
- `dateIsUnlocked()`
- `jobUpdateAllowed()`
- `adminJobUpdateAllowed()`
- `technicianJobUpdateAllowed()`
- In/Out update blocks for expenses, earnings, and AC installs
- shared-install and invoice-claim validation helpers

Observed emulator hotspots have included jobs, expenses, earnings, and
`ac_installs`, including denied updates. The strict runner intentionally fails
on any `maximum of 1000 expressions` message.

## Permanent Rules Architecture To Implement

### Phase A - Safe branch isolation

1. Refactor each collection's update rule into explicit operation predicates.
2. Put authorization at the branch boundary exactly once:
   - admin correction/update branch
   - technician pending-edit branch
   - technician auto-approved-edit branch
   - technician archive branch
   - admin restore branch
3. Move cheap checks first:
   - authentication/role
   - ownership
   - document status
   - affected-key allowlist
   - period lock/config reads
   - expensive payload validation last
4. Avoid repeating `isAdmin()`, `isActiveUser()`, `dateIsUnlocked()`, and
   `inOutApprovalRequired()` inside every OR branch.
5. Preserve immediate deactivation behavior while refactoring. Do not remove
   Firestore user-document active checks without a completed claims migration.
6. Run rules lint and the complete emulator suite after each collection slice:
   AC installs, expenses, earnings, then jobs.

The first AC-install refactor was attempted and linted, but the full emulator
suite still exceeded the 1,000-expression limit. It must be treated as
incomplete, not closed.

### Phase B - Authorization claims migration decision

Custom Auth claims can reduce repeated role lookups, but they are not a blind
replacement for active-user Firestore checks:

- Existing users need a trusted migration script.
- Claims must be set by Admin SDK, never by the client.
- Tokens must refresh after role/active changes.
- Deactivation must not leave a stale active claim trusted indefinitely.
- A rollback path is required before production deployment.

Potential implementation files:

- `scripts/setup_users.js` - set role/active claims for seeded users.
- New `scripts/sync_auth_claims.js` - read user documents and set claims for
  all existing Auth users; require service-account credentials and an explicit
  project-id allowlist.
- `firestore.rules` - only switch to claims after migration is run and tested.
- `scripts/tests/firestore_rules_test.js` and related tests - use explicit
  claims in emulator auth contexts.

Do not deploy claim-only rules until all production users are migrated and the
client/token refresh behavior is verified.

### Phase C - Correction workflow

Jobs already have transaction history and invoice-claim reconciliation. Extend
correction coverage to In/Out:

1. Keep ordinary pending edits available to technicians.
2. Keep auto-approved edits available only when approval is disabled.
3. Keep approved records locked when approval is required.
4. Record actor, timestamp, reason, changed fields, and before/after values.
5. Keep archive/restore separate from ordinary corrections.
6. Add emulator tests for every approval-toggle and period-lock state.
7. For identity-sensitive job corrections, preserve invoice-claim transaction
   behavior and prevent duplicate claims.

### Phase D - Listener and Spark-quota reduction

Existing good patterns:

- Day views derive from monthly listeners.
- Soft-delete filtering is done in Dart to avoid unnecessary indexes.
- Settlement/history views are intended to be bounded or one-shot.

Remaining review targets:

- `techExpensesProvider` versus monthly expense streams.
- `techEarningsProvider` versus monthly earning streams.
- `technicianJobsProvider` versus `monthlyJobsProvider`.
- Admin streams for all jobs, pending approvals, transfers, shared installs,
  technicians, companies, pending expenses, and pending earnings.
- `DailyInOutScreen` still has a job-state watch that must be verified and
  removed if it is not strictly required by the In/Out workflow.

Rules:

- Never add an unbounded collection listener.
- Prefer one monthly listener plus derived providers.
- Prefer bounded one-time reads for admin reports.
- Keep settlement reads capped and visible to the admin.
- Measure listener ownership by screen lifetime instead of counting every
  provider globally.

## Release Sign-Off Sequence

Do not skip or reorder this sequence:

1. Resolve rules expression failures.
2. Run `get_errors` on every modified file.
3. Run `dart format` on modified Dart files.
4. Run `flutter analyze --no-pub` and require `No issues found!`.
5. Run `flutter test --coverage`.
6. Run `node scripts/tests/coverage_gate.js` and resolve the scoped contract.
7. Run `Set-Location scripts; npm run lint:firestore-rules`.
8. Run `Set-Location scripts; npm test` and require no expression-budget output.
9. Run code generation only if models changed:
   `dart run build_runner build --delete-conflicting-outputs`.
10. Run `flutter gen-l10n` only if ARB files changed.
11. Confirm governance synchronization.
12. Confirm current version `2.7.8+124` and bump again for any later release.
13. If `firestore.rules` changed, deploy before APK build:
    `firebase deploy --only firestore:rules --project actechs-d415e`.
14. If indexes changed, deploy indexes before APK build.
15. Build web with the production App Check key:
    `flutter build web --release --no-wasm-dry-run --dart-define=FIREBASE_APP_CHECK_WEB_KEY=<key>`.
16. Deploy Hosting:
    `firebase deploy --only hosting --project actechs-d415e`.
17. Verify the live web app in a browser:
    - no indefinite initialization screen
    - login/auth screen reaches a stable state
    - no console auth/Firestore/App Check errors
    - first Flutter frame appears
18. Build split-ABI APK:
    `flutter build apk --release --split-per-abi --no-tree-shake-icons`.
19. Verify release signing and artifact names.
20. If a device is available: uninstall first, then install arm64 APK; never
    use `install -r`.
21. Update SESSION_LOG, CHANGELOG, MASTER_BLUEPRINT, and What's New if the
    release version changed.
22. Run `git status --short`; remove only generated disposable artifacts.
23. Commit only intended changes.
24. Push only after all validation and deployment steps pass.

## Web Authentication Loading Investigation

Known completed fix:

- `auth_repository.dart` emits Firebase Auth state immediately and runs profile
  synchronization with `unawaited()`. This fixed the identified startup deadlock
  where a Firestore profile sync could hold the router on the splash/loading
  screen.

Still required:

- Build the current web release with the real App Check key.
- Deploy it to Hosting.
- Use a browser runtime probe, not just HTTP fetch, to confirm:
  - `flutter-first-frame` occurs.
  - loading overlay disappears.
  - login/auth route becomes interactive.
  - Firebase Auth, Firestore, and App Check produce no fatal console errors.
- Test a fresh incognito session and a returning authenticated session.
- Check service-worker and cache behavior if the old loading shell appears.

## Files And Responsibilities

Rules/security:

- `firestore.rules`
- `scripts/tests/firestore_rules_strict_runner.js`
- `scripts/tests/firestore_rules_test.js`
- `scripts/tests/firestore_rules_settlement_shared_test.js`
- `scripts/tests/daily_operations_rules_test.js`
- `scripts/setup_users.js`

Auth/startup:

- `lib/features/auth/data/auth_repository.dart`
- `lib/features/auth/providers/auth_providers.dart`
- `lib/routing/app_router.dart`
- `lib/main.dart`

Correction data layer:

- `lib/features/jobs/data/job_repository.dart`
- `lib/features/expenses/data/expense_repository.dart`
- `lib/features/expenses/data/earning_repository.dart`
- `lib/features/expenses/presentation/daily_in_out_screen.dart`

Navigation/frontend:

- `lib/core/widgets/zoom_drawer.dart`
- `lib/core/widgets/shell_back_navigation_scope.dart`
- `lib/core/widgets/drawer_menu_content.dart`
- `lib/features/admin/presentation/admin_shell.dart`
- `lib/features/technician/presentation/tech_shell.dart`
- `lib/routing/app_router.dart`

Release/governance:

- `pubspec.yaml`
- `CHANGELOG.md`
- `MASTER_BLUEPRINT.md`
- `SESSION_LOG.md`
- `docs/audits/ultimate_master_audit_report_v21.txt`
- `.github/workflows/build-apk.yml`
- `.github/workflows/release.yml`
- `.github/workflows/deploy-web.yml`
- `docs/governance/ZERO_TOLERANCE_SIGNOFF.md`

## Current Worktree Notes

Existing modified files are intentional work from the audit/release passes,
including navigation, rules, repositories, workflows, governance metadata,
`pubspec.yaml`, and the v21 audit report. Do not revert them wholesale.
Review the current diff before committing.

Generated or disposable files such as emulator logs, coverage output, build
output, and temporary reports may be removed only after confirming they are not
part of an existing audit record. Preserve audit `.txt`/`.md` files and session
records; they are the continuity layer for the next AI account.

## Handoff Rule

The next AI must begin by reading:

1. `plan.md`
2. `SESSION_LOG.md`
3. `MASTER_BLUEPRINT.md`
4. `docs/audits/ultimate_master_audit_report_v21.txt`
5. `.github/instructions/release-surface-sync.instructions.md`
6. `docs/governance/ZERO_TOLERANCE_SIGNOFF.md`

Then re-run only the cheapest discriminating checks before editing:

- `flutter analyze --no-pub`
- `node scripts/tests/coverage_gate.js`
- `Set-Location scripts; npm run lint:firestore-rules`
- `Set-Location scripts; npm test`

Do not build or deploy until the rules runner and coverage contract are green.
