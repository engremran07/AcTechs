'use strict';
const fs = require('fs');
const path = require('path');
const {sortObject} = require('./util');

const VOLATILE_KEYS = ['generatedAt', 'durationMs'];
const REPORT_PATH = 'docs/governance/harness_report.json';

function buildReport({scope, gates, facts, heal, suggestions, now = new Date()}) {
  const count = (status) => gates.filter((gate) => gate.status === status).length;
  const failing = gates.flatMap((gate) => gate.findings).filter((item) => item.severity === 'fail');
  return {
    facts,
    gates,
    generatedAt: now.toISOString(),
    heal,
    registry: {
      linked: failing.filter((item) => item.registry && item.registry !== 'NEW').length,
      newFindings: suggestions,
    },
    schemaVersion: 1,
    scope,
    status: gates.some((gate) => gate.status === 'fail') ? 'fail' : 'pass',
    summary: {
      failingFindings: failing.length,
      fail: count('fail'),
      pass: count('pass'),
      skipped: count('skipped'),
    },
    volatileKeys: VOLATILE_KEYS,
  };
}

// Report with run-dependent fields removed, for equality comparisons.
function stableView(report) {
  const strip = (value) => {
    if (Array.isArray(value)) return value.map(strip);
    if (value && typeof value === 'object') {
      return Object.fromEntries(
        Object.entries(value).filter(([key]) => !VOLATILE_KEYS.includes(key)).map(([key, item]) => [key, strip(item)]),
      );
    }
    return value;
  };
  return sortObject(strip(report));
}

function serialize(report) {
  return `${JSON.stringify(sortObject(report), null, 2)}\n`;
}

function writeReport(file, report) {
  fs.mkdirSync(path.dirname(file), {recursive: true});
  fs.writeFileSync(file, serialize(report));
}

// Minimal JSON-schema subset: type, enum, required, properties, items.
function validateSchema(value, schema, at = '$') {
  const errors = [];
  const types = [].concat(schema.type || []);
  const actual = value === null ? 'null' : Array.isArray(value) ? 'array' : typeof value;
  if (types.length > 0 && !types.includes(actual) && !(actual === 'number' && types.includes('integer') && Number.isInteger(value))) {
    return [`${at}: expected ${types.join('|')}, got ${actual}`];
  }
  if (schema.enum && !schema.enum.includes(value)) errors.push(`${at}: ${JSON.stringify(value)} not in enum`);
  if (actual === 'object') {
    for (const key of schema.required || []) {
      if (!(key in value)) errors.push(`${at}: missing required "${key}"`);
    }
    for (const [key, sub] of Object.entries(schema.properties || {})) {
      if (key in value) errors.push(...validateSchema(value[key], sub, `${at}.${key}`));
    }
  }
  if (actual === 'array' && schema.items) {
    value.forEach((item, index) => errors.push(...validateSchema(item, schema.items, `${at}[${index}]`)));
  }
  return errors;
}

module.exports = {REPORT_PATH, VOLATILE_KEYS, buildReport, serialize, stableView, validateSchema, writeReport};
