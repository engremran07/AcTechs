const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const repoRoot = path.resolve(__dirname, '..', '..');
const importRoot = path.join(repoRoot, 'lib', 'features', 'import');

function dartFiles(directory) {
  return fs.readdirSync(directory, {withFileTypes: true}).flatMap((entry) => {
    const entryPath = path.join(directory, entry.name);
    if (entry.isDirectory()) return dartFiles(entryPath);
    return entry.isFile() && entry.name.endsWith('.dart') ? [entryPath] : [];
  });
}

test('import feature emits no raw cell PII through logging APIs', () => {
  for (const file of dartFiles(importRoot)) {
    const source = fs.readFileSync(file, 'utf8');
    assert.doesNotMatch(source, /\b(?:debugPrint|print)\s*\(/,
      `${path.relative(repoRoot, file)} contains a raw logging call`);
    assert.doesNotMatch(source, /\b(?:recordError|setCustomKey)\s*\(/,
      `${path.relative(repoRoot, file)} contains a Crashlytics PII channel`);
  }
});
