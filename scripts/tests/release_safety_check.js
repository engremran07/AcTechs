// Release-safety gates for CI (never runs a build or deploy).
//
// 1. signing-fail-closed — release tasks require a valid production key; no
//                          workflow step may silently skip keystore setup.
// 2. sdk-sync         — compileSdk == targetSdk in android/app/build.gradle.kts.
// 3. secrets-untracked— signing/Firebase client config is never tracked by git.
// 4. play-upload-gated— the Play Console upload in release.yml is a manual,
//                       environment-protected workflow_dispatch step only.
//
// Usage: node scripts/tests/release_safety_check.js
const fs = require('fs');
const path = require('path');
const {execFileSync} = require('child_process');

const repoRoot = path.resolve(__dirname, '..', '..');
const failures = [];

function read(relative) {
  const file = path.join(repoRoot, relative);
  if (!fs.existsSync(file)) {
    failures.push(`${relative}: file not found`);
    return '';
  }
  return fs.readFileSync(file, 'utf8');
}

// Splits a workflow into step blocks (each starting at a "- name:" / "- uses:" / "- run:" item).
function stepBlocks(text) {
  return text.split(/^(?=\s*- (?:name|uses|run|id|if|shell|env|with):)/m);
}

const workflowDir = path.join(repoRoot, '.github', 'workflows');
const workflows = fs.readdirSync(workflowDir).filter((name) => /\.ya?ml$/.test(name));

for (const name of workflows) {
  const text = read(`.github/workflows/${name}`);
  for (const block of stepBlocks(text)) {
    if (/keystore|key\.properties/i.test(block) && /^\s*continue-on-error:\s*true\b/m.test(block)) {
      const title = (block.match(/- name:\s*(.+)/) || [, 'unnamed step'])[1].trim();
      failures.push(`keystore-steps: .github/workflows/${name} step "${title}" uses continue-on-error`);
    }
  }
}

const gradle = read('android/app/build.gradle.kts');
if (/signingConfig\s*=\s*signingConfigs\.getByName\("debug"\)/.test(gradle)) {
  failures.push('signing-fail-closed: release build falls back to the debug signing config');
}
if (!/gradle\.taskGraph\.whenReady/.test(gradle) ||
    !/includesReleaseTasks\s*&&\s*!hasReleaseSigning/.test(gradle) ||
    !/GradleException/.test(gradle)) {
  failures.push('signing-fail-closed: release task graph is not blocked when release signing is unavailable');
}
if (!/requiredSigningProperties\.all/.test(gradle) ||
    !/releaseStoreFile\?\.isFile\s*==\s*true/.test(gradle)) {
  failures.push('signing-fail-closed: release signing does not validate all required credentials and keystore file');
}
const compileSdk = (gradle.match(/^\s*compileSdk\s*=\s*(\d+)/m) || [])[1];
const targetSdk = (gradle.match(/^\s*targetSdk\s*=\s*(\d+)/m) || [])[1];
if (!compileSdk || !targetSdk) {
  failures.push('sdk-sync: compileSdk/targetSdk not found in android/app/build.gradle.kts');
} else if (compileSdk !== targetSdk) {
  failures.push(`sdk-sync: compileSdk (${compileSdk}) != targetSdk (${targetSdk})`);
}

try {
  const tracked = execFileSync('git', ['ls-files'], {cwd: repoRoot, encoding: 'utf8'})
    .split(/\r?\n/)
    .filter(Boolean);
  const forbidden = [
    /(^|\/)key\.properties$/,
    /\.(keystore|jks)$/,
    /(^|\/)google-services\.json$/,
    /(^|\/)GoogleService-Info\.plist$/,
    /(^|\/)firebase_options\.dart$/,
    /(^|\/)\.env$/,
  ];
  for (const file of tracked) {
    if (forbidden.some((pattern) => pattern.test(file))) {
      failures.push(`secrets-untracked: ${file} is tracked by git`);
    }
  }
} catch (error) {
  failures.push(`secrets-untracked: could not run git ls-files (${error.message})`);
}

const release = read('.github/workflows/release.yml');
if (/upload-google-play|play-publisher|supply\b/i.test(release)) {
  if (!/publish_to_play:/.test(release)) {
    failures.push('play-upload-gated: release.yml uploads to Play without a publish_to_play input');
  }
  if (!/environment:\s*play-production/.test(release)) {
    failures.push('play-upload-gated: release.yml Play upload job lacks environment: play-production');
  }
  if (!/github\.event_name\s*==\s*'workflow_dispatch'\s*&&\s*inputs\.publish_to_play\s*==\s*'true'/.test(release)) {
    failures.push("play-upload-gated: Play upload must run only for workflow_dispatch with publish_to_play == 'true'");
  }
}
if (!/flutter build appbundle --release/.test(release)) {
  failures.push('release.yml does not build the AAB (flutter build appbundle --release)');
}

if (failures.length > 0) {
  console.error('Release safety check failed:');
  for (const failure of failures) console.error(`  - ${failure}`);
  process.exit(1);
}
console.log('Release safety check passed.');
