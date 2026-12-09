'use strict';
const path = require('path');
const {listDirs, listFiles, readJson, readText, toPosix, walk} = require('./util');

const ROUTER_FILE = 'lib/routing/app_router.dart';
const CONSTANTS_FILE = 'lib/core/constants/app_constants.dart';

// Replaces comments with spaces (same length) so offsets stay valid.
function blankDartComments(source) {
  return source
    .replace(/\/\*[\s\S]*?\*\//g, (match) => match.replace(/[^\n]/g, ' '))
    .replace(/\/\/[^\n]*/g, (match) => ' '.repeat(match.length));
}

// Returns the index of the ")" matching the "(" at openIndex, skipping strings.
function matchParen(source, openIndex) {
  let depth = 0;
  for (let index = openIndex; index < source.length; index += 1) {
    const char = source[index];
    if (char === "'" || char === '"') {
      for (index += 1; index < source.length && source[index] !== char; index += 1) {
        if (source[index] === '\\') index += 1;
      }
    } else if (char === '(') {
      depth += 1;
    } else if (char === ')') {
      depth -= 1;
      if (depth === 0) return index;
    }
  }
  return source.length;
}

function joinRoute(parent, segment) {
  if (segment.startsWith('/')) return segment;
  const base = parent === '/' ? '' : parent;
  return `${base}/${segment}`.replace(/\/+$/, '') || '/';
}

function extractRoutes(root) {
  const raw = readText(root, ROUTER_FILE);
  if (raw === null) return null;
  const source = blankDartComments(raw);
  const stack = [];
  const routes = new Set();
  for (const match of source.matchAll(/\bGoRoute\s*\(/g)) {
    const open = match.index + match[0].length - 1;
    const end = matchParen(source, open);
    while (stack.length > 0 && stack[stack.length - 1].end < match.index) stack.pop();
    const pathMatch = /\bpath:\s*'([^']*)'/.exec(source.slice(open, end));
    const parent = stack.length > 0 ? stack[stack.length - 1].full : '';
    const full = pathMatch ? joinRoute(parent, pathMatch[1]) : parent;
    if (pathMatch) routes.add(full);
    stack.push({end, full});
  }
  return [...routes].sort();
}

function extractContractRoutes(root) {
  const text = readText(root, 'docs/governance/SOLO_CONTRACT.md');
  if (text === null) return null;
  const section = /^## 4\.[^\n]*\n([\s\S]*?)(?=^## |(?![\s\S]))/m.exec(text);
  if (!section) return null;
  const routes = new Set();
  for (const token of section[1].matchAll(/`(\/[^`\s]*)`/g)) routes.add(token[1]);
  return [...routes].sort();
}

function extractCollections(root) {
  const source = readText(root, CONSTANTS_FILE);
  if (source === null) return null;
  const result = {};
  for (const match of blankDartComments(source).matchAll(
    /static\s+const\s+String\s+(\w+(?:Collection|DocId))\s*=\s*'([^']*)'/g,
  )) {
    result[match[1]] = match[2];
  }
  return Object.fromEntries(Object.entries(result).sort(([a], [b]) => a.localeCompare(b)));
}

function extractContractCollections(root) {
  const text = readText(root, 'docs/governance/SOLO_CONTRACT.md');
  if (text === null) return null;
  const section = /^## 1\.[^\n]*\n([\s\S]*?)(?=^## |(?![\s\S]))/m.exec(text);
  if (!section) return null;
  const result = {};
  for (const match of section[1].matchAll(/\b(\w+(?:Collection|DocId))='([^']*)'/g)) {
    result[match[1]] = match[2];
  }
  return result;
}

function extractVersion(root) {
  const pubspec = readText(root, 'pubspec.yaml');
  const flutter = readText(root, '.flutter-version');
  const full = pubspec && /^version:\s*([^\s#]+)/m.exec(pubspec);
  const riverpod = pubspec && /^\s*flutter_riverpod:\s*\^?(\d+)/m.exec(pubspec);
  const [name, build] = full ? full[1].split('+') : [null, null];
  return {
    build: build || null,
    flutter: flutter ? flutter.trim() : null,
    full: full ? full[1] : null,
    name: name || null,
    riverpodMajor: riverpod ? riverpod[1] : null,
  };
}

function extractArb(root) {
  const result = {};
  for (const locale of ['en', 'ur', 'ar']) {
    const parsed = readJson(root, `lib/l10n/app_${locale}.arb`);
    result[locale] = parsed.value
      ? Object.keys(parsed.value).filter((key) => !key.startsWith('@')).length
      : null;
  }
  return result;
}

function countBy(items, key) {
  const counts = {};
  for (const item of items) counts[item[key]] = (counts[item[key]] || 0) + 1;
  return Object.fromEntries(Object.entries(counts).sort(([a], [b]) => a.localeCompare(b)));
}

function extractMatrix(root) {
  const parsed = readJson(root, 'docs/governance/FEATURE_TEST_MATRIX.json');
  if (!parsed.value || !Array.isArray(parsed.value.features)) return null;
  const matrix = parsed.value;
  return {
    byStatus: countBy(matrix.features, 'status'),
    retired: Array.isArray(matrix.retiredFeatures) ? matrix.retiredFeatures.length : 0,
    stories: Array.isArray(matrix.selectedUserStories) ? matrix.selectedUserStories.length : 0,
    total: matrix.features.length,
  };
}

function extractQueue(root) {
  const parsed = readJson(root, 'docs/governance/WORK_QUEUE.json');
  if (!parsed.value || !Array.isArray(parsed.value.tasks)) return null;
  return {
    byPriority: countBy(parsed.value.tasks, 'priority'),
    byStatus: countBy(parsed.value.tasks, 'status'),
    total: parsed.value.tasks.length,
  };
}

function extractTests(root) {
  const dartTests = walk(path.join(root, 'test'), (file) => file.endsWith('_test.dart'));
  const nodeTests = walk(path.join(root, 'scripts', 'tests'), (file) => file.endsWith('.test.js'));
  const harnessTests = nodeTests.filter((file) => /harness_[^/\\]*\.test\.js$/.test(file));
  return {
    dart: dartTests.length,
    harnessNode: harnessTests.length,
    node: nodeTests.length,
  };
}

function extractInventory(root) {
  const skillDirs = (dir) => listDirs(root, dir).filter(
    (name) => readText(root, `${dir}/${name}/SKILL.md`) !== null,
  );
  const registry = readText(root, 'REGRESSION_REGISTRY.md') || '';
  const decisions = readText(root, 'docs/governance/DECISION_REGISTER.md') || '';
  return {
    claudeAgents: listFiles(root, '.claude/agents', /\.md$/).length,
    claudeCommands: listFiles(root, '.claude/commands', /\.md$/).length,
    claudeRules: listFiles(root, '.claude/rules', /\.md$/).length,
    claudeSkills: skillDirs('.claude/skills').length,
    decisions: [...decisions.matchAll(/^### (D-\d{3}) — /gm)].length,
    githubAgents: listFiles(root, '.github/agents', /\.agent\.md$/).length,
    githubInstructions: listFiles(root, '.github/instructions', /\.instructions\.md$/).length,
    githubPrompts: listFiles(root, '.github/prompts', /\.prompt\.md$/).length,
    githubSkills: skillDirs('.github/skills').length,
    regressions: [...registry.matchAll(/^\| (REG-\d{3}) \|/gm)].length,
    soloGuards: [...registry.matchAll(/^\| (SOLO-G\d{2}) \|/gm)].length,
    workflows: listFiles(root, '.github/workflows', /\.ya?ml$/).length,
  };
}

function extractFacts(root) {
  return {
    arb: extractArb(root),
    collections: extractCollections(root),
    contractCollections: extractContractCollections(root),
    contractRoutes: extractContractRoutes(root),
    inventory: extractInventory(root),
    matrix: extractMatrix(root),
    queue: extractQueue(root),
    routes: extractRoutes(root),
    tests: extractTests(root),
    version: extractVersion(root),
  };
}

module.exports = {
  CONSTANTS_FILE,
  ROUTER_FILE,
  blankDartComments,
  extractFacts,
  extractRoutes,
  toPosix,
};
