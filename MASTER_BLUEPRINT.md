# MASTER_BLUEPRINT

## Snapshot

- Project: AC Techs (solo model, decision [D-008](docs/governance/DECISION_REGISTER.md))
- Date: 2026-12-11
- Current app version: 3.0.10+6143 (source version; not built or installed)
- Version status: The test device runs 3.0.9/versionCode 8142. The repository
  source version was advanced to 3.0.10+6143 by the monotonic pre-commit hook;
  no 3.0.10 build is claimed. The installed release
  addresses compact-screen Customer Invoices and Historical Import action
  visibility. Its arm64 APK is 47,085,043 bytes and SHA-256
  `bc9b96cc6b0923f6819ebf4f4f3362cf27c13882870fbe435573375e631f218d`;
  D-010 records it as the current owner-approved installed size baseline.
  Details are in [session evidence](SESSION_LOG.md). Hosting and Play were not
  deployed.
- Release surfaces: Android (signed AAB via Google Play, split-ABI APK for
  side-load) and Flutter web on Firebase Hosting
- Backend: Firebase Auth, Cloud Firestore, Hosting, App Check (Spark plan; no
  Cloud Functions, no Cloud Storage)
- Canonical plan: [`docs/governance/SOLO_MODEL_PLAN.md`](docs/governance/SOLO_MODEL_PLAN.md);
  agent contract: [`docs/governance/SOLO_CONTRACT.md`](docs/governance/SOLO_CONTRACT.md)

## Product

Anyone registers with email and password and owns a **private account**. The
owner ingests today's or historical installation/maintenance jobs through one
manual/Excel entry, updates today's job statuses, browses filtered job history,
creates bilingual customer invoices for manually entered customers or selected
jobs, and confirms company receipts before per-technician payouts
([D-009](docs/governance/DECISION_REGISTER.md)).
There are no workspaces,
roles, approvals, supervisors, or platform superadmin.

**Technicians are roster profiles** (name plus one primary phone and optional
extra phones, with worldwide dialing codes), not accounts. Installation jobs
support solo or owner-entered shared allotment; maintenance jobs do not use
shared allotment. Technicians can be reassigned at any time, including after
completion, with an append-only history. Languages: English, Urdu (RTL),
Arabic (RTL); Western digits everywhere.

## Data model

All data lives under `users/{uid}/…`; ownership is structural, so rules need no
`get()` calls and a cross-user query is impossible by path.

| Path | Model | Purpose |
| --- | --- | --- |
| `users/{uid}` | `UserModel` | Profile, language, theme, `deletionState` |
| `users/{uid}/settings/branding` | `AppBrandingConfig` | Report and invoice header/footer |
| `users/{uid}/settings/preferences` | owner preferences | Owner defaults |
| `users/{uid}/technicians/{id}` | `TechnicianProfile` | Roster: name, phones, archived |
| `users/{uid}/companies/{id}` | `CompanyModel` | Client companies and contact details; no company invoice prefix |
| `users/{uid}/jobs/{id}` | `JobModel` | Installation/maintenance record, customer geography, technician snapshots, lifecycle, payment, visits, assignment log |
| `users/{uid}/invoice_claims/{companyId-normalized}` | `InvoiceClaimModel` | Duplicate-invoice guard |
| `users/{uid}/daily_invoices/{id}` | `DailyInvoiceModel` | Source intake linked atomically to the ingested job |
| `users/{uid}/ac_installs/{id}` | `AcInstallModel` | Daily install log |
| `users/{uid}/expenses/{id}`, `earnings/{id}` | `ExpenseModel`, `EarningModel` | Owner's cash In/Out; optional technician attribution |

Collection and document names come from `AppConstants`; paths are built only
through `OwnerPaths`. Archival is soft (`isDeleted` / `deletedAt`); hard delete
exists only in the account-wipe path. `InvoiceUtils.normalize*` is **frozen**
(claim IDs depend on it).

## Job lifecycle

`open → completed | partial | postponed | cancelled`, plus independent
`paymentStatus` (`unpaid` / `paid`) with `paidAt`. Partial jobs track remaining
units and a bounded `visits` array (capped at 50). Reassignment writes the
field change and an `assignmentLog` entry in one transaction (capped at 50).
Technician name/phone on a job are snapshots; reports default to the current
technician and state which mode they use.

## Navigation model

- One `AppShell` using `StatefulShellRoute.indexedStack`; tabs in order:
  Today (`/today`), All Jobs (`/jobs`), Ingest (`/invoices`), Money (`/money`),
  More (`/more`). `/jobs/new` redirects to the canonical Ingest form.
- A floating, auto-hiding bar (Material 3 `NavigationBar` in a rounded, inset
  container) on phones; `NavigationRail` at tablet/desktop breakpoints.
- Every list, form, FAB, and sticky action gets bottom clearance from
  `ShellInsets` / `AppScaffoldBody`; no ad-hoc padding.
- Detail and edit routes use `context.push`; only tab changes and auth redirects
  use `context.go`. `ShellBackNavigationScope` keeps double-back exit on the
  shell root. The zoom drawer and the role shells are retired.
- The side drawer labels the invoice-document area **Customer Invoices**.
  Its existing invoice profile (seller/header, VAT/CR, address/contact,
  footer/bank/terms, numbering and preview) is opened from Settings; the
  separate `BrandingSection` remains report branding.
- Auth routes: `/splash`, `/login`, `/register`, `/verify-email`,
  `/forgot-password`.

## State and data rules

- Firestore access belongs in repositories built from `ownerPathsProvider` and
  invalidated on sign-out; repositories throw `AppException` subclasses.
- One bounded listener for today's jobs; monthly data from bounded queries;
  roster and companies via one-shot `get()` with cache; per-day views derive
  from monthly data. Budget: at most 40 reads and 15 writes per active user per
  day; every query has `limit()`; batches at most 400 operations.
- Models are Freezed with `@Default` so partial documents deserialize.

## Security model

- Rules are fail-closed: `request.auth.uid == uid` on every path; writes also
  require a verified email; key allow-lists, type/size validators, and
  immutable `createdAt` on every collection; default deny elsewhere.
- Emulator suite covers owner positives and negatives (second UID, anonymous,
  unverified email, forged owner, unknown keys, oversize arrays).
- App Check enforced for Firestore and Auth after every client is registered
  (Play Integrity on Android, reCAPTCHA Enterprise on web).
- Account deletion is a resumable batched wipe ending with `user.delete()`.

## Release gates

1. `flutter analyze --no-pub` (zero issues)
2. `flutter test --coverage` and `node scripts/tests/coverage_gate.js` (D-007:
   at least 85% aggregate line coverage of handwritten `lib/`)
3. `npm run lint:firestore-rules` in `scripts/`
4. `npm test` in `scripts/` (rules emulator suite, governance, feature matrix)
5. `flutter build web --release --no-wasm-dry-run`
6. `flutter build apk --release --split-per-abi --no-tree-shake-icons` and a
   signed `flutter build appbundle --release` for Play

Rules and indexes deploy before any APK install. No deploy, production wipe, or
release runs without an explicit instruction (D-004 and plan section 10).

## Governance files

- `MASTER_BLUEPRINT.md` — architecture handoff and operating constraints
- `plan.md` — the single continuation plan (points to the solo plan);
  `IMPLEMENTATION_PLAN.md` is a pointer only
- `REGRESSION_REGISTRY.md` — regression history, solo classification, and solo guards
- `SESSION_LOG.md` — session-by-session implementation ledger
- `docs/governance/SOLO_MODEL_PLAN.md` and `SOLO_CONTRACT.md` — binding plan and agent contract
- `docs/governance/WORK_QUEUE.json` — durable prioritized work and dependencies
- `docs/governance/FIREBASE_SPARK_SAAS_LIMITS.md` — official quota and billing constraints
- `docs/governance/DECISION_REGISTER.md` — stable decision IDs (D-008 binding)
- `docs/governance/MODERNIZATION_GOVERNANCE.md` — decision stability and regression closure
- `docs/governance/FEATURE_TEST_MATRIX.json` — feature-to-test evidence
- `CHANGELOG.md` — human-readable release history

## Current implementation focus

- Current implementation separates ingestion, today's status updates and
  paginated all-date history. Company Save is sticky and company prefixes
  are removed independently of sales invoice-profile numbering.
- The previous `2.11.1+136` candidate passed recorded release gates; its
  split-ABI APKs were built and the arm64 build was copied to and installed on
  `R5GL22RGT9V`. Backup/restore and emulator wipe-rehearsal evidence is
  recorded in the session log. The current `2.11.3+138` source changes still
  require release validation and a fresh build; no Hosting or Play release has
  been performed. See [SESSION_LOG.md](SESSION_LOG.md).
- The explicitly authorized production cutover ran on 2026-12-08; rules and
  indexes were deployed again on 2026-12-09 before the dependent client build.
  Do not repeat the data wipe.
- The Spark quota decision (G-1) stays open until the owner decides on Blaze.

## Known limitations (accepted trade-offs)

| Limitation | Scope | Accepted reason |
| --- | --- | --- |
| Spark quota is project-wide (50k reads, 20k writes per day) | All users | "Free for everyone" is a soft-launch tier; escape hatch is Blaze with budget alerts (owner decision G-1) |
| Verification emails 1,000/day, password resets 150/day, 100 sign-ups/hour/IP | Auth | Spark limits; mitigated by App Check |
| Counters and shares are owner-entered | Multi-technician jobs | Validated by the `sharesMatchUnits` checksum, not by technician accounts |
| Reassignment changes current-technician reports | Reports | Reports state current vs at-work-time mode; history is exported |

## Supported platforms

- Android 10+ (minSdk = 29); test on API 29+ only
- Flutter web (Hosting)
