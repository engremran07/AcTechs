# Feature Lifecycle: Full-Stack Sync Policy

**Status:** Binding (owner instruction, 2026-12-08)
**Scope:** Every feature addition, change, or removal in AC Techs.

A feature ships as **one complete change set**, never as a frontend-only or
docs-later slice. The same applies in reverse for removals: nothing stays
behind to rot.

## Adding or changing a feature

The change is not done until every affected surface lands together:

1. **Code** — models, repositories, providers, screens, and utilities.
2. **Backend** — `firestore.rules` allow-lists/validators and
   `firestore.indexes.json` composites for every new field, document, or
   query. Rules and indexes deploy before any build that relies on them
   (D-004 gates still apply).
3. **Localization** — all user-visible text in en, ur, and ar with Western
   digits (`lib/l10n/*.arb`, synced via `node scripts/l10n_sync.js`).
4. **Tests** — behaviour tests for the new flow; positive, negative, and
   cross-owner emulator cases in `scripts/tests/firestore_rules_test.js`
   whenever rules, schema, or query contracts change.
5. **Documentation** — the PRD feature inventory,
   `docs/governance/FEATURE_TEST_MATRIX.json`, `docs/error-messages.md` for
   new error codes, and the contract/plan when the data model changes.

## Removing a feature

Removal means **zero traces** in the same change set:

1. Delete the code, screens, providers, and utilities.
2. Delete the l10n keys (all three ARBs) and regenerate.
3. Remove the rules clauses, validators, and indexes the feature owned, and
   redeploy (`--force` prunes orphaned indexes).
4. Delete its tests and emulator cases; update the feature matrix and PRD.
5. Record the removal (CHANGELOG, SESSION_LOG, and the decision register when
   it reverses an accepted decision). Historical log entries stay as history;
   normative docs must not keep describing the removed feature.

## Enforcement

- `npm --prefix scripts test` runs the governance sync, feature-matrix,
  rules lint, and emulator suites; it must pass on every change.
- A feature-matrix entry with `status: covered` requires test evidence, and
  Firebase-boundary features require emulator evidence (see
  `scripts/tests/feature_test_matrix_validator.js`).
- Reviewers reject partial slices: UI without rules, rules without tests,
  removals that leave l10n keys, constants, or docs behind.
