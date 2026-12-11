# Governance Harness

A closed-loop, dependency-free (Node built-ins only) system that **runs the
governance gates, detects documentation drift, heals derived facts, links every
failure to the regression registry, and writes a machine-readable report**.
Binding context: [D-008](DECISION_REGISTER.md), [solo contract](SOLO_CONTRACT.md),
[modernization governance](MODERNIZATION_GOVERNANCE.md),
[zero-tolerance sign-off](ZERO_TOLERANCE_SIGNOFF.md).

## Usage

```
node scripts/harness/run.js [--heal] [--full] [--only a,b] [--json out.json]
```

| Flag | Effect |
| --- | --- |
| *(none)* | Run the fast gates in order, write `docs/governance/harness_report.json`, exit 1 on any failure |
| `--only a,b` | Run only the listed gate ids (heavy ids allowed) |
| `--full` | Also run the heavy gates; each is **skipped** (not failed) when its tool or input is missing |
| `--heal` | Rewrite marker blocks and derived JSON summaries from facts, print a diff summary, then run the gates against the healed tree |
| `--heal-files a,b` | Limit `--heal` to these repo-relative files |
| `--json out.json` | Also write the report to `out.json` |
| `--root dir` | Inspect another tree (drift, work queue, heal, and file requirements). Script gates always inspect the repository that contains the harness |
| `--no-report` | Do not write `harness_report.json` |

Exit codes: `0` all gates pass or are skipped, `1` at least one gate failed,
`2` usage error. Warnings (`severity: warn`) never fail a gate.

CI wiring: `scripts/package.json` is owned by the CI owner, so the harness is
not yet an npm script. Add `"check:harness": "node harness/run.js"` there (and a
`node scripts/harness/run.js` step in the `solo-gates` job of
[`ci.yml`](../../.github/workflows/ci.yml)) to enforce it. The unit tests run
with `node --test scripts/tests/harness_*.test.js`.

## Gates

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

Each result is `{id, status: pass|fail|skipped, durationMs, findings[]}`. A
finding is `{id, severity, file, message, expected, actual, healable, registry}`.
Heavy gates are never a silent pass: a missing `flutter`, `java`,
`coverage/lcov.info`, or `scripts/node_modules` yields `skipped` with a reason.

## Drift detector

Pure Node extraction of **facts** from the code, compared with documentation:

| Fact | Source |
| --- | --- |
| Routes | `GoRoute(path: …)` literals in `lib/routing/app_router.dart` (nested relative paths are joined; skipped while the file is absent) |
| Collection and doc-id names | `AppConstants.*Collection` / `*DocId` in `lib/core/constants/app_constants.dart` |
| Version, Flutter pin, Riverpod major | `pubspec.yaml`, `.flutter-version` |
| ARB key counts | `lib/l10n/app_{en,ur,ar}.arb` (metadata keys excluded) |
| Matrix and queue counts | `FEATURE_TEST_MATRIX.json`, `WORK_QUEUE.json` |
| Test file counts | `test/**/*_test.dart`, `scripts/tests/**/*.test.js` |
| Customization inventory | `.github/*`, `.claude/*`, registries |

Checks:

- `drift.marker.stale|unknown|malformed|unresolvable` — marker blocks (below).
- `drift.version.blueprint`, `drift.version.readme-flutter`,
  `drift.version.readme-riverpod` — prose claims that cannot be auto-healed
  (edit the prose, or wrap the claim in a marker block).
- `drift.routes.contract-missing` (fail) / `drift.routes.router-extra` (warn) —
  router versus [contract section 4](SOLO_CONTRACT.md).
- `drift.collections.contract` — `AppConstants` versus contract section 1.
- `drift.queue.summary`, `drift.matrix.summary` — derived `summary` objects in
  the JSON files (absent = warning, stale = failure).
- `drift.registry.map-target` — `finding_map.json` points at a missing registry ID.

## Marker-block convention

Any Markdown file under the repository root, `.claude/`, `.github/`, or `docs/`
may adopt a machine-owned block. Write the begin marker, the generated content,
and the end marker, each marker on its own line:

```
<!-- harness:facts:begin app-version -->
(generated content)
<!-- harness:facts:end -->
```

Rules: names are lowercase kebab-case; the end marker takes no name (an
optional matching name is accepted); blocks do not nest; markers inside fenced
or inline code are ignored (so documentation can show the syntax). Never hand-edit
inside a block: `--heal` overwrites it.

Known block names: `app-version`, `arb-counts`, `collections`,
`customization-inventory`, `gates`, `matrix-counts`, `queue-counts`, `routes`,
`test-counts`. Add a renderer in `scripts/harness/lib/drift.js` to introduce a
new fact.

Adoption: `.claude/CLAUDE.md` and `.github/copilot-instructions.md` can wrap
their route and collection lists in `routes` and `collections` blocks; their
owners adopt this when they next edit those files.

## Heal mode

`--heal` rewrites **only**:

1. the contents of marker blocks, from the rendered facts;
2. a single-line `"summary"` object (and `updatedAt` for the work queue) in
   `WORK_QUEUE.json`, and a `"summary"` object in `FEATURE_TEST_MATRIX.json`.

It never edits prose outside markers, never touches code, preserves line
endings, and is idempotent: the second run changes nothing. It prints one line
per change (`heal: <file> [<kind> <name>] +N -M lines`). Prose-claim drift is
reported but left for a human or the owning agent.

## Registry linkage

[`scripts/harness/finding_map.json`](../../scripts/harness/finding_map.json)
maps a finding id (exact or `prefix.*`) to a `REG-nnn` or `SOLO-Gnn` ID. Failing
findings carry that ID in `registry`. An unmapped failure is reported as `NEW`
and a suggested `REGRESSION_REGISTRY.md` row is printed. The harness never edits
the registry; a human adds the row (REG IDs are never reused) and, when useful,
a new map entry.

## Report and loop closure

`docs/governance/harness_report.json` has a stable key order and a JSON schema
at [`scripts/harness/schemas/harness_report.schema.json`](../../scripts/harness/schemas/harness_report.schema.json).
`generatedAt` and every `durationMs` are volatile and excluded from comparisons
(`volatileKeys` lists them). The report is a generated artifact: commit it only
when a reviewed baseline is wanted.

Loop: run → read failures and `registry` links → fix code or run `--heal` for
healable drift → rerun until exit 0 → add registry rows for `NEW` classes.

## Facts snapshot

<!-- harness:facts:begin app-version -->
- `pubspec.yaml` version: `3.0.10+6143`
<!-- harness:facts:end -->

<!-- harness:facts:begin queue-counts -->
- Tasks: 72 (blocked 9, done 31, in_progress 18, pending 14)
<!-- harness:facts:end -->

<!-- harness:facts:begin matrix-counts -->
- Features: 42 (covered 42)
- Retired features: 0; selected user stories: 7
<!-- harness:facts:end -->

<!-- harness:facts:begin collections -->
- `acInstallsCollection` = `ac_installs`
- `brandingDocId` = `branding`
- `companiesCollection` = `companies`
- `dailyInvoicesCollection` = `daily_invoices`
- `earningsCollection` = `earnings`
- `expensesCollection` = `expenses`
- `importBatchesCollection` = `import_batches`
- `importPresetsCollection` = `import_presets`
- `invoiceClaimsCollection` = `invoice_claims`
- `invoiceProfileDocId` = `invoice_profile`
- `invoicesCollection` = `invoices`
- `invoiceSequenceDocId` = `invoice_sequence`
- `jobsCollection` = `jobs`
- `phoneCountryPreferenceDocId` = `phone_country_preference`
- `settingsCollection` = `settings`
- `technicianPayoutHistoryCollection` = `technician_payout_history`
- `techniciansCollection` = `technicians`
- `usersCollection` = `users`
<!-- harness:facts:end -->
