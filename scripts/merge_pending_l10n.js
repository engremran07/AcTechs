#!/usr/bin/env node
// Merges lib/l10n/pending/*.json into lib/l10n/app_{en,ur,ar}.arb.
//
// Pending file shape (SOLO_CONTRACT working rule 0.6):
//   { "en": {key: text}, "ur": {...}, "ar": {...},
//     "meta": { key: { "description": "...", "placeholders": { name: "int" | {type} } } } }
//
// Usage: node scripts/merge_pending_l10n.js [--dry-run]
//          [--l10n-dir <dir>] [--pending-dir <dir>]
// Exits non-zero when any pending file is invalid; nothing is written then.
// A key that already exists with different text is overwritten (pending wins)
// and the change is reported. Re-running with no new pending content is a no-op.
const fs = require('fs');
const path = require('path');

const LOCALES = ['en', 'ur', 'ar'];
const KEY_PATTERN = /^[a-z][a-zA-Z0-9]*$/;
const NON_WESTERN_DIGITS = /[\u0660-\u0669\u06F0-\u06F9]/;
const INT_PLACEHOLDERS = new Set([
  'count', 'total', 'active', 'current', 'split', 'window', 'freestanding',
  'old', 'jobs', 'conflicts', 'seconds', 'minutes', 'hours', 'days', 'months',
  'years', 'build', 'share', 'units', 'number', 'index', 'n',
]);
const PLACEHOLDER_TYPES = new Set(['String', 'int', 'num', 'double', 'DateTime', 'Object']);

// Returns Map<name, 'simple' | 'plural' | 'select'>; throws on malformed ICU.
function extractPlaceholders(text) {
  const found = new Map();
  scan(text, found);
  return found;
}

function scan(text, found) {
  let i = 0;
  while (i < text.length) {
    const ch = text[i];
    if (ch === '}') throw new Error('unbalanced "}"');
    if (ch !== '{') {
      i += 1;
      continue;
    }
    let depth = 1;
    let j = i + 1;
    while (j < text.length && depth > 0) {
      if (text[j] === '{') depth += 1;
      else if (text[j] === '}') depth -= 1;
      j += 1;
    }
    if (depth !== 0) throw new Error('unbalanced "{"');
    handleArgument(text.slice(i + 1, j - 1), found);
    i = j;
  }
}

function handleArgument(inner, found) {
  const simple = inner.match(/^\s*(\w+)\s*$/);
  if (simple) {
    if (!found.has(simple[1])) found.set(simple[1], 'simple');
    return;
  }
  const complex = inner.match(/^\s*(\w+)\s*,\s*(plural|select|selectordinal)\s*,([\s\S]*)$/);
  if (!complex) throw new Error(`malformed placeholder "{${inner.trim().slice(0, 30)}}"`);
  found.set(complex[1], complex[2] === 'select' ? 'select' : 'plural');
  const options = complex[3];
  let i = 0;
  while (i < options.length) {
    if (options[i] !== '{') {
      i += 1;
      continue;
    }
    let depth = 1;
    let j = i + 1;
    while (j < options.length && depth > 0) {
      if (options[j] === '{') depth += 1;
      else if (options[j] === '}') depth -= 1;
      j += 1;
    }
    scan(options.slice(i + 1, j - 1), found);
    i = j;
  }
}

function placeholderSignature(text) {
  return [...extractPlaceholders(text).keys()].sort().join(',');
}

function readJson(file) {
  return JSON.parse(fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, ''));
}

// Validates one parsed pending file and returns normalized {texts, meta}.
function validatePendingFile(name, data, errors) {
  const texts = {};
  if (data === null || typeof data !== 'object' || Array.isArray(data)) {
    errors.push(`${name}: top level must be an object`);
    return null;
  }
  for (const top of Object.keys(data)) {
    if (!LOCALES.includes(top) && top !== 'meta') {
      errors.push(`${name}: unknown top-level property "${top}" (expected en, ur, ar, meta)`);
    }
  }
  for (const locale of LOCALES) {
    const block = data[locale];
    if (block === null || typeof block !== 'object' || Array.isArray(block)) {
      errors.push(`${name}: missing or invalid "${locale}" object`);
      return null;
    }
    texts[locale] = block;
  }
  const keys = new Set(LOCALES.flatMap((locale) => Object.keys(texts[locale])));
  for (const key of [...keys].sort()) {
    if (!KEY_PATTERN.test(key)) {
      errors.push(`${name}: key "${key}" is not camelCase (^[a-z][a-zA-Z0-9]*$)`);
      continue;
    }
    const missing = LOCALES.filter((locale) => !(key in texts[locale]));
    if (missing.length > 0) {
      errors.push(`${name}: key "${key}" is missing in ${missing.join(', ')}`);
      continue;
    }
    const signatures = {};
    for (const locale of LOCALES) {
      const value = texts[locale][key];
      if (typeof value !== 'string' || value.trim() === '') {
        errors.push(`${name}: ${locale}.${key} must be a non-empty string`);
        continue;
      }
      if (NON_WESTERN_DIGITS.test(value)) {
        errors.push(`${name}: ${locale}.${key} contains non-Western digits (use 0-9)`);
      }
      try {
        signatures[locale] = placeholderSignature(value);
      } catch (error) {
        errors.push(`${name}: ${locale}.${key} has invalid ICU syntax (${error.message})`);
      }
    }
    const distinct = new Set(Object.values(signatures));
    if (distinct.size > 1) {
      const detail = LOCALES.filter((l) => l in signatures)
        .map((l) => `${l}={${signatures[l]}}`).join(' ');
      errors.push(`${name}: key "${key}" placeholders differ across languages: ${detail}`);
    }
  }
  const meta = data.meta === undefined ? {} : data.meta;
  if (meta === null || typeof meta !== 'object' || Array.isArray(meta)) {
    errors.push(`${name}: "meta" must be an object`);
    return { texts, meta: {} };
  }
  for (const [key, entry] of Object.entries(meta)) {
    if (!keys.has(key)) errors.push(`${name}: meta for unknown key "${key}"`);
    if (entry === null || typeof entry !== 'object' || Array.isArray(entry)) {
      errors.push(`${name}: meta.${key} must be an object`);
      continue;
    }
    if ('description' in entry && typeof entry.description !== 'string') {
      errors.push(`${name}: meta.${key}.description must be a string`);
    }
    for (const [ph, spec] of Object.entries(entry.placeholders || {})) {
      const type = typeof spec === 'string' ? spec : spec && spec.type;
      if (!PLACEHOLDER_TYPES.has(type)) {
        errors.push(`${name}: meta.${key}.placeholders.${ph} has unsupported type "${type}"`);
      }
    }
  }
  return { texts, meta };
}

function loadPending(pendingDir) {
  const errors = [];
  const merged = {}; // key -> {texts: {en,ur,ar}, meta, file}
  if (!fs.existsSync(pendingDir)) return { merged, files: [], errors };
  const files = fs.readdirSync(pendingDir).filter((f) => f.endsWith('.json')).sort();
  for (const file of files) {
    let data;
    try {
      data = readJson(path.join(pendingDir, file));
    } catch (error) {
      errors.push(`${file}: invalid JSON (${error.message})`);
      continue;
    }
    const before = errors.length;
    const parsed = validatePendingFile(file, data, errors);
    if (!parsed || errors.length > before) continue;
    for (const key of Object.keys(parsed.texts.en)) {
      const texts = Object.fromEntries(LOCALES.map((l) => [l, parsed.texts[l][key]]));
      const existing = merged[key];
      if (!existing) {
        merged[key] = { texts, meta: parsed.meta[key] || {}, file };
        continue;
      }
      const differing = LOCALES.filter((l) => existing.texts[l] !== texts[l]);
      if (differing.length > 0) {
        errors.push(
          `key "${key}" is defined with different ${differing.join('/')} text in ` +
            `${existing.file} and ${file}`,
        );
      }
    }
  }
  return { merged, files, errors };
}

function placeholderSpec(name, kind, metaEntry) {
  const override = metaEntry.placeholders && metaEntry.placeholders[name];
  if (override) return { type: typeof override === 'string' ? override : override.type };
  if (kind === 'plural') return { type: 'int' };
  if (kind === 'select') return { type: 'String' };
  return { type: INT_PLACEHOLDERS.has(name) ? 'int' : 'String' };
}

// Builds the @key metadata, keeping fields (and placeholder types) of any existing entry.
function buildMetadata(text, metaEntry, existing) {
  const detected = extractPlaceholders(text);
  const result = {};
  const description = metaEntry.description !== undefined
    ? metaEntry.description
    : existing && existing.description;
  if (description) result.description = description;
  if (detected.size > 0) {
    const old = (existing && existing.placeholders) || {};
    result.placeholders = {};
    for (const [name, kind] of detected) {
      const explicit = metaEntry.placeholders && metaEntry.placeholders[name];
      result.placeholders[name] = old[name] && !explicit
        ? old[name]
        : placeholderSpec(name, kind, metaEntry);
    }
  }
  if (existing) {
    for (const [field, value] of Object.entries(existing)) {
      if (field !== 'description' && field !== 'placeholders') result[field] = value;
    }
  }
  return result;
}

function isFlat(value) {
  return value !== null && typeof value === 'object' && !Array.isArray(value) &&
    Object.values(value).every((v) => v === null || typeof v !== 'object');
}

function inline(value) {
  const parts = Object.entries(value).map(([k, v]) => `${JSON.stringify(k)}: ${JSON.stringify(v)}`);
  return `{ ${parts.join(', ')} }`;
}

function formatMetaValue(value, indent) {
  if (!value || typeof value !== 'object' || Array.isArray(value)) return JSON.stringify(value);
  const entries = Object.entries(value);
  if (entries.length === 0) return '{}';
  if (isFlat(value) && entries.length === 1) return inline(value);
  const pad = ' '.repeat(indent + 2);
  const lines = entries.map(([k, v]) => `${pad}${JSON.stringify(k)}: ${formatMetaValue(v, indent + 2)}`);
  return `{\n${lines.join(',\n')}\n${' '.repeat(indent)}}`;
}

function formatMeta(meta) {
  const entries = Object.entries(meta);
  const lines = entries.map(([k, v]) => `    ${JSON.stringify(k)}: ${formatMetaValue(v, 4)}`);
  return `{\n${lines.join(',\n')}\n  }`;
}

// ARB entries are an ordered list of [key, value] pairs.
function serializeArb(entries, eol) {
  const lines = entries.map(([key, value]) => {
    const body = key.startsWith('@') && key !== '@@locale' ? formatMeta(value) : JSON.stringify(value);
    return `  ${JSON.stringify(key)}: ${body}`;
  });
  return `{\n${lines.join(',\n')}\n}\n`.replace(/\n/g, eol);
}

function readArb(file) {
  if (!fs.existsSync(file)) throw new Error(`missing ${file}`);
  const raw = fs.readFileSync(file, 'utf8').replace(/^\uFEFF/, '');
  const data = JSON.parse(raw);
  return { entries: Object.entries(data), eol: raw.includes('\r\n') ? '\r\n' : '\n' };
}

function indexOfKey(entries, key) {
  return entries.findIndex(([k]) => k === key);
}

function setKey(entries, key, text, meta, isTemplate) {
  const at = indexOfKey(entries, key);
  const metaAt = indexOfKey(entries, `@${key}`);
  if (at === -1) {
    entries.push([key, text]);
  } else {
    entries[at][1] = text;
  }
  if (!isTemplate) return;
  const position = at === -1 ? entries.length - 1 : at;
  const existing = metaAt === -1 ? undefined : entries[metaAt][1];
  const built = buildMetadata(text, meta, existing);
  if (metaAt !== -1) {
    if (Object.keys(built).length === 0) entries.splice(metaAt, 1);
    else entries[metaAt][1] = built;
  } else if (Object.keys(built).length > 0) {
    entries.splice(position + 1, 0, [`@${key}`, built]);
  }
}

function mergePending({ l10nDir, pendingDir, dryRun = false }) {
  const { merged, files, errors } = loadPending(pendingDir);
  const report = { files, added: [], changed: [], unchanged: 0, errors, written: false };
  if (errors.length > 0) return report;

  const arbs = {};
  for (const locale of LOCALES) {
    try {
      arbs[locale] = readArb(path.join(l10nDir, `app_${locale}.arb`));
    } catch (error) {
      errors.push(`app_${locale}.arb: ${error.message}`);
    }
  }
  if (errors.length > 0) return report;

  for (const key of Object.keys(merged).sort()) {
    const { texts, meta } = merged[key];
    const isNew = indexOfKey(arbs.en.entries, key) === -1;
    for (const locale of LOCALES) {
      const at = indexOfKey(arbs[locale].entries, key);
      if (at !== -1 && arbs[locale].entries[at][1] !== texts[locale]) {
        report.changed.push({
          key, locale, from: arbs[locale].entries[at][1], to: texts[locale], file: merged[key].file,
        });
      }
      setKey(arbs[locale].entries, key, texts[locale], meta, locale === 'en');
    }
    if (isNew) report.added.push(key);
  }
  report.unchanged = Object.keys(merged).length - report.added.length -
    new Set(report.changed.map((c) => c.key)).size;

  // A semantic no-op must not rewrite (or reformat) the ARBs.
  if (!dryRun && hasContentChange(arbs, l10nDir)) {
    for (const locale of LOCALES) {
      fs.writeFileSync(
        path.join(l10nDir, `app_${locale}.arb`),
        serializeArb(arbs[locale].entries, arbs[locale].eol),
        'utf8',
      );
    }
    report.written = true;
  }
  return report;
}

// True when the merged entries differ semantically from what is on disk.
function hasContentChange(arbs, l10nDir) {
  return LOCALES.some((locale) => {
    const disk = readJson(path.join(l10nDir, `app_${locale}.arb`));
    return JSON.stringify(disk) !== JSON.stringify(Object.fromEntries(arbs[locale].entries));
  });
}

function parseArgs(argv) {
  const repoRoot = path.resolve(__dirname, '..');
  const options = {
    l10nDir: path.join(repoRoot, 'lib', 'l10n'),
    pendingDir: null,
    dryRun: false,
  };
  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (arg === '--dry-run') options.dryRun = true;
    else if (arg === '--l10n-dir') options.l10nDir = path.resolve(argv[++i]);
    else if (arg === '--pending-dir') options.pendingDir = path.resolve(argv[++i]);
    else throw new Error(`unknown argument ${arg}`);
  }
  if (!options.pendingDir) options.pendingDir = path.join(options.l10nDir, 'pending');
  return options;
}

function main() {
  let options;
  try {
    options = parseArgs(process.argv.slice(2));
  } catch (error) {
    console.error(`FAIL: ${error.message}`);
    process.exit(2);
  }
  const report = mergePending(options);
  if (report.errors.length > 0) {
    console.error(`FAIL: ${report.errors.length} pending l10n problem(s); nothing written`);
    for (const error of report.errors) console.error(`  - ${error}`);
    process.exit(1);
  }
  const prefix = options.dryRun ? '[dry-run] ' : '';
  console.log(`${prefix}pending files: ${report.files.length}`);
  console.log(`${prefix}added ${report.added.length} key(s): ${report.added.join(', ') || '-'}`);
  for (const c of report.changed) {
    console.log(`${prefix}CHANGED ${c.locale}.${c.key} (${c.file}): ${JSON.stringify(c.from)} -> ${JSON.stringify(c.to)}`);
  }
  console.log(`${prefix}unchanged ${report.unchanged} key(s)`);
  console.log(report.written ? 'ARB files written' : 'ARB files not modified');
}

if (require.main === module) main();

module.exports = {
  LOCALES, extractPlaceholders, mergePending, readArb, serializeArb, readJson,
};
