# AC Techs Workspace Guidance

AC Techs is a **solo** app: every email-registered user owns a private account
with every feature in one interface ([D-008](../docs/governance/DECISION_REGISTER.md)).
Binding references: [solo plan](../docs/governance/SOLO_MODEL_PLAN.md) and
[solo contract](../docs/governance/SOLO_CONTRACT.md). The pre-pivot tree at
`D:\AcTechs_pre_solo_backup` is a read-only reference for old code.

## Process

- Resume from `SESSION_LOG.md`, `MASTER_BLUEPRINT.md`, and the active task list
  before adding work.
- For each new or materially changed request, run the [prompt-intake workflow](skills/prompt-intake/SKILL.md)
  against [the durable work queue](../docs/governance/WORK_QUEUE.json) and
  session todos before implementation. A requirement that revives workspaces,
  roles, approvals, supervisors, or settlement handshakes is rejected unless it
  cites D-008 and passes the decision-change protocol.
- Follow [modernization governance](../docs/governance/MODERNIZATION_GOVERNANCE.md)
  and check [accepted decisions](../docs/governance/DECISION_REGISTER.md)
  before any cross-cutting change.
- Load the matching `.github/instructions/*.instructions.md` file before
  editing.
- Preserve unrelated worktree changes. Never commit, push, deploy, wipe data,
  or install a release unless explicitly requested and the gates in
  [zero-tolerance sign-off](../docs/governance/ZERO_TOLERANCE_SIGNOFF.md) pass.
- Report blockers and actual verification evidence; never claim completion
  from a plan or a partial test run.

## Solo model invariants

- **Data:** everything lives under `users/{uid}/…`, accessed through
  `OwnerPaths`; rules need no `get()`/`exists()`. No cross-user path exists.
- **People:** the user is the *owner*. A technician is only a roster profile
  (name + phones PK/SA, no account). No roles, approvals, workspaces,
  supervisors, superadmin, settlement handshake, or shared-install teams.
- **Jobs:** lifecycle `open → completed | partial | postponed | cancelled` plus
  manual `paymentStatus` (`unpaid`/`paid`, `paidAt`). The technician can be
  reassigned at any time with an append-only `assignmentLog` written in the
  same transaction.
- **Invoices:** `InvoiceUtils.normalize*` is frozen; claim IDs stay
  `companyId-normalized`.
- **Shell:** one `AppShell` with a floating auto-hiding bottom bar
  (Today · Jobs · Invoices · Money · More) and `ShellInsets` for all bottom
  clearance. No role shells, no zoom drawer.
- **Budget (Spark):** at most 40 reads and 15 writes per active user per day;
  every query has `limit()`; no per-day listeners; batches of at most 400.
- **Text:** all user text through `context.l10n.*` (en, ur, ar); Western digits
  everywhere via `NumeralNormalizer`; WhatsApp button opens `wa.me` with the
  normalized number. Never expose raw Firebase errors.
- **Folders:** `lib/features/{auth,jobs,technicians,companies,invoices,payments,money,reports,import,settings,shell}`
  and `lib/core`, `lib/routing`. Add collection names to `AppConstants` first.

## Quality

- Every feature needs behavior-focused tests. Firestore authorization, schema,
  or query changes need positive and negative emulator coverage, including
  cross-owner denial.
- Keep at least 85% aggregate line coverage across handwritten production Dart
  in `lib/`; see `scripts/coverage_scope.json` and
  [testing strategy](../docs/testing-strategy.md).
- `flutter analyze --no-pub --fatal-infos` must report zero issues.
