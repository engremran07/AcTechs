---
name: governance-change-control
description: "Use for regression audits, design-drift reviews, repeated findings, architecture changes, governance updates, and prioritizing modernization work while preserving accepted decisions (D-008 solo model)."
user-invocable: true
---

# Governance Change Control

Use this workflow for an audit or a change that can affect multiple features,
data boundaries, release surfaces, or agent customization.

## Procedure

1. Read the active todo list, `SESSION_LOG.md`, `MASTER_BLUEPRINT.md`,
   [the work queue](../../../docs/governance/WORK_QUEUE.json),
   [modernization governance](../../../docs/governance/MODERNIZATION_GOVERNANCE.md),
   the [decision register](../../../docs/governance/DECISION_REGISTER.md)
   (D-008 binding), the [solo plan](../../../docs/governance/SOLO_MODEL_PLAN.md),
   the [solo contract](../../../docs/governance/SOLO_CONTRACT.md), and the
   [regression registry](../../../REGRESSION_REGISTRY.md).
2. Record repository state before editing. Keep unrelated changes intact.
3. Merge new requirements through the [prompt-intake workflow](../prompt-intake/SKILL.md).
   Map each to its decision ID, surfaces, tests, emulator cases (Firebase
   boundary), and release gate.
4. Search actual code and docs for evidence. Separate confirmed defects from
   stale documentation, proposals, and blocked work.
5. **Design-drift check:** flag any code, rule, route, or doc that reintroduces
   a retired concept (workspace, role, approval, supervisor, settlement
   handshake, shared-install team, zoom drawer, role shell, Drive media,
   Cloud Functions/Storage, `get()` in rules). Fix it, or file a D-008
   change request; do not redesign the accepted solution on repeated evidence.
6. For repeated issues, check the existing decision and regression guard
   first; challenge evidence and guard rather than replacing the decision.
7. Prioritize accepted P0 work, then approved lower-priority work; state
   dependencies and blockers.
8. Implement only supported work with narrow edits; update consumers; test at
   the layer holding the behavior.
9. Run diagnostics after each edit, focused tests, the analyzer, and every
   applicable emulator, rules, and release check. Keep the 85% coverage floor
   over all handwritten `lib/` Dart and its canonical exclusions. No deploy,
   production wipe, or release install without authorization.
10. Update the regression registry and CI/audit gate only for a confirmed
    regression or a new invariant. Keep one canonical policy source and link to
    it. Run `node scripts/tests/governance_sync_check.js` after editing the
    queue or customization files.

## Required report

- Worktree changes preserved and baseline.
- Requirements and decisions checked (D-008 cited).
- Findings with evidence, severity, confidence, guards, and consumers.
- Changes and tests completed.
- Open tasks, dependencies, and blockers; never mark unverified work done.
