const assert = require('node:assert/strict');
const fs = require('node:fs');
const path = require('node:path');
const test = require('node:test');

const repoRoot = path.resolve(__dirname, '../..');

function read(relativePath) {
  return fs.readFileSync(path.join(repoRoot, relativePath), 'utf8');
}

test('release instructions preserve app data for compatible sideload updates', () => {
  const instructions = read(
    '.github/instructions/release-surface-sync.instructions.md',
  );

  assert.match(instructions, /application ID matches/i);
  assert.match(instructions, /signer matches/i);
  assert.match(instructions, /versionCode is higher/i);
  assert.match(instructions, /adb install -r <apk>/);
  assert.match(instructions, /preserves local app data/i);
  assert.match(instructions, /Never\s+uninstall by default/i);
  assert.match(instructions, /separate explicit owner consent/i);
  assert.doesNotMatch(instructions, /never `install -r`/i);
  assert.doesNotMatch(instructions, /uninstall first/i);
});

test('zero-tolerance device-install gate follows the safe update procedure', () => {
  const signoff = read('docs/governance/ZERO_TOLERANCE_SIGNOFF.md');
  const deviceInstallGate = signoff
    .split(/\r?\n/)
    .find((line) => /^\| 30 \| Device install \|/.test(line));

  assert.ok(deviceInstallGate, 'device install gate 30 exists');
  assert.match(deviceInstallGate, /adb install -r/);
  assert.match(deviceInstallGate, /same-signer higher-version update/);
  assert.match(deviceInstallGate, /separate explicit consent/);
  assert.doesNotMatch(deviceInstallGate, /NEVER `install -r`/);
  assert.doesNotMatch(deviceInstallGate, /adb uninstall .* then/);
});

test('the destructive sideload regression has a permanent registry guard', () => {
  const registry = read('REGRESSION_REGISTRY.md');

  assert.match(registry, /^\| REG-033 \| Android sideload update data loss \|/m);
  assert.match(registry, /release_install_policy\.test\.js/);
  assert.match(registry, /^\| `REG-033` \| keep \|/m);
});
