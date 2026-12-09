---
description: Firebase data-layer, Firestore rules, and Spark budget rules for AC Techs (solo model).
paths:
  - lib/features/*/data/**
  - lib/core/data/**
  - firestore.rules
  - firestore.indexes.json
---

# Firebase & Data Layer Rules — AC Techs

Canonical contract: [SOLO_CONTRACT.md](../../docs/governance/SOLO_CONTRACT.md) sections 1 and 3. Quotas: [FIREBASE_SPARK_SAAS_LIMITS.md](../../docs/governance/FIREBASE_SPARK_SAAS_LIMITS.md). Pattern examples: the `firestore-patterns` skill.

## Data layout

- Everything lives under `users/{uid}/…`: `settings`, `technicians`, `companies`, `jobs`, `technician_payout_history`, `invoice_claims`, `daily_invoices`, `ac_installs`, `expenses`, `earnings`.
- Reach collections only through `OwnerPaths` (from `ownerPathsProvider`) and `AppConstants.*` names. No top-level business collections, no cross-user queries.
- Repositories wrap Firestore calls and rethrow as `AppException` subclasses. Validate data before writing.
- Archive with `isDeleted` + `deletedAt` and filter in Dart (no composite index for the flag). Hard delete exists only in the resumable account-wipe path.
- New model field: update the collection's key allow-list and validators in `firestore.rules`, add `@Default` so older docs still parse, and cover it in emulator tests.

## Spark budget

Target per active user per day: **≤ 40 reads and ≤ 15 writes**. The project-wide quota is 50k reads / 20k writes / 20k deletes, so one runaway client hurts everyone.

- Every query has `limit()` (`AppConstants.maxListQueryLimit` max); no whole-collection reads; paginate with `startAfterDocument`.
- Roster and companies: one-shot `get()` served cache-first. At most one bounded listener for today's jobs; monthly figures come from bounded queries.
- **No per-day listeners.** Day views derive in Dart from the monthly stream.
- Batches ≤ `AppConstants.maxBatchOperations` (400). Reports and reconciliations are `FutureProvider`s, not streams.
- Review any new stream for read cost before merging.

## Rules (owner subtree)

- Access only when `request.auth.uid == uid`; writes additionally require `request.auth.token.email_verified == true`.
- Every collection has a key allow-list (unknown keys denied), type/size validators, finite bounded numbers, and immutable `createdAt`.
- **No `get()` or `exists()`.** Ownership is structural. Never write `let d = cond ? get(...) : null` (see the ternary-get guard in [regression-prevention](regression-prevention.md)).
- One `allow` rule per verb per `match`. Default deny elsewhere.
- Rules changes must pass `npm run lint:firestore-rules` and `npm test` in `scripts/` with positive and negative cases (anonymous, wrong UID, unverified email, forged owner, oversize, wrong type). Compile warnings and expression-limit messages are release blockers.
- Never deploy rules or indexes without explicit instruction (D-004). When authorized, deploy them before any build that depends on them.

## Indexes

Keep `firestore.indexes.json` minimal: `date`, `technicianId + date`, `companyId + date`, `invoiceNumber`, month ranges. Add an index only for a query that ships, and prune unused composites.
