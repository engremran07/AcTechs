---
applyTo: test/**/*.dart,scripts/tests/**
---

# Testing Conventions — AC Techs (solo model)

Commands and gate order live in [testing strategy](../../docs/testing-strategy.md);
release evidence in [zero-tolerance sign-off](../../docs/governance/ZERO_TOLERANCE_SIGNOFF.md).

## Coverage

- At least 85% line coverage across all handwritten `lib/**/*.dart`. Only
  generated Freezed/JSON, localization glue, and FlutterFire options are
  excluded. Never narrow the manifest or lower the threshold. Run
  `flutter test --coverage --concurrency=1`, then
  `node scripts/tests/coverage_gate.js`.

## Models

- Test the missing-key default, deserialization from a Firestore map, and
  round-trip serialization for every new field.

## Repositories

Use `fake_cloud_firestore` with an `OwnerPaths` for a test uid. Each new
method needs:

- A happy-path test of resulting state.
- `FirebaseException` → `AppException` translation, never raw errors.
- Budget behavior where relevant: bounded `limit()`, batches ≤ 400, no
  per-day listener.
- Race-safety for claims (two concurrent submits of one invoice: one wins).
- Reassignment: field change and `assignmentLog` entry are atomic; history is
  append-only and capped.
- Archive/restore: `isDeleted` flips, streams filter archived records, restore
  works, and no hard delete exists outside the account-wipe path.

## Firestore rules (emulator, `scripts/tests/`)

Every new or changed rule needs, per collection under `users/{uid}/…`:

- Owner with verified email: allowed read/write.
- **Cross-owner denial:** a second account can neither read nor write the first
  account's data, including queries.
- Denied: anonymous, unverified-email writes, forged keys, oversize arrays or
  strings, wrong types, changed `createdAt`.
- Rules contain no `get()`/`exists()`/ternary-get; the strict lint stays clean.

## Widgets and flows

- Floating bar: hides on scroll-down, returns on scroll-up, is visible at top,
  on tab change, and when the keyboard hides; honors disabled animations; RTL
  ordering; targets ≥ 48dp.
- `ShellInsets`: no interactive element overlaps the bar rect at three screen
  sizes × three locales (en, ur, ar).
- Roster → job → reassign flow, company receipts and separate technician
  payouts under [D-009](../../docs/governance/DECISION_REGISTER.md).
- Assert Western digits in rendered numbers; assert l10n keys exist in all
  three ARBs.

## Do not test

Third-party internals (Riverpod, Freezed output, Firebase SDK) or pixel
details; prefer behavior tests. Production identifiers and endpoints are
forbidden in tests.
