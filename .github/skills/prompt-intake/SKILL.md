---
name: prompt-intake
description: 'Use whenever a new user prompt, attachment, backlog, or requirement may add, change, reprioritize, or complete AC Techs work. Reconcile it with the central work queue, accepted decisions (D-008 solo model), and active todos before implementation.'
user-invocable: true
---

# Prompt Intake and Work-Queue Reconciliation

Use the repository's [work queue](../../../docs/governance/WORK_QUEUE.json) as
the durable source for open requirements and the session todo list for
execution state. This is an LLM-assisted intake workflow; do not claim a shell
hook can infer intent from arbitrary natural language.

## Solo-model gate (run first)

The product is the solo model in
[D-008](../../../docs/governance/DECISION_REGISTER.md), detailed in the
[solo plan](../../../docs/governance/SOLO_MODEL_PLAN.md) and
[solo contract](../../../docs/governance/SOLO_CONTRACT.md). Screen every
requirement:

- **Reject or escalate** anything that adds or revives workspaces, tenants,
  roles (admin, supervisor, technician account, superadmin), approval queues,
  technician transfer requests, a settlement handshake, shared-install teams,
  Drive media, a zoom drawer/role shells, or Cloud Functions/Storage. Cite D-008 and
  the decision-change protocol in the register; without owner approval, record
  the item as rejected or blocked, never as planned work.
- Apply accepted amendments in
  [D-009](../../../docs/governance/DECISION_REGISTER.md) for standard side
  navigation and the two financial domains; do not mistake these for revived
  role shells or settlement workflows.
- **Map** accepted work onto the owner-subtree model: roster profiles,
  job lifecycle plus manual `paymentStatus`, reassign-any-time, single
  floating-bar shell, Spark budget.
- Every queue entry for this model lists `D-008` in its related decisions.

## Intake procedure

1. Read the prompt and attachments. Record unavailable or truncated inputs
   explicitly; do not reconstruct missing requirements from guesses.
2. Read the queue, active todos, relevant product requirements, the
   [decision register](../../../docs/governance/DECISION_REGISTER.md), and
   [governance policy](../../../docs/governance/MODERNIZATION_GOVERNANCE.md).
3. Split the prompt into independently verifiable requirements. Identify
   outcomes, constraints, destructive actions, data boundaries, affected
   release surfaces, and requested validation.
4. For each requirement, search existing tasks and decisions. Reuse and update
   a matching task instead of duplicating; keep accepted designs stable unless
   new evidence warrants a formal change request; never mark a requirement
   done because a document or plan was written.
5. Add or update queue tasks with a unique kebab-case ID, source prompt,
   priority, status, acceptance criteria, validation, related decision IDs
   (including D-008), dependencies, and a blocker reason when blocked.
6. Add the same execution tasks to the session todo list. Insert dependency
   rows only after both todos exist; keep independent work independent.
7. Order by accepted P0 priority, prerequisites, and risk. Implement a bounded
   batch; retain remaining work in both trackers.
8. For prompt files added or materially changed under `.github/prompts/`,
   evaluate scope, overlap, frontmatter, test/release assumptions, and queue
   impact; link each to this workflow. CI can validate structure and links, not
   semantics.
9. Run `node scripts/tests/governance_sync_check.js` after queue or
   customization changes, plus focused tests and applicable release checks.
10. Report queue IDs changed, decisions reused or proposed, implementation
    status, validation evidence, and unresolved blockers.

## Safety and quality rules

- Preserve unrelated worktree changes.
- Do not delete features, dependencies, data, or prompts on absence of an
  obvious call site; establish consumers and owner approval first.
- Do not uninstall globally installed editor extensions without owner approval.
- Do not weaken test or coverage contracts, claim emulator coverage without a
  Firebase boundary, or deploy, wipe, or install without authorization and
  passed gates.
- Link canonical policies rather than copying them into tasks or prompts.
