# AC Techs — Solo AC Business Manager

## Source of truth

- Binding decision: [D-008](../docs/governance/DECISION_REGISTER.md) (solo model). Plan: [SOLO_MODEL_PLAN.md](../docs/governance/SOLO_MODEL_PLAN.md). Cross-agent contract (paths, models, rules, routes): [SOLO_CONTRACT.md](../docs/governance/SOLO_CONTRACT.md).
- Workflow: [MODERNIZATION_GOVERNANCE.md](../docs/governance/MODERNIZATION_GOVERNANCE.md). Regressions: [REGRESSION_REGISTRY.md](../REGRESSION_REGISTRY.md). Release gates: [ZERO_TOLERANCE_SIGNOFF.md](../docs/governance/ZERO_TOLERANCE_SIGNOFF.md). Quotas: [FIREBASE_SPARK_SAAS_LIMITS.md](../docs/governance/FIREBASE_SPARK_SAAS_LIMITS.md).
- Check the decision register before any cross-cutting change. Link to canonical docs; never copy their rules here.
- Old role-based code is mirrored read-only in `D:\AcTechs_pre_solo_backup`. Use it as reference only.

## Product

Anyone registers with email and password and owns one **private account**. The owner records daily AC installs, ingests daily invoices from companies, tracks job status and manual payment, and keeps a personal cash ledger. Everything former admins and technicians did lives in one interface.

- **Technicians are roster profiles** (name + Pakistan/Saudi phones), not accounts. A job's technician can be reassigned at any time with an append-only history.
- There are no roles, approvals, workspaces, supervisors, superadmin, settlement handshake, shared-install teams, month-closure notices, or zoom drawer. Do not reintroduce them or their vocabulary (admin, approval, tenant, settlement).
- Languages: English, Urdu (RTL), Arabic (RTL). Western digits `0-9` everywhere.

## Stack

Flutter (Android + Web), Firebase Spark only (Auth + Firestore, no Functions, no Storage), Riverpod 3.x, GoRouter, Freezed + json_serializable, Material 3 dark with arctic blue seed `#00D4FF`, fl_chart, excel + share_plus, ARB l10n. Package `com.actechs.pk`, Firebase project `actechs-d415e`.

## Commands

- `flutter analyze`, `flutter test`, `flutter gen-l10n`, `dart run build_runner build --delete-conflicting-outputs`
- `flutter build apk --release --split-per-abi --no-tree-shake-icons`, `flutter build web --release`
- Rules lint and emulator tests: `npm run lint:firestore-rules` and `npm test` in `scripts/`

## Architecture

- `lib/features/<feature>/{data,domain,presentation,providers}`; shared code in `lib/core/` (theme, widgets, utils, models, constants). Check `lib/core/utils` and `lib/core/widgets` before writing anything new.
- **Data** lives only under `users/{uid}/…`; paths come from `OwnerPaths`, collection names from `AppConstants.*`. Ownership is structural: no `get()` in rules.
- **Providers**: every repository provider is built from `ownerPathsProvider` and invalidated on sign-out; stream providers return empty when `ownerUidProvider` is null. See [state-management](rules/state-management.md).
- **Domains** stay separate: jobs (`JobModel`), owner ledger (`expenses`/`earnings`, see [owner-ledger](rules/owner-ledger.md)), AC installs (`AcInstallModel`). A job holds no ledger sub-documents.
- **Errors**: repositories throw `AppException` subclasses; raw Firebase text never reaches the UI.
- **Offline**: Firestore persistence on; `connectivity_plus` for detection.

## Navigation

Single `AppShell` (`StatefulShellRoute.indexedStack`), 5 tabs in order: **Today, Jobs, Invoices, Money, More**. More opens Technicians, Companies, Reports, Import, Reconciliation, Received Invoices, Settings. Tablet/desktop use `NavigationRail`.

- The bottom bar is **floating and auto-hiding**. Every screen must respect its inset through `ShellInsets` and `AppScaffoldBody`; FABs and sticky actions position from `ShellInsets`, never ad-hoc padding.
- `context.go` only for tab changes and auth redirects; `context.push` for detail/edit routes; never `Navigator.push`.
- Shell-root back handling uses `ShellBackNavigationScope`. Route list: [SOLO_CONTRACT.md](../docs/governance/SOLO_CONTRACT.md) section 4. Details: [ui-conventions](rules/ui-conventions.md).

## Domain rules (summary; canonical files linked)

- **Jobs**: lifecycle `open → completed | partial | postponed | cancelled` plus an independent manual `paymentStatus` (`unpaid`/`paid`, `paidAt`). Bulk "mark month paid" uses batches ≤ 400. Reassignment writes `assignmentLog` in the same transaction as the field change.
- **Invoice claims**: transactional; `InvoiceUtils` normalization is **FROZEN**. See [invoice-claims](rules/invoice-claims.md).
- **Spark budget**: ≤ 40 reads and ≤ 15 writes per active user per day, `limit()` on every query, no per-day listeners. See [firebase](rules/firebase.md).
- **Rules**: owner subtree, `email_verified` writes, key allow-lists, no `get()`. See [firebase](rules/firebase.md).
- **WhatsApp**: a `wa.me` button with the WhatsApp icon (never an SMS icon) using the normalized E.164 number. Phones are PK (+92, default) or SA (+966).
- **Numerals/Excel**: [numerals-and-excel](rules/numerals-and-excel.md).
- **Code quality and regressions**: [code-quality](rules/code-quality.md), [regression-prevention](rules/regression-prevention.md).

## Workflow

- **Zero problems**: `flutter analyze` must print "No issues found!", and the Problems panel must be clean for every file type (`.dart`, `.md`, `.yaml`, `.json`, `.js`, `.rules`). One issue is a hard stop.
- **Session start**: read `SESSION_LOG.md`, `MASTER_BLUEPRINT.md`, and the active todo list; resume the interrupted step before adding work. At the end update `SESSION_LOG.md`, `CHANGELOG.md`, and `MASTER_BLUEPRINT.md` (when a build ships).
- **Tests**: every feature needs behavior tests; rules changes need positive and negative emulator coverage; keep ≥ 85% aggregate `lib/` line coverage ([testing-strategy](../docs/testing-strategy.md), `scripts/coverage_scope.json`).
- **Release**: bump `pubspec.yaml` versionName and versionCode (always increasing), update the `whats_new_dialog.dart` changelog map (en/ur/ar), `MASTER_BLUEPRINT.md`, and `CHANGELOG.md`; build; analyze; test. Surface sync: [release-surface-sync](../.github/instructions/release-surface-sync.instructions.md).
- **Play delivery**: Android App Bundle for Play, `in_app_update` flow (flexible by default, immediate when a release is marked critical), monotonic versionCode. Device installs: uninstall first, then install (never `install -r`).
- **Never** deploy rules/indexes, reset or flush production data, or release/install without explicit instruction and passed gates (D-004). Rules and indexes deploy before any build that relies on them.
- Large files (> 800 lines) follow the REG-018 protocol in [code-quality](rules/code-quality.md).
