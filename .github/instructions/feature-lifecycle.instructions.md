---
applyTo: "lib/**,firestore.rules,firestore.indexes.json,docs/**,test/**,scripts/tests/**"
description: "Every feature add/change/removal ships as one full-stack change set: code, rules/indexes, l10n (en/ur/ar), tests, and docs together; removals leave zero traces."
---

# Feature Lifecycle

Follow the binding [full-stack sync policy](../../docs/governance/FEATURE_LIFECYCLE.md):

- A feature is complete only when code, Firestore rules/indexes, l10n
  (en/ur/ar), behaviour + emulator tests, and the PRD/feature-matrix docs land
  in the same change set.
- A removal is complete only when the code, l10n keys, rules clauses, indexes,
  tests, and normative docs are all deleted in the same change set — zero
  traces, no orphaned backend surface.
- `npm --prefix scripts test` must pass after the change.
