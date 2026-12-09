const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const manifestPath = path.resolve(__dirname, '../coverage_scope.json');
const manifest = JSON.parse(fs.readFileSync(manifestPath, 'utf8'));

test('coverage contract measures the whole handwritten application Dart scope', () => {
  assert.equal(manifest.scopes.length, 1);
  assert.equal(manifest.scopes[0].name, 'application');
  assert.ok(manifest.scopes[0].include.includes('lib/**/*.dart'));
  assert.ok(manifest.scopes[0].minimumLinePercent >= 85);
});

test('coverage exclusions are limited to generated sources and Firebase options', () => {
  assert.deepEqual(manifest.excluded, [
    '**/*.g.dart',
    '**/*.freezed.dart',
    'lib/l10n/app_localizations*.dart',
    'lib/firebase_options.dart',
  ]);
});
