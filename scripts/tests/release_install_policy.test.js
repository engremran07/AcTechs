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

test('APK size gate uses the latest verified installed arm64 baseline', () => {
  const signoff = read('docs/governance/ZERO_TOLERANCE_SIGNOFF.md');
  const decision = read('docs/governance/DECISION_REGISTER.md');
  const sizeGate = signoff
    .split(/\r?\n/)
    .find((line) => /^\| 28 \| Android build \|/.test(line));

  assert.ok(sizeGate, 'Android build gate 28 exists');
  assert.match(sizeGate, /D-010/);
  assert.match(
    sizeGate,
    /versionName 3\.0\.9, source build \+6142, manifest versionCode 8142, 47,085,043 bytes, SHA-256 `bc9b96cc6b0923f6819ebf4f4f3362cf27c13882870fbe435573375e631f218d`/,
  );
  assert.doesNotMatch(sizeGate, /v2\.8\.5/);
  assert.match(
    decision,
    /After each future candidate is installed and verified, refresh the\s+recorded\s+baseline/,
  );
});

test('current candidate and next auto-bump floors preserve monotonic versioning', () => {
  const versioning = read('scripts/versioning.ps1');
  const audit = read('.github/workflows/audit.yml');
  const pubspec = read('pubspec.yaml');

  assert.match(pubspec, /^version:\s*3\.0\.9\+6142$/m);
  assert.match(versioning, /\$script:AcTechsMinimumNextBuild = 6143/);
  assert.match(audit, /CODE.*-lt 6142/);
});

test('the destructive sideload regression has a permanent registry guard', () => {
  const registry = read('REGRESSION_REGISTRY.md');

  assert.match(registry, /^\| REG-033 \| Android sideload update data loss \|/m);
  assert.match(registry, /release_install_policy\.test\.js/);
  assert.match(registry, /^\| `REG-033` \| keep \|/m);
});
