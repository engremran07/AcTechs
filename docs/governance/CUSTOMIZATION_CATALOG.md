# Governance, Documentation, and Agent-Customization Inventory

**Reviewed:** 2026-12-08 (solo model, [D-008](DECISION_REGISTER.md))
**Scope:** workspace files under `.github/`, `.claude/`, `docs/`, the root
continuity files, and the automated governance checks. Counts below are
machine-owned and refreshed by the [harness](HARNESS.md) (`node scripts/harness/run.js --heal`).

## Inventory (machine-owned)

<!-- harness:facts:begin customization-inventory -->
| Kind | Location | Count |
| --- | --- | ---: |
| Copilot file instructions | `.github/instructions/` | 10 |
| Copilot prompts | `.github/prompts/` | 4 |
| Copilot custom agents | `.github/agents/` | 1 |
| Copilot skills | `.github/skills/` | 4 |
| Claude rules | `.claude/rules/` | 9 |
| Claude agents | `.claude/agents/` | 6 |
| Claude skills | `.claude/skills/` | 2 |
| Claude commands | `.claude/commands/` | 5 |
| CI/CD workflows | `.github/workflows/` | 5 |
| Accepted decisions | `DECISION_REGISTER.md` | 10 |
| Regression entries (REG) | `REGRESSION_REGISTRY.md` | 38 |
| Solo guards (SOLO-G) | `REGRESSION_REGISTRY.md` | 10 |
<!-- harness:facts:end -->

## What exists now

| Area | Source of truth | Notes |
| --- | --- | --- |
| Workspace Copilot entry point | [`.github/copilot-instructions.md`](../../.github/copilot-instructions.md) | Solo invariants, process, quality bar; links the prompt-intake workflow |
| Copilot file instructions | `.github/instructions/*.instructions.md` | Scoped by `applyTo` globs: Firestore data layer, import/reports/l10n, in/out (money), jobs and roster, models, release-surface sync, shell navigation, testing, governance |
| Copilot prompts | `.github/prompts/*.prompt.md` | Audit, post-implementation checklist, governance remediation, requirement intake; each must carry a `description` and link the prompt-intake skill (enforced by `governance_sync_check.js`) |
| Copilot custom agent | `.github/agents/governance-coordinator.agent.md` | Cross-feature audits, regression governance, design-drift control against D-008 |
| Copilot skills | `.github/skills/` | Governance change control, prompt intake, Firestore patterns, Riverpod patterns |
| Claude rules | `.claude/rules/*.md` | Code quality, Firebase, Flutter, invoice claims, numerals and Excel, owner ledger, regression prevention, state management, UI conventions |
| Claude agents | `.claude/agents/*.md` | Architect, backend engineer, code reviewer, frontend engineer, QA engineer, security auditor |
| Claude skills and commands | `.claude/skills/`, `.claude/commands/` | Firestore and Riverpod skill mirrors; build-apk, build-web, gen, review, test commands |
| Claude settings | `.claude/CLAUDE.md`, `.claude/settings.json`, `.claude/settings.local.json` | Project guidance and tool permissions (local settings are user state) |
| Workspace editor settings | `.vscode/settings.json` | No `extensions.json`; no global extensions are managed by the repository |
| Workspace hooks | `.github/hooks/` | None; see "Intentionally absent" |
| Governance docs | `docs/governance/` | Solo plan and contract, decision register, modernization governance, zero-tolerance sign-off, Spark limits, harness, validated work queue, PRD-to-test matrix. `SAAS_TENANT_MODEL.md` is pre-pivot history (superseded by D-008) |
| Regression history | [`REGRESSION_REGISTRY.md`](../../REGRESSION_REGISTRY.md) | Immutable REG history plus solo-pivot classification and `SOLO-G` guards |
| Architecture and testing | `docs/ADR.md`, `docs/domain-architecture.md`, `docs/testing-strategy.md`, `docs/firestore-rules-guide.md` | Present |
| Continuity files | `SESSION_LOG.md`, `MASTER_BLUEPRINT.md`, `CHANGELOG.md`, `IMPLEMENTATION_PLAN.md` | Version synchronization is gated by `governance_sync_check.js` and the CI hygiene job |

## Automated enforcement

The harness runs these gates in order; the full list with modes is generated from
the catalog so it cannot drift.

<!-- harness:facts:begin gates -->
| Gate | Mode | Purpose |
| --- | --- | --- |
| `governance_sync_check` | default | Decision, work-queue, registry, version and prompt linkage |
| `work_queue_validator` | default | WORK_QUEUE.json schema and dependency graph |
| `feature_test_matrix_check` | default | PRD feature to test-evidence matrix integrity |
| `arb_parity_check` | default | ARB key parity across en/ur/ar |
| `solo_gates` | default | Solo-model structural gates (owner paths, role words, deleted names, floating bar) |
| `release_safety_check` | default | Keystore steps, sdk sync, untracked secrets, gated Play upload |
| `drift` | default | Docs-versus-code fact drift and marker blocks |
| `rules_lint` | `--full` | Strict Firestore rules lint |
| `flutter_analyze` | `--full` | flutter analyze --no-pub --fatal-infos |
| `flutter_test` | `--full` | flutter test --coverage |
| `coverage_gate` | `--full` | 85% aggregate line coverage over lib/ |
| `rules_emulator` | `--full` | Firestore rules emulator suite (needs java and scripts/node_modules) |
<!-- harness:facts:end -->

Supporting automation: [`.github/workflows/ci.yml`](../../.github/workflows/ci.yml)
(solo gates, analyze, rules lint and emulator, tests with the 85% coverage gate,
builds, hygiene), `.github/workflows/audit.yml` (weekly drift audit),
`scripts/tests/work_queue_validator.test.js`,
`scripts/tests/feature_test_matrix_validator.test.js`,
`scripts/tests/coverage_scope_contract.test.js`, and
`scripts/tests/harness_*.test.js`. The harness is not yet wired into CI or
`scripts/package.json` (owned by the CI owner); see [HARNESS.md](HARNESS.md).

## Gaps and required follow-up

| Priority | Gap | Evidence | Required next action |
| --- | --- | --- | --- |
| P0 | Code is mid-migration from the pre-solo model | `solo_gates.js` still reports role words, root collections, and deleted names under `lib/`; the router still declares pre-pivot routes (`drift.routes.contract-missing`) | Finish the solo waves; do not weaken gates or allowlists to pass |
| P0 | PRD-to-test matrix is out of sync with the solo PRD | `feature_test_matrix_check.js` reports PRD features absent from the matrix and missing test paths | Reconcile the matrix and PRD feature table; keep rows `missing` until tests exist |
| P0 (resolved 2026-12-11) | Version surfaces disagree | `MASTER_BLUEPRINT.md` and `pubspec.yaml` previously disagreed on 2.9.0+133 versus 2.8.5+132 (`drift.version.blueprint`) | Synchronized surfaces to source 3.0.10+6143 while recording installed release 3.0.9+6142 separately; the current approved arm64 size baseline is manifest versionCode 8142, 47,085,043 bytes, SHA-256 `bc9b96cc6b0923f6819ebf4f4f3362cf27c13882870fbe435573375e631f218d`. APK size policy is governed by [D-010](DECISION_REGISTER.md). |
| P1 | Prose claims are not machine-owned | README states a Flutter minor that differs from `.flutter-version` (`drift.version.readme-flutter`) | Correct the prose or adopt a `harness:facts` block |
| P1 | Instruction files do not use fact blocks yet | Route and collection lists in `.claude/CLAUDE.md` and `.github/copilot-instructions.md` are hand-written | Owners wrap them in `routes` and `collections` blocks when next editing |
| P1 | Harness not enforced in CI | `scripts/package.json` and `ci.yml` do not call it | CI owner adds `node scripts/harness/run.js` to the `solo-gates` job |
| P2 | Hooks absent | `.github/hooks/` does not exist | Add only deterministic, cross-platform hooks with a tested fail-safe |
| P2 | Retired SaaS vocabulary in historical docs | `SAAS_TENANT_MODEL.md` and old audits use role language | Keep as history; the `role-words` gate scans `lib/` and ARB files only |

## Intentionally absent

- **Workspace hooks:** a hook that blocks or runs commands without a tested
  approval contract risks false blocks and unsafe side effects. Semantic prompt
  review stays with the intake skill; CI validates structure.
- **Global extension management:** user-profile extensions are not repository
  state. Do not uninstall or recommend removal from a repository scan; add
  `.vscode/extensions.json` only after owner review.
- **Role, workspace, and approval customizations:** retired by D-008. A new
  agent, prompt, or rule that needs them must cite D-008 and pass the
  decision-change protocol.

## Canonical links

- [Harness usage](HARNESS.md)
- [Modernization and regression governance](MODERNIZATION_GOVERNANCE.md)
- [Decision register](DECISION_REGISTER.md)
- [Solo contract](SOLO_CONTRACT.md)
- [Zero-tolerance release sign-off](ZERO_TOLERANCE_SIGNOFF.md)
- [Audit index](../audits/README.md)
