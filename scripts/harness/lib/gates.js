'use strict';
const fs = require('fs');
const path = require('path');
const {spawnSync} = require('child_process');
const {computeDrift} = require('./drift');
const {validateFindingMap} = require('./registry');
const {GATE_CATALOG} = require('./catalog');
const {readJson, readText, which} = require('./util');

const SCRIPTS_ROOT = path.resolve(__dirname, '..', '..', '..');
const MAX_FINDINGS = 50;
const FAST_TIMEOUT_MS = 120000;
const HEAVY_TIMEOUT_MS = 1800000;

function lines(text) {
  return String(text || '').split(/\r?\n/).map((line) => line.trim()).filter(Boolean);
}

function finding(id, message, file = '') {
  return {actual: message, expected: 'gate passes', file, healable: false, id, message, severity: 'fail'};
}

// Parsers turn a failing gate's output into findings with stable ids.
const PARSERS = {
  arb_parity_check(output) {
    return lines(output).filter((line) => line.startsWith('- '))
      .map((line) => finding('gate.arb_parity_check', line.slice(2), 'lib/l10n'));
  },
  feature_test_matrix_check(output) {
    return lines(output).filter((line) => line.startsWith('- '))
      .map((line) => finding('gate.feature_test_matrix_check', line.slice(2), 'docs/governance/FEATURE_TEST_MATRIX.json'));
  },
  governance_sync_check(output) {
    return lines(output).filter((line) => line.startsWith('- ')).map((line) => {
      const message = line.slice(2);
      const file = (/^([\w./-]+):/.exec(message) || [])[1] || '';
      const suffix = /version|CHANGELOG|whats_new/i.test(message) ? '.version' : '';
      return finding(`gate.governance_sync_check${suffix}`, message, file);
    });
  },
  release_safety_check(output) {
    return lines(output).filter((line) => line.startsWith('- ')).map((line) => {
      const message = line.slice(2);
      const kind = (/^([a-z][a-z-]*):/.exec(message) || [])[1] || 'other';
      return finding(`gate.release_safety_check.${kind}`, message);
    });
  },
  solo_gates(output) {
    const found = [];
    let current = null;
    for (const line of lines(output)) {
      const header = /^FAIL\s+([\w-]+)\s+—\s+(.*)$/.exec(line);
      if (header) {
        current = {name: header[1], hits: 0, title: header[2]};
        found.push({current, hits: []});
      } else if (current && !/^PASS\b/.test(line)) {
        found[found.length - 1].hits.push(line);
      }
    }
    return found.flatMap(({current: gate, hits}) => (
      hits.length === 0
        ? [finding(`gate.solo_gates.${gate.name}`, gate.title)]
        : hits.map((hit) => finding(`gate.solo_gates.${gate.name}`, hit, (/^([\w./-]+):\d+/.exec(hit) || [])[1] || ''))
    ));
  },
};

function genericFindings(id, output) {
  return lines(output).slice(-20).map((line) => finding(`gate.${id}`, line.replace(/^- /, '')));
}

function nodeScript(relative, cwd = '') {
  return {args: [path.join(SCRIPTS_ROOT, relative)], bin: process.execPath, cwd, shell: false};
}

function buildGates() {
  const titles = Object.fromEntries(GATE_CATALOG.map((gate) => [gate.id, gate]));
  const define = (id, rest) => ({heavy: titles[id].heavy, id, title: titles[id].title, ...rest});
  return [
    define('governance_sync_check', {command: nodeScript('scripts/tests/governance_sync_check.js')}),
    define('work_queue_validator', {inline: inlineWorkQueue}),
    define('feature_test_matrix_check', {command: nodeScript('scripts/tests/feature_test_matrix_check.js')}),
    define('arb_parity_check', {command: nodeScript('scripts/tests/arb_parity_check.js')}),
    define('solo_gates', {command: nodeScript('scripts/tests/solo_gates.js')}),
    define('release_safety_check', {command: nodeScript('scripts/tests/release_safety_check.js')}),
    define('drift', {inline: inlineDrift}),
    define('rules_lint', {
      command: nodeScript('scripts/tests/firestore_rules_strict_lint.js'),
      requires: ['firestore.rules'],
    }),
    define('flutter_analyze', {
      command: {args: ['analyze', '--no-pub', '--fatal-infos'], bin: 'flutter', cwd: '', shell: true},
      requires: ['pubspec.yaml'],
      tools: ['flutter'],
    }),
    define('flutter_test', {
      command: {args: ['test', '--coverage'], bin: 'flutter', cwd: '', shell: true},
      requires: ['pubspec.yaml'],
      tools: ['flutter'],
    }),
    define('coverage_gate', {
      command: nodeScript('scripts/tests/coverage_gate.js'),
      requires: ['coverage/lcov.info'],
    }),
    define('rules_emulator', {
      command: {args: ['run', 'test:firestore-rules'], bin: 'npm', cwd: 'scripts', shell: true},
      requires: ['scripts/node_modules'],
      tools: ['npm', 'java'],
    }),
  ];
}

function inlineWorkQueue(ctx) {
  const queue = readJson(ctx.root, 'docs/governance/WORK_QUEUE.json');
  const file = 'docs/governance/WORK_QUEUE.json';
  if (queue.missing) return [finding('gate.work_queue_validator', 'file not found', file)];
  if (queue.error) return [finding('gate.work_queue_validator', `invalid JSON (${queue.error})`, file)];
  const register = readText(ctx.root, 'docs/governance/DECISION_REGISTER.md') || '';
  const decisionIds = [...register.matchAll(/^### (D-\d{3}) — /gm)].map((match) => match[1]);
  const {validateWorkQueue} = require(path.join(SCRIPTS_ROOT, 'scripts/tests/work_queue_validator.js'));
  return validateWorkQueue(queue.value, decisionIds).map((failure) => finding('gate.work_queue_validator', failure, file));
}

function inlineDrift(ctx) {
  const {findings} = computeDrift(ctx.root);
  return [...findings, ...validateFindingMap(ctx.root, ctx.findingMap || {})];
}

function skipReason(gate, ctx) {
  for (const tool of gate.tools || []) {
    if (!ctx.which(tool)) return `${tool} is not installed`;
  }
  for (const required of gate.requires || []) {
    if (!fs.existsSync(path.join(ctx.root, required))) return `${required} not found`;
  }
  return null;
}

function runProcess(gate, ctx) {
  const {command} = gate;
  const [bin, args] = command.shell
    ? [[command.bin, ...command.args].join(' '), []]
    : [command.bin, command.args];
  const result = ctx.spawn(bin, args, {
    cwd: path.join(ctx.root, command.cwd),
    encoding: 'utf8',
    maxBuffer: 64 * 1024 * 1024,
    shell: command.shell,
    timeout: gate.timeoutMs || (gate.heavy ? HEAVY_TIMEOUT_MS : FAST_TIMEOUT_MS),
  });
  const output = `${result.stdout || ''}${result.stderr ? `\n${result.stderr}` : ''}`;
  if (result.error) {
    return {findings: [finding(`gate.${gate.id}`, `could not run: ${result.error.message}`)], output};
  }
  if (result.status === 0) return {findings: [], output};
  const parse = PARSERS[gate.id];
  let findings = parse ? parse(result.stderr || result.stdout) : [];
  if (findings.length === 0) findings = genericFindings(gate.id, result.stderr || result.stdout);
  if (findings.length === 0) findings = [finding(`gate.${gate.id}`, `exited with code ${result.status}`)];
  return {findings, output};
}

function runGate(gate, ctx) {
  const started = Date.now();
  const reason = skipReason(gate, ctx);
  if (reason) {
    return {durationMs: 0, findings: [], id: gate.id, reason, status: 'skipped'};
  }
  let outcome;
  try {
    outcome = gate.inline
      ? {findings: gate.inline(ctx), output: ''}
      : runProcess(gate, ctx);
  } catch (error) {
    outcome = {findings: [finding(`gate.${gate.id}`, `gate crashed: ${error.message}`)], output: ''};
  }
  const failing = outcome.findings.some((item) => item.severity === 'fail');
  const result = {
    durationMs: Date.now() - started,
    findings: outcome.findings.slice(0, MAX_FINDINGS),
    id: gate.id,
    status: failing ? 'fail' : 'pass',
  };
  if (outcome.findings.length > MAX_FINDINGS) result.truncatedFindings = outcome.findings.length - MAX_FINDINGS;
  if (failing && outcome.output) result.outputTail = outcome.output.slice(-1500);
  return result;
}

function makeContext(overrides = {}) {
  return {
    findingMap: {},
    root: SCRIPTS_ROOT,
    spawn: spawnSync,
    which,
    ...overrides,
  };
}

function runGates(gates, ctx, onResult = () => {}) {
  return gates.map((gate) => {
    const result = runGate(gate, ctx);
    onResult(result);
    return result;
  });
}

function selectGates(gates, {full = false, only = null} = {}) {
  if (only) {
    const known = new Set(gates.map((gate) => gate.id));
    const unknown = only.filter((id) => !known.has(id));
    if (unknown.length > 0) throw new Error(`unknown gate id(s): ${unknown.join(', ')}`);
    return gates.filter((gate) => only.includes(gate.id));
  }
  return gates.filter((gate) => full || !gate.heavy);
}

module.exports = {
  PARSERS,
  SCRIPTS_ROOT,
  buildGates,
  makeContext,
  runGate,
  runGates,
  selectGates,
};
