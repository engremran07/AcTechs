---
applyTo: lib/features/jobs/**,lib/features/technicians/**,lib/features/companies/**,lib/features/invoices/**
---

# Jobs, Roster, Companies, Invoices — AC Techs (solo model)

Contract: [solo contract](../../docs/governance/SOLO_CONTRACT.md),
[plan section 2.2](../../docs/governance/SOLO_MODEL_PLAN.md). Decision:
[D-008](../../docs/governance/DECISION_REGISTER.md).

## Roster profiles

- A technician is `TechnicianProfile`: name, worldwide E.164 phones (PK `+92`
  default, one primary, at most `maxTechnicianPhones`), note, `archived`. No
  account, no role. Names may repeat; `id` is unique.
- Phones are stored as E.164. A duplicate phone **warns and asks**; never merge
  silently. Archive instead of delete; archived profiles stay on historical
  jobs.
- One central searchable technician picker is reused everywhere; do not build
  per-screen pickers.
- Roster and companies load with one cache-first `get()` (not a listener).

## Job lifecycle

- `status`: `open → completed | partial | postponed | cancelled`; independent
  `paymentStatus` (`unpaid|paid`). Use the enums, never string literals.
- Partial jobs track units ordered/done/remaining with a reason; follow-ups are
  `visits` (capped at `maxVisitsPerJob`).
- Multi-technician work is owner-entered `technicianShares`; `sharesMatchUnits`
  must hold against the invoice totals. Whole-unit allocation behavior is
  defined in [operations flow](../../docs/governance/OPERATIONS_FLOW.md).
- Receipt, per-technician payout and reassignment semantics follow
  [D-009](../../docs/governance/DECISION_REGISTER.md) and the model contract;
  do not restore blind month-wide payouts.
- Technician name/phone on the job are snapshots. Reports default to the job's
  **current** technician and must say whether they use current or at-time.

## Reassign any time

Reassignment is allowed in every status, including completed. The field change
and an `assignmentLog` entry `{at, from, to}` are written in one transaction;
the log is append-only and capped at `maxAssignmentLogPerJob`. Never rewrite or
drop log entries.

## Invoices and claims

- `InvoiceUtils.normalize*` and `normalizeWithCompanyPrefix` are **frozen**:
  changing them invalidates claim IDs (`companyId-normalized`). Westernize
  digits with `NumeralNormalizer` before normalizing imported invoice numbers.
- Submission reserves the claim inside the same Firestore transaction as the
  job write (no preflight-then-write race). Duplicate raises a typed
  `AppException`; archiving a job releases or retains its claim consistently.
- `fetchInvoiceClaimsForCompany` filters by `createdAt` and applies a hard
  `limit()`; every `get()` is wrapped to throw `AppException`.
- Daily invoice ingestion creates pre-assigned jobs atomically and marks the
  `daily_invoices` entry converted.

## Budget and errors

Bounded `limit()` and pagination everywhere (no 150/500 truncation that skews
reports); one bounded listener for today's jobs; derive day and month views;
batches ≤ 400. Repositories wrap Firebase calls and throw `AppException`
subclasses; the UI shows a localized error card, never raw errors.
