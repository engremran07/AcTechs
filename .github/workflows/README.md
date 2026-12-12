# Workflow Guide

Solo model (D-008): one owner, one account, all data under `users/{uid}/…`.
See [SOLO_MODEL_PLAN.md](../../docs/governance/SOLO_MODEL_PLAN.md) §9–§10 and
[SOLO_CONTRACT.md](../../docs/governance/SOLO_CONTRACT.md).

## Overview

| Workflow | File | Trigger | Purpose |
| --- | --- | --- | --- |
| CI | `ci.yml` | push / PR / manual | Solo gates, fatal-infos analyse, Firestore rules lint + emulator tests, unit tests + 85% coverage, debug APK, web build, hygiene gates |
| Weekly audit | `audit.yml` | weekly / manual | Mirrors the CI gates plus repository pattern checks to catch drift |
| Release | `release.yml` | version tag / manual | All gates, split-per-ABI release APKs, release AAB, debug APKs, web bundle, GitHub Release; optional manual Play draft upload |
| Deploy web | `deploy-web.yml` | manual only | All gates + web build; Hosting deploy only with `deploy_hosting = true` |
| Build APK | `build-apk.yml` | manual only | On-demand debug or release APK for side-loading |

## Gate list

- **Solo gates** (`scripts/tests/solo_gates.js`, allow-list in `solo_gates_allowlist.json`): no root-level Firestore collection access, `collectionGroup`, or string-literal collection names in `lib/` (owner paths only); no admin/supervisor/approval/workspace/tenant language in `lib/` Dart or ARB files; no reference to collections/doc ids deleted by the pivot; a floating-bar widget test exists.
- **ARB parity** (`scripts/tests/arb_parity_check.js`): `app_en/ur/ar.arb` define identical message keys.
- **Release safety** (`scripts/tests/release_safety_check.js`): release task graphs fail closed without valid production signing credentials and never use debug signing; no `continue-on-error` on keystore steps, `compileSdk == targetSdk`, no tracked keystores/`key.properties`/`google-services.json`/`firebase_options.dart`/`.env`, Play upload stays manual and environment-gated, release builds the AAB.
- `flutter analyze --no-pub --fatal-infos` must be clean; `flutter test --coverage` followed by `node scripts/tests/coverage_gate.js` (≥85% across handwritten `lib/**/*.dart`, scope in `scripts/coverage_scope.json`).
- `npm run lint:firestore-rules` and `npm test` (emulator) from `scripts/`.
- `FIREBASE_APP_CHECK_WEB_KEY` must be set for web builds (CI enforces it on pushes; PRs do not receive secrets).
- Release also requires `GOOGLE_SERVICES_JSON`, `FIREBASE_OPTIONS_DART`, `KEYSTORE_FILE`, `KEYSTORE_PASSWORD`, `KEY_ALIAS`, `KEY_PASSWORD`.

## Deploys and Play upload are manual

- No workflow deploys Firestore rules or indexes. Deploy them manually **before** installing an APK. When `firestore.rules` / `firestore.indexes.json` changed since the previous tag, `release.yml` stops until it is re-run via `workflow_dispatch` with `rules_deployed_confirmed = true`.
- Hosting deploys require `deploy-web.yml` with `deploy_hosting = true` (credentials: `FIREBASE_SERVICE_ACCOUNT_ACTECHS_D415E`, or Workload Identity via `GOOGLE_WORKLOAD_IDENTITY_PROVIDER` + `GOOGLE_SERVICE_ACCOUNT_EMAIL`).
- Play Console upload: run `release.yml` via `workflow_dispatch` with `publish_to_play = true` and a `play_track` (`internal` | `alpha` | `beta`). The `publish-play` job waits for approval on the `play-production` GitHub environment (set required reviewers there), reads `PLAY_SERVICE_ACCOUNT_JSON` from that environment's secrets, and uploads the AAB from the same run as a **draft**. Promote to production by hand in Play Console. Secrets live only in GitHub, never in the repo.

## Expectations

- Shell tab changes and auth redirects may use `context.go()`; pushed detail routes may not.
- Web and APK are one release surface: if behavior changes, both must be validated.
- Firestore rule changes are not complete until lint and emulator tests pass.
- Every CI/release path enforces at least 85% aggregate line coverage for all handwritten Dart application code through `scripts/tests/coverage_gate.js`; do not narrow the measured scope to satisfy the gate.
- Governance continuity files must stay present in the repository root.
- `versionCode` must always increase. The current installed release uses
  pubspec build `6142` (arm64 manifest code `8142`). The repository source is
  `3.0.10+6143` and has not been built or installed; the next auto-bumped
  pubspec build is at least `6144`. Android's split-ABI manifest offsets are
  applied by the Flutter build.

## Local equivalent order

1. `node scripts/tests/arb_parity_check.js`, `node scripts/tests/solo_gates.js`, `node scripts/tests/release_safety_check.js`
2. `flutter analyze --no-pub --fatal-infos`
3. `flutter test --coverage --concurrency=1 --timeout 2m`
4. `node scripts/tests/coverage_gate.js` (minimum 85% across handwritten `lib/**/*.dart`)
5. `npm run lint:firestore-rules` from `scripts/`
6. `npm test` from `scripts/`
7. `flutter build web --release --no-wasm-dry-run`
8. `flutter build apk --release --split-per-abi --no-tree-shake-icons`
9. `flutter build appbundle --release --no-tree-shake-icons`

Steps 7–9 are build commands: run them only when a release is explicitly requested.
