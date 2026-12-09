# Domain Architecture

Status: rewritten for the solo model ([D-008](governance/DECISION_REGISTER.md)).
All data belongs to one owner and lives under `users/{uid}/…`; see the
[solo contract](governance/SOLO_CONTRACT.md) for exact paths and models.

## Business domains

| Domain | Collections (under `users/{uid}/`) | Primary models | UI ownership |
| --- | --- | --- | --- |
| Jobs | `jobs`, `invoice_claims`, `daily_invoices` | `JobModel`, `InvoiceClaimModel`, `DailyInvoiceModel` | `features/jobs`, Today, All Jobs, Ingest tabs |
| Roster | `technicians`, `companies` | `TechnicianProfile`, `CompanyModel` | Technicians and Companies screens (side drawer) |
| In/Out | `expenses`, `earnings` | `ExpenseModel`, `EarningModel` | `features/money`, Money tab |
| AC installs | `ac_installs` | `AcInstallModel` | `features/money`, installs screen |
| Settings | `settings/branding`, `settings/preferences` | `AppBrandingConfig` | Settings screen |

## Why this separation exists

- Jobs represent invoice-based field work for customers, with a technician from the roster.
- In/Out represents the owner's own daily money in and out; `technicianId` is optional attribution only.
- AC installs are per-unit-type daily install records.
- A job document contains no expense or earning sub-documents.

## Job model

- `status`: `open`, `completed`, `partial`, `postponed`, `cancelled`.
- Company receipt and per-technician payout are separate under [D-009](governance/DECISION_REGISTER.md). Aggregate `paymentStatus` is `paid` only after all current assignees are paid; it remains independent of lifecycle `status`. No blanket month-wide payout action.
- `technicianId` plus a name and phone snapshot; reassignable at any time. Each change appends to `assignmentLog` (cap 50) in the same transaction.
- `visits` (cap 50) track follow-up work; `technicianShares` hold owner-entered per-technician unit shares and must match the job's units per type.
- Daily invoice ingestion creates `daily_invoices` entries with the technician pre-assigned; converting one creates the job and its claim atomically.

## Enforced boundaries

- Repositories are collection-specific and built from the owner paths; none reads another owner's data.
- Day views derive from monthly providers instead of opening extra listeners. Every query has `limit()`.
- Roster and companies use one-shot, cache-first reads.
- Rules validate each collection independently and need no `get()` calls.
- `InvoiceUtils` normalization is frozen; claim ids stay `companyId-normalized`.

## Navigation ownership

- One shell with five tabs: Today, All Jobs, Ingest, Money, Customer Invoices, shown in a floating auto-hide bar (a rail on wide layouts).
- A standard side drawer replaces More; Company Payments is secondary. Customer Invoices and Company Payments are the two invoice/payment entry points; Money remains the separate owner cash ledger.
- Today/Historical manual/Excel ingestion is centralized in Ingest; no competing Import, Reconciliation or Received Invoices menu entries.
- Detail, edit, and tool screens are pushed with `context.push`; `context.go` is only for tab changes and auth redirects.
- Roles, role shells, `/tech/*` and `/admin/*` routes, and the zoom drawer no longer exist.

## Retired domain concepts

Settlement, shared-install aggregates, approvals, month-closure notices,
workspaces, and the Drive image library are retired. See the
[ADR supersession index](ADR.md#supersession-index).
