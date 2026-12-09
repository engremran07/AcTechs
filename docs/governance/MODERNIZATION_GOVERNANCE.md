# Modernization and Regression Governance

## Purpose and authority

Use this policy for requirement changes, cross-feature implementation, audits,
security and data-boundary changes, release work, and agent-customization
changes.

The durable [work queue](WORK_QUEUE.json) tracks accepted open work. On every
new or materially changed request, evaluate the request against the queue and
active session todos before implementation. Prompt files must link to the
prompt-intake workflow; CI validates their metadata and queue structure, while
semantic interpretation remains the responsibility of the agent.

Source-of-truth order:

1. The latest explicit, user-approved requirement.
2. The accepted choices in the [Decision Register](DECISION_REGISTER.md).
3. Product requirements and scope in the [PRD](../PRD.md) and the solo model
   documents ([plan](SOLO_MODEL_PLAN.md) and
   [implementation contract](SOLO_CONTRACT.md)). The earlier SaaS
   [transition assessment](../audits/saas_transition_assessment_2026-11-11.md)
   and [tenant model](SAAS_TENANT_MODEL.md) are superseded history.
4. Technical rationale in [ADRs](../ADR.md), domain documentation, rules, and
   code.
5. Tests and emulator evidence for implemented behavior.
6. Audit reports, which identify evidence and gaps but do not independently
   authorize a design change.

The PRD describes the solo model (D-008). Features marked planned are not
shipped; do not treat the PRD as proof that the solo model has been released.
Platform limits are in [Firebase Spark limits](FIREBASE_SPARK_SAAS_LIMITS.md).

## Decision stability and design-drift control

- Every cross-cutting solution receives a stable `D-NNN` ID and one accountable
  owner. Link requirements, ADR rationale, affected code, tests, and gates to
  that ID.
- A repeated audit finding references its existing decision and regression ID.
  It does not silently replace the accepted solution with a new one.
- Reopen an accepted decision only through the change-request process in the
  register, with new evidence, blast-radius analysis, migration and rollback
  steps, tests, and owner approval.
- Auditors challenge whether the evidence and guard still hold. They do not
  relitigate the design from scratch when those facts have not changed.
- Keep superseded decisions and regression entries as history. Never delete
  evidence merely to make a report appear clean.

## Inline audit before and after each change

Before editing:

1. Read the matching instructions, current decision, linked requirement, and
   relevant regression entry.
2. Trace the full behavior across model, repository, provider, rules/indexes,
   routes, UI, localization, exports, and both release surfaces as applicable.
3. Identify existing consumers, persisted fields, tests, and migration or
   rollback needs. Do not assume the repository is a clean baseline.
4. Create or update a task with explicit dependencies and a measurable outcome.

After each logical edit:

1. Run the Problems check on the edited file and resolve every diagnostic.
2. Add focused behavioral tests before relying on broad tests.
3. For Firestore rules or authorization changes, add positive and negative
   emulator tests. For features with no Firebase boundary, use relevant local
   unit/widget tests rather than an unrelated emulator test.
4. Run the targeted tests, analyzer, formatter, and cross-surface checks that
   cover the change. Use the complete
   [zero-tolerance sign-off](ZERO_TOLERANCE_SIGNOFF.md) before release.
5. Search for every consumer of changed APIs, fields, route names, and
   localized keys. Report blockers instead of masking them with success-shaped
   fallbacks.

## Regression closure loop

Every confirmed regression follows this sequence:

1. **Reproduce:** Capture a failing test, emulator case, analyzer result, or
   precise user-visible behavior.
2. **Trace:** Identify the triggering change, root cause, affected contracts,
   and all consumers. Do not patch only the first visible symptom.
3. **Choose:** Reuse the accepted decision unless new evidence justifies a
   formal change request.
4. **Fix:** Make the smallest complete change at the responsible boundary.
5. **Lock:** Add a focused regression test, emulator test when the Firebase
   boundary is involved, an entry in
   [`REGRESSION_REGISTRY.md`](../../REGRESSION_REGISTRY.md), and a deterministic
   CI/audit gate when the invariant can be checked automatically.
6. **Verify:** Run the targeted test, relevant suite, analyzer, rules lint, and
   emulator suite as applicable.
7. **Synchronize:** Update the owning instruction, ADR/register, PRD, and
   release checklist only when their policy or evidence changed. Keep one
   canonical rule and link to it instead of copying it into every prompt.

An audit finding is not closed by adding a comment, catch-all, retry, or
fallback alone. It is closed only when the root cause is addressed and the guard
would fail if the regression returns.

## Requirement and feature coverage

- Every delivered feature has behavior-focused unit or widget tests.
- Any change that affects Firestore authorization, data shape, or query
  guarantees has emulator coverage, including allowed and denied cases.
- Tests that only exercise local UI or a third-party service must not claim
  emulator coverage they do not have.
- [`FEATURE_TEST_MATRIX.json`](FEATURE_TEST_MATRIX.json) is the PRD inventory
  and evidence index. Regular governance checks validate exact inventory and
  test-file references; release sign-off additionally requires
  `npm run check:feature-test-matrix-release` to pass with no partial or
  missing shipped-feature coverage.
- Application Dart source has one aggregate line-coverage floor of at least
  85%; do not exclude handwritten bootstrap, platform, domain, or UI code to
  make the threshold pass. Only generated code/glue may be excluded by the
  canonical coverage manifest. A separate feature matrix enforces behavior
  evidence, including emulator cases for Firebase behavior.
- The 85% application-wide floor supersedes the former tiered 100% domain /
  85% presentation and shared-UI coverage contract.
- Feature removal requires requirement traceability, consumer/data searches,
  replacement or migration evidence, and regression tests.
- Existing persisted data and compatibility paths are retained until a
  versioned migration is approved and verified.

## Scope, priority, and stop conditions

- Prioritize accepted P0 requirements, then approved lower-priority work.
- Keep production reset, rule deployment, account provisioning, and release
  installation blocked until their documented safety gates pass.
- Do not force package upgrades through incompatible constraints; record the
  exact resolver blocker and continue with the compatible release.
- Do not commit unrelated worktree changes. A task may report an explicit
  blocker; it must not claim completion while a required test or decision is
  open.
