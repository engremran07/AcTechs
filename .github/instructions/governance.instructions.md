---
description: "Use when auditing, modernizing, changing architecture or requirements, addressing regressions, or editing agent customizations and release gates."
---

# Governance and Design-Drift Controls

- On each new or materially changed request, follow the
  [prompt-intake workflow](../skills/prompt-intake/SKILL.md), reconcile against
  [the durable work queue](../../docs/governance/WORK_QUEUE.json), and sync
  executable tasks and dependencies to the active session todo list.
- Read [modernization governance](../../docs/governance/MODERNIZATION_GOVERNANCE.md),
  the [decision register](../../docs/governance/DECISION_REGISTER.md), and the
  [regression registry](../../REGRESSION_REGISTRY.md) before proposing a
  cross-cutting solution. The solo model is binding:
  [D-008](../../docs/governance/DECISION_REGISTER.md),
  [plan](../../docs/governance/SOLO_MODEL_PLAN.md),
  [contract](../../docs/governance/SOLO_CONTRACT.md).
- **No revival of removed concepts.** Workspaces, tenants, roles
  (admin, supervisor, technician account, superadmin), approvals, technician
  transfer requests, the settlement handshake, shared-install teams, month
  approval config, Drive media, and the zoom drawer are retired. A requirement
  that needs one must cite D-008 and pass the decision-change protocol.
- Audit findings provide evidence; they do not override accepted decisions.
  Reopen a decision only with new evidence, blast-radius analysis, migration
  and rollback steps, required tests, and owner approval.
- Reuse existing regression IDs and guards. Do not introduce a different fix
  for the same unchanged evidence.
- Trace changes through every affected surface: models, repositories,
  providers, rules/indexes, routes, UI, localization (en/ur/ar), tests, and
  Android/web release behavior.
- Every feature needs behavior-focused tests. Rules, authorization, schema, or
  query-contract changes need positive, negative, and cross-owner emulator
  coverage.
- Enforce at least 85% aggregate line coverage across handwritten production
  Dart (`lib/**/*.dart`); do not exclude code to improve the score. Follow
  `docs/testing-strategy.md` and `scripts/coverage_scope.json`.
- Never silently discard, default, or mask failures.
- Keep policies canonical: link to the owning governance document instead of
  copying a rule into prompts, agents, and instructions.
- Do not wipe production data, deploy rules/indexes, or release/install an APK
  without explicit authorization and passed gates.
