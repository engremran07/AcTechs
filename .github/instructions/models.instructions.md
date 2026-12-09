---
applyTo: lib/core/models/**/*.dart
---

# Model Conventions — AC Techs (solo model)

Canonical shapes: [solo contract section 2](../../docs/governance/SOLO_CONTRACT.md).
Models are created or changed only in a dedicated model task, because Freezed
generation (`dart run build_runner build`) must follow.

## Required structure

1. `@freezed` (no plain Dart models), with `fromFirestore(DocumentSnapshot)`
   and `toFirestore()` (omit `id`).
2. Timestamps use the `_timestampFromJson` / `_timestampToJson` helpers.
3. Every optional field has `@Default(...)` or a `JsonKey` default so partial
   documents deserialize.
4. Enums are stored by `name` (`JobStatus`, `JobPaymentStatus`,
   `DailyInvoiceStatus`); never hardcode status strings in Dart.
5. Soft-deletable models carry `isDeleted` (default false) and `deletedAt`.

## Domains and vocabulary

- Owner subtree only. No role, workspace, approval, review, settlement, or
  shared-install fields. Technician fields are a roster `technicianId` plus
  name/phone **snapshots**.
- Separate domains, never cross-wired: **Jobs** (`JobModel`), **Money ledger**
  (`ExpenseModel`, `EarningModel`; optional `technicianId` attribution only),
  **AC installs** (`AcInstallModel`), **Roster** (`TechnicianProfile`), plus
  `CompanyModel`, `InvoiceClaimModel`, `DailyInvoiceModel`.
- Phones are `TechnicianPhone {e164, country PK|SA, isPrimary}`; lists have
  caps from `AppConstants` (`maxTechnicianPhones`, `maxVisitsPerJob`,
  `maxAssignmentLogPerJob`).

## New-field checklist

For any new field evaluate every affected surface in the same change:

1. `firestore.rules`: the collection's key allow-list, type/size validator, and
   immutability (`createdAt`), with no `get()`/`exists()`.
2. `firestore.indexes.json` if the field is queried or ordered.
3. Repository write paths, import service, reports, and Excel/PDF export.
4. Document size: arrays stay capped (the 1 MiB document limit).
5. Localization keys for any user-visible label (en, ur, ar).

## Tests

- Missing-key default (simulates an old document) and round-trip serialization.
- A rules emulator case that accepts the new field and one that rejects an
  unknown or oversized value.
