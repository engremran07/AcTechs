#!/usr/bin/env node
// Removes retired (pre-solo) message keys from app_{en,ur,ar}.arb.
//
// A key is removed ONLY when it is listed in scripts/l10n_obsolete_keys.json
// AND not referenced from lib/**/*.dart (generated lib/l10n/app_localizations*.dart
// files are ignored) AND not defined by a pending file in lib/l10n/pending/.
//
// Obsolete list format: { "keys": ["exactKey"], "patterns": ["regex"] }.
// Patterns must match the whole key (they are anchored with ^(?:...)$).
//
// Usage: node scripts/prune_obsolete_l10n.js [--dry-run] [--report]
//          [--l10n-dir <dir>] [--lib-dir <dir>] [--obsolete <file>] [--pending-dir <dir>]
//   --report   print obsolete-but-still-referenced and unused-not-listed keys; no writes.
// Exits non-zero when the obsolete list is invalid.
const fs = require('fs');
const path = require('path');
const { LOCALES, readArb, serializeArb, readJson } = require('./merge_pending_l10n.js');
const GENERATED_L10N = /^app_localizations.*\.dart$/;
// Accessors a Dart file may use to read a message: l10n.key, l10n?.key, loc.key, ...
const ACCESS_PATTERN =
  /(?:\b(?:l10n|loc|l|localizations|strings)|AppLocalizations\.of\([^)]*\))[!?]?\.([A-Za-z_]\w*)/g;

function walkDart(dir, out = []) {
  if (!fs.existsSync(dir)) return out;
  for (const entry of fs.readdirSync(dir, { withFileTypes: true })) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walkDart(full, out);
    else if (entry.name.endsWith('.dart') && !GENERATED_L10N.test(entry.name)) out.push(full);
  }
  return out;
}

function referencedKeys(libDir) {
  const refs = new Set();
  for (const file of walkDart(libDir)) {
    const text = fs.readFileSync(file, 'utf8');
    for (const match of text.matchAll(ACCESS_PATTERN)) refs.add(match[1]);
  }
  return refs;
}

function loadObsolete(file) {
  const data = readJson(file);
  const keys = Array.isArray(data.keys) ? data.keys : [];
  const patterns = Array.isArray(data.patterns) ? data.patterns : [];
  if (!Array.isArray(data.keys) && !Array.isArray(data.patterns)) {
    throw new Error('expected an object with "keys" and/or "patterns" arrays');
  }
  for (const key of keys) {
    if (typeof key !== 'string' || !/^[a-z][a-zA-Z0-9]*$/.test(key)) {
      throw new Error(`invalid key name ${JSON.stringify(key)}`);
    }
  }
  const regexes = patterns.map((pattern) => {
    if (typeof pattern !== 'string') throw new Error(`invalid pattern ${JSON.stringify(pattern)}`);
    return new RegExp(`^(?:${pattern})$`);
  });
  const exact = new Set(keys);
  return (key) => exact.has(key) || regexes.some((re) => re.test(key));
}

function pendingKeys(pendingDir) {
  const keys = new Set();
  if (!fs.existsSync(pendingDir)) return keys;
  for (const file of fs.readdirSync(pendingDir).filter((f) => f.endsWith('.json'))) {
    try {
      const data = readJson(path.join(pendingDir, file));
      for (const locale of LOCALES) Object.keys((data && data[locale]) || {}).forEach((k) => keys.add(k));
    } catch (error) {
      throw new Error(`${file}: invalid JSON (${error.message})`);
    }
  }
  return keys;
}

function messageKeys(entries) {
  return entries.map(([k]) => k).filter((k) => !k.startsWith('@'));
}

function prune({ l10nDir, libDir, obsoleteFile, pendingDir, dryRun = false }) {
  const isObsolete = loadObsolete(obsoleteFile);
  const refs = referencedKeys(libDir);
  const protectedByPending = pendingKeys(pendingDir);
  const arbs = Object.fromEntries(LOCALES.map((l) => [l, readArb(path.join(l10nDir, `app_${l}.arb`))]));
  const allKeys = new Set(LOCALES.flatMap((l) => messageKeys(arbs[l].entries)));

  const listed = [...allKeys].filter(isObsolete).sort();
  const removable = listed.filter((k) => !refs.has(k) && !protectedByPending.has(k));
  const stillReferenced = listed.filter((k) => refs.has(k));
  const protectedListed = listed.filter((k) => !refs.has(k) && protectedByPending.has(k));
  const unusedNotListed = [...allKeys].filter((k) => !isObsolete(k) && !refs.has(k)).sort();

  let written = false;
  if (!dryRun && removable.length > 0) {
    const drop = new Set(removable.flatMap((k) => [k, `@${k}`]));
    for (const locale of LOCALES) {
      const kept = arbs[locale].entries.filter(([k]) => !drop.has(k));
      fs.writeFileSync(path.join(l10nDir, `app_${locale}.arb`), serializeArb(kept, arbs[locale].eol), 'utf8');
    }
    written = true;
  }
  return { removable, stillReferenced, protectedListed, unusedNotListed, written, totalKeys: allKeys.size };
}

function parseArgs(argv) {
  const repoRoot = path.resolve(__dirname, '..');
  const options = {
    l10nDir: path.join(repoRoot, 'lib', 'l10n'),
    libDir: path.join(repoRoot, 'lib'),
    obsoleteFile: path.join(__dirname, 'l10n_obsolete_keys.json'),
    pendingDir: null,
    dryRun: false,
    report: false,
  };
  for (let i = 0; i < argv.length; i += 1) {
    const arg = argv[i];
    if (arg === '--dry-run') options.dryRun = true;
    else if (arg === '--report') options.report = true;
    else if (arg === '--l10n-dir') options.l10nDir = path.resolve(argv[++i]);
    else if (arg === '--lib-dir') options.libDir = path.resolve(argv[++i]);
    else if (arg === '--obsolete') options.obsoleteFile = path.resolve(argv[++i]);
    else if (arg === '--pending-dir') options.pendingDir = path.resolve(argv[++i]);
    else throw new Error(`unknown argument ${arg}`);
  }
  if (!options.pendingDir) options.pendingDir = path.join(options.l10nDir, 'pending');
  if (options.report) options.dryRun = true;
  return options;
}

function printList(title, keys) {
  console.log(`${title} (${keys.length})${keys.length ? ':' : ''}`);
  for (const key of keys) console.log(`  ${key}`);
}

function main() {
  let options;
  let result;
  try {
    options = parseArgs(process.argv.slice(2));
    result = prune(options);
  } catch (error) {
    console.error(`FAIL: ${error.message}`);
    process.exit(1);
  }
  const prefix = options.dryRun ? '[dry-run] ' : '';
  console.log(`${prefix}${result.totalKeys} message keys scanned`);
  printList(`${prefix}${options.dryRun ? 'would remove' : 'removed'} (listed, unreferenced)`, result.removable);
  if (options.report) {
    printList('obsolete but still referenced in lib/', result.stillReferenced);
    printList('obsolete but defined by a pending file (kept)', result.protectedListed);
    printList('unused in lib/ and not listed as obsolete', result.unusedNotListed);
  } else {
    console.log(`kept ${result.stillReferenced.length} listed key(s) still referenced in lib/`);
    if (result.protectedListed.length > 0) {
      console.log(`kept ${result.protectedListed.length} listed key(s) defined by pending files`);
    }
  }
}

if (require.main === module) main();

module.exports = { prune, referencedKeys, loadObsolete };
