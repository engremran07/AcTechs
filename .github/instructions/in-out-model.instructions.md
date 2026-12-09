---
applyTo: lib/features/money/**,lib/features/payments/**
---

# Money Ledger and Payments — AC Techs (solo model)

Filename kept for link stability; it now covers the owner's cash **In/Out**
ledger and manual job **payments**. Contract:
[solo contract](../../docs/governance/SOLO_CONTRACT.md).

## Separate domains — never cross-wire

| Domain | Path under `users/{uid}/` | Model |
| --- | --- | --- |
| Jobs | `jobs/` | `JobModel` |
| In/Out ledger | `expenses/`, `earnings/` | `ExpenseModel`, `EarningModel` |
| AC installs | `ac_installs/` | `AcInstallModel` |

A job has no expense/earning sub-documents (job `expenses` is a plain amount
field). Ledger screens never watch job providers. `technicianId` on a ledger
entry is optional attribution only; empty means the owner.

## Ledger rules

- No approval flow, status enum, or reviewer fields. Entries are saved
  directly.
- Archive, never `delete()`: `archiveExpense/Earning/Install`, with a short
  in-session undo. Streams filter `isDeleted == true` in Dart.
- One listener per month (`monthlyEarningsProvider`,
  `monthlyExpensesProvider`); today and single-day views derive from it. The
  derived "today" provider must roll over at midnight. No per-day listener.
- Navigation: shell tab `/money`; pushed `/inout` (optional date `extra`),
  `/summary`, `/installs`. Day cards in history push `/inout` with the date;
  never push the read-only `/summary` for a day.

## Payments (manual, per job)

- `paymentStatus` is `JobPaymentStatus.unpaid|paid` with `paidAt`; use the
  enum, never string literals. There is no handshake, correction, or dispute
  state.
- The owner ticks jobs to tally, or marks every job of a month paid in bulk:
  batched writes of at most 400, resumable, with an explicit partial-failure
  message. Marking paid never changes the job lifecycle `status`.
- Job cards always show the technician's name and contact number; call and
  WhatsApp shortcuts use `tel:` and `wa.me` with the normalized number
  (WhatsApp icon, never an SMS icon).

## Tests

Monthly derivation and midnight rollover, archive/restore round trip, bulk
mark-paid batching and partial failure, and rules emulator cases (owner
allowed, cross-owner denied, unknown key denied).
