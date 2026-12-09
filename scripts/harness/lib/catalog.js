'use strict';
// Gate catalog: static metadata only (no execution logic) so docs and drift
// rendering can list gates without importing the runner.
const GATE_CATALOG = [
  {id: 'governance_sync_check', title: 'Decision, work-queue, registry, version and prompt linkage', heavy: false},
  {id: 'work_queue_validator', title: 'WORK_QUEUE.json schema and dependency graph', heavy: false},
  {id: 'feature_test_matrix_check', title: 'PRD feature to test-evidence matrix integrity', heavy: false},
  {id: 'arb_parity_check', title: 'ARB key parity across en/ur/ar', heavy: false},
  {id: 'solo_gates', title: 'Solo-model structural gates (owner paths, role words, deleted names, floating bar)', heavy: false},
  {id: 'release_safety_check', title: 'Keystore steps, sdk sync, untracked secrets, gated Play upload', heavy: false},
  {id: 'drift', title: 'Docs-versus-code fact drift and marker blocks', heavy: false},
  {id: 'rules_lint', title: 'Strict Firestore rules lint', heavy: true},
  {id: 'flutter_analyze', title: 'flutter analyze --no-pub --fatal-infos', heavy: true},
  {id: 'flutter_test', title: 'flutter test --coverage', heavy: true},
  {id: 'coverage_gate', title: '85% aggregate line coverage over lib/', heavy: true},
  {id: 'rules_emulator', title: 'Firestore rules emulator suite (needs java and scripts/node_modules)', heavy: true},
];

module.exports = {GATE_CATALOG};
