---
applyTo: lib/features/import/**,lib/features/reports/**,lib/core/services/**,lib/core/utils/**,lib/l10n/**
---

# Import, Reports, Numerals, and Localization — AC Techs (solo model)

## Localization

- Every user-visible string uses `context.l10n.*` in English, Urdu (RTL), and
  Arabic (RTL); keys exist in all three ARBs. Reuse an existing key before
  adding one. Technical Excel/PDF headers use l10n where practical.
- No role, approval, workspace, or settlement vocabulary: the user is the
  *owner*; a technician is a roster profile.
- Run `flutter gen-l10n` after ARB changes and verify key parity.

## Western digits everywhere

Every number on screen, in Excel, and in PDF uses `0-9`, regardless of locale.
Route text through `AppFormatters.safeText()` /
`NumeralNormalizer.normalizeForDisplay()`. Numeric inputs put
`const WesternDigitsInputFormatter()` **before** any
`FilteringTextInputFormatter`. When parsing imports, westernize digits before
stripping non-numeric characters (stripping first turns Eastern digits into
`0`).

## Excel ingestion

- Read workbooks only through `XlsxReader`: `tryDecode(bytes)` (never
  `Excel.decodeBytes` directly) and `resolvedRows(sheet)` for single-column
  reads so merged invoice cells resolve. The typed multi-column historical
  import keeps raw rows to avoid horizontal merge spill.
- Ingest Jobs is the single Today/Historical manual/Excel entry; mode/type
  pass into its nested wizard. See [operations flow](../../docs/governance/OPERATIONS_FLOW.md).
- Company job intake scans every sheet. Imports map names/phones to
  roster profiles, run as staged dry-run first, and never write unbounded
  batches (≤ 400).
- Invoice numbers are westernized before the frozen `InvoiceUtils.normalize`.
- Source payment columns are reference metadata, not company receipt or payout
  confirmation. Financial behavior follows [D-009](../../docs/governance/DECISION_REGISTER.md).

## Reports and exports

- No approval or admin-note columns. Provide technician, company, and day
  statements, stating whether the technician is current or at-time.
- Null or zero numeric report cells export as blank text via the
  `_intCell`/`_doubleCell` helpers, not literal `0`.
- Bilingual (Urdu/Arabic) output uses the bundled fonts. Reads are bounded
  and paginated, never truncated silently.
- New customer extra-service invoices always render English and Arabic together
  with the owner's header/footer; historical issued document kinds remain readable.
