# ZERO-TOLERANCE RELEASE SIGN-OFF — AC Techs

This is the release contract for the solo model
([D-008](DECISION_REGISTER.md)). Every gate is **blocking**: a single failure
stops the release. No step may be skipped, reordered, or "noted for later". The
APK/AAB, web bundle, and Firestore configuration must always ship from the same
source tree. Nothing here authorizes a deploy, wipe, or release by itself; each
destructive or external step still needs the owner's explicit instruction
([plan section 10](SOLO_MODEL_PLAN.md#10-safety-gates-not-executed-by-this-plan)).

Project: `actechs-d415e` · Package: `com.actechs.pk` · Surfaces: Android (Play) + Firebase Hosting

## Phase 1 — Static gates

| # | Gate | Command | Pass criterion |
| --- | ------ | ------- | ---------------- |
| 1 | Analyzer | `flutter analyze` | exit 0 AND output contains `No issues found!` |
| 2 | Problems panel | `get_errors` on every file modified this session | zero issues, all file types |
| 3 | Format | `dart format --set-exit-if-changed lib test` | exit 0 |
| 4 | Rules lint | `cd scripts; npm run lint:firestore-rules` | zero `[W]` warnings |

## Phase 2 — Test gates

| # | Gate | Command | Pass criterion |
| --- | ------ | ------- | ---------------- |
| 5 | Full suite | `flutter test --coverage` | 100% pass |
| 6 | Repository-wide application coverage | `node scripts/tests/coverage_gate.js` | At least 85% aggregate line coverage for all handwritten `lib/**/*.dart`; only generated Freezed/JSON, localization glue, and FlutterFire platform options excluded; missing files, parse errors, unassigned sources, and scope overlap fail |
| 7 | Feature test matrix | `cd scripts; npm run check:feature-test-matrix-release` | Every shipped PRD feature has complete behavior coverage and relevant emulator coverage for Firebase behavior; no partial or missing entries |
| 8 | Rules emulator | `cd scripts; npm test` | all pass; no expression-limit evaluator messages |
| 9 | Codegen freshness | `dart run build_runner build --delete-conflicting-outputs` (if models changed) | exit 0, no diff surprises |
| 10 | L10n sync | `flutter gen-l10n` (if ARB changed) + key-parity check en/ur/ar | exit 0; identical key sets |

## Phase 3 — Solo model behavior gates

| # | Gate | Check | Pass criterion |
| --- | ------ | ------- | ---------------- |
| 11 | Owner isolation (emulator) | Rules suite for every `users/{uid}/…` collection | Owner allow passes; anonymous, wrong-UID, unverified-email, forged-owner, oversize, wrong-type, and cross-owner read/query cases are denied; no rule uses `get()` or `exists()` |
| 12 | Floating bottom bar | Widget tests | Hides on scroll down and returns on scroll up; visible at scroll top, on tab change, and when the keyboard is hidden; no interactive element overlaps the bar at three screen sizes in en, ur, and ar; RTL order; reduced motion honored; targets at least 48dp |
| 13 | Roster and reassign flow | Widget, repository, and integration tests | Roster create/edit/archive/restore; Pakistan and Saudi Arabia phones stored as E.164; duplicate phone warns and never merges; ingestion pre-assigns the technician; reassignment works at any time including after completion and appends `assignmentLog` in the same transaction |
| 14 | Job lifecycle and payment | Repository and widget tests | `open`, `completed`, `partial`, `postponed`, `cancelled` transitions; `paymentStatus` independent of status; bulk mark-month-paid and one-by-one tick both set `paidAt`; batches never exceed 400 operations; saved card shows technician name and number |
| 15 | WhatsApp button | Widget tests | Opens `wa.me` with the normalized number; shows the WhatsApp icon, never an SMS icon; no validation API call |
| 16 | Spark read/write budget | Scenario tests | At most 40 reads and 15 writes per active user per day in the measured scenarios; every query has `limit()`; no per-day listeners |
| 17 | Retired concepts absent | Search of `lib/`, `lib/l10n/`, routes, and rules | No role, approval workflow, workspace/tenant, settlement handshake, shared-install team/account, month-closure, Drive media, or zoom-drawer behavior remains; owner-managed shared AC allocations remain valid under D-008; each deletion has a consumer inventory (D-003) |

## Phase 4 — Version & governance gates

| # | Gate | Check | Pass criterion |
| --- | ------ | ------- | ---------------- |
| 18 | versionCode monotonic | pubspec `+N` vs last installed/released build | strictly greater; never reused |
| 19 | whats_new coverage | `_changelog` map in `whats_new_dialog.dart` | key exists for current versionName, en/ur/ar all present |
| 20 | CHANGELOG entry | `## X.Y.Z+N` heading | exists for current version |
| 21 | MASTER_BLUEPRINT sync | `Current app version:` line | equals pubspec version |
| 22 | SESSION_LOG entry | latest entry | describes this release scope |
| 23 | Registry discipline | every regression fixed this cycle | has a REG-NNN entry + guard |

## Phase 5 — Firestore alignment gates (⛔ before ANY install/deploy)

| # | Gate | Command | Pass criterion |
| --- | ------ | ------- | ---------------- |
| 24 | Rules deploy | `firebase deploy --only firestore:rules --project actechs-d415e` (if firestore.rules changed) | success BEFORE building the release |
| 25 | Indexes deploy | `firebase deploy --only firestore:indexes --project actechs-d415e` (if indexes changed) | success; wait for index build completion |

A build that depends on undeployed rules WILL fail with silent
PERMISSION_DENIED. Old builds also fail after the owner-subtree rules cutover;
this is expected and handled by the update prompt (gate 29).

After an APK is installed and verified, update the D-010 baseline in this
table and the linked governance/docs records from the installed arm64 APK,
including its versionName, source build number, manifest versionCode, exact
byte size, and SHA-256. Do not baseline an uninstalled candidate.

## Phase 6 — Build, Play, and deploy gates

| # | Gate | Command | Pass criterion |
| --- | ------ | ------- | ---------------- |
| 26 | Web build | `flutter build web --release` (with `--dart-define=FIREBASE_APP_CHECK_WEB_KEY=...` for live deploys) | exit 0 |
| 27 | Hosting deploy | `firebase deploy --only hosting --project actechs-d415e` | success; served version matches source |
| 28 | Android build | `flutter build appbundle --release` for Play; `flutter build apk --release --split-per-abi --no-tree-shake-icons` for device verification | exit 0; arm64 APK size ≤ the immediately preceding owner-approved installed arm64 baseline ([D-010](DECISION_REGISTER.md)); current baseline: versionName 3.0.10, source build +6143, manifest versionCode 8143, 47,085,043 bytes, SHA-256 `183000f15061f6914bfa6c0ce6e9c483bd72b9b6892d971331bd4877b02e8960` |
| 29 | Play In-App Update check | Install an older Play-delivered build, publish the new one to an internal or closed track | Flexible update prompt appears and completes; a release marked critical forces the immediate flow; sideloaded builds are not prompted |
| 30 | Device install | After explicit authorization, verify package ID, signer, and version; use `adb install -r <apk>` for a same-signer higher-version update, or `adb install <apk>` if not installed | In-place update preserves local data; verify installed version and launch without PERMISSION_DENIED. On signer mismatch/downgrade, stop; uninstall only after separate explicit consent acknowledging local app-data loss |
| 31 | Version visible | Settings → About on device | shows the new versionName+build |

## Phase 7 — Cutover and wipe verification (only when the release includes the cutover)

| # | Gate | Check | Pass criterion |
| --- | ------ | ------- | ---------------- |
| 32 | Backup verified | `node scripts/safety/cutover_safety.js export` → `verify` → emulator-only `restore` | Private local Auth/Firestore files and checksum manifest exist; exported counts match a post-export source count; restored Firestore/Auth identity counts match; production is read-only |
| 33 | Emulator rehearsal | `firebase emulators:exec --only auth,firestore --project demo-actechs-cutover "node scripts/safety/cutover_safety.js rehearse --project demo-actechs-cutover --backup <private-backup-directory> --confirm-demo-wipe demo-actechs-cutover"` | Dedicated loopback emulators only; restores the backup, simulates interruption, resumes, verifies zero Firestore documents/Auth users, and writes `emulator-wipe-rehearsal.json`; explicit owner approval required before running |
| 34 | Production wipe verification | Post-wipe checklist, after the owner's explicit instruction | Zero Auth users and zero legacy documents; the new build registers, verifies, and creates a roster and job; a second account cannot read the first |
| 35 | In-app account deletion | Delete a test owner on a real device | Leaves zero documents under `users/{uid}`; an interrupted wipe resumes at next sign-in |

## Phase 8 — Git hygiene gates

| # | Gate | Command | Pass criterion |
| --- | ------ | ------- | ---------------- |
| 36 | Tree state | `git status --short` | only intended changes; no stray logs/artifacts |
| 37 | Commit | `git add -A && git commit` | pre-commit hook passes; if hook bumps version, re-sync MASTER_BLUEPRINT |
| 38 | Push | `git push origin main` | success |

## Editing discipline (REG-018 protocol)

For any file > 800 lines:

- One logical block per edit; never multi-hunk structural patches.
- Run `get_errors` after EVERY edit; a single error stops further edits until fixed.
- If a file accumulates ≥ 3 failed patches, STOP: `git checkout HEAD -- <file>` and
  re-apply changes incrementally on the clean base.

## Self-healing loop

```text
Failure found → fix → rule (.claude/rules) → gate (audit.yml/ci.yml) → test (test/)
→ REGRESSION_REGISTRY entry → this checklist updated if a new phase/gate is needed
```

A release is signed off only when all 38 gates are green in order (Phase 7
applies only to a release that includes the cutover). Treat warnings —
including info-level lints — as failures. Zero tolerance means zero.
