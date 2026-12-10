# AC Techs Operations Flow (Solo Model)

**Status:** Binding description of the interconnected daily flow
(owner decisions, 2026-12-08). Routes and APIs live in
[SOLO_CONTRACT.md](SOLO_CONTRACT.md); this page explains how the pieces
connect.

## The one flow

```text
Companies ──► Ingest Jobs ──► Today's Jobs ──► All Jobs history
                 │   customer + per-type units                        status +
                 │   solo / shared allotment                          payment
                 │
                 ├──► Customer extra-service invoice (English + Arabic)
                 ├──► Company payment reconciliation ──► Per-technician payout
                 └──► Today / Historical (manual or mapped Excel)
```

1. **Companies** are the invoice sources the owner works with. A name is
   required; the billing period is optional metadata.
2. **Ingest Jobs** (the Ingest tab) is the single entry form where a company order enters the
   system — by Excel upload or manual entry. A manual entry captures the
   *customer* (name, phone — any country, city, area) and the *per-type unit
   breakdown*: Split, Window, Freestanding, Cassette, Duct, and the matching
   uninstallation types. Each job is either **installation** or
   **maintenance**; maintenance calls need no installation units and cannot
   carry shared-install allotments. Today/Historical mode and job type carry
   into the nested Excel wizard. Today dates all rows today; Historical
   preserves mapped file dates. Historical manual dates persist for the next
   entry, and changing mode retains other form fields. City/area and
   Duct/Cassette columns are mapped.
3. **Intake auto-creates the job.** Saving an intake entry immediately creates
   the linked `JobModel` (intake, exclusive invoice claim and job are written
   atomically; duplicate invoices leave no orphan intake). During manual
   installation intake the owner chooses the allotment:
   - **Solo** — one technician (or unassigned, to be assigned later).
   - **Shared** — multiple roster technicians, each allotted per-type units
     that must sum exactly to the entered breakdown
     (`JobModel.sharesMatchUnits`).
     Every supported AC and uninstallation type is available in the type
     dropdown. The explicit even-split action assigns whole units only; the
     owner assigns any remaining units by agreement. For example, 5
     freestanding units across 2 technicians starts at 2 each with 1 left.
     No fractions, halves, points or arbitrary remainder assignment are used.
   The lead technician and the shared allotment can both be **changed at any
   time later** from job details; lead changes are logged (`assignmentLog`).
   Excel rows start solo with mapped/resolved technicians; the preview source
   step explains that shared allotment is edited on the saved job rather than
   inferred or silently discarded.
4. **Today's Jobs** lists today's work across companies, showing company,
   type and technician, with direct lifecycle actions. **All Jobs** is a
   separate all-date, cursor-paginated history with status, company,
   technician, payment and search filters, explicit errors and retry.
   At **end of day** the owner updates each job's status
   (`open → completed | partial | postponed | cancelled`). Unitless
   maintenance cannot be marked partially installed.
5. **Customer Invoices** starts with a selected ingested job and issues a
   VAT/non-VAT invoice for extra brackets, pipe, tape, labour or other
   services. English and Arabic always appear together on the same invoice.
   The header/footer builder is inside this domain, not another menu option.
   There is **no standing customers entity**: customer details are copied
   from the job into the invoice snapshot.
6. **Company Payments** accepts the company's received-payment Excel or
   one-by-one manual reconciliation against installed jobs. Review unmatched,
   duplicate and ambiguous references before confirming company receipt.
   Receipt is not a technician payout and must be confirmed before payout.
   The owner marks each assigned
   technician paid separately; a shared job's aggregate `paymentStatus`
   becomes `paid` only after all assigned technicians are paid. Lifecycle
   status is unchanged. See [D-009](DECISION_REGISTER.md).
7. **AC installations** is the owner's personal share log (own units out of
   shared invoices). The screen also derives a read-only per-type summary from
   the period's completed jobs (day view reuses the Today listener; month view
   is one bounded query), alongside the manual share entries.
8. **Historical import**, reached only through Ingest, bulk-ingests past
   company Excels through the column-mapping wizard. Client contact must be
   mapped and present on each imported row; client name is optional and is
   never synthesized. Rows without contact stay invalid for owner review.
   Imported rows create jobs exactly like manual intake, inside the write budget.
   Estimates include all three per-row writes (job, claim, converted intake)
   and import checkpoints; rollback removes all three records for that import.
   Imported paid/date columns remain source-reference metadata; the owner
   confirms company receipts and technician payouts in Company Payments.

The five primary branches are Today, All Jobs, Ingest, Money and Customer
Invoices. A standard side drawer holds secondary destinations including
Company Payments, Technicians, Companies and Settings; it replaces More.
Customer Invoices and Company Payments are the two invoice/payment entry
points; Money remains the owner's separate daily cash ledger.
`/jobs/new` is only a compatibility redirect to `/invoices`; `/import`
redirects to the nested `/invoices/import` wizard. There is no
second manual-entry sheet. The separate personal installation ledger is
retained as secondary functionality, not a competing job-ingestion path.

## Removed concepts

Standing **customers** (collection, screens, routes) are removed — intake
carries the customer details. Roles, workspaces, approvals, settlement, and
the period lock remain removed per
[D-008](DECISION_REGISTER.md) and the owner's 2026-12-08 instructions.
