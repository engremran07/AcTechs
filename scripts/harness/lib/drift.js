'use strict';
const fs = require('fs');
const path = require('path');
const {extractFacts} = require('./facts');
const {GATE_CATALOG} = require('./catalog');
const {readText, sortObject, toPosix, walk} = require('./util');

const MARKER_TOKEN = /<!--\s*harness:facts:(begin|end)(?:\s+([a-z0-9-]+))?\s*-->/g;

const list = (items) => items.map((item) => `- ${item}`).join('\n');

function inline(value) {
  return `\`${value}\``;
}

// Markdown renderers keyed by marker-block name. Returning null means the fact
// cannot be resolved (for example the router file does not exist yet).
const RENDERERS = {
  'app-version': (facts) => (
    facts.version.full
      ? list([`\`pubspec.yaml\` version: ${inline(facts.version.full)}`])
      : null
  ),
  'arb-counts': (facts) => (
    Object.values(facts.arb).some((count) => count === null)
      ? null
      : list(Object.entries(facts.arb).map(([locale, count]) => `${locale}: ${count} keys`))
  ),
  collections: (facts) => (
    facts.collections
      ? list(Object.entries(facts.collections).map(([name, value]) => `${inline(name)} = ${inline(value)}`))
      : null
  ),
  'customization-inventory': (facts) => {
    const inv = facts.inventory;
    const rows = [
      ['Copilot file instructions', '`.github/instructions/`', inv.githubInstructions],
      ['Copilot prompts', '`.github/prompts/`', inv.githubPrompts],
      ['Copilot custom agents', '`.github/agents/`', inv.githubAgents],
      ['Copilot skills', '`.github/skills/`', inv.githubSkills],
      ['Claude rules', '`.claude/rules/`', inv.claudeRules],
      ['Claude agents', '`.claude/agents/`', inv.claudeAgents],
      ['Claude skills', '`.claude/skills/`', inv.claudeSkills],
      ['Claude commands', '`.claude/commands/`', inv.claudeCommands],
      ['CI/CD workflows', '`.github/workflows/`', inv.workflows],
      ['Accepted decisions', '`DECISION_REGISTER.md`', inv.decisions],
      ['Regression entries (REG)', '`REGRESSION_REGISTRY.md`', inv.regressions],
      ['Solo guards (SOLO-G)', '`REGRESSION_REGISTRY.md`', inv.soloGuards],
    ];
    return ['| Kind | Location | Count |', '| --- | --- | ---: |']
      .concat(rows.map(([kind, location, count]) => `| ${kind} | ${location} | ${count} |`))
      .join('\n');
  },
  gates: () => ['| Gate | Mode | Purpose |', '| --- | --- | --- |']
    .concat(GATE_CATALOG.map((gate) => `| ${inline(gate.id)} | ${gate.heavy ? '`--full`' : 'default'} | ${gate.title} |`))
    .join('\n'),
  'matrix-counts': (facts) => {
    if (!facts.matrix) return null;
    const parts = Object.entries(facts.matrix.byStatus).map(([status, count]) => `${status} ${count}`);
    return list([
      `Features: ${facts.matrix.total} (${parts.join(', ')})`,
      `Retired features: ${facts.matrix.retired}; selected user stories: ${facts.matrix.stories}`,
    ]);
  },
  'queue-counts': (facts) => {
    if (!facts.queue) return null;
    const parts = Object.entries(facts.queue.byStatus).map(([status, count]) => `${status} ${count}`);
    return list([`Tasks: ${facts.queue.total} (${parts.join(', ')})`]);
  },
  routes: (facts) => (
    facts.routes ? list(facts.routes.map(inline)) : null
  ),
  'test-counts': (facts) => list([
    `Dart test files: ${facts.tests.dart}`,
    `Node test files: ${facts.tests.node}`,
  ]),
};

// Blanks fenced code and inline code so documented examples of the marker
// syntax are never parsed as live blocks. Offsets are preserved.
function maskCode(text) {
  const lines = text.split('\n');
  let fence = null;
  const masked = lines.map((line) => {
    const open = /^\s*(```|~~~)/.exec(line);
    if (fence) {
      if (open && open[1] === fence) fence = null;
      return line.replace(/[^\r]/g, ' ');
    }
    if (open) {
      fence = open[1];
      return line.replace(/[^\r]/g, ' ');
    }
    return line.replace(/`[^`\n]*`/g, (span) => ' '.repeat(span.length));
  });
  return masked.join('\n');
}

function scanBlocks(text) {
  const masked = maskCode(text);
  const blocks = [];
  const errors = [];
  let open = null;
  for (const token of masked.matchAll(MARKER_TOKEN)) {
    const [raw, kind, name] = token;
    if (kind === 'begin') {
      if (!name) {
        errors.push({index: token.index, message: 'begin marker has no block name'});
      } else if (open) {
        errors.push({index: token.index, message: `block ${name} begins inside unclosed block ${open.name}`});
      } else {
        open = {innerStart: token.index + raw.length, name, start: token.index};
      }
    } else if (!open) {
      errors.push({index: token.index, message: 'end marker without a matching begin'});
    } else if (name && name !== open.name) {
      errors.push({index: token.index, message: `end marker ${name} closes block ${open.name}`});
      open = null;
    } else {
      blocks.push({
        content: text.slice(open.innerStart, token.index),
        end: token.index + raw.length,
        innerEnd: token.index,
        innerStart: open.innerStart,
        name: open.name,
        start: open.start,
      });
      open = null;
    }
  }
  if (open) errors.push({index: open.start, message: `block ${open.name} is never closed`});
  return {blocks, errors};
}

function normalizeBlock(content) {
  return content.replace(/\r\n/g, '\n').trim();
}

function scanDocs(root) {
  const files = [];
  for (const entry of fs.readdirSync(root, {withFileTypes: true})) {
    if (entry.isFile() && entry.name.endsWith('.md')) files.push(path.join(root, entry.name));
  }
  for (const dir of ['.claude', '.github', 'docs']) {
    files.push(...walk(path.join(root, dir), (file) => file.endsWith('.md')));
  }
  return files.map((file) => toPosix(path.relative(root, file))).sort();
}

function lineOf(text, index) {
  return text.slice(0, index).split('\n').length;
}

function checkMarkerBlocks(root, facts) {
  const findings = [];
  for (const file of scanDocs(root)) {
    const text = fs.readFileSync(path.join(root, file), 'utf8');
    if (!text.includes('harness:facts:')) continue;
    const {blocks, errors} = scanBlocks(text);
    for (const error of errors) {
      findings.push({
        actual: error.message,
        expected: 'balanced <!-- harness:facts:begin name --> ... <!-- harness:facts:end --> pair',
        file,
        healable: false,
        id: 'drift.marker.malformed',
        message: `${file}:${lineOf(text, error.index)} ${error.message}`,
        severity: 'fail',
      });
    }
    for (const block of blocks) {
      const where = `${file}:${lineOf(text, block.start)}`;
      const render = RENDERERS[block.name];
      if (!render) {
        findings.push({
          actual: block.name,
          expected: `one of: ${Object.keys(RENDERERS).join(', ')}`,
          file,
          healable: false,
          id: 'drift.marker.unknown',
          message: `${where} unknown fact block "${block.name}"`,
          name: block.name,
          severity: 'fail',
        });
        continue;
      }
      const expected = render(facts);
      if (expected === null) {
        findings.push({
          actual: 'fact source missing',
          expected: `fact "${block.name}" resolvable from the repository`,
          file,
          healable: false,
          id: 'drift.marker.unresolvable',
          message: `${where} fact block "${block.name}" cannot be resolved (source file missing)`,
          name: block.name,
          severity: 'warn',
        });
      } else if (normalizeBlock(block.content) !== normalizeBlock(expected)) {
        findings.push({
          actual: normalizeBlock(block.content),
          expected: normalizeBlock(expected),
          file,
          healable: true,
          id: 'drift.marker.stale',
          message: `${where} fact block "${block.name}" is stale`,
          name: block.name,
          severity: 'fail',
        });
      }
    }
  }
  return findings;
}

function claim(root, file, pattern, group) {
  const text = readText(root, file);
  if (text === null) return null;
  const matches = [...text.matchAll(pattern)].map((match) => match[group]);
  return matches.length > 0 ? matches : null;
}

function checkClaims(root, facts) {
  const findings = [];
  const prose = (id, file, expected, actual, message) => findings.push({
    actual,
    expected,
    file,
    healable: false,
    id,
    message,
    severity: 'fail',
  });

  const {version} = facts;
  const blueprint = claim(root, 'MASTER_BLUEPRINT.md', /Current app version:\s*(\S+)/g, 1);
  if (blueprint && version.full && blueprint[0] !== version.full) {
    prose('drift.version.blueprint', 'MASTER_BLUEPRINT.md', version.full, blueprint[0],
      `MASTER_BLUEPRINT.md claims version ${blueprint[0]}; pubspec.yaml has ${version.full}`);
  }

  const flutterMinor = version.flutter && /^(\d+\.\d+)/.exec(version.flutter);
  const readmeFlutter = claim(root, 'README.md', /Flutter(?:-|\s+)(\d+\.\d+)/g, 1);
  if (readmeFlutter && flutterMinor && readmeFlutter.some((value) => value !== flutterMinor[1])) {
    const wrong = readmeFlutter.find((value) => value !== flutterMinor[1]);
    prose('drift.version.readme-flutter', 'README.md', flutterMinor[1], wrong,
      `README.md claims Flutter ${wrong}; .flutter-version pins ${version.flutter}`);
  }

  const readmeRiverpod = claim(root, 'README.md', /Riverpod(?:%20|\s+)(\d+)/g, 1);
  if (readmeRiverpod && version.riverpodMajor && readmeRiverpod.some((value) => value !== version.riverpodMajor)) {
    const wrong = readmeRiverpod.find((value) => value !== version.riverpodMajor);
    prose('drift.version.readme-riverpod', 'README.md', version.riverpodMajor, wrong,
      `README.md claims Riverpod ${wrong}; pubspec.yaml depends on flutter_riverpod ${version.riverpodMajor}.x`);
  }
  return findings;
}

function diff(left, right) {
  const rightSet = new Set(right);
  return left.filter((item) => !rightSet.has(item));
}

function checkContracts(facts) {
  const findings = [];
  if (facts.routes && facts.contractRoutes) {
    const missing = diff(facts.contractRoutes, facts.routes);
    const extra = diff(facts.routes, facts.contractRoutes);
    if (missing.length > 0) {
      findings.push({
        actual: 'not declared in lib/routing/app_router.dart',
        expected: missing.join(', '),
        file: 'lib/routing/app_router.dart',
        healable: false,
        id: 'drift.routes.contract-missing',
        message: `${missing.length} route(s) in SOLO_CONTRACT section 4 are missing from the router`,
        severity: 'fail',
      });
    }
    if (extra.length > 0) {
      findings.push({
        actual: extra.join(', '),
        expected: 'only routes listed in SOLO_CONTRACT section 4',
        file: 'lib/routing/app_router.dart',
        healable: false,
        id: 'drift.routes.router-extra',
        message: `${extra.length} router path(s) are not in SOLO_CONTRACT section 4`,
        severity: 'warn',
      });
    }
  }
  if (facts.collections && facts.contractCollections) {
    const problems = Object.entries(facts.contractCollections).filter(
      ([name, value]) => facts.collections[name] !== value,
    );
    if (problems.length > 0) {
      findings.push({
        actual: problems.map(([name]) => `${name}=${facts.collections[name] ?? '<absent>'}`).join(', '),
        expected: problems.map(([name, value]) => `${name}=${value}`).join(', '),
        file: 'lib/core/constants/app_constants.dart',
        healable: false,
        id: 'drift.collections.contract',
        message: `${problems.length} AppConstants name(s) differ from SOLO_CONTRACT section 1`,
        severity: 'fail',
      });
    }
  }
  return findings;
}

function summaryOf(kind, facts) {
  const source = kind === 'queue' ? facts.queue : facts.matrix;
  return source ? sortObject(source) : null;
}

const JSON_TARGETS = {
  matrix: 'docs/governance/FEATURE_TEST_MATRIX.json',
  queue: 'docs/governance/WORK_QUEUE.json',
};

function checkJsonSummaries(root, facts) {
  const findings = [];
  for (const [kind, file] of Object.entries(JSON_TARGETS)) {
    const expected = summaryOf(kind, facts);
    const text = readText(root, file);
    if (!expected || text === null) continue;
    const current = JSON.parse(text).summary;
    const expectedText = JSON.stringify(expected);
    if (current === undefined) {
      findings.push({
        actual: 'no summary field',
        expected: expectedText,
        file,
        healable: true,
        id: `drift.${kind}.summary`,
        message: `${file} has no derived summary (run --heal to add it)`,
        severity: 'warn',
      });
    } else if (JSON.stringify(sortObject(current)) !== expectedText) {
      findings.push({
        actual: JSON.stringify(sortObject(current)),
        expected: expectedText,
        file,
        healable: true,
        id: `drift.${kind}.summary`,
        message: `${file} summary no longer matches its ${kind === 'queue' ? 'tasks' : 'features'}`,
        severity: 'fail',
      });
    }
  }
  return findings;
}

function computeDrift(root) {
  const facts = extractFacts(root);
  const findings = [
    ...checkMarkerBlocks(root, facts),
    ...checkClaims(root, facts),
    ...checkContracts(facts),
    ...checkJsonSummaries(root, facts),
  ];
  return {facts, findings};
}

module.exports = {
  JSON_TARGETS,
  RENDERERS,
  computeDrift,
  normalizeBlock,
  scanBlocks,
  scanDocs,
  summaryOf,
};
