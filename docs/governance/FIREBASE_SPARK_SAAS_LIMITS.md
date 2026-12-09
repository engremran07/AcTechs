# Firebase Spark Limits and Capacity

**Reviewed:** 2026-12-08 (supersedes the 2026-11-13 SaaS feasibility review)
**Scope:** Official Firebase plan, quota, security, and product documentation
**Decisions:** D-001, D-004, D-006, D-007, D-008. D-002 and D-005 are superseded.
**Status:** Operating constraints for the solo model; not a billing-plan change

## Executive finding

The solo model ([D-008](DECISION_REGISTER.md)) runs on one Firebase Spark
project shared by every registered owner. All quotas are project-wide, not per
user. "Free for everyone" is therefore a soft-launch tier, not unlimited
capacity: one runaway client can exhaust quota for all users, and exceeding a
Spark product quota can shut that product off until the quota resets.

Isolation is structural: every owner's data lives under `users/{uid}/…`, so
rules need no `get()` calls and no tenant ID field is trusted. Per-owner usage
is not metered by Firebase; the usage dashboard reports project totals only.

## Verified no-cost limits (2026-12-08)

| Resource | Spark limit |
| --- | ---: |
| Firestore reads | 50,000 per day per project |
| Firestore writes | 20,000 per day per project |
| Firestore deletes | 20,000 per day per project |
| Firestore stored data | 1 GiB |
| Firestore outbound transfer | 10 GiB per month |
| Firestore composite indexes | 200 per database |
| Free Firestore databases | Exactly one per project |

Daily quotas reset around midnight Pacific time. Hosting on Spark allows 10 GB
stored and 360 MB/day transfer.

### Authentication

- Tier-1 usage is documented as 3,000 daily active users,
  while the pricing page lists 50,000 monthly active users. The two figures are
  unresolved; plan for the lower number until Firebase clarifies or the project
  is measured.
- Verification email: 1,000 per day per project.
- Password reset email: 150 per day per project.
- Account creation: 100 sign-ups per hour per IP.
- SMS verification (phone Auth) is Blaze-only and not used.

### Not available on Spark

- Cloud Storage for Firebase and Firestore TTL deletes need the Blaze plan.
- Firestore managed backup, restore, point-in-time recovery, and clone need
  billing; the D-004 backup is taken another way (Admin SDK export and
  `auth:export`, per the plan).
- Cloud Functions are unavailable. Scheduled jobs, server-side cleanup, and
  trusted entitlement checks cannot be assumed.

### App Check

App Check is no-cost, but providers have quotas:

- Play Integrity: 10,000 attestation requests per day.
- reCAPTCHA Enterprise (web): 10,000 assessments per month.

Every client must be registered before enforcement is enabled, because
enforcement blocks unregistered builds. App Check reduces abuse; it does not
replace authentication or rules.

## Capacity table

Supported daily active users, limited by the 50,000-read daily quota:

| Reads per user per day | Supported DAU |
| ---: | ---: |
| 300 | ~165 |
| 150 | ~330 |
| 50 | ~1,000 |
| 30 | ~1,650 |

Writes allow about 20,000 divided by the per-user daily write count; at the
design target of 15 writes this is about 1,300 users, so reads bind first.

## Design budget

Every feature must fit **at most 40 reads and 15 writes per active user per
day**:

- Persistence cache on; one-shot, cache-first `get()` for roster and companies.
- One bounded listener for today's jobs; monthly figures from bounded queries.
- `limit()` on every query; no whole-collection reads; no per-day listeners
  (derive day views from monthly data).
- Paginate reports and show a visible completeness indicator; never truncate
  silently at a client row cap.
- Batches of at most 400 operations. Bulk payment marking and account wipe use
  batches; wipes count against the 20,000 daily delete quota.
- Show a clear message when a quota is exhausted; never a success-shaped
  fallback for a failed write.

Mitigations: client-side read-budget telemetry and a scenario test, project
usage alerts well below the caps, and sign-up throttling through App Check.

## Backup and data reset

D-004 stays in force: no production reset without a verified backup, emulator
rehearsal, and explicit instruction. The owner authorized, on 2026-12-08, a
cutover that removes every Auth user and flushes the database with no kept
account and no data migration. Spark has no managed export, so the backup is a
local Admin SDK JSON export plus `auth:export` taken first unless the owner
waives it at that moment. An emulator export or an untested JSON dump is not a
verified backup.

## Escape hatch

Blaze with budget alerts (for example $5 and $20) is the recommended response
if Spark capacity proves insufficient before public growth. It needs an
explicit owner decision (plan gate G-1) because D-001 targets Spark. Do not
build around Cloud Functions or Cloud Storage until then.

## Phone numbers and WhatsApp

Storing an E.164 number does not prove ownership or WhatsApp registration.
Roster numbers are Pakistan (+92) or Saudi Arabia (+966). The WhatsApp button
opens `wa.me` with the normalized number and uses no validation API. Do not add
scraping, undocumented WhatsApp endpoints, or SMS verification.

## Superseded SaaS constraints

The 2026-11-13 review sized a multi-workspace SaaS with Admin and Supervisor
roles, a platform superadmin, workspace IDs on every record, and a Google Drive
image path (D-005). D-008 supersedes that target. The related draft is kept as
history in the [SaaS tenant model](SAAS_TENANT_MODEL.md). The quota and
platform facts above carry over; the tenant-ID, role, and Drive guidance does
not.

## Gates before production cutover

1. Rules and indexes for the owner subtree are written, linted, and covered by
   positive and negative emulator tests, including cross-owner denial.
2. Read and write budgets are measured against the design target.
3. Backup is taken and verified, and the wipe is rehearsed on the emulator.
4. The Spark-versus-Blaze decision (G-1) is recorded.
5. The 85% coverage gate, feature matrix, strict analyzer, and release
   validation pass per the [zero-tolerance sign-off](ZERO_TOLERANCE_SIGNOFF.md).
6. Explicit production authorization is given; until then do not create,
   change, delete, or reset production users or data.

## Primary sources

Reviewed 2026-12-08:

- [Firebase pricing plans](https://firebase.google.com/pricing)
- [Firebase pricing-plan behavior](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans)
- [Cloud Firestore quotas and limits](https://firebase.google.com/docs/firestore/quotas)
- [Cloud Firestore pricing](https://firebase.google.com/docs/firestore/pricing)
- [Firestore security rules conditions and query constraints](https://firebase.google.com/docs/firestore/security/rules-conditions)
- [Firebase Authentication limits](https://firebase.google.com/docs/auth/limits)
- [Firebase App Check](https://firebase.google.com/docs/app-check)
- [Cloud Storage for Firebase billing changes and FAQ](https://firebase.google.com/docs/storage/faqs-storage-changes-announced-sept-2024)
