---
description: State management rules for provider-layer files (Riverpod 3.x, owner-scoped).
paths:
  - lib/features/*/providers/**
  - lib/core/providers/**
---

# State Management Rules — AC Techs (Riverpod 3.x)

## Owner-scoped providers

- Session chain: `authStateProvider` → `currentUserProvider` → `ownerUidProvider` → `ownerPathsProvider` (throws `NoOwnerSession` when signed out).
- Every repository is a `Provider<XRepository>` built from `ownerPathsProvider`. Providers built on it are invalidated on sign-out so no data leaks between accounts.
- Stream providers read `ownerUidProvider` first and return an empty stream or list when it is null.
- Auth errors propagate: `currentUserProvider` uses `Stream.error(e, st)`, never `Stream.value(null)`. A missing profile is a distinct typed state.

## Choosing a provider

- `StreamProvider`: one bounded real-time listener (today's jobs, a month of ledger entries).
- `FutureProvider`: one-shot reads (roster, companies, reports, reconciliation, statements); use `ref.invalidate` for refresh.
- `AsyncNotifierProvider`: async state with methods; `NotifierProvider`: local form and filter state.
- Prefer `@riverpod` code generation where the project already uses it. Naming: `<noun>Provider`.
- Keep providers thin; business logic lives in repositories. `ref.watch` in `build`, never `ref.read`. Use `autoDispose` and `keepAlive()` only when caching is intentional.
- Widgets handle all three `AsyncValue` states.

## Rules

- **No zero-consumer providers.** Write the consumer first. A provider only referenced by `ref.invalidate()` must be removed.
- **No per-day listeners.** Day views derive from the monthly stream with `Provider.autoDispose.family`; today's providers must roll over at midnight. Budget: [firebase](firebase.md).
- Two providers must not read the same Firestore path; consolidate and derive.
- One shared combiner for multiple `AsyncValue`s; do not copy `_combineAsyncValues` helpers.
- Domain boundaries: jobs, ledger ([owner-ledger](owner-ledger.md)), and AC installs each have their own provider files; never cross them.
