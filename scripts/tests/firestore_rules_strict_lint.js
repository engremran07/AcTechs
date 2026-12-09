const fs = require('fs');
const path = require('path');

const rulesPath = path.resolve(__dirname, '../../firestore.rules');
const rules = fs.readFileSync(rulesPath, 'utf8');

function fail(message) {
  console.error(`STRICT RULES LINT FAILED: ${message}`);
  process.exitCode = 1;
}

function checkReservedFunctionNames(source) {
  const reserved = new Set(['exists', 'existsAfter', 'get', 'getAfter']);
  const functionPattern = /function\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(/g;
  let match;
  while ((match = functionPattern.exec(source)) !== null) {
    if (reserved.has(match[1])) {
      fail(`Function name '${match[1]}' is reserved in Firestore rules.`);
    }
  }
}

function checkUnusedFunctions(source) {
  const functionPattern = /function\s+([A-Za-z_][A-Za-z0-9_]*)\s*\(/g;
  const functionNames = [];
  let match;

  while ((match = functionPattern.exec(source)) !== null) {
    functionNames.push(match[1]);
  }

  for (const name of functionNames) {
    const usagePattern = new RegExp(`\\b${name}\\s*\\(`, 'g');
    const uses = source.match(usagePattern) || [];

    if (uses.length <= 1) {
      fail(`Function '${name}' is declared but never used.`);
    }
  }
}

function checkForbiddenTokens(source) {
  const forbidden = ['TODO', 'FIXME'];
  for (const token of forbidden) {
    if (source.includes(token)) {
      fail(`Forbidden token '${token}' found in firestore.rules.`);
    }
  }
}

function stripComments(source) {
  return source.replace(/\/\/.*$/gm, '');
}

// No document reads inside rules (owner-subtree model needs none) and no
// conditional get() ternaries.
function checkNoDocumentReads(source) {
  const code = stripComments(source);
  const readPattern = /\b(get|exists|getAfter|existsAfter)\s*\(\s*\/databases/g;
  if (readPattern.test(code)) {
    fail('get()/exists() document reads are forbidden in firestore.rules.');
  }
  if (/\?[^:\n]*\bget\(/.test(code)) {
    fail('Ternary expressions around get() are forbidden in firestore.rules.');
  }
}

function checkNoDuplicateAllowVerbs(source) {
  const code = stripComments(source);
  const matchPattern = /match\s+[^{]+\{/g;
  let match;
  while ((match = matchPattern.exec(code)) !== null) {
    let depth = 1;
    let index = matchPattern.lastIndex;
    let body = '';
    while (index < code.length && depth > 0) {
      const char = code[index];
      if (char === '{') depth += 1;
      if (char === '}') depth -= 1;
      if (depth === 1 && char !== '}') body += char;
      else if (depth === 2 && char === '{') body += '{}';
      index += 1;
    }
    const verbs = [];
    const allowPattern = /allow\s+([a-z,\s]+?)\s*:/g;
    let allow;
    while ((allow = allowPattern.exec(body)) !== null) {
      verbs.push(...allow[1].split(',').map((verb) => verb.trim()));
    }
    const seen = new Set();
    for (const verb of verbs) {
      if (seen.has(verb)) fail(`Duplicate 'allow ${verb}' in match ${match[0].trim()}`);
      seen.add(verb);
    }
  }
}

// Collection-scope composites only, each with 2+ fields, on owner-subtree
// collections (see query/index map at the top of firestore_rules_test.js).
function checkIndexes() {
  const indexesPath = path.resolve(__dirname, '../../firestore.indexes.json');
  const allowedGroups = new Set(['jobs', 'daily_invoices', 'invoices', 'expenses', 'earnings', 'ac_installs']);
  const parsed = JSON.parse(fs.readFileSync(indexesPath, 'utf8'));
  for (const index of parsed.indexes || []) {
    if (!allowedGroups.has(index.collectionGroup)) {
      fail(`Index on unexpected collection '${index.collectionGroup}'.`);
    }
    if (index.queryScope !== 'COLLECTION') {
      fail(`Index on '${index.collectionGroup}' must use queryScope COLLECTION.`);
    }
    if (!Array.isArray(index.fields) || index.fields.length < 2) {
      fail(`Index on '${index.collectionGroup}' must be a composite (2+ fields).`);
    }
  }
}

checkReservedFunctionNames(rules);
checkUnusedFunctions(rules);
checkForbiddenTokens(rules);
checkNoDocumentReads(rules);
checkNoDuplicateAllowVerbs(rules);
checkIndexes();

if (!process.exitCode) {
  console.log('Strict Firestore rules lint passed.');
}
