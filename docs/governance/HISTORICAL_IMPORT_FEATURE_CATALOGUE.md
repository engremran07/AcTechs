# Historical Import Feature Catalogue

This catalogue reconciles the research and proposed feature groups in
[`historical/features.txt`](../../historical/features.txt) with the current
solo-model product. The source is a narrative proposal, not an accepted
implementation specification. Its suggested hybrid backend, workspace/tenant
model, privileged approvals, Cloud Storage/Functions, and external AI
processing are not adopted: they conflict with D-008, the Spark-only boundary,
or the local-data requirement. Owner review of an individual staged row is
not a multi-role approval workflow.

The source's A-I groups below use line numbers as temporary anchors. A
first-pass search found 16 explicit `WB-01` through `WB-16` references; the
previously reported total of 136 feature IDs has not been independently
reconciled. Do not treat that count as verified or invent stable IDs.

| Source group | Current evidence and status | Accepted work / gap |
| --- | --- | --- |
| A. Workbook inspection and structural recovery (lines 1543-1647) | `XlsxReader` provides guarded decode, merged-cell recovery, and 20,000-row/200-column limits. Import scanning now reports empty/unrecognized sheets, repeated headers, formula/error cells, and values beyond inferred headers; mapped formulas and anomalous rows are blocked. Hidden worksheet/row/column metadata is not exposed and is disclosed to the owner. | P0: `review-workbook-data-safely`, `harden-unified-daily-historical-workbooks`. Full hidden-data inspection, shifted-value inference, and exact file-repeat confirmation remain open. |
| B. Column mapping and schema intelligence (lines 1648-1726) | Existing header detection, synonym/fuzzy suggestions, sample values, per-company presets, layout fingerprints, mapping validation, and row parsing are in use. | Keep one mapping flow. Extend only after evidence shows a real mapping gap; never auto-correct ambiguous values. Covered by `solo-import-column-mapping` and the import unit/widget tests. |
| C. Company and technician reconciliation (lines 1727-1849) | The owner selects a company for the workbook; technician matching uses normalized names/phones and requires confirmation for fuzzy candidates. | P0: `map-company-technician-history`. Worksheet-level company overrides and a reviewed historical identity catalogue remain open. Never merge same-name roster profiles across companies automatically. |
| D. Data cleansing and normalization (lines 1850-1998) | Existing deterministic cleanup trims whitespace/invisible marks and westernizes digits; parsers handle supported date, amount, unit, and phone forms. Formula-derived mapped values are not trusted. | P0: `review-workbook-data-safely`. Preserve ambiguous date/number/identifier interpretations and original values for owner review; no factual correction by fuzzy guessing. |
| E. Business validation and error detection (lines 1999-2105) | Staging validates required invoice/date/contact and supported units/statuses, detects normalized invoice duplicates, and exposes row issues before writes. Imported client name remains optional; source contact is required. | Keep existing job and D-009 payment semantics. Cross-record contradictions, broader configurable rules, and business-duplicate review remain open; see `centralize-daily-historical-ingestion`. |
| F. Human review and approval (lines 2106-2184) | The local dry-run exposes ready, warning, duplicate, invalid, and skipped rows, with technician resolution and row-level reasons. | Preserve owner-only review and explicit row choices. Do not add approver roles, approval queues, or multi-user authorization under D-008. Inline correction and broader decision-history behavior remain open. |
| G. Import integrity, database safety and traceability (lines 2185-2277) | Import batches support bounded writes, cancellation/resume, duplicate protection, and rollback. Imported jobs retain file, sheet, and source-row metadata; all persisted data remains owner-scoped. | P0: `throttle-month-year-imports` and `harden-unified-daily-historical-workbooks`. Exact repeat-file fingerprints, full row disposition, and scale-safe recovery need evidence. Original workbook bytes remain local to the current import session; no server or cloud-file staging is accepted. |
| H. Historical dashboard and reporting (lines 2278-2362) | Existing Jobs/Reports surfaces provide bounded owner data views; the requested historical company/technician comparison is not yet fully verified. | P1: `add-company-history-filters`, dependent on `map-company-technician-history`. Keep filters owner-scoped and queries bounded; do not model companies as tenants. |
| I. Performance, security and reliability (lines 2363-2463) | Current parsing materializes a workbook and enforces 20,000 rows and 200 columns per sheet; this is not evidence for the proposed 10,000-100,000 record target. `excel_plus` claims streaming and legacy XLS support, but its performance claims are not independently benchmarked and its current dependency ranges conflict with the project's pinned spreadsheet/PDF family. | P0: `evaluate-local-workbook-engine`, then `validate-local-large-workbooks`. Benchmark only anonymized fixtures. Do not add a package, use a server, or claim 100k support without compatibility, license, privacy, memory, and recovery evidence. |

## Prioritized queue mapping

1. **P0 data safety:** `review-workbook-data-safely`,
   `centralize-daily-historical-ingestion`, and
   `harden-unified-daily-historical-workbooks`.
2. **P0 attribution and budget:** `map-company-technician-history` and
   `throttle-month-year-imports`.
3. **P0 engine and scale evidence:** `evaluate-local-workbook-engine` and
   `validate-local-large-workbooks`.
4. **P1 historical reporting:** `add-company-history-filters`.

The proposed Python/Cloud Run/Cloud Tasks architecture, Firebase Storage,
workspace/tenant records, administrator approval, and external workbook/AI
processing are rejected for this product under D-008. Reconsideration requires
the formal decision-change process; this catalogue does not authorize it.

## Current validation references

- Reader and structural diagnostics: `test/unit/services/xlsx_reader_test.dart`,
  `test/unit/import/mapping/header_scanner_test.dart`, and
  `test/unit/import/mapping/row_parser_safety_test.dart`.
- User review and lineage: `test/widget/import/historical_import_screen_test.dart`.
- Existing staging, identity, quota, and rollback behavior:
  `test/unit/import/staging/`.
- Canonical boundaries: [D-008](./DECISION_REGISTER.md),
  [SOLO_CONTRACT.md](./SOLO_CONTRACT.md), and
  [FIREBASE_SPARK_SAAS_LIMITS.md](./FIREBASE_SPARK_SAAS_LIMITS.md).
