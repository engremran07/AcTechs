'use strict';
const fs = require('fs');
const path = require('path');
const {JSON_TARGETS, RENDERERS, computeDrift, normalizeBlock, scanBlocks, scanDocs, summaryOf} = require('./drift');
const {detectEol} = require('./util');

function lineDelta(before, after) {
  const beforeLines = normalizeBlock(before).split('\n').filter(Boolean);
  const afterLines = normalizeBlock(after).split('\n').filter(Boolean);
  const counts = new Map();
  for (const line of beforeLines) counts.set(line, (counts.get(line) || 0) + 1);
  let added = 0;
  for (const line of afterLines) {
    if (counts.get(line) > 0) counts.set(line, counts.get(line) - 1);
    else added += 1;
  }
  const removed = [...counts.values()].reduce((sum, count) => sum + count, 0);
  return {added, removed};
}

function healMarkerBlocks(text, facts) {
  const eol = detectEol(text);
  const {blocks} = scanBlocks(text);
  const changes = [];
  let result = text;
  for (const block of [...blocks].reverse()) {
    const render = RENDERERS[block.name];
    const expected = render ? render(facts) : null;
    if (expected === null || normalizeBlock(block.content) === normalizeBlock(expected)) continue;
    const inner = `${eol}${expected.replace(/\n/g, eol)}${eol}`;
    result = result.slice(0, block.innerStart) + inner + result.slice(block.innerEnd);
    changes.push({kind: 'block', name: block.name, ...lineDelta(block.content, expected)});
  }
  return {changes: changes.reverse(), text: result};
}

function healJsonSummary(text, kind, facts, today) {
  const summary = summaryOf(kind, facts);
  if (!summary) return {changes: [], text};
  const eol = detectEol(text);
  const encoded = JSON.stringify(summary);
  const existing = /^([ \t]*)"summary":[ \t]*(\{[^\r\n]*\})(,?)[ \t]*\r?$/m.exec(text);
  let next;
  if (existing) {
    if (JSON.stringify(JSON.parse(existing[2])) === encoded) return {changes: [], text};
    const carriage = existing[0].endsWith('\r') ? '\r' : '';
    next = text.replace(existing[0], () => `${existing[1]}"summary": ${encoded}${existing[3]}${carriage}`);
  } else {
    const anchor = kind === 'queue'
      ? /^([ \t]*)"updatedAt":[ \t]*"[^"\r\n]*",[ \t]*\r?$/m
      : /^([ \t]*)"schemaVersion":[ \t]*\d+,[ \t]*\r?$/m;
    const found = anchor.exec(text);
    if (!found) throw new Error(`no insertion anchor for the ${kind} summary`);
    const stripped = found[0].replace(/\r$/, '');
    const carriage = found[0].endsWith('\r') ? '\r' : '';
    next = text.replace(found[0], () => `${stripped}${eol}${found[1]}"summary": ${encoded},${carriage}`);
  }
  if (kind === 'queue') {
    next = next.replace(/^([ \t]*"updatedAt":[ \t]*)"[^"\r\n]*"/m, (_, prefix) => `${prefix}"${today}"`);
  }
  JSON.parse(next);
  return {
    changes: [{kind: 'json-summary', name: 'summary', added: 1, removed: existing ? 1 : 0}],
    text: next,
  };
}

function localDate(now) {
  const pad = (value) => String(value).padStart(2, '0');
  return `${now.getFullYear()}-${pad(now.getMonth() + 1)}-${pad(now.getDate())}`;
}

// Rewrites only machine-readable marker blocks and derived JSON summaries.
// Prose, code, and every other byte of each file are preserved.
function heal(root, {dryRun = false, files = null, now = new Date()} = {}) {
  const {facts} = computeDrift(root);
  const allowed = files ? new Set(files.map((file) => file.replace(/\\/g, '/'))) : null;
  const today = localDate(now);
  const changes = [];

  const apply = (relative, transform) => {
    if (allowed && !allowed.has(relative)) return;
    const file = path.join(root, relative);
    if (!fs.existsSync(file)) return;
    const original = fs.readFileSync(file, 'utf8');
    const result = transform(original);
    if (result.text === original) return;
    if (!dryRun) fs.writeFileSync(file, result.text);
    for (const change of result.changes) changes.push({file: relative, ...change});
  };

  for (const relative of scanDocs(root)) {
    if (allowed && !allowed.has(relative)) continue;
    const text = fs.readFileSync(path.join(root, relative), 'utf8');
    if (!text.includes('harness:facts:')) continue;
    apply(relative, (original) => healMarkerBlocks(original, facts));
  }
  for (const [kind, relative] of Object.entries(JSON_TARGETS)) {
    apply(relative, (original) => healJsonSummary(original, kind, facts, today));
  }
  return changes;
}

function formatChanges(changes) {
  if (changes.length === 0) return ['heal: nothing to change (already in sync)'];
  return changes.map(
    (change) => `heal: ${change.file} [${change.kind} ${change.name}] +${change.added} -${change.removed} lines`,
  );
}

module.exports = {formatChanges, heal, healJsonSummary, healMarkerBlocks, localDate};
