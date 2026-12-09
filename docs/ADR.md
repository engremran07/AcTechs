# AC Techs — Architecture Decision Records (ADRs)

**Format:** Title · Status · Context · Decision · Consequences

Cross-cutting accepted decisions are indexed in the
[Decision Register](governance/DECISION_REGISTER.md). The register governs
reopening decisions; this file retains the technical rationale. Superseded
records are kept as history and marked, never erased.

Since 2026-12-08 the product follows the solo model
([D-008](governance/DECISION_REGISTER.md),
[plan](governance/SOLO_MODEL_PLAN.md)). The
[supersession index](#supersession-index) lists what it replaced.

## Supersession Index

| Superseded or retired | Replaced by | Records |
| --- | --- | --- |
| Settlement batches and technician confirmation | Manual `paymentStatus` per job | ADR-010, ADR-012 |
| Month closure and period-lock notices | Removed entirely (owner decision, 2026-12-08) | ADR-008 |
| Shared-install aggregates and team system | Owner-entered technician shares | ADR-009, ADR-013 |
| Job, edit, In/Out, and transfer approvals | None; the owner is the only actor | ADR-012, ADR-013 |
| Google Drive admin image library (D-005) | None; Storage needs Blaze | ADR-017 |
| Workspaces, roles, supervisors, superadmin (D-002) | Owner subtree `users/{uid}/…` | ADR-011 |

---

## ADR-001: Riverpod 3.x over BLoC

**Status:** Accepted
**Date:** ~2024-06-01 (project inception)

**Context:** Need state management for a multi-screen app with real-time Firestore streams and shared state.

**Decision:** Use `flutter_riverpod: ^3.3.1` with `StreamProvider.autoDispose` for Firestore streams and derived `Provider.family` for filtered views.

**Consequences:**

- ✅ Zero boilerplate compared to BLoC events/states
- ✅ autoDispose prevents stale Firestore listeners when navigating away
- ✅ StreamProvider deduplicates identical subscriptions automatically
- ✅ `ref.invalidate()` in signOut() cleanly resets all state; under D-008 every repository provider is built from the owner paths and invalidated on sign-out

---

## ADR-002: Soft Delete over Hard Delete

**Status:** Accepted (scope amended by D-008)
**Date:** ~2024-08-01

**Context:** Records (expenses, earnings, jobs, ac_installs) are referenced by reports and statements. Hard deletes create orphaned references.

**Decision:** All owner-created documents use `isDeleted: bool` + `deletedAt: Timestamp`. Archive methods set these fields instead of calling `.delete()`. Hard delete exists only in the account-wipe path (ADR-015).

**Consequences:**

- ✅ Report and statement history remains accurate after a record is archived
- ⚠️ Collections grow indefinitely — acceptable at Spark scale
- ⚠️ No Firestore index on `isDeleted` (Dart-layer filter to save index budget)

---

## ADR-003: Firebase Spark Tier (No Cloud Functions)

**Status:** Accepted (limits amended by D-008, 2026-12-08)
**Date:** Project inception

**Context:** The product is free for every registered owner on one Firebase project. Spark quotas are project-wide, not per user.

**Decision:** Use Auth and Firestore on Spark. No Cloud Functions, no Cloud Storage, no Cloud Messaging. Enforce per-user budgets in design: at most 40 reads and 15 writes per active user per day, `limit()` on every query, no per-day listeners, one-shot cache-first reads for roster and companies, batches of at most 400.

**Consequences:**

- ✅ Zero monthly cost
- ✅ Firestore rules give server-side enforcement without Cloud Functions
- ⚠️ 50,000 reads and 20,000 writes per day for the whole project cap the active user count; see [Spark limits](governance/FIREBASE_SPARK_SAAS_LIMITS.md)
- ⚠️ One runaway client can exhaust quota for all users
- ⚠️ Moving to Blaze needs an explicit owner decision (gate G-1)

---

## ADR-004: GoRouter over auto_route

**Status:** Accepted (routes amended by D-008)

**Context:** Need type-safe navigation with auth guards and shell routes for tab navigation.

**Decision:** Use GoRouter with one `StatefulShellRoute.indexedStack` shell (Today, Jobs, Invoices, Money, More), auth redirect guards, and `context.push()` vs `context.go()` discipline. Role shells and `/tech/*`, `/admin/*` prefixes are removed. The package version is maintained with `pubspec.yaml` rather than frozen here.

**Consequences:**

- ✅ Per-tab state and scroll preserved
- ✅ Redirect guards enforce authentication and email verification only
- ✅ `context.go()` for tab changes and auth redirects; `context.push()` for detail routes (REG-006 prevention)
- ⚠️ GoRouter's redirect debounce (80ms) can cause double-evaluation on slow connections

---

## ADR-005: Freezed Models over Plain Classes

**Status:** Accepted

**Context:** Need immutable models with `copyWith`, equality, serialization, and pattern matching for 60+ fields in `JobModel`.

**Decision:** Use Freezed + `json_serializable` for domain models. The package version is maintained with `pubspec.yaml` rather than frozen here.

**Consequences:**

- ✅ Zero runtime equality bugs (value equality by default)
- ✅ `@Default` annotations handle missing Firestore fields gracefully
- ✅ copyWith prevents accidental mutation
- ⚠️ Code generation required (`build_runner`) — must run when models change
- ⚠️ Generated files (`.freezed.dart`, `.g.dart`) must be committed

---

## ADR-006: Three-Language ARB Localization (EN, UR, AR)

**Status:** Accepted

**Context:** The app is used in Saudi Arabia and Pakistan. Arabic and Urdu are RTL.

**Decision:** Use Flutter's `flutter_localizations` + ARB files for EN, UR, AR. CI enforces key parity across all three. NotoNastaliqUrdu + NotoNaskhArabic bundled for offline PDF generation. Numbers are always Western digits.

**Consequences:**

- ✅ Native RTL layout for Arabic and Urdu
- ✅ Font bundling enables offline PDF generation with correct script rendering
- ⚠️ All three ARB files must be updated synchronously on every string addition
- ⚠️ CI ARB parity gate prevents mismatches

---

## ADR-007: MethodChannel for Per-Package WhatsApp Detection

**Status:** Accepted (amended by D-008)
**Date:** 2026-06-09

**Context:** `canLaunchUrl()` with `intent://` URIs checks the scheme (`whatsapp://`) not the specific `package=` field. Both `com.whatsapp` and `com.whatsapp.w4b` returned true regardless of which was installed.

**Decision:** Implement `MethodChannel('com.actechs.pk/packages')` in `MainActivity.kt` calling `PackageManager.getPackageInfo()`. Both packages declared in `<queries>` in AndroidManifest.xml. Under D-008 the owner-facing contact action is a free WhatsApp button (WhatsApp icon, never an SMS icon) that opens `wa.me` with the normalized E.164 number; no live validation API is used. The chooser applies only where code still calls it.

**Consequences:**

- ✅ Reliable per-package detection on Android 11+ (confirmed via REG-013)
- ✅ Fallback chain: specific intent → wa.me universal → browser
- ⚠️ Test environments receive `false` for both packages (acceptable behavior)

---

## ADR-008: Period Lock Architecture

**Status:** Superseded in part by D-008 (kept as history)

**Context:** The company needed to close historical months to prevent retroactive edits that would affect settled payments.

**Original decision:** `approvalConfig.lockedBeforeDate` Firestore field, guarded by a `dateIsUnlocked()` rule function; settlement responses exempt (REG-011); admin month closure broadcast a notice to technicians.

**Current decision:** The approval config, month-closure document, technician notices, and the period lock itself are retired entirely (owner decision, 2026-12-08). No lock field exists in `users/{uid}/settings/preferences`.

**Consequences:**

- ✅ No shared `app_settings` document and no rule `get()` call
- ✅ Historical import has no lock interaction; rows import for any date

---

## ADR-009: Shared Install Aggregate Architecture

**Status:** Superseded by D-008 (kept as history)

**Original context:** Multiple technician accounts contributed to one installation.

**Original decision:** Deterministic group key `{companyId}-{invoiceNumber}`; `shared_install_aggregates` collection held running totals incremented by each technician's contribution.

**Superseded because:** Technicians no longer have accounts, so there are no concurrent contributors to coordinate. The aggregate collection, its team-membership rules, and the stale-aggregate cleanup are removed. The owner enters per-technician `technicianShares` on one job; a checksum requires the shares' units per type to equal the job's units (see ADR-013). The `companyId-normalized` claim format is unchanged.

---

## ADR-010: FLAG_SECURE for Sensitive Screens

**Status:** Retired with the settlement screen (kept as history)
**Date:** 2026-06-09

**Original context:** Settlement screens displayed invoice amounts and technician personal data.

**Original decision:** `SecureScreen` utility using `MethodChannel` → `WindowManager.LayoutParams.FLAG_SECURE`, enabled in `initState()` and disabled in `dispose()`.

**Current state:** Settlement screens are removed (ADR-012). The unused utility and native channel handler are removed as well. Applying screenshot restrictions to owner statement screens is not part of D-008 and needs a separate decision.

---

## ADR-011: Owner Subtree Data Model (D-008)

**Status:** Accepted (2026-12-08)

**Context:** The prior design stored shared global collections guarded by role checks that needed `get()` reads, and a draft SaaS model added workspace IDs ([history](governance/SAAS_TENANT_MODEL.md)). Both made rules expensive and tenant isolation depend on every query.

**Decision:** Every user is a single owner. All data lives under `users/{uid}/…`: `settings`, `technicians`, `companies`, `jobs`, `invoice_claims`, `daily_invoices`, `ac_installs`, `expenses`, `earnings`. Rules allow access only when `request.auth.uid == uid`; writes also need `email_verified`, a key allow-list, type and size validators, and immutable `createdAt`. No rule calls `get()` or `exists()`. See the [solo contract](governance/SOLO_CONTRACT.md).

**Consequences:**

- ✅ A cross-user read or query is impossible by path
- ✅ Zero rule-side reads
- ✅ Supersedes D-002 (workspaces, roles, supervisors, superadmin)
- ⚠️ No cross-user features, and no recovery path if an owner loses their account
- ⚠️ Legacy global collections are flushed at cutover; there is no data migration

---

## ADR-012: Job Lifecycle with Manual Payment Status (D-008)

**Status:** Accepted (2026-12-08)

**Context:** The previous design used an approval queue and a settlement state machine (unpaid → awaiting technician → confirmed, with correction and dispute branches) because technicians were accounts that had to confirm payment.

**Decision:** A job has two independent fields: `status` (`open`, `completed`, `partial`, `postponed`, `cancelled`) and `paymentStatus` (`unpaid`, `paid`, with `paidAt`). The owner marks a month's jobs paid in bulk or ticks jobs one by one. Bulk writes are batched at most 400 operations. Partial jobs record units ordered, done, and remaining with a reason; follow-up visits are a bounded `visits` list (cap 50). There are no approvals.

**Consequences:**

- ✅ Supersedes settlement batches, technician confirm/dispute/correction, and the settlement status chain (REG settlement entries remain as history)
- ✅ Supersedes job, edit, and In/Out approval and their configuration toggles
- ⚠️ Payment records are the owner's own tally; there is no counter-party confirmation

---

## ADR-013: Technician Roster and Reassignment (D-008)

**Status:** Accepted (2026-12-08)

**Context:** Technicians are people the owner dispatches, not users. Transfer requests and Auth-backed technician profiles added accounts, invitations, and rules without value for a solo owner.

**Decision:** A technician is a roster profile `{name, phones[], note, archived}` with one primary phone plus up to 4 numbers, each Pakistan (+92) or Saudi Arabia (+966) in E.164. Names may repeat; the generated id is unique. Duplicate phones warn and never merge silently. A job stores `technicianId` plus a name and phone snapshot. Reassignment is allowed at any time and appends `{from, to, at}` to `assignmentLog` (cap 50) in the same transaction as the field change. Daily invoice ingestion pre-assigns the technician. Reports state whether they use the current or the at-work-time technician; the default is current.

**Consequences:**

- ✅ Supersedes technician transfer requests, bulk-transfer approvals, and Auth-backed technician profiles
- ✅ Multi-technician jobs use owner-entered `technicianShares` with a units checksum
- ⚠️ Reassignment can change historical reports unless the report mode is explicit

---

## ADR-014: Floating Auto-Hide Bottom Bar and Shared Insets (D-008)

**Status:** Accepted (2026-12-08)

**Context:** Two role shells with bottom bars and a zoom drawer caused FAB and action collisions and duplicated back handling.

**Decision:** One `AppShell` with five destinations (Today, Jobs, Invoices, Money, More). The bar is a floating, rounded, inset container around the Material 3 `NavigationBar`. It hides on scroll down and returns on scroll up using a depth-0, active-tab scroll listener; it is always visible at scroll top, on tab change, and when the keyboard is hidden. It honors reduced motion, RTL order, 48dp targets, and semantics. A single `ShellInsets` inherited widget publishes the bar extent; lists, forms, FABs, and sticky actions use it instead of ad-hoc padding. Wider layouts use a `NavigationRail`. `ShellBackNavigationScope` stays for the double-back exit. The zoom drawer is retired.

**Consequences:**

- ✅ Supersedes the zoom-drawer decision and the role-specific tab sets
- ✅ A widget test asserts no interactive element overlaps the bar at three sizes and three locales
- ⚠️ Every screen must adopt the shared body wrapper

---

## ADR-015: Resumable Account Wipe Without Cloud Functions (D-008)

**Status:** Accepted (2026-12-08)

**Context:** Spark has no Cloud Functions, so server-side cleanup on account deletion is unavailable.

**Decision:** Re-authenticate, set `deletionState=wiping`, delete every subcollection in batches of at most 400, delete the profile, and call `user.delete()` last. An interrupted wipe resumes on the next sign-in. Rules allow the owner to delete all subcollections.

**Consequences:**

- ✅ Deletion leaves zero documents
- ⚠️ A failed wipe is visible and resumable, never silent
- ⚠️ Deletes count against the 20,000 daily project delete quota

---

## ADR-016: Play In-App Updates (D-008)

**Status:** Accepted (2026-12-08)

**Context:** The minimum-build screen depended on the approval config document, which no longer exists.

**Decision:** Use Google Play In-App Updates through the `in_app_update` package: flexible by default, immediate when a release is marked critical. Ship an Android App Bundle so Play serves delta patches, with a monotonic `versionCode`. The web build updates through Hosting.

**Consequences:**

- ✅ Supersedes minimum-build enforcement via `app_settings`
- ⚠️ The prompt appears only for Play-installed builds; sideloaded APKs are not prompted
- ⚠️ A new personal Play developer account may need a closed test before production access

---

## ADR-017: Google Drive Admin Image Library Retired (D-008)

**Status:** Supersedes D-005 (Drive media provider); kept as history

**Context:** D-005 approved a private Google Drive `drive.file` library for admin-managed operational images. There is no admin role under D-008, and Cloud Storage for Firebase needs Blaze.

**Decision:** The Drive image library, its route, and its setup are removed. Small company and app logos continue through the existing Base64 branding fields in `settings/branding`. See the [retired setup note](admin-image-storage-setup.md).

**Consequences:**

- ✅ No OAuth scope, Drive API enablement, or Drive credentials to maintain
- ⚠️ Operational photos are not supported without a new decision and Blaze
