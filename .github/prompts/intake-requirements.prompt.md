---
description: "Evaluate new AC Techs requirements against the solo model (D-008) and merge valid work into the central queue without dropping existing tasks or reviving retired concepts."
agent: Governance Coordinator
argument-hint: "Paste a new request or identify an attachment or prompt to reconcile."
---

# Intake AC Techs Requirements

Follow the [prompt-intake workflow](../skills/prompt-intake/SKILL.md) for the
provided request or attachment.

1. Read the source in full where possible; report unavailable or truncated
   attachments rather than inventing their contents.
2. **Solo-model gate:** reject or escalate any requirement that adds or revives
   workspaces, roles, approvals, supervisors, a settlement handshake,
   shared-install teams, role shells, a drawer, Drive media, or paid backend
   services. Cite [D-008](../../docs/governance/DECISION_REGISTER.md) and its
   decision-change protocol; without owner approval, record it as rejected or
   blocked, not as planned work.
3. Compare each remaining requirement with
   [`docs/governance/WORK_QUEUE.json`](../../docs/governance/WORK_QUEUE.json),
   the active session todos, the
   [solo plan](../../docs/governance/SOLO_MODEL_PLAN.md) and
   [contract](../../docs/governance/SOLO_CONTRACT.md), and accepted decisions.
4. Deduplicate against existing work. Record new requirements with priority,
   acceptance criteria, validation, dependencies, blockers, and `D-008`; update
   items when the request changes an accepted requirement.
5. Preserve open, blocked, and completed history. A plan, prompt, or task record
   is never implementation evidence.
6. Implement only a bounded, approved batch when execution is requested. Add
   behavior tests, and emulator coverage (including cross-owner denial) when
   Firebase behavior is affected.
7. Run `node scripts/tests/governance_sync_check.js` and relevant tests. Report
   queue IDs changed, completed work, remaining work, and blockers.
