# AC Techs — Product Requirements Document (PRD)

**Version:** 3.0.10+6143 (source version; not built)
**Last Updated:** 2026-12-11
**Status:** Solo model (D-008) implemented · installed release 3.0.9+6142 fixes compact-screen import and invoice action visibility and is launch-verified on the test device · source version 3.0.10+6143 has not been built or installed · D-010 baseline remains the installed arm64 APK · no rules or indexes changed · no Hosting or Play deployment

> The solo model described below replaces the multi-role, single-workspace
> product of 2.8.5. Production reset and cutover stay behind the
> [safety gates](governance/SOLO_MODEL_PLAN.md#10-safety-gates-not-executed-by-this-plan).
> Binding sources: [D-008](governance/DECISION_REGISTER.md),
> [solo model plan](governance/SOLO_MODEL_PLAN.md), and the
> [solo implementation contract](governance/SOLO_CONTRACT.md).

---

## 1. Vision

AC Techs is a single-owner app for running an AC installation business in
Saudi Arabia and Pakistan. The owner records daily installs, ingests the
invoices received from companies, assigns each job to a technician from a
roster, tracks end-of-day job status, and tallies payments manually.

- Anyone can install the APK or open the web app, register with email and
  password, and own a private account.
- The owner has every feature in one interface. There are no workspaces,
  roles, approvals, supervisors, or platform superadmin.
- Technicians are roster profiles (name and phone numbers), not accounts.
- Languages: English, Urdu (RTL), Arabic (RTL). Western digits everywhere.

---

## 2. Users

| User | Access | Key workflows |
| --- | --- | --- |
| **Owner** | Android and web, one private account | Record jobs, ingest daily invoices, manage the technician roster, update job status, reassign, mark payments, export reports |
| **Technician** | No app access | A roster profile only; contacted by call or WhatsApp |

---

## 3. Feature Inventory

### 3.1 Jobs and Lifecycle

| Feature | Status | Notes |
| --- | --- | --- |
| Job record | 🟡 Specified | Installation or maintenance; company, invoice number, customer name/phone/city/area, AC units for installations, charges, date, technician snapshot; all-date paginated history with lifecycle/company/technician/payment/search filters |
| Job status lifecycle | 🟡 Specified | `open` → `completed`, `partial`, `postponed`, `cancelled`; set per job at end of day |
| Partial installs and follow-up visits | 🟡 Specified | Units ordered, done, and remaining with a reason; bounded `visits` list (cap 50) |
| Independent payment status | 🟡 Specified | Company receipt and technician payout are separate; aggregate payout becomes paid only after every assigned technician is paid; lifecycle is independent (D-009) |
| Manual payment tally | 🟡 Specified | Confirm an individual company receipt, then record each technician's payout; no month-wide payout shortcut |
| Technician reassignment | 🟡 Specified | Any time, including after completion; append-only `assignmentLog` written in the same transaction |
| Multi-technician shares | 🟡 Specified | All AC/uninstallation types via dropdown; whole-unit equal-split proposal with remainders assigned manually by agreement; exact per-type checksum before saving |
| Duplicate-invoice guard | 🟡 Specified | `invoice_claims` with the frozen `InvoiceUtils` normalization |
| Soft archive and restore | 🟡 Specified | `isDeleted`/`deletedAt`; hard delete only in account wipe |

### 3.2 Technician Roster

| Feature | Status | Notes |
| --- | --- | --- |
| Roster profiles | 🟡 Specified | Name, note, archive/restore; names may repeat, the id is unique; at most 200 per owner. Exact normalized names and unique phones can match automatically; fuzzy import candidates require owner review, and a confirmed new profile may start without a phone |
| Phone numbers | 🟡 Specified | One primary plus up to 4 numbers; any country via a searchable global dial-code picker; the owner can set an app-wide default (Pakistan until changed), override it per field, and explicit +/00 prefixes take precedence; PK (+92) and SA (+966) validated strictly; stored as E.164 |
| Owner default phone country | 🟡 Implemented | Stored under the owner settings subtree; applies to new phone inputs and local import parsing, while existing international numbers and explicit +/00 prefixes retain their country |
| Duplicate-phone warning | 🟡 Specified | Warn, never silently merge |
| Technician picker | 🟡 Specified | One searchable picker reused by job entry, ingestion, and reassignment |
| Contact shortcuts | 🟡 Specified | Call, and a free WhatsApp button that opens `wa.me` with the normalized number; WhatsApp icon, never an SMS icon; no live number validation |
| Technician card contact | 🟡 Specified | A saved job always shows the technician's name and contact number |

### 3.3 Daily Invoice Ingestion

| Feature | Status | Notes |
| --- | --- | --- |
| Atomic intake and source-invoice links | 🟡 Specified | Jobs, claims and linked `daily_invoices` records are created together; Ingest is entry-only, not a second job list |
| Manual intake entry | 🟡 Specified | One Ingest Jobs form for Today or Historical; installation solo/shared or maintenance; manual entry or Excel; historical manual dates persist for repeated entries |
| Convert to job | 🟡 Specified | Manual ingestion atomically writes converted intake, job and exclusive claim; existing pending records may still be converted; no orphan intake after duplicate rejection |
| Historical import | 🟡 Specified | Excel wizard inside Ingest, no separate Import menu; carries Today/Historical and installation/maintenance choice; historical mode preserves mapped dates, daily mode dates rows today; client contact must be mapped and present, while client name is optional and never synthesized; dry run, duplicates, rollback and shared allocation editing retained; source payment columns are reference metadata, never payout confirmation; empty and unrecognized worksheets are reported, repeated headers and mapped formula/error cells are blocked for review, and hidden-sheet/row/column visibility limitations are disclosed |
| Company payment reconciliation | 🟡 Specified | Company payment Excel or manual references matched against the company's installed jobs across dates; review duplicate, unmatched and ambiguous references before confirming receipt |
| Per-technician payouts | 🟡 Specified | Company Payments records each assigned technician paid separately; a shared job is paid out only when everyone is paid; reassignment preserves payout evidence |

### 3.4 Money (In/Out and AC Installs)

| Feature | Status | Notes |
| --- | --- | --- |
| Daily expense and earning entry | 🟡 Specified | Owner's own cash in/out; optional technician attribution |
| Monthly summary | 🟡 Specified | Derived from monthly queries; no per-day listeners |
| AC install log | 🟡 Specified | Per-type daily install records |

### 3.5 Reports and Documents

| Feature | Status | Notes |
| --- | --- | --- |
| Excel export | 🟡 Specified | Blank cells for null or zero numbers; Western digits |
| PDF export | 🟡 Specified | RTL-aware; technician, company, and day statements; states whether the current or at-work-time technician is used |
| Customer extra-service invoices | 🟡 Specified | Enter customer details manually or optionally select an ingested customer job, add brackets/pipe/tape/labour/custom services and issue VAT/non-VAT; preview the rendered invoice pages as images; always English and Arabic together; manage the existing header/footer profile in Settings; historical issued documents remain readable |

### 3.6 Navigation and Shell

| Feature | Status | Notes |
| --- | --- | --- |
| Single shell with five destinations | 🟡 Specified | Today, All Jobs, Ingest, Money, Customer Invoices; standard side drawer replaces More (D-009), with roster, companies, Company Payments and reports; Profile and Settings are grouped under the account identity; no competing Import, Received Invoices or Reconciliation entries |
| Floating auto-hide bottom bar | 🟡 Specified | Rounded, inset, hides on scroll down and returns on scroll up; always visible at scroll top; honors reduced motion and RTL |
| Bottom clearance | 🟡 Specified | One shared inset publishes the bar extent; no list, form, FAB, or action overlaps the bar |
| Tablet and desktop rail | 🟡 Specified | `NavigationRail` at the existing breakpoints |

### 3.7 Account and Platform

| Feature | Status | Notes |
| --- | --- | --- |
| Registration and email verification | 🟡 Specified | Register, verification gate, idempotent first-run onboarding, password reset |
| Account deletion | 🟡 Specified | Re-authenticate, mark wiping, resumable batched delete of every subcollection, delete profile, delete Auth user last |
| Owner data isolation | 🟡 Specified | All data under `users/{uid}/…`; rules need no `get()` calls |
| Multilingual (EN/UR/AR) | ✅ Shipped | RTL support, locale-aware fonts, ARB parity gate |
| What's New dialog | ✅ Shipped | Source integration now invokes once per installed build from the real shell, records only after dismissal, and adds localized emoji/icon highlights and expandable release history; current changes are not yet released |
| Profile language and appearance | ✅ Shipped | Language and theme controls are in Profile; Settings no longer duplicates them |
| Offline persistence | ✅ Shipped | Firestore local cache |
| Legal and compliance pages | 🟡 Specified | About (A3onisLabs), privacy policy, and account-deletion info pages reachable from Settings; required for Play listing |
| Business branding logo | 🟡 Specified | Base64 logo upload with intelligent resize/compression (≤ 200k chars) stored on `settings/branding` |
| Play In-App Updates | 🟡 Specified | Automatic launch check without blocking sign-in; actionable download/restart/error states and interrupted immediate resumption; flexible by default, immediate for critical releases; Android Play-installer eligibility and user consent; final testing needs an older Play-delivered installation |

---

## 4. User Stories (Selected)

**As an owner**, I want to enter the day's invoices with the technician already chosen so each job starts assigned.

**As an owner**, I want to set each job to completed, partial, postponed, or cancelled at the end of the day.

**As an owner**, I want to reassign a job to another technician at any time and see who had it before.

**As an owner**, I want to confirm company receipts, then mark each assigned technician paid separately, without changing job lifecycle status.

**As an owner**, I want a WhatsApp button next to a technician's number that opens the chat without an extra app or fee.

**As an owner**, I want to choose a default phone country for new phone entries and imported numbers, while keeping existing numbers unchanged.

**As an owner**, I want to export a statement for a technician or company for a month.

---

## 5. Non-functional Requirements

| Requirement | Target | Status |
| --- | --- | --- |
| Android support | API 29+ (Android 10+) | ✅ minSdk = 29 |
| Offline capability | Core workflows offline | ✅ Firestore cache |
| Read/write budget (Spark) | At most 40 reads and 15 writes per active user per day; every query has `limit()`; batches at most 400 | 🟡 Design target; see [Spark limits](governance/FIREBASE_SPARK_SAAS_LIMITS.md) |
| Backend | Firebase Spark: Auth and Firestore; no Cloud Functions, no Cloud Storage | ✅ D-001, D-008 |
| RTL support | Arabic and Urdu | ✅ supportsRtl, RTL-aware fonts |
| Security | Owner-only rules, `email_verified` write gate, key allow-lists; App Check on Firestore and Auth | 🟡 Rules rewrite in progress |
| Privacy | No cloud backup | ✅ allowBackup=false |
| Application source coverage | At least 85% aggregate line coverage across handwritten `lib/` Dart (D-007) | 🟡 Enforced by the coverage gate; baseline below the floor |

---

## 6. Roadmap

| Item | Priority | Notes |
| --- | --- | --- |
| Solo model implementation (waves W2–W5) | Shipped | Models, owner-subtree rules, shell, roster, jobs, payments, and reports are implemented; see the plan for remaining follow-ups |
| APK size baseline | Current | Compare arm64 APK size to the latest owner-approved installed build under [D-010](governance/DECISION_REGISTER.md) |
| Release 3.0.9+6142 | Local device release verified | Compact-screen import and invoice action fixes; web/Android builds passed; arm64 APK installed and launch-verified; no Play or Hosting release implied |
| Blaze upgrade decision (G-1) | P1 | Only if Spark quotas prove insufficient; needs an explicit owner decision |
| Firebase Crashlytics consent and redaction | P2 | Tracked in the work queue |
| Push notifications | P4 | Requires Blaze (FCM); out of scope |

---

## 7. Removed and Superseded Scope

Removed by [D-008](governance/DECISION_REGISTER.md); history is kept in the
[ADRs](ADR.md) and the [SaaS tenant model](governance/SAAS_TENANT_MODEL.md).

- Admin, technician, supervisor, and superadmin roles, and role-prefixed routes
- Job approval queues, edit requests, and In/Out approval
- Technician-initiated transfer and transfer requests (replaced by owner reassignment)
- Settlement batches, technician confirmation and dispute (replaced by manual payment status)
- Month-closure notices to technicians and the owner period lock (dropped by owner decision, 2026-12-08)
- Shared-install multi-account aggregates (replaced by owner-entered shares)
- Workspaces and workspace bootstrap
- Google Drive admin image library (D-005, superseded; Cloud Storage also needs Blaze)
- Zoom drawer navigation (replaced by the More destination and the floating bar)
- Minimum-build enforcement tied to approval config (replaced by Play In-App Updates)
