---
description: Evidence-led AC Techs audit of the solo model (D-008) that preserves accepted decisions and verifies actual guards.
agent: Governance Coordinator
---

# AC Techs Audit

Before reviewing, follow the [prompt-intake workflow](../skills/prompt-intake/SKILL.md)
and reconcile any new requirements with `docs/governance/WORK_QUEUE.json`.

Audit the requested scope using current repository evidence. With no scope,
inspect the current change set and its direct consumers rather than inventing a
checklist.

## Before reviewing

1. Read `SESSION_LOG.md`, `MASTER_BLUEPRINT.md`,
   [solo plan](../../docs/governance/SOLO_MODEL_PLAN.md),
   [solo contract](../../docs/governance/SOLO_CONTRACT.md),
   [modernization governance](../../docs/governance/MODERNIZATION_GOVERNANCE.md),
   the [decision register](../../docs/governance/DECISION_REGISTER.md) (D-008),
   `REGRESSION_REGISTRY.md`, and the applicable `.github/instructions/` files.
2. Record the worktree state and preserve unrelated changes.
3. Identify the requirement, decision IDs, prior regression IDs, affected
   consumers, current tests, and CI/audit guards.

## Review method

- Inspect implementation, rules, tests, and docs. Use direct searches for
  short traces; delegate only a substantial independent evidence thread.
- Verify each claim with a file and line, a reproducible test or analyzer
  result, emulator evidence, or an explicit missing guard. Separate confirmed
  defects from suggestions and unverified assumptions.
- For a repeated issue, compare new evidence with its decision and guard; do
  not propose another solution unless the change protocol is followed.
- Do not deploy, wipe data, or install a release during an audit.

## Solo-model gates to check

- **Drift:** no `workspace`, `UserRole`, `approval`, `settlement`,
  shared-install, `ZoomDrawer`, `TechShell`, or `AdminShell` in `lib/`,
  `test/`, rules, or docs outside recorded history.
- **Owner isolation:** all paths via `OwnerPaths`/`AppConstants`; rules have no
  `get()`/`exists()`; emulator tests prove cross-owner read, write, and query
  denial, plus anonymous, unverified, forged-key, and oversize denial.
- **Jobs:** lifecycle enums only; manual `paymentStatus`; reassignment works in
  any status with an atomic append-only `assignmentLog`; the claim is reserved
  in the same transaction; `InvoiceUtils` is unchanged.
- **Roster:** profiles are name plus PK/SA phones; a duplicate phone warns; one
  central picker; WhatsApp uses `wa.me`.
- **Shell:** single `AppShell`; floating-bar hide/show tests; `ShellInsets` is
  the only bottom clearance; no overlap at 3 sizes × 3 locales.
- **Budget:** `limit()` on every query, no per-day listener, batches ≤ 400,
  at most 40 reads and 15 writes per user per day.
- **Text:** all strings via `context.l10n.*` with en/ur/ar parity; Western
  digits in UI, Excel, and PDF.
- **Release:** Play In-App Update wiring, monotonic versionCode, rules and
  indexes deployed before clients, 85% coverage.

## Report

Start with a short scope and evidence summary, then findings in priority order:

| Priority | Finding | Evidence | Existing guard / decision | Required action |
| --- | --- | --- | --- | --- |

For each finding give a confidence level and whether it is confirmed, blocked,
or informational. End with:

- Confirmed passes and ruled-out findings.
- Tests, emulator suites, linters, or builds actually run, with outcomes.
- Open tasks by priority, with dependencies and blockers.
- Any decision-change request needed; otherwise state that accepted decisions
  (including D-008) were preserved.

Never report unrun checks as passed. Update the active task list rather than
creating a new plan for work it already contains.
