# Audit Index

## Available audit artifacts

- `../ultimate_master_audit_report_v6.txt` — broad April 2026 audit report
- `ultimate_master_audit_report_v14.md` — comprehensive regression and governance audit
- `ultimate_master_audit_report_v15.md` — security, RBAC, and release audit
- `ultimate_master_audit_report_v16.md` — Excel, sharing, and design-system audit
- `ultimate_master_audit_report_v17.md` — settlement and money-trail audit
- `enterprise_full_audit_2026-09-15.txt` — dispatch, export, release, and security audit
- `ultimate_master_audit_report_v20.md` — full-read audit and governance plan
- `ultimate_master_audit_report_v21.txt` — 2026-09-22 audit; records open coverage, Firestore expression-budget, correction-history, and visual-verification blockers
- `saas_transition_assessment_2026-11-11.md` — superseded SaaS target and phased requirements (history; replaced by D-008)

## Solo model baseline

The 2026-12-08 solo-model evidence (14 read-only domain audits of the
repository and a Firebase quota review) is summarized in the
[solo model plan](../governance/SOLO_MODEL_PLAN.md) and
[Firebase Spark limits](../governance/FIREBASE_SPARK_SAAS_LIMITS.md). The
reports above that describe roles, approvals, settlement, shared installs, or
workspaces refer to retired design; their findings are history unless
re-verified against the solo model. Do not label them current.

## Usage

- Add new dated audit reports here and distinguish verified results from open
  findings. Do not label an older report as current after newer evidence exists.
- Audits propose findings; accepted architecture decisions are indexed in
  [`../governance/DECISION_REGISTER.md`](../governance/DECISION_REGISTER.md) and
  governed by
  [`../governance/MODERNIZATION_GOVERNANCE.md`](../governance/MODERNIZATION_GOVERNANCE.md).
- Update the root
  [`REGRESSION_REGISTRY.md`](../../REGRESSION_REGISTRY.md) when a confirmed
  regression is fixed and its guard is verified.
- Update the root [`SESSION_LOG.md`](../../SESSION_LOG.md) when an
  implementation pass closes findings.
