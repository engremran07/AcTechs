const fs = require('fs');
const path = require('path');

const sourceRoot = path.resolve(__dirname, '..', '..');
const coveragePath = path.join(sourceRoot, 'coverage', 'lcov.info');
const scopeConfigPath = path.join(sourceRoot, 'scripts', 'coverage_scope.json');

function fail(message) {
  console.error(`FAIL: ${message}`);
  process.exit(1);
}

if (!fs.existsSync(scopeConfigPath)) {
  fail(`missing coverage scope manifest: ${path.relative(sourceRoot, scopeConfigPath)}`);
}

let scopeConfig;
try {
  scopeConfig = JSON.parse(fs.readFileSync(scopeConfigPath, 'utf8'));
} catch (error) {
  fail(`coverage scope manifest is not valid JSON: ${error.message}`);
}

function globToRegex(glob) {
  let expression = '^';
  for (let index = 0; index < glob.length; index += 1) {
    const character = glob[index];
    if (
      character === '*' &&
      glob[index + 1] === '*' &&
      glob[index + 2] === '/'
    ) {
      expression += '(?:.*/)?';
      index += 2;
    } else if (character === '*' && glob[index + 1] === '*') {
      expression += '.*';
      index += 1;
    } else if (character === '*') {
      expression += '[^/]*';
    } else {
      expression += character.replace(/[.+?^${}()|[\]\\]/g, '\\$&');
    }
  }
  return new RegExp(`${expression}$`);
}

const excludedPatterns = (scopeConfig.excluded ?? []).map(globToRegex);
const scopes = (scopeConfig.scopes ?? []).map((scope) => ({
  ...scope,
  includePatterns: (scope.include ?? []).map(globToRegex),
}));

if (scopes.length === 0) fail('coverage scope manifest defines no scopes');
if (scopes.some((scope) => scope.minimumLinePercent < 85)) {
  fail('every application coverage scope must enforce at least 85% line coverage');
}
if (scopes.length !== 1 || scopes[0].name !== 'application') {
  fail('coverage must be aggregated across the complete application Dart source scope');
}

function listDartFiles(directory) {
  return fs.readdirSync(directory, {withFileTypes: true}).flatMap((entry) => {
    const entryPath = path.join(directory, entry.name);
    if (entry.isDirectory()) return listDartFiles(entryPath);
    return entry.name.endsWith('.dart') ? [entryPath] : [];
  });
}

function normalizeSource(sourceFile) {
  return sourceFile.replaceAll('\\', '/').replace(/^\.\//, '');
}

function isExcluded(sourceFile) {
  return excludedPatterns.some((pattern) => pattern.test(sourceFile));
}

function scopeFor(sourceFile) {
  const matches = scopes.filter((scope) =>
    scope.includePatterns.some((pattern) => pattern.test(sourceFile)),
  );
  if (matches.length > 1) {
    fail(`coverage source belongs to multiple scopes: ${sourceFile}`);
  }
  return matches[0];
}

function hasExecutableDartLines(file) {
  const source = fs.readFileSync(file, 'utf8');
  return source.split(/\r?\n/).some((line) => {
    const trimmed = line.replace(/\/\/.*$/, '').trim();
    return (
      trimmed.length > 0 &&
      !trimmed.startsWith('import ') &&
      !trimmed.startsWith('export ') &&
      !trimmed.startsWith('part ') &&
      !trimmed.startsWith('library ') &&
      !/^[{}();,]+$/.test(trimmed)
    );
  });
}

if (!fs.existsSync(coveragePath)) {
  fail(`missing coverage file: ${path.relative(sourceRoot, coveragePath)}`);
}

const content = fs.readFileSync(coveragePath, 'utf8');
if (!content.trim()) fail('coverage file is empty');

const records = content
  .split('end_of_record')
  .map((record) => record.trim())
  .filter(Boolean);
if (records.length === 0) fail('LCOV contains no records');

const auditedSources = new Set(
  listDartFiles(path.join(sourceRoot, 'lib'))
    .map((file) => normalizeSource(path.relative(sourceRoot, file)))
    .filter((file) => !isExcluded(file))
    .filter((file) => scopeFor(file) != null)
    .filter((file) => hasExecutableDartLines(path.join(sourceRoot, file))),
);
const coveredSources = new Set();
const scopeTotals = new Map(
  scopes.map((scope) => [scope.name, {hitLines: 0, totalLines: 0}]),
);
const malformed = [];
let totalLines = 0;
let hitLines = 0;
let includedRecords = 0;

for (const record of records) {
  const lines = record.split(/\r?\n/);
  const sourceFile = lines.find((line) => line.startsWith('SF:'))?.slice(3);
  const lineData = lines.filter((line) => line.startsWith('DA:'));
  if (!sourceFile || lineData.length === 0) {
    malformed.push(sourceFile || '<missing SF>');
    continue;
  }

  const normalizedSource = normalizeSource(sourceFile);
  if (!normalizedSource.startsWith('lib/')) {
    fail(`unexpected LCOV source outside production scope: ${sourceFile}`);
  }
  if (isExcluded(normalizedSource)) continue;

  const scope = scopeFor(normalizedSource);
  if (!scope) {
    fail(`auditable LCOV source is not assigned to a scope: ${normalizedSource}`);
  }
  const totals = scopeTotals.get(scope.name);
  coveredSources.add(normalizedSource);
  includedRecords += 1;

  for (const entry of lineData) {
    const match = /^DA:(\d+),(\d+)/.exec(entry);
    if (!match) {
      malformed.push(`${sourceFile}: ${entry}`);
      continue;
    }
    const hit = Number(match[2]) > 0 ? 1 : 0;
    totalLines += 1;
    hitLines += hit;
    totals.totalLines += 1;
    totals.hitLines += hit;
  }
}

if (malformed.length > 0) {
  fail(`LCOV parse failure in ${malformed.slice(0, 5).join(', ')}`);
}
if (includedRecords === 0 || totalLines === 0) {
  fail('no scoped production lines remain after exclusions');
}

const missingSources = [...auditedSources].filter((file) => !coveredSources.has(file));
if (missingSources.length > 0) {
  fail(
    `LCOV is missing ${missingSources.length} scoped production file(s): ` +
      missingSources.slice(0, 20).join(', '),
  );
}

const scopeFailures = [];
for (const scope of scopes) {
  const totals = scopeTotals.get(scope.name);
  if (totals.totalLines === 0) {
    scopeFailures.push(`${scope.name} has no measured lines`);
    continue;
  }
  const coverage = (totals.hitLines / totals.totalLines) * 100;
  console.log(
    `${scope.name}: ${coverage.toFixed(2)}% (${totals.hitLines}/${totals.totalLines}), minimum ${scope.minimumLinePercent}%`,
  );
  if (coverage < scope.minimumLinePercent) {
    scopeFailures.push(
      `${scope.name} is below its ${scope.minimumLinePercent}% minimum`,
    );
  }
}

const coverage = (hitLines / totalLines) * 100;
console.log(`Auditable scoped line coverage: ${coverage.toFixed(2)}% (${hitLines}/${totalLines})`);
if (scopeFailures.length > 0) {
  fail(`coverage contract failed: ${scopeFailures.join('; ')}`);
}
console.log(`PASS: ${scopes.length} coverage scopes satisfy their configured minimums`);
