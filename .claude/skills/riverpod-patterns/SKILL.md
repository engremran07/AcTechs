---
name: riverpod-patterns
description: Riverpod 3.x provider patterns for AC Techs built on ownerPathsProvider. Activate when creating or modifying providers, working with AsyncValue, or debugging state management issues.
---

# Riverpod Patterns — AC Techs (Riverpod 3.x, solo model)

Canonical rules: [state-management](../../rules/state-management.md), [firebase](../../rules/firebase.md), [owner-ledger](../../rules/owner-ledger.md).

## Session and repository providers

```dart
final ownerPathsProvider = Provider<OwnerPaths>((ref) { /* throws NoOwnerSession when signed out */ });

final jobRepositoryProvider = Provider<JobRepository>(
  (ref) => JobRepository(ref.watch(ownerPathsProvider)),
);
```

Every repository provider is built from `ownerPathsProvider` and is invalidated on sign-out.

## Stream providers check the session first

```dart
final todaysJobsProvider = StreamProvider.autoDispose<List<JobModel>>((ref) {
  if (ref.watch(ownerUidProvider) == null) return const Stream.empty();
  return ref.watch(jobRepositoryProvider).watchToday();
});
```

Use a stream only for one bounded listener (today's jobs, one month of ledger entries).

## One-shot data

```dart
final techniciansProvider = FutureProvider.autoDispose<List<TechnicianProfile>>(
  (ref) => ref.watch(technicianRepositoryProvider).fetchAll(),
);
// Pull-to-refresh: await ref.refresh(techniciansProvider.future) in ArcticRefreshIndicator.onRefresh
```

Use `FutureProvider` for roster, companies, reports, reconciliation, and statements.

## Derived providers (no extra listeners)

```dart
final unpaidJobsProvider = Provider.autoDispose<AsyncValue<List<JobModel>>>((ref) =>
    ref.watch(monthlyJobsProvider(month)).whenData(
          (jobs) => jobs.where((j) => !j.isPaid).toList(),
        ));
```

Day, today, and per-technician views derive from the month in Dart. Never add a per-day `StreamProvider`. Today providers must roll over at midnight.

## Notifiers

`AsyncNotifierProvider` for async state with methods (reassign, mark paid); `NotifierProvider` for form and filter state. Actions call repositories and then `ref.invalidate` the affected one-shot providers.

## AsyncValue in widgets

```dart
ref.watch(todaysJobsProvider).when(
  data: (jobs) => JobList(jobs: jobs),
  loading: () => const ListSkeleton(),
  error: (e, _) => ErrorCard(error: e, onRetry: () => ref.invalidate(todaysJobsProvider)),
);
```

## Rules

- Every provider has a consumer; invalidate-only providers are removed.
- `ref.watch` in `build`, `ref.read` only in callbacks.
- Dart-side filtering for small bounded sets; a Firestore filter only when it needs a shipped index.
- Domains stay apart: jobs, ledger, AC installs.
- Auth errors propagate with `Stream.error`.
