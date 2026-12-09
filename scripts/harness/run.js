#!/usr/bin/env node
'use strict';
// AC Techs governance harness: gate runner, drift detector, and healer.
// Usage: node scripts/harness/run.js [--heal] [--full] [--only a,b] [--json out.json]
//        [--root dir] [--heal-files a.md,b.md] [--no-report]
// See docs/governance/HARNESS.md.
const path = require('path');
const {extractFacts} = require('./lib/facts');
const {formatChanges, heal} = require('./lib/heal');
const {SCRIPTS_ROOT, buildGates, makeContext, runGates, selectGates} = require('./lib/gates');
const {linkFindings, loadFindingMap, registryIds} = require('./lib/registry');
const {REPORT_PATH, buildReport, writeReport} = require('./lib/report');

const FLAGS_WITH_VALUE = new Set(['--only', '--json', '--root', '--heal-files']);
const BOOLEAN_FLAGS = new Set(['--heal', '--full', '--no-report', '--help']);

function parseArgs(argv) {
  const options = {full: false, heal: false, healFiles: null, json: null, only: null, report: true, root: null};
  for (let index = 0; index < argv.length; index += 1) {
    const arg = argv[index];
    const [flag, inlineValue] = arg.split(/=(.*)/s);
    if (FLAGS_WITH_VALUE.has(flag)) {
      const value = inlineValue !== undefined ? inlineValue : argv[(index += 1)];
      if (!value) throw new Error(`${flag} needs a value`);
      if (flag === '--only') options.only = value.split(',').filter(Boolean);
      if (flag === '--json') options.json = value;
      if (flag === '--root') options.root = value;
      if (flag === '--heal-files') options.healFiles = value.split(',').filter(Boolean);
    } else if (BOOLEAN_FLAGS.has(flag)) {
      if (flag === '--heal') options.heal = true;
      if (flag === '--full') options.full = true;
      if (flag === '--no-report') options.report = false;
      if (flag === '--help') options.help = true;
    } else {
      throw new Error(`unknown argument ${arg}`);
    }
  }
  return options;
}

const USAGE = [
  'node scripts/harness/run.js [--heal] [--full] [--only a,b] [--json out.json]',
  '  --heal              rewrite harness marker blocks and derived JSON summaries, then re-check',
  '  --heal-files a,b    limit --heal to these repo-relative files',
  '  --full              also run heavy gates (rules lint, flutter analyze/test, coverage, emulator)',
  '  --only a,b          run only these gate ids (heavy ids allowed)',
  '  --json out.json     also write the report to this path',
  '  --root dir          repository root to inspect (default: this repository)',
  '  --no-report         do not write docs/governance/harness_report.json',
].join('\n');

function main(argv, io = {}) {
  const log = io.log || ((message) => console.log(message));
  const logError = io.error || ((message) => console.error(message));
  let options;
  try {
    options = parseArgs(argv);
  } catch (error) {
    logError(`harness: ${error.message}\n${USAGE}`);
    return {exitCode: 2, report: null};
  }
  if (options.help) {
    log(USAGE);
    return {exitCode: 0, report: null};
  }

  const root = path.resolve(options.root || SCRIPTS_ROOT);
  const findingMap = loadFindingMap();
  const ctx = makeContext({findingMap, root, ...(io.context || {})});
  let gates;
  try {
    gates = selectGates(io.gates || buildGates(), {full: options.full, only: options.only});
  } catch (error) {
    logError(`harness: ${error.message}`);
    return {exitCode: 2, report: null};
  }

  const healResult = {applied: options.heal, changes: []};
  if (options.heal) {
    healResult.changes = heal(root, {files: options.healFiles, now: io.now});
    for (const line of formatChanges(healResult.changes)) log(line);
  }

  const results = runGates(gates, ctx, (result) => {
    log(`${result.status.toUpperCase().padEnd(7)}${result.id} (${result.durationMs} ms)${result.reason ? ` - skipped: ${result.reason}` : ''}`);
    for (const item of result.findings.slice(0, 10)) {
      log(`  ${item.severity === 'fail' ? '-' : '~'} [${item.id}] ${item.message}`);
    }
    if (result.findings.length > 10) log(`  ... ${result.findings.length - 10} more finding(s) in the report`);
  });

  const suggestions = linkFindings(results, findingMap, registryIds(root));
  const scope = options.only ? `only:${options.only.join(',')}` : options.full ? 'full' : 'fast';
  const report = buildReport({
    facts: extractFacts(root),
    gates: results,
    heal: healResult,
    now: io.now,
    scope,
    suggestions,
  });

  const linked = new Map();
  for (const gate of results) {
    for (const item of gate.findings) {
      if (item.severity === 'fail' && item.registry && item.registry !== 'NEW') linked.set(item.id, item.registry);
    }
  }
  for (const [id, target] of linked) log(`registry: ${id} -> ${target}`);
  if (suggestions.length > 0) {
    log('NEW findings have no registry mapping. Suggested REGRESSION_REGISTRY.md rows (not applied):');
    for (const suggestion of suggestions) log(suggestion.text);
  }

  if (options.report) writeReport(path.join(root, REPORT_PATH), report);
  if (options.json) writeReport(path.resolve(options.json), report);
  const {pass, fail, skipped} = report.summary;
  log(`harness: ${report.status.toUpperCase()} - ${pass} passed, ${fail} failed, ${skipped} skipped (${scope})`);
  if (fail > 0 && !options.heal && results.some((gate) => gate.findings.some((item) => item.healable && item.severity === 'fail'))) {
    log('Some drift is healable: rerun with --heal.');
  }
  return {exitCode: fail > 0 ? 1 : 0, report};
}

if (require.main === module) {
  process.exitCode = main(process.argv.slice(2)).exitCode;
}

module.exports = {main, parseArgs};
