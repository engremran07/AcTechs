#!/usr/bin/env node
// Lock-guarded l10n sync for parallel agents: merges lib/l10n/pending/*.json
// into the ARB files and regenerates AppLocalizations, one caller at a time.
//
// Usage: node scripts/l10n_sync.js
// Exits non-zero when the merge or gen-l10n fails, or the lock times out.
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');

const root = path.resolve(__dirname, '..');
const lockPath = path.join(root, 'lib', 'l10n', '.l10n-sync.lock');
const staleMs = 3 * 60 * 1000;
const timeoutMs = 6 * 60 * 1000;

function sleep(ms) {
  Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, ms);
}

function acquire() {
  const start = Date.now();
  for (;;) {
    try {
      const fd = fs.openSync(lockPath, 'wx');
      fs.writeSync(fd, String(process.pid));
      fs.closeSync(fd);
      return;
    } catch (err) {
      if (err.code !== 'EEXIST') throw err;
      try {
        const age = Date.now() - fs.statSync(lockPath).mtimeMs;
        if (age > staleMs) fs.rmSync(lockPath, { force: true });
      } catch (_) {
        // Lock vanished between checks; retry.
      }
      if (Date.now() - start > timeoutMs) {
        throw new Error(`timed out waiting for ${lockPath}`);
      }
      sleep(500 + Math.floor(Math.random() * 500));
    }
  }
}

function run(cmd, args) {
  const res = spawnSync(cmd, args, { cwd: root, stdio: 'inherit', shell: process.platform === 'win32' });
  return res.status === null ? 1 : res.status;
}

acquire();
let code = 0;
try {
  code = run('node', [path.join('scripts', 'merge_pending_l10n.js')]);
  if (code === 0) code = run('flutter', ['gen-l10n']);
} finally {
  fs.rmSync(lockPath, { force: true });
}
process.exit(code);
