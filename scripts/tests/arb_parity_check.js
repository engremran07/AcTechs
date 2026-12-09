// Fails when app_en.arb, app_ur.arb and app_ar.arb do not define the same
// message keys. Metadata keys (prefixed with "@") are ignored. Parity only:
// unused or missing `context.l10n.` references are not checked here.
const fs = require('fs');
const path = require('path');

const repoRoot = path.resolve(__dirname, '..', '..');
const l10nDir = process.argv[2]
  ? path.resolve(process.argv[2])
  : path.join(repoRoot, 'lib', 'l10n');
const locales = ['en', 'ur', 'ar'];

function messageKeys(locale) {
  const file = path.join(l10nDir, `app_${locale}.arb`);
  if (!fs.existsSync(file)) {
    console.error(`FAIL: missing ${path.relative(repoRoot, file)}`);
    process.exit(1);
  }
  try {
    const data = JSON.parse(fs.readFileSync(file, 'utf8'));
    return new Set(Object.keys(data).filter((key) => !key.startsWith('@')));
  } catch (error) {
    console.error(`FAIL: ${path.relative(repoRoot, file)} is not valid JSON (${error.message})`);
    process.exit(1);
  }
}

const keys = Object.fromEntries(locales.map((locale) => [locale, messageKeys(locale)]));
const problems = [];

for (const locale of locales.filter((candidate) => candidate !== 'en')) {
  const missing = [...keys.en].filter((key) => !keys[locale].has(key)).sort();
  const extra = [...keys[locale]].filter((key) => !keys.en.has(key)).sort();
  if (missing.length > 0) {
    problems.push(`app_${locale}.arb is missing ${missing.length} key(s): ${missing.join(', ')}`);
  }
  if (extra.length > 0) {
    problems.push(`app_${locale}.arb has ${extra.length} key(s) absent from app_en.arb: ${extra.join(', ')}`);
  }
}

if (problems.length > 0) {
  console.error('FAIL: ARB key parity (en/ur/ar)');
  for (const problem of problems) console.error(`  - ${problem}`);
  process.exit(1);
}

console.log(`ARB key parity OK: ${keys.en.size} keys x ${locales.length} locales`);
