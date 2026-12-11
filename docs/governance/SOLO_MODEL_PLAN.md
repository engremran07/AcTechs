# AC Techs Solo Model — Master Plan (D-008)

Status: plan approved as direction by the product owner on 2026-12-08;
implementation and every destructive step are gated (section 10).
Evidence base: 14 read-only domain audits of the repository (141 handwritten
`lib/` files, 85 test files, rules, indexes, CI, governance) and an official
Firebase-limits review. Decision record: [D-008](DECISION_REGISTER.md).

## 1. Product definition

- Anyone installs the APK (or opens the web app), registers with email and
  password, and owns a **private account**. There are no workspaces, roles,
  approvals, supervisors, or platform superadmin.
- The owner records daily installs, ingests the daily invoices received from
  companies, and updates each job's status at end of day. The owner has every
  former admin feature and every former technician feature in one interface.
- **Technicians are roster profiles** (name + phone), not accounts. A job has a
  technician chosen from the roster, optionally pre-assigned during invoice
  ingestion, and the technician can be **reassigned at any time**, including
  after completion, with an append-only history.
- Languages stay English, Urdu (RTL), Arabic (RTL). Western digits everywhere.

Out of scope and removed: admin/technician/supervisor/superadmin roles,
approval queues, technician transfer requests, admin↔technician settlement
handshake, shared-install multi-account teams, workspace bootstrap, Drive
image console (D-005), shared `app_settings` documents.

The pasted Django/PostgreSQL/WhatsApp-API specification is not used: it
contradicts D-001 (Firebase Spark, no paid backend). Its useful ideas
(technician roster, shared-job checksum, multi-visit tracking, bilingual
invoices) are kept as feature requirements on the Firebase stack.

## 2. Architecture contract

### 2.1 Data ownership — per-owner subtree

All data lives under `users/{uid}/…`. Ownership is structural, so rules need
zero `get()` calls and a cross-user query is impossible by path.

| Path | Purpose | Replaces |
| --- | --- | --- |
| `users/{uid}` | profile: name, email, locale, theme, createdAt, `deletionState` | `users` + `workspaces` |
| `users/{uid}/settings/branding` | report/invoice header and footer | `app_settings/company_branding` |
| `users/{uid}/settings/preferences` | owner defaults | `approval_config`, `month_closures` |
| `users/{uid}/technicians/{id}` | `name`, `phones[]` (`e164`, `country` PK/SA, `isPrimary`), `archived`, timestamps | technician Auth users |
| `users/{uid}/companies/{id}` | client companies, optional billing period | `companies` |
| `users/{uid}/jobs/{id}` | job/invoice record with `technicianId` + name/phone snapshot, status, capped `assignmentLog` | `jobs` |
| `users/{uid}/invoice_claims/{companyId-normalized}` | duplicate-invoice guard | `invoice_claims` |
| `users/{uid}/daily_invoices/{id}` | ingested invoice queue (tech pre-assigned) | `daily_invoice_assignments` |
| `users/{uid}/ac_installs/{id}` | daily install log | `ac_installs` |
| `users/{uid}/expenses/{id}`, `earnings/{id}` | owner's own cash In/Out; optional `technicianId` attribution only | `expenses`, `earnings` |

Rules: `match /users/{uid}/{document=**}` allows access only when
`request.auth.uid == uid` **and** `request.auth.token.email_verified == true`
for writes; every collection has a key allow-list, type/size validators, and
immutable `createdAt`. `InvoiceUtils` normalization stays **frozen**; claim IDs
keep the `companyId-normalized` format, so owner-scoped claims remain
compatible. Archival is soft (`isDeleted`/`deletedAt`); hard delete exists only
in the account-wipe path.

### 2.2 Job lifecycle (owner-driven)

`open → completed | partial | postponed | cancelled`, plus an independent
`paymentStatus` (`unpaid`/`paid`) with `paidAt`. Under
[D-009](DECISION_REGISTER.md), company receipt precedes independent
per-technician payouts; no blanket month-wide payout action remains.
See the [model contract](SOLO_CONTRACT.md).
Partial jobs track
`unitsOrdered / unitsDone / unitsRemaining` with a reason code; follow-up visits
are a bounded `visits` array (≥10 supported, capped at 50 for the 1 MiB limit).
Reassignment writes `{from, to, at}` to `assignmentLog` in the same transaction
as the field change. Reports state explicitly whether they use the **current**
or the **at-work-time** technician (default: current, with history exported).

### 2.3 Navigation shell

- One `AppShell` using `StatefulShellRoute.indexedStack` (per-tab state and
  scroll preserved). `TechShell`, `AdminShell`, `/tech/*`, `/admin/*` are
  deleted; routes lose role prefixes.
- Destinations (5), amended by [D-009](DECISION_REGISTER.md):
  **Today · All Jobs · Ingest · Money · Customer Invoices**. A standard side
  drawer holds secondary destinations, including Company Payments and
  Settings. Tablet/desktop: `NavigationRail` at existing breakpoints.
- **Floating, auto-hiding bar**: a custom floating container around Material 3
  `NavigationBar`, inset from screen edges, rounded, with safe-area gap. Hides
  on scroll-down and returns on scroll-up using a `NotificationListener` at the
  shell with `depth == 0` and active-tab filtering; always visible at scroll
  top, on tab change, route return, keyboard hidden. Honors
  `MediaQuery.disableAnimations`, RTL ordering, ≥48dp targets, semantics.
  Design tokens (height, radius, margin, motion) go in `design_tokens.dart`.
- **Bottom clearance**: a single `ShellInsets` InheritedWidget publishes the
  bar's current extent; a shared `AppScaffoldBody` applies it to every list and
  form. FABs and sticky actions are positioned from `ShellInsets` — never
  ad-hoc padding. Known collision points to migrate:
  `tech_dashboard_screen.dart:661`, `companies_screen.dart:402`,
  `daily_invoice_assignments_screen.dart:979`, `team_screen.dart:579`
  (extended FABs), plus in-content bottom buttons in `submit_job_screen.dart`,
  `daily_in_out_screen.dart`. A widget test asserts no interactive element
  overlaps the bar rect at 3 screen sizes × 3 locales.
- Back behavior: `ShellBackNavigationScope` is kept (double-back exit only on
  the shell root); `context.go` only for tab/auth changes; `context.push` for
  details. Predictive back verified on device.
- The zoom drawer remains retired. D-009 authorizes a standard side drawer
  instead of More; it does not restore roles or separate account shells.

### 2.4 Auth and account lifecycle

Register → verification email → verified gate → idempotent first-run
onboarding (profile, settings, empty roster). Password reset; session-expiry
and re-auth handling. Missing profile is a distinct typed state, never a silent
sign-out; Auth errors propagate (existing REG rule kept). App Check enforced
for Firestore and Auth (Play Integrity on Android, reCAPTCHA Enterprise on
web); every client registered first, because enforcement blocks unregistered
builds.

**Account deletion (Spark, no Cloud Functions):** re-authenticate → mark
`deletionState=wiping` → resumable batched delete (≤400 docs per batch) of every
subcollection → delete profile → `user.delete()` last. Interrupted wipes resume
on next sign-in; partial-failure UI is explicit.

### 2.5 Firebase Spark reality check (blocking decision G-1)

Official figures retrieved 2026-12-08 (cites in the research appendix of the
session): Firestore 50k reads / 20k writes / 20k deletes per day **for the whole
project**; 1 GiB storage; Auth Tier-1 3,000 daily active users (pricing page
says 50K MAU — unresolved); verification emails 1,000/day, password resets
150/day project-wide; 100 sign-ups/hour/IP; Cloud Storage and TTL need Blaze;
Functions not available.

| Reads/user/day | Supported DAU (reads cap) |
| --- | --- |
| 300 | ~165 |
| 150 | ~330 |
| 50 | ~1,000 |
| 30 | ~1,650 |

Consequences: "free for everyone" on one Spark project is a **soft-launch
tier**, not unlimited SaaS. One runaway client can exhaust quota for all users.
Design target: **≤40 reads and ≤15 writes per active user per day**:
persistence cache on, one-shot `get()` for roster/companies (cache-first), one
bounded listener for today's jobs, monthly stats from bounded queries,
`limit()` everywhere, no per-day listeners, no whole-collection reads
(current `allJobs()` caps of 150/500 also truncate reports — replaced by
paginated bounded reads). Mitigations: client-side budget telemetry, quota
alerts, signup throttle by App Check. Recommended escape hatch: Blaze with
budget alerts ($5/$20) before public growth — this needs an owner decision
because D-001 forbids a paid backend. Do **not** build around Cloud Functions
or Storage until that decision.

## 3. Feature disposition (from the domain audits)

- **Keep:** companies, historical import, invoice reconciliation, received-
  invoices intake, daily invoice ingestion (retargeted to roster), reports (PDF/Excel), In/Out ledger,
  AC installs, bilingual invoices/receipts, WhatsApp/call shortcuts.
- **Rewrite:** `team_screen` → Technician Roster CRUD (phone normalization,
  duplicate-phone warning, archive/restore); `approvals_screen` → owner review
  of recent changes and exceptions; `flush_database_screen` → "Reset my data"
  with typed confirmation; `user_repository` → roster repository;
  `historical_jobs_import_service` → map names/phones to roster profiles.
- **Merge:** tech + admin dashboards, job detail/history/all-jobs, analytics +
  reports hub + monthly summary, settlement inbox/screens into per-technician
  statements, duplicated `_combineAsyncValues` helpers.
- **Delete (after consumer inventory per D-003):** workspace model/screens,
  approval config/history, transfer-request flows, shared-install aggregates
  (replaced by owner-entered multi-technician shares), settlement state
  machine (open decision Q2), Drive image feature, role redirects, force-update
  tied to approval config.
- **Owner answers (2026-12-08), now binding:**
  - Q1 No account is kept. Every Auth user is removed and the database is
    flushed. There is no data migration, so WP-096 is dropped and the legacy
    technician-to-roster conversion is not needed. The wipe is authorized for
    the cutover step only (section 10), after the new build and rules are ready.
  - Q2 Payments are manual. The owner selects all jobs of a month and marks
    them paid in bulk, or ticks jobs one by one to tally them. Each job has
    `paymentStatus` (`unpaid`/`paid`) and `paidAt`; no handshake or settlement
    state machine. A saved job's card always shows the technician's name and
    contact number.
  - Q3/G-1 Spark free plan with strict read/write limits. No Functions, no
    Storage.
  - Q4 A technician profile has one primary phone plus optional extra numbers.
    Each number is Pakistan (+92) or Saudi Arabia (+966); the picker defaults
    to Pakistan with KSA selectable per number.
  - Q5 Free only: a WhatsApp button (WhatsApp icon, never an SMS icon) opens
    `wa.me` with the normalized number. No live validation API.
- **Play delivery:** Play In-App Updates (flexible by default, immediate when a
  release is marked critical) via the `in_app_update` package, an Android App
  Bundle so Google Play serves delta patches, a monotonic versionCode, and a
  listing with the existing privacy policy page, data-safety form, and content
  rating. A new personal Play developer account may need a closed test (12
  testers for 14 days) before production access; this is verified at release.
  The browser session is used only at the release step and only for the steps
  the owner confirms then.

## 4. Stack modernization (zero-tolerance, resolver-honest)

Flutter 3.50.1 stable and Dart ^3.11 are current. Batch 1 (compatible bumps,
one PR, full gates): cloud_firestore 7.2.0, firebase_auth 7.1.0,
firebase_core 5.2.0, firebase_app_check 0.5.2, firebase_crashlytics 6.1.0,
go_router 18.2.0, file_picker 13.5.0, fl_chart 1.3.2, material_ui 1.12.0,
cupertino_ui 1.1.8. Batch 2 (exact pins, tested separately): cross_file 0.4.0,
flutter_svg 2.5.1, desktop_drop 0.9.2, pdf 3.13.1 + printing 5.15.1.
Batch 3 (resolver blockers: `archive` 3.x via excel/pdf, image 4.3.0, qr):
recorded, not forced (D-006). Add `in_app_update` for Play update prompts only
after Play distribution is chosen. Also: AGP 9.3.3/Gradle 9.5.0/compileSdk 36
verified; `--no-tree-shake-icons` revisited; font subsetting and optional OCR
(ML Kit is the largest size lever) evaluated; `test_one_out.txt` untracked;
`functions/` leftovers removed; `responsive.dart` import of `material_ui`
verified.

## 5. Dual orchestration

- **Orchestrator A — Builder/Integrator:** owns the work queue, assigns each
  WP, controls file ownership, merges, runs build/gen/analyze.
- **Orchestrator B — Independent Verifier/Red team:** never edits product code;
  runs `code-review`, `rubber-duck`, `security-review` and the gates, replays
  the acceptance evidence, and holds a **veto** at every wave exit.
- A WP is done only when A shows evidence and B signs it. Two-key rule applies
  to every gate in section 10.
- **Concurrency rule:** parallel agents may run only on disjoint file sets.
  The audit wave ran 14 agents because 141 files do not support more without
  overlap; the 100 WPs below are scheduled in waves so concurrent WPs never
  share a file. Shared hot files (`app_router.dart`, `app_constants.dart`,
  `firestore.rules`, ARB files, `job_repository.dart` 3.9k lines) have a
  single owner per wave. Files over 800 lines follow the REG-018 protocol
  (`job_repository.dart`, `settings_screen.dart` 1,776, `whats_new_dialog.dart`
  1,073, the technician/admin screens).

## 6. The 100 work packages

Each WP lists owner domain-expert agent role in brackets.

**G — Governance (WP-001–008)** [governance-coordinator]
001 D-008 register entry and D-002/D-005 supersession · 002 PRD rewrite ·
003 ADR supersession notes (settlement, month-closure, shared install) ·
004 `.claude/CLAUDE.md` + `.github/copilot-instructions.md` rewrite ·
005 `.claude/rules/*` + `.github/instructions/*` rewrite (drawer, tabs, three
domains) · 006 agents/skills rewrite (architect, backend, frontend, qa,
riverpod, firestore-patterns) · 007 REGRESSION_REGISTRY triage
(keep/retire/replace) + MASTER_BLUEPRINT/plan.md/IMPLEMENTATION_PLAN
consolidation · 008 governance validators, FEATURE_TEST_MATRIX, queue sync.

**M — Models and data contract (WP-009–018)** [freezed/json expert]
009 `TechnicianProfile` · 010 slim `UserModel`, delete `WorkspaceModel` ·
011 `JobModel` (technician ref, lifecycle, visits, assignmentLog, remove
approval/settlement/transfer) · 012 `AcInstallModel` · 013 `ExpenseModel` /
`EarningModel` (owner ledger, remove approval) · 014 `CompanyModel` ·
015 `DailyInvoiceModel` · 016 `InvoiceClaimModel` owner scope · 017
`AppConstants` collection/path rewrite · 018 tolerant legacy readers +
build_runner regeneration.

**R — Rules, indexes, emulator (WP-019–026)** [Firestore rules expert]
019 owner-subtree rules skeleton + email_verified write gate · 020 per-
collection validators/key allow-lists/size caps · 021 invoice-claim
transaction rules · 022 account-wipe delete rules · 023 index rewrite
(`date`, `technicianId+date`, `companyId+date`, `invoiceNumber`, month) and
prune of 20+ legacy composites · 024 emulator suite rewrite: positives,
anonymous/wrong-UID/unverified denials, forged owner/oversize/type denials ·
025 strict rules lint gate update · 026 rules guide + `firebase.json` CSP and
header review.

**A — Auth and account (WP-027–034)** [auth expert]
027 `registerOwner` · 028 email verification screen/flow · 029 password reset ·
030 idempotent onboarding · 031 re-auth + session expiry · 032 resumable
account wipe · 033 sign-out provider invalidation (owner-scoped) · 034 App
Check registration/enforcement plan (Play Integrity + reCAPTCHA Enterprise).

**N — Shell, router, floating bar (WP-035–044)** [navigation/UX expert]
035 single route tree · 036 `AppShell` with StatefulShellRoute · 037 floating
auto-hide bar widget · 038 scroll-direction controller + tests ·
039 `ShellInsets` + `AppScaffoldBody` · 040 FAB/bottom-action migration
(inventory above) · 041 More destination + tablet rail · 042 back/predictive-
back + unsaved-form guard · 043 delete role shells, drawers, legacy
`bottomNavigationBarTheme` · 044 deep-link/redirect tests, 3 locales × 3
sizes layout tests.

**J — Jobs, invoices, assignment (WP-045–054)** [jobs expert]
045 owner `JobRepository` (strip approval/settlement/transfer) ·
046 transactional submit with claim reservation (race-safe) ·
047 reassign technician (transaction + log) · 048 job lifecycle + end-of-day
status screen · 049 partial installs and remaining units · 050 multi-visit
history (≥10 shown) · 051 owner-entered multi-technician shares with checksum
vs invoice total · 052 daily invoice ingestion creating pre-assigned jobs
atomically · 053 bounded/paginated job queries (remove 150/500 caps) ·
054 archive/restore/duplicate-claim release correctness.

**T — Technician roster (WP-055–060)** [directory UX expert]
055 `TechnicianRepository` · 056 roster screen CRUD · 057 phone normalization
E.164 + duplicate warning (never silent merge) · 058 searchable technician
picker widget (central, reused everywhere) · 059 technician profile
(history, workload, statement) · 060 call/WhatsApp shortcuts.

**F — Money ledger (WP-061–064)** [finance expert]
061 owner `LedgerRepository` (shared expense/earning logic) · 062 Daily
In/Out screen unification · 063 monthly summary merge · 064 midnight-rollover
fix for derived today providers.

**C — Companies, settings, branding (WP-065–068)** [settings expert]
065 per-owner settings/branding repository · 066 settings screen unification
(1,776-line protocol) · 067 dropped (owner removed the period lock, 2026-12-08) · 068 What's New and
update-available screen.

**I — Import and reconciliation (WP-069–073)** [Excel expert]
069 historical import → roster mapping · 070 dynamic mapping wizard +
templates · 071 invoice reconciliation retarget · 072 received-invoices intake
retarget · 073 `XlsxReader` guard rails and staging/dry-run/rollback.

**P — Reports and documents (WP-074–078)** [PDF/Excel expert]
074 remove approval/admin-note columns, add technician/company/day
statements · 075 bilingual language prompt (Urdu/Arabic) + Excel localization
· 076 Western-digit gaps (dates, numeric cells) · 077 customer invoice and cash
receipt with header/footer preview · 078 OCR serialization, size review.

**L — Localization and accessibility (WP-079–082)** [l10n expert]
079 delete admin/approval/settlement/team keys (~64) in en/ur/ar ·
080 add ~40 new keys (roster, reassign, registration, verification, bar) ·
081 ARB parity test + `flutter gen-l10n` gate · 082 RTL, font, contrast,
text-scale, reduced-motion pass.

**B — Build, dependencies, release (WP-083–088)** [release engineer]
083 dependency batch 1 · 084 batch 2 · 085 resolver-blocker record (D-006) ·
086 APK size (split ABI, R8, font subsetting, optional OCR) · 087 CI/workflow
gates retarget (keep analyze, tests, 85% coverage, rules, signing; drop
workspace gates) · 088 repository hygiene (`test_one_out.txt`, `functions/`,
stray logs).

**Q — Quality (WP-089–094)** [QA expert]
089 delete obsolete role/approval tests (only with their code) · 090 new
widget tests: floating bar, picker, roster, reassign · 091 repository/unit
tests for owner flows · 092 integration flow register→roster→job→reassign→
report on emulator · 093 coverage to the D-007 floor (currently 39.98%; deletion
alone cannot reach 85%, focused tests required) · 094 read-budget telemetry
test (reads per scenario ≤ target).

**X — Transition and release (WP-095–100)** [data/release owners, B holds veto]
095 guarded backup tooling (`scripts/safety/cutover_safety.js`): Admin SDK
Firestore JSON plus `auth:export`, checksum/count manifest, local restore
verification; Spark has no managed export · 096 dropped: no migration, no kept
account (Q1) · 097 isolated Auth/Firestore emulator wipe rehearsal using
restored backup plus synthetic fixtures, interruption/resume, and zero-count
verification; never production ·
098 production wipe: delete every Auth user and flush all legacy documents ·
099 post-wipe verification checklist · 100 release: version bump (`2.9.0+133`),
What's New in 3 languages, Play In-App Update wiring, rules/indexes deploy,
then signed AAB upload to Play Console.

## 7. Waves and exit gates

| Wave | Scope | Exit gate (A evidence + B sign-off) |
| --- | --- | --- |
| W0 ✔ | audits, this plan | plan reviewed by B; D-008 recorded; queue synced |
| W1 | G-001–008, owner decisions Q1–Q5, G-1 | decisions answered; D-008 final |
| W2 | M, R, N core, L keys, B batch 1 (disjoint files) | build_runner, gen-l10n, strict analyze clean; rules emulator suite green |
| W3 | A, J, T, F, C, I, P in dependency order | feature tests + emulator positive/negative per feature |
| W4 | purge dead code, tests, coverage | consumer inventory proves each deletion; coverage ≥85% |
| W5 | hardening: device, performance, a11y, security review | Android + web runtime evidence, read-budget evidence |
| W6 | transition (gated, section 10) | backup verified, dry-run diff clean |
| W7 | release | all gates pass; rules/indexes deployed before APK |

## 8. Risk register

Spark quota exhaustion blocks all users (G-1) · Auth 3,000 DAU ambiguity ·
password-reset 150/day cap · orphaned data if a wipe is interrupted ·
App Check enforcement breaks unregistered builds · old APKs get
PERMISSION_DENIED after rules cutover (force-update screen) · large-file edit
corruption (REG-018) · UID-based references orphaned by migration · reassignment
changing historical reports (explicit current-vs-at-time mode) · claim ID
compatibility (frozen normalization) · coverage 39.98% vs 85% · race
conditions found by audit: claim preflight vs transaction, OCR scan vs dispose,
static PDF font cache, midnight-stale providers, listener duplication.

## 9. Acceptance (every item verified, none assumed)

Register→verify→onboard works on Android and web · second account cannot read
or write the first account's data (emulator) · roster CRUD with duplicate-phone
warning · ingestion pre-assigns a technician · reassignment at any time with
history · floating bar hides/shows, never overlaps content or actions, RTL
correct · account deletion leaves zero documents · reports bilingual with
Western digits · `flutter analyze --fatal-infos` zero · full tests pass ·
coverage ≥85% · arm64 APK size does not exceed the immediately preceding
owner-approved installed baseline ([D-010](DECISION_REGISTER.md)) · rules and
indexes deployed before APK install when they change.

## 10. Safety gates (not executed by this plan)

Nothing below runs outside its scheduled cutover step (W6/W7). The owner has
authorized, on 2026-12-08, deleting every Firebase Auth user and flushing the
production database as part of that cutover, with no kept account. It still
runs only after the new build, rules, and indexes are ready, because wiping
earlier would break the live app with no replacement and cannot be undone.
A local backup export is taken first unless the owner waives it at that moment.
Still requiring an explicit instruction when reached: rules/index deploy,
release build, Play Console upload, Blaze upgrade, App Check enforcement
toggle, git commit/push. The working tree already holds unrelated uncommitted
changes; they are preserved.
