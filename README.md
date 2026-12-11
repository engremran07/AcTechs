# AC Techs

[![Flutter](https://img.shields.io/badge/Flutter-3.44.0%20stable-02569B?logo=flutter&logoColor=white)](#stack)
[![Firebase](https://img.shields.io/badge/Firebase-Spark%20Only-FFCA28?logo=firebase&logoColor=black)](#platform-constraints)
[![Platform](https://img.shields.io/badge/Platforms-Android%20%7C%20Web-0A84FF)](#build-and-release)
[![State](https://img.shields.io/badge/State-Riverpod%203-00C2B8)](#stack)

AC Techs is a personal operations app for people who run AC installation work.
Anyone can register with an email and password and gets a **private account**
with everything in one interface: record daily installs, ingest the daily
invoices received from companies, keep a roster of technicians, update each
job's status at the end of the day, mark payments, and export reports.

Technicians are **roster profiles** (a name plus phone numbers for Pakistan or
Saudi Arabia), not accounts. A job's technician can be reassigned at any time,
including after completion, with a history of every change. There are no
workspaces, roles, or approvals. The app is available in English, Urdu (RTL),
and Arabic (RTL), with Western digits everywhere.

**Status:** the solo model (decision D-008) is shipped. The test device runs
3.0.9+6142, including the compact-screen import and invoice-action fixes. The
repository source version is 3.0.10+6143; it has not been built or installed.
The installed arm64 APK is the current D-010 size baseline. See
[`MASTER_BLUEPRINT.md`](MASTER_BLUEPRINT.md) and [`plan.md`](plan.md).

> [!IMPORTANT]
> This repository is intentionally Spark-only. Supported backend surface:
> Firebase Auth, Cloud Firestore, Hosting, and client-side App Check. Do not
> add Cloud Functions, Cloud Storage, or anything else that requires Blaze
> without an owner decision.

## Contents

- [Stack](#stack)
- [Platform constraints](#platform-constraints)
- [What you can do](#what-you-can-do)
- [Architecture](#architecture)
- [Data model](#data-model)
- [Security](#security)
- [Account deletion and local cache](#account-deletion-and-local-cache)
- [Versioning](#versioning)
- [Build and release](#build-and-release)
- [Developer commands](#developer-commands)
- [Testing](#testing)
- [Governance files](#governance-files)
- [Play Store readiness](#play-store-readiness)

## Stack

| Area | Technology |
| --- | --- |
| Framework | Flutter 3.44.0 (stable) |
| Language | Dart 3 |
| Backend | Firebase Auth + Cloud Firestore + Hosting |
| App integrity | Firebase App Check |
| State | Riverpod 3 |
| Navigation | GoRouter |
| Models | Freezed + json_serializable |
| Localization | `gen-l10n` with English, Urdu, Arabic |
| Reports | PDF + Excel |
| Updates | Play In-App Updates (Android) |

## Platform constraints

- Spark-tier safe only; no Cloud Functions or Cloud Storage.
- Budget per active user per day: at most 40 reads and 15 writes. Every query
  has a `limit()`, per-day views derive from monthly data, and batches stay at
  or below 400 operations.
- Repository-mediated Firestore access; no raw Firebase error text in the UI.
- The Spark quota is shared by the whole project, so a public launch is a
  soft-launch tier until the owner decides on Blaze (plan gate G-1).

## What you can do

- **Today, All Jobs, Ingest, Money, Customer Invoices**: five tabs behind a
  floating, auto-hiding navigation bar (a rail on tablets and desktop), with a
  standard side drawer for secondary screens (D-009).
- Record jobs by invoice with multiple AC unit types, charges, and company;
  duplicate invoices are blocked per company.
- Keep a technician roster with call and WhatsApp shortcuts; pick a technician
  per job, pre-assign during invoice ingestion, and reassign later.
- Track job status (open, completed, partial, postponed, cancelled), remaining
  units, and follow-up visits; split a job across technicians with a checksum.
- Ingest today's or historical installation/maintenance jobs manually or from
  mapped Excel through one entry screen.
- Issue job-linked VAT/non-VAT extra-service invoices in English and Arabic
  together, with configurable header/footer.
- Reconcile company payment sheets or confirm receipts manually, then record
  each assigned technician's payout separately in Company Payments.
- Track your own daily In/Out cash ledger and AC installs.
- Export PDF and Excel reports and per-technician statements.
- Delete your account and all of its data from inside the app.

## Architecture

```text
lib/
  core/        constants, models, data (OwnerPaths), services, theme, utils, widgets
  features/    auth, jobs, technicians, companies, invoices, money, payments,
               settings, import, reports, shell
  l10n/        ARB files (en, ur, ar)
  routing/     single AppShell route tree
docs/
scripts/       rules emulator tests, governance and coverage gates
```

- Firestore access belongs in repositories built from `ownerPathsProvider`.
- Collection and document names come from `AppConstants`; user-visible text from
  `context.l10n`; colors and spacing from theme tokens.
- Detail and edit routes use `context.push`; only tab changes and auth
  redirects use `context.go`.
- Widgets never expose raw backend exceptions.

## Data model

All data lives under `users/{uid}/…`.

| Path | Purpose |
| --- | --- |
| `users/{uid}` | Profile, language, theme, deletion state |
| `settings/branding`, `settings/preferences` | Report branding, owner preferences |
| `technicians/{id}` | Roster profiles with phones |
| `companies/{id}` | Client companies and invoice prefixes |
| `jobs/{id}` | Job records with technician snapshot, status, payment, visits, assignment log |
| `invoice_claims/{companyId-normalized}` | Duplicate-invoice guard (normalization is frozen) |
| `daily_invoices/{id}` | Ingested invoice queue |
| `ac_installs/{id}` | Daily install log |
| `expenses/{id}`, `earnings/{id}` | Your cash In/Out ledger |

Records are archived with `isDeleted` / `deletedAt`; hard delete exists only in
the account-wipe path. See [`MASTER_BLUEPRINT.md`](MASTER_BLUEPRINT.md) and
[`docs/governance/SOLO_MODEL_PLAN.md`](docs/governance/SOLO_MODEL_PLAN.md).

## Security

- Every path is guarded by `request.auth.uid == uid`; writes also require a
  verified email. Rules use no `get()` calls, key allow-lists, type and size
  validators, and immutable `createdAt`. Everything else is denied.
- The emulator suite covers owner positives and cross-account, anonymous,
  unverified, forged-owner, unknown-key, and oversize negatives.
- App Check is enforced after every client is registered.

## Account deletion and local cache

- **Delete account** (in app): re-authenticate, mark the account as wiping,
  delete every subcollection in batches of at most 400, delete the profile,
  then delete the Auth user last. An interrupted wipe resumes on next sign-in.
- **Sign-out** invalidates session-scoped providers and schedules a Firestore
  persistence wipe for the next cold launch.
- **Uninstall** removes app-local data but does not delete server-side data.

## Versioning

Versioning is centralized in `scripts/versioning.ps1` and shared by
`scripts/bump_version.ps1` and the pre-commit hook. The build number never
resets and must always increase (REG-017). Current installed release: 3.0.9+6142
(arm64 manifest versionCode 8142). Current source version: 3.0.10+6143 (not
built or installed). The next auto-bumped pubspec build is at least 6144.
APK-size checks compare against the latest
verified installed arm64 build; see [D-010](docs/governance/DECISION_REGISTER.md).

## Build and release

Release web, APK/AAB, rules, and indexes from the same source tree. Deploy
rules and indexes before installing any APK. Releases and deploys happen only on
explicit instruction after every gate passes.

```powershell
flutter analyze --no-pub
flutter test --coverage
Set-Location scripts
npm run lint:firestore-rules
npm test
Set-Location ..
flutter build web --release --no-wasm-dry-run
flutter build apk --release --split-per-abi --no-tree-shake-icons
flutter build appbundle --release
```

Play delivery uses a signed Android App Bundle, a monotonic versionCode, and
Play In-App Updates (flexible by default, immediate for critical releases).

## Developer commands

| Command | Purpose |
| --- | --- |
| `flutter pub get` | Install dependencies |
| `flutter analyze --no-pub` | Static analysis (must be clean) |
| `flutter test` | Flutter tests |
| `flutter test --coverage` | Tests with LCOV for the coverage gate |
| `dart run build_runner build --delete-conflicting-outputs` | Freezed / JSON generation |
| `flutter gen-l10n` | Localization generation |
| `flutter run -d chrome` | Run the web app |
| `flutter build apk --release --split-per-abi --no-tree-shake-icons` | Release split APKs |
| `flutter build web --release --no-wasm-dry-run` | Release web bundle |
| `cd scripts; npm run lint:firestore-rules` | Rules lint |
| `cd scripts; npm test` | Rules emulator suite and governance checks |

## Testing

Gates and layers are described in [`docs/testing-strategy.md`](docs/testing-strategy.md):
strict analysis, the full Flutter suite, the 85% aggregate coverage floor
(D-007), owner-isolation emulator tests, floating-bar overlap tests, the
roster to job to reassign flow, and ARB parity across English, Urdu, and
Arabic. Also see [`docs/firestore-rules-guide.md`](docs/firestore-rules-guide.md).

## Governance files

| File | Purpose |
| --- | --- |
| `MASTER_BLUEPRINT.md` | Current architecture and operating constraints |
| `plan.md` | Single continuation plan (points to the solo plan) |
| `REGRESSION_REGISTRY.md` | Regression history, solo classification, solo guards |
| `SESSION_LOG.md` | Session-by-session implementation ledger |
| `CHANGELOG.md` | Human-readable release history |
| `docs/governance/SOLO_MODEL_PLAN.md` | Binding solo-model plan (D-008) |
| `docs/governance/DECISION_REGISTER.md` | Stable decision IDs |
| `docs/governance/MODERNIZATION_GOVERNANCE.md` | Decision stability and audit process |
| `docs/governance/FEATURE_TEST_MATRIX.json` | Feature-to-test evidence |
| `docs/audits/README.md` | Index of audit artifacts |

## Play Store readiness

- Privacy policy page: `web/privacy-policy.html`; About page: `web/about-us.html`
- Listing and data-safety checklist: `docs/play-store-metadata.md`
- Crash reporting: Firebase Crashlytics in release Android builds
