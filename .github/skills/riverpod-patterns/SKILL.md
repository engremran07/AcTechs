---
name: riverpod-patterns
description: Riverpod 3.x provider patterns for the AC Techs owner-scoped data layer. Activate when creating or modifying providers, working with AsyncValue, or debugging state management issues.
---

# Riverpod Patterns — AC Techs (solo model)

Instruction file:
[firestore-data-layer](../../instructions/firestore-data-layer.instructions.md).
Budget and path rules: [firestore-patterns](../firestore-patterns/SKILL.md).

## Owner scoping

- `authStateProvider` → `currentUserProvider` → `ownerUidProvider` →
  `ownerPathsProvider`. Repository providers are `Provider<XRepository>` built
  from `ownerPathsProvider` and invalidated on sign-out.
- A stream provider reads `ownerUidProvider` first and returns an empty stream
  when null; it never calls `ownerPathsProvider` while signed out
  (`NoOwnerSession`).
- Auth errors propagate (`Stream.error`); never swallow into `null`.

## Choosing a provider

- Today's jobs and the current month ledger: `StreamProvider.autoDispose`
  (one bounded listener).
- Roster, companies, reports, stale lists: `FutureProvider.autoDispose`
  (one-shot `get()`, `ref.invalidate` to refresh).
- Single-day or filtered views: `Provider.autoDispose` derived from the
  monthly provider.
- Form or multi-step action state: `AsyncNotifier` / `Notifier` with methods.

Use code generation (`@riverpod`) where practical. Do not add a second
listener for a path already watched; derive with `whenData`.

## Derived providers

```dart
final dailyEarningsProvider = Provider.autoDispose
    .family<AsyncValue<List<EarningModel>>, DateTime>((ref, date) {
  final month = DateTime(date.year, date.month);
  return ref.watch(monthlyEarningsProvider(month)).whenData(
    (list) => list.where((e) => isSameDay(e.date, date)).toList(),
  );
});
```

"Today" providers must not freeze at build time; recompute across midnight.

## AsyncValue in widgets

Use `when` with localized loading (shimmer), error (custom localized card with
retry), and data states. Never show a raw exception.

## Rules

- Every provider has at least one `ref.watch/read/listen` consumer outside its
  definition; `ref.invalidate` in sign-out is not a consumer.
- Business logic lives in repositories and notifiers, not widgets.
- Do not use `ref.read` inside `build` for reactive data.
- Test with `ProviderContainer` overrides and `fake_cloud_firestore`; include a
  sign-out isolation test (no data from the previous owner survives).
