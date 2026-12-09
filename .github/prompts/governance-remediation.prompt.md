---
description: "Resume and close accepted AC Techs solo-model (D-008) governance, regression, customization, documentation, and modernization tasks without design drift."
agent: Governance Coordinator
argument-hint: "Optional scope, requirement IDs, work-package IDs, or wave to prioritize."
---

# Resume Governance Remediation

Continue the existing work from the active tasks and todos. Do not restart or
silently drop pending work.

Use the [prompt-intake workflow](../skills/prompt-intake/SKILL.md) and reconcile
all new requirements with `docs/governance/WORK_QUEUE.json` and session todos.

1. Read `SESSION_LOG.md`, `MASTER_BLUEPRINT.md`, the active task list,
   [solo plan](../../docs/governance/SOLO_MODEL_PLAN.md),
   [solo contract](../../docs/governance/SOLO_CONTRACT.md),
   [modernization governance](../../docs/governance/MODERNIZATION_GOVERNANCE.md),
   the [decision register](../../docs/governance/DECISION_REGISTER.md) (D-008),
   `REGRESSION_REGISTRY.md`, and the current PRD.
2. Reconcile user-provided requirements with stored ones. Report unavailable
   attachments rather than inventing contents.
3. Inventory the worktree and open tasks. Add missing tasks with dependencies,
   priority, acceptance criteria, tests, and blockers. Preserve unrelated
   changes and respect each task's file ownership.
4. For repeated findings, check the decision ID, regression ID, test, and CI
   guard; reuse the accepted solution unless new evidence and the change
   protocol justify reopening it. Reject drift toward workspaces, roles,
   approvals, settlement handshakes, shared-install teams, or a drawer.
5. Prioritize accepted P0 work in plan wave order, then approved lower-priority
   work. Implement the complete bounded batch including consumers,
   documentation, tests, and release-surface sync. Delete retired features only
   with consumer evidence (D-003) and their tests together.
6. Every feature needs a behavior test; Firebase rules, authorization, schema,
   or query changes need emulator tests with cross-owner denial. Do not invent
   emulator tests for local-only behavior.
7. After each edit check diagnostics; run focused tests first, then the
   relevant suite, analyzer, localization parity, rules lint and emulator
   tests, and web/Android checks. Fix any new failure before continuing.
8. Keep dependency upgrades resolver-compatible (D-006); record blockers rather
   than forcing versions.
9. Keep wipe, rules/index deploy, release upload, and install blocked unless
   explicitly authorized and every safety gate in plan section 10 passes.
10. Update canonical decision, regression, PRD, and customization records only
    when evidence or policy changes; link rather than duplicate.

## Required completion report

Completed task IDs, changed files, requirement/decision traceability (D-008),
tests and gates with outcomes, remaining tasks by priority, and blockers. Do
not claim completion for any unverified or blocked item.
