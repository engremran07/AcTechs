---
name: firestore-patterns
description: Firestore query patterns, owner-subtree security rules, and offline/budget strategy for AC Techs. Activate when working with Firestore collections, queries, security rules, indexes, or offline behavior.
---

# Firestore Patterns — AC Techs (solo model)

Canonical: [SOLO_CONTRACT.md](../../../docs/governance/SOLO_CONTRACT.md), rules in [firebase](../../rules/firebase.md), claims in [invoice-claims](../../rules/invoice-claims.md), ledger in [owner-ledger](../../rules/owner-ledger.md).

## Alignment gate

Rules and indexes that a build depends on are deployed before that build is installed (never skip; never deploy without explicit instruction, D-004). Commands when authorized:

```text
firebase deploy --only firestore:rules --project actechs-d415e
firebase deploy --only firestore:indexes --project actechs-d415e
```

## Collections (all under `users/{uid}/`)

`settings/{branding|preferences}`, `technicians`, `companies`, `jobs`, `invoice_claims`, `daily_invoices`, `ac_installs`, `expenses`, `earnings`. Always reach them with `OwnerPaths` and `AppConstants.*`.

## Query patterns

Every query has `limit()`. Soft-deleted rows are filtered in Dart, not with an `isDeleted` where-clause.

```dart
// Today's jobs: the single bounded listener
paths.jobs
    .where('date', isGreaterThanOrEqualTo: startOfDay)
    .where('date', isLessThan: endOfDay)
    .orderBy('date', descending: true)
    .limit(AppConstants.maxListQueryLimit)
    .snapshots();

// Roster/companies: one-shot, cache-first
paths.technicians.limit(AppConstants.maxTechniciansPerOwner)
    .get(const GetOptions(source: Source.serverAndCache));

// A technician's jobs in a month (statement, workload)
paths.jobs
    .where('technicianId', isEqualTo: id)
    .where('date', isGreaterThanOrEqualTo: monthStart)
    .where('date', isLessThan: monthEnd)
    .limit(AppConstants.maxListQueryLimit)
    .get();
```

Indexes (keep minimal): `date`, `technicianId + date`, `companyId + date`, `invoiceNumber`, month ranges.

## Day view without a new listener

```dart
final dailyExpensesProvider = Provider.autoDispose.family<AsyncValue<List<ExpenseModel>>, DateTime>((ref, date) {
  final month = DateTime(date.year, date.month);
  return ref.watch(monthlyExpensesProvider(month)).whenData(
        (list) => list.where((e) => DateUtils.isSameDay(e.date, date)).toList(),
      );
});
```

## Transactions and batches

- Submit job: one transaction reserves the invoice claim and writes the job.
- Reassign technician: one transaction updates the snapshot fields and appends `{from, to, at}` to `assignmentLog` (capped by `maxAssignmentLogPerJob`).
- Payment state follows [D-009](../../../docs/governance/DECISION_REGISTER.md) and the [solo contract](../../../docs/governance/SOLO_CONTRACT.md); do not restore blanket month-wide payouts.
- Account wipe: resumable batches ≤ 400, `deletionState: wiping` first, `user.delete()` last.

## Archive pattern

Set `isDeleted: true` and `deletedAt`; never `doc.delete()` outside the wipe path. Restore clears both. Mappers drop `isDeleted` documents in Dart. Archiving never rewrites other documents' counters.

## Offline

Persistence is on: reads return cache, writes queue, listeners fire with `metadata.isFromCache`. Show a pending-sync indicator, not an error, when offline.

## Security rules summary

Owner-only (`request.auth.uid == uid`), `email_verified` for writes, key allow-lists, type and size caps, immutable `createdAt`, no `get()`/`exists()`, no ternary-get, one `allow` per verb, owner delete everywhere for the wipe. Emulator tests cover positives and anonymous, wrong-UID, unverified, forged-owner, oversize, and wrong-type denials. Lint: `npm run lint:firestore-rules` in `scripts/`.

## Budget reminder

≤ 40 reads and ≤ 15 writes per active user per day; no per-day listeners; no whole-collection reads.
