---
applyTo: firestore.rules,firestore.indexes.json,scripts/tests/**,lib/core/data/**,lib/features/*/data/**,lib/features/*/providers/**
---

# Data Layer, Rules, and Providers — AC Techs (solo model)

Contract: [solo contract sections 1 and 3](../../docs/governance/SOLO_CONTRACT.md).
Patterns: [firestore-patterns](../skills/firestore-patterns/SKILL.md) and
[riverpod-patterns](../skills/riverpod-patterns/SKILL.md).

## Paths

- All data is `users/{uid}/…` via `OwnerPaths`; collection and document names
  come only from `AppConstants`. A repository provider is built from
  `ownerPathsProvider` and invalidated on sign-out; stream providers check
  `ownerUidProvider` first and return empty when signed out.

## Rules

- `match /users/{uid}`: access only when `request.auth.uid == uid`; writes also
  need `request.auth.token.email_verified == true`.
- Every collection has a key allow-list (unknown keys denied), type and size
  validators, array caps from the contract, and immutable `createdAt`.
- **No `get()`, `exists()`, or ternary-get** anywhere; ownership is structural.
- Never two `allow` rules for the same verb in one `match`. Owner delete is
  allowed (account wipe); default deny elsewhere.
- Strict lint (`npm run lint:firestore-rules`) must show zero `[W]` warnings.
- Emulator tests cover owner, cross-owner, anonymous, unverified, forged, and
  oversize cases. Do not rely on the emulator exit code on Windows alone; use
  the runner's inner success signal.

## Indexes

Queries are single-owner (`date`, `technicianId+date`, `companyId+date`,
`invoiceNumber`, month ranges). Add an index only for a real query and delete
legacy composites; missing indexes fail silently as empty results.

## Spark budget

At most 40 reads and 15 writes per active user per day. Persistence cache on;
`limit()` on every query; one-shot cache-first `get()` for roster/companies;
no listener per day (derive from monthly); no whole-collection reads;
batches ≤ 400. Do not build on Cloud Functions or Cloud Storage.

## Errors and providers

- Repositories wrap Firestore calls and throw `AppException` subclasses; never
  convert a failure into `null` or an empty list.
- `currentUserProvider` and auth streams propagate errors
  (`Stream.error`), never `Stream.value(null)`.
- Derive; do not add a second provider on the same path. Providers without a
  consumer are forbidden.
