# Testing Strategy

## Local gate order

1. `flutter analyze --no-pub` (zero issues, including infos)
2. `flutter test --coverage`
3. `node scripts/tests/coverage_gate.js` (D-007 floor: 85%)
4. `npm run lint:firestore-rules` in `scripts/`
5. `npm test` in `scripts/` (rules emulator suite, governance sync, feature matrix)
6. `npm --prefix scripts run test:offline` from the repository root, followed
   by `npm --prefix scripts run check:feature-test-matrix-release`.

The browser-only offline scenario uses the actual Flutter Firebase SDK and
`CompanyRepository` against isolated Auth/Firestore emulators configured by
[`firebase.offline-test.json`](../firebase.offline-test.json). It exercises a
verified synthetic owner, cross-owner denial, cached reads, a pending offline
write and reconnect acknowledgement. Restart persistence still needs a
fresh-browser-context scenario; terminating and retrieving the same cached
FlutterFire instance is not a valid client restart.
It requires Chrome; the ordinary VM suite does not execute this browser test.
Both JavaScript and WebAssembly attempts currently fail during iframe loading,
before assertions run, so the offline feature remains an open release gate.
Do not replace this runtime evidence with `fake_cloud_firestore` or label a
successful emulator startup as a passed persistence test.

## Solo-model gates (D-008)

Every gate below must have a named test before the matching feature row in
[`FEATURE_TEST_MATRIX.json`](governance/FEATURE_TEST_MATRIX.json) can leave
`missing`. See the guards in [`REGRESSION_REGISTRY.md`](../REGRESSION_REGISTRY.md).

| Gate | Guard | What it proves |
| --- | --- | --- |
| Owner isolation (emulator) | SOLO-G01 | Owner can read and write only `users/{own uid}/…`; a second UID, anonymous, unverified-email, forged-owner, unknown-key, oversize-array, and mutated-`createdAt` request is denied; rules use no `get()`/`exists()` |
| Floating bar (widget) | SOLO-G02 | The bar hides on scroll-down and returns on scroll-up, at scroll top, on tab change, and when the keyboard hides; no interactive element overlaps the bar rect at 3 screen sizes and 3 locales (en, ur, ar); RTL order and reduced-motion respected |
| Roster to job to reassign flow | SOLO-G03 | Register, add a technician, create a job, reassign it, and see an append-only `assignmentLog` entry written in the same transaction; reports state current vs at-work-time technician |
| Frozen invoice normalization | SOLO-G04 | `invoice_utils_test.dart` output is unchanged; claim IDs keep the `companyId-normalized` format |
| Spark read/write budget | SOLO-G05 | Reads and writes per scenario stay at or below 40 and 15; queries carry `limit()`; no per-day listeners; batches at most 400 operations; capped lists show a notice |
| Account wipe (emulator) | SOLO-G06 | Wipe deletes every subcollection in batches, resumes after interruption, and leaves zero documents under `users/{uid}` |
| Localization parity | — | `lib/l10n/` ARBs for en, ur, and ar have identical key sets after `flutter gen-l10n`; no role or approval wording remains |
| Coverage floor | D-007 | At least 85% aggregate line coverage of handwritten `lib/` through `coverage_gate.js` |

## Test layers in this repo

| Layer | Location | Purpose |
| --- | --- | --- |
| Unit and provider tests | `test/unit/` | Business logic, providers, model serialization, regression checks |
| Widget tests | `test/widget/` | Screen-level interactions, async states, navigation, layout and overlap |
| Firestore rules tests | `scripts/tests/` | Emulator-backed owner-isolation and validator checks |

## Current expectations

- Any new model field needs serialization coverage and a rules validator case.
- Any new repository behavior should have a behavior test using `fake_cloud_firestore`.
- Any Firestore rule change needs matching emulator coverage with positive and negative cases.
- Any regression fix on a user-facing screen should add a focused widget or rules test.
- Legacy role, approval, workspace, settlement, and shared-install tests are deleted only together with the code they cover, after a consumer inventory (D-003). Until then they run and must pass.

## Coverage notes

- CI enforces a single repository-wide application Dart source floor of 85% line coverage through `scripts/tests/coverage_gate.js` and `scripts/coverage_scope.json`. The gate covers every handwritten `lib/**/*.dart` production source, including bootstrap and platform-specific file-picker code. Only generated Freezed/JSON serialization, generated localization glue, and FlutterFire-generated Firebase platform options are excluded. Missing, malformed, unassigned, or overlapping LCOV sources fail the gate.
- `docs/governance/FEATURE_TEST_MATRIX.json` maps every feature in the PRD inventory to candidate behavior-test files, Firebase emulator files where applicable, and explicit gaps. After the solo pivot most new rows are honestly `missing` until their tests exist. `npm test` checks exact PRD parity and that referenced test files exist; scenario relevance still requires review. A matrix entry marked partial or missing is an open requirement, not a passing feature gate; `feature_test_matrix_check.js --strict` blocks release while any remain.
- Flutter screens are verified by behavior and flow tests rather than framework-painting line counts. Tests must use `fake_cloud_firestore` or the Local Emulator Suite; production Firebase identifiers and endpoints are forbidden in test sources.
- Web and Android remain separate runtime gates: CI performs strict analysis, test isolation checks, web compilation, and Android compilation; Hosting/release workflows perform the corresponding production builds.
- Coverage is treated as a regression floor, not a final target.
- Widget tests are preferred for navigation, tap targets, loading states, and layout regressions.

## Browser and device end-to-end testing

- Use [Playwright Test](https://playwright.dev/docs/intro) for browser-visible
  Flutter Web behavior and `integration_test` for native Android interactions.
  Browser device emulation is not a substitute for testing the installed APK.
- Browser tests must run against a local/staging build with isolated test data
  and non-production credentials. Do not use production accounts or mutate
  production Firestore data.
- Once the npm/Node baseline is reproducible, pin the Playwright toolchain and
  browser version. Current Playwright requirements list Node 22.x, 24.x, or
  26.x; do not use the unsupported Node 25 environment recorded in the active
  work queue.
- Cover deterministic smoke flows first: app boot and first frame, login
  and verification states, route redirects for signed-out users, and the
  register, roster, job, reassign flow. Add more scenarios only with stable
  fixtures and explicit teardown.
- Produce a concise test report and retain screenshots/traces for failures.
  Playwright documents traces as a CI debugging aid and recommends limiting
  capture to failed attempts/retries. Treat traces as sensitive: they may
  contain visible user data, URLs, or form values; use synthetic data and
  restricted artifact retention.
- Capture browser console errors and failed network requests as test
  diagnostics, but redact credentials, tokens, personal contact data, invoice
  values, and customer/technician records before storing artifacts.

## Runtime diagnostics and user reports

- `AppFeedback` and `AppException` are the existing centralized localized
  in-app feedback path. Extend these owners instead of adding screen-specific
  message buses.
- Android release builds currently send fatal Flutter/platform errors to
  Firebase Crashlytics; collection is disabled in debug builds. Crash reports
  are not the same as user-submitted support reports and must not be presented
  as one.
- Use [Flutter integration tests](https://docs.flutter.dev/testing/integration-tests)
  for device-level behavior and Android [Logcat](https://developer.android.com/studio/debug/logcat)
  for development diagnostics. Any user-initiated export must have explicit
  consent, a clear preview, bounded size/retention, and tested redaction of
  tokens, credentials, personal information, and business records.
- Never silently upload complete logcat buffers or user-entered reports.
  Establish privacy, retention, access, and support-triage policy before adding
  an upload endpoint or external issue-report integration.
- For an explicitly requested local Android debug session, run
  `.\scripts\capture_android_logs.ps1` while an authorized phone is connected
  over USB with Developer Options/USB debugging enabled. The script captures
  only the `com.actechs.pk` process using `adb logcat --pid`, follows process
  restarts, prints a short reference code, and writes timestamped files to
  `logs/android/` on the PC. The default per-session cap is 250 MB (adjust with
  `-MaxCaptureMegabytes`); this directory is git-ignored. Nothing is written to
  Firestore or uploaded. If multiple devices are connected, pass
  `-DeviceSerial <adb-serial>`. Stop with Ctrl+C; review/redact local logs
  before sharing because app exceptions can include sensitive context.
