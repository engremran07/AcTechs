---
name: firestore-patterns
description: Firestore owner-subtree patterns, rules without get(), Spark read/write budget, and emulator testing for AC Techs. Activate when working with Firestore paths, queries, rules, indexes, or offline behavior.
---

# Firestore Patterns — AC Techs (solo model)

Canonical: [solo contract](../../../docs/governance/SOLO_CONTRACT.md) and
[D-008](../../../docs/governance/DECISION_REGISTER.md). Instruction file:
[firestore-data-layer](../../instructions/firestore-data-layer.instructions.md).

## Owner subtree

All data is `users/{uid}/…` through `OwnerPaths`; names come from
`AppConstants`. No query can cross users, so no tenant filter is needed.

```dart
final paths = ref.watch(ownerPathsProvider);
final today = paths.jobs
    .where('date', isGreaterThanOrEqualTo: start)
    .where('date', isLessThan: end)
    .orderBy('date')
    .limit(AppConstants.maxListQueryLimit);
```

## Rules without `get()`

```javascript
function isOwner(uid) {
  return request.auth != null && request.auth.uid == uid;
}
function verified() { return request.auth.token.email_verified == true; }

match /users/{uid}/jobs/{jobId} {
  allow read: if isOwner(uid);
  allow create, update: if isOwner(uid) && verified() &&
      validJob(request.resource.data);
  allow delete: if isOwner(uid);
}
```

- Validators check key allow-list, types, string/array caps, finite bounded
  numbers, and immutable `createdAt`; no `get()`, `exists()`, or ternary-get.
- One `allow` per verb per `match`. Default deny elsewhere.

## Budget (Spark): ≤ 40 reads, ≤ 15 writes per active user per day

- `limit()` on every query; paginate instead of truncating.
- Roster/companies: cache-first one-shot `get()`, invalidated on write.
- One bounded listener for today's jobs and one per month for the ledger;
  single-day views derive from them.
- Batches ≤ 400 operations; imports are chunked and resumable.
- Payment state follows [D-009](../../../docs/governance/DECISION_REGISTER.md)
  and the [solo contract](../../../docs/governance/SOLO_CONTRACT.md);
  do not restore blanket month-wide payouts.
- Persistence cache on; never read a whole collection.

## Transactions

- Claim reservation and job write share one transaction.
- Reassignment writes the job field and the `assignmentLog` entry together.
- Archive is soft (`isDeleted`, `deletedAt`); hard delete exists only in the
  account-wipe path (re-auth → `deletionState=wiping` → batched delete →
  profile → `user.delete()` last).

## Indexes and deploy

Add an index only for a real query; a missing index returns empty results.
When rules or indexes change: `npm run lint:firestore-rules`, emulator suite,
then deploy **before** any client install, and only when explicitly
authorized.

## Tests

`fake_cloud_firestore` for repositories; emulator for rules with owner,
cross-owner, anonymous, unverified, forged-key, and oversize cases.
