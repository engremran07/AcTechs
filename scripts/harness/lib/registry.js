'use strict';
const fs = require('fs');
const path = require('path');
const {readText} = require('./util');

const DEFAULT_MAP_FILE = path.join(__dirname, '..', 'finding_map.json');

function loadFindingMap(file = DEFAULT_MAP_FILE) {
  const parsed = JSON.parse(fs.readFileSync(file, 'utf8'));
  if (parsed.schemaVersion !== 1 || typeof parsed.map !== 'object') {
    throw new Error(`${file}: unsupported finding map schema`);
  }
  return parsed.map;
}

function registryIds(root) {
  const text = readText(root, 'REGRESSION_REGISTRY.md') || '';
  return new Set([...text.matchAll(/^\| (REG-\d{3}|SOLO-G\d{2}) \|/gm)].map((match) => match[1]));
}

// Exact id first, then the longest "prefix.*" wildcard.
function lookup(map, id) {
  if (Object.prototype.hasOwnProperty.call(map, id)) return map[id];
  const wildcard = Object.keys(map)
    .filter((key) => key.endsWith('.*') && id.startsWith(key.slice(0, -1)))
    .sort((a, b) => b.length - a.length)[0];
  return wildcard ? map[wildcard] : null;
}

function nextRegNumber(ids) {
  const numbers = [...ids].filter((id) => id.startsWith('REG-')).map((id) => Number(id.slice(4)));
  return Math.max(0, ...numbers) + 1;
}

function areaOf(id) {
  const parts = id.split('.');
  return parts.length > 1 ? `${parts[0]} ${parts[1]}` : id;
}

// Attaches `registry` (REG-/SOLO-G id or "NEW") to every failing finding and
// returns suggested registry rows for the unmapped finding classes.
function linkFindings(gates, map, ids) {
  const suggestions = new Map();
  let next = nextRegNumber(ids);
  for (const gate of gates) {
    for (const finding of gate.findings) {
      if (finding.severity !== 'fail') continue;
      const target = lookup(map, finding.id);
      if (target) {
        finding.registry = target;
        continue;
      }
      finding.registry = 'NEW';
      if (!suggestions.has(finding.id)) {
        const regId = `REG-${String(next).padStart(3, '0')}`;
        next += 1;
        suggestions.set(finding.id, {
          findingId: finding.id,
          text: `| ${regId} | Harness: ${areaOf(finding.id)} | ${finding.message} | TBD: record the root cause when fixed | Harness finding \`${finding.id}\` (\`node scripts/harness/run.js\`) |`,
        });
      }
    }
  }
  return [...suggestions.values()];
}

function validateFindingMap(root, map) {
  const ids = registryIds(root);
  if (ids.size === 0) return [];
  return Object.entries(map)
    .filter(([, target]) => !ids.has(target))
    .map(([key, target]) => ({
      actual: target,
      expected: 'an ID present in REGRESSION_REGISTRY.md',
      file: 'scripts/harness/finding_map.json',
      healable: false,
      id: 'drift.registry.map-target',
      message: `finding map entry ${key} points to unknown registry ID ${target}`,
      severity: 'fail',
    }));
}

module.exports = {
  DEFAULT_MAP_FILE,
  linkFindings,
  loadFindingMap,
  lookup,
  registryIds,
  validateFindingMap,
};
