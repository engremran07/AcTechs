# MASTER_BLUEPRINT

## Snapshot

- Project: AC Techs
- Date: 2026-09-23
- Current app version: 2.8.3+130
- Release surfaces: Android APK and Flutter web
- Backend: Firebase Auth, Cloud Firestore, Hosting, App Check

## Product domains

| Domain | Collections | Models | Feature ownership |
| --- | --- | --- | --- |
| Jobs | `jobs`, `invoice_claims`, `shared_install_aggregates` | `JobModel`, `SharedInstallAggregate` | `lib/features/jobs/` plus technician/admin presentation |
| In/Out | `expenses`, `earnings` | `ExpenseModel`, `EarningModel` | `lib/features/expenses/` |
| AC installs | `ac_installs` | `AcInstallModel` | `lib/features/expenses/` |

These domains are intentionally separate. Expense and earning data never live inside a job document, and job-domain providers are not used by In/Out screens.

## Navigation model

- Technician shell routes are root tabs: `/tech`, `/tech/submit`, `/tech/inout`, `/tech/history`, `/tech/reports`
- Admin shell routes are root tabs: `/admin`, `/admin/approvals`, `/admin/analytics`, `/admin/team`
- Detail or pushed routes must preserve back stack with `context.push()` or `context.pop()`
- Shell-root tab changes use `context.go()`

## State and data rules

- Firestore access belongs in repositories
- Riverpod `StreamProvider` is used for real-time Firestore data; derived day views reuse monthly listeners
- Soft delete is the default for technician-owned records
- User-facing errors come from typed app exceptions or localized feedback helpers

## Security model

- Firestore rules are fail-closed and backed by emulator tests in `scripts/tests/`
- Technician writes require both Firebase Auth and active-user checks
- Admin-only flows stay backed by both route guards and Firestore rules
- Shared-install ownership and settlement transitions are enforced at repository and rules layers

## Release gates

1. `flutter analyze --no-pub`
2. `flutter test --coverage`
3. `npm run lint:firestore-rules` in `scripts/`
4. `npm test` in `scripts/`
5. `flutter build web --release --no-wasm-dry-run`
6. `flutter build apk --release --split-per-abi --no-tree-shake-icons`

## Governance files

- `MASTER_BLUEPRINT.md` — architecture handoff and operating constraints
- `REGRESSION_REGISTRY.md` — previously fixed bugs and their guard rails
- `SESSION_LOG.md` — session-by-session implementation ledger
- `CHANGELOG.md` — human-readable release history

## Current implementation focus

- Supervisor operations: role and company-scope promotion is transactional and audited; live profile changes route supervisors to scoped daily operations, scoped company streams, and real-time daily assignment streams.
- Daily dispatch operations: supervisors now have company-scoped access, daily
  assignments have separate outcomes and approval state, and all mutations write
  append-only history events. Admins and supervisors can edit, assign, approve,
  close, archive, restore, and export daily jobs.
- Final master-audit hardening: daily dispatch rules now enforce schema and
  technician lifecycle transitions; dispatch screens validate input and map
  provider failures to localized messages. Release remains gated by clean
  Firestore expression-budget output and the CI coverage threshold.
- v21 audit: mobile drawer access now covers pushed shell routes, desktop
  operational navigation is expanded, and production APK signing workflows
  fail closed. Remaining v21 blockers are tracked in
  `docs/audits/ultimate_master_audit_report_v21.txt`.

- Monthly Statement subsystem: per-technician, per-month install statement (tech self-view + admin verification view), reachable from Monthly Summary (tech) and Invoice Settlements / Analytics / Team / Admin dashboard (admin); reuses `monthlyJobsProvider` / `filteredAdminJobsProvider` (zero new listeners); pure `StatementBuckets` classifier unit-tested
- Company-level month closure: per-company "Close this month" on the Companies list (complements Settings closure), reuses `monthClosureRepositoryProvider.closeCompanyMonth`
- v17 audit: chartered-accountant money-trail review (`docs/audits/ultimate_master_audit_report_v17.md`)
- v15 Ultimate Master Audit FULLY resolved: all P0/P1/P2 open findings closed
- SETTLE-005 fixed: mounted check after dialog in settlement inbox (REG-021)
- A11Y-003 fixed: all 47 IconButton instances now have tooltip parameters
- PLAY-005 fixed: android:label now uses `@string/app_name` via strings.xml
- GOV-007/008: month-closure and invoice-claims governance rule files created
- Prior session: sign-out isolation (REG-019), AppConstants (REG-020), try-catch, CI version
- Custom zoom drawer navigation integrated into both TechShell and AdminShell
- Stale shared install cleanup feature added to admin dashboard
- Comprehensive backend + security audits completed; all critical findings remediated
- AC installs Firestore rules hardened: auto-approved edit path, soft-archive exception
- 6 dead repository methods removed to reduce unnecessary Firestore listener risk
- 424 tests passing (25 new tests added)
- Zero analyzer issues, zero Problems-panel errors
- Firestore rules pending deploy before APK build

## Known Limitations (accepted trade-offs, reviewed each audit)

| Limitation | Scope | Accepted reason | Added |
| --- | --- | --- | --- |
| Settlement view capped at 200 records | `fetchSettlementCandidates()` | Spark free-tier 50k reads/day; current operation never exceeds 200 unsettled jobs simultaneously | v8 audit |
| Settlement summary capped at 500 records | `fetchSettlementSummary()` | Same Spark tier constraint | v8 audit |
| allJobs() capped at 150 documents | `AdminAllJobsScreen` | Bounded to prevent quota exhaustion; server-side filtering deferred to Blaze tier | v9 audit |
| Phone numbers not retroactively normalized | `UserModel.phone` | One-time migration requires re-saving all technician records; safe to skip until next admin review | v11 audit |

## Supported platforms

- Android 10+ (minSdk = 29) — covers ~92% of active Android devices globally
- Minimum API 28 emulators will fail — test only on API 29+
