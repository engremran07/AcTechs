# Testing Strategy

## Local gate order

1. `flutter analyze --no-pub`
2. `flutter test --coverage`
3. `npm run lint:firestore-rules` in `scripts/`
4. `npm test` in `scripts/`

## Test layers in this repo

| Layer | Location | Purpose |
| --- | --- | --- |
| Unit and provider tests | `test/unit/` | Business logic, providers, model serialization, regression checks |
| Widget tests | `test/widget/` | Screen-level interactions, async states, navigation behavior |
| Firestore rules tests | `scripts/tests/` | Emulator-backed security and transition checks |

## Current expectations

- Any new model field needs serialization coverage.
- Any new repository behavior should have a behavior test.
- Any Firestore rule change needs matching emulator coverage.
- Any regression fix on a user-facing screen should add a focused widget or rules test.

## Coverage notes

- CI enforces the checked-in scoped coverage contract through `scripts/tests/coverage_gate.js` and `scripts/coverage_scope.json`: 100% for domain/data/state code and 85% for presentation/shared UI. Generated `*.g.dart`, `*.freezed.dart`, localization/configuration glue, conditional file-picker glue, and bootstrap runtime glue are excluded only by the manifest; missing, malformed, unassigned, or overlapping LCOV sources fail the gate.
- Flutter screens are verified by behavior and flow tests rather than framework-painting line counts. Tests must use `fake_cloud_firestore` or the Local Emulator Suite; production Firebase identifiers and endpoints are forbidden in test sources.
- Web and Android remain separate runtime gates: CI performs strict analysis, test isolation checks, web compilation, and Android compilation; Hosting/release workflows perform the corresponding production builds.
- Coverage is treated as a regression floor, not a final target.
- Widget tests are preferred for navigation, tap targets, loading states, and layout regressions.
