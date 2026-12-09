// Real FlutterFire browser persistence, isolated demo emulators, no deployment.
const { spawn } = require('node:child_process');
const { createServer } = require('node:http');
const fs = require('node:fs/promises');
const path = require('node:path');
const { once } = require('node:events');

const root = path.resolve(__dirname, '..', '..');
const work = path.join(root, 'build', 'offline-runtime');
const web = path.join(work, 'web');
const success = 'OFFLINE_RUNTIME_GATE_PASSED';
const sleep = (ms) => new Promise((resolve) => setTimeout(resolve, ms));

async function bounded(promise, ms, label) {
  let timer;
  try {
    return await Promise.race([
      promise,
      new Promise((_, reject) => {
        timer = setTimeout(() => reject(new Error(`${label} timed out (${ms}ms)`)), ms);
      }),
    ]);
  } finally {
    clearTimeout(timer);
  }
}

async function stop(child) {
  if (child.exitCode !== null) return;
  const done = once(child, 'close');
  if (process.platform === 'win32') {
    await new Promise((resolve) => {
      spawn('taskkill', ['/PID', String(child.pid), '/T', '/F'], {
        stdio: 'ignore',
      }).once('close', resolve);
    });
  } else {
    child.kill('SIGTERM');
  }
  await bounded(done, 10000, 'process cleanup');
}

async function command(commandLine, timeout) {
  console.log(`> ${commandLine}`);
  const child = spawn(commandLine, {
    cwd: root,
    shell: true,
    stdio: ['ignore', 'pipe', 'pipe'],
  });
  let output = '';
  for (const stream of [child.stdout, child.stderr]) {
    stream.on('data', (chunk) => {
      output += chunk;
      process.stdout.write(chunk);
    });
  }
  try {
    const [code] = await bounded(once(child, 'close'), timeout, commandLine);
    return { code, output };
  } finally {
    await stop(child);
  }
}

async function cdp(url) {
  const socket = new WebSocket(url);
  await once(socket, 'open');
  let sequence = 0;
  const pending = new Map();
  const unexpectedRequests = [];
  socket.addEventListener('message', ({ data }) => {
    const message = JSON.parse(data);
    if (message.id) {
      const request = pending.get(message.id);
      if (!request) return;
      pending.delete(message.id);
      if (message.error) request.reject(new Error(JSON.stringify(message.error)));
      else request.resolve(message.result);
    } else if (message.method === 'Fetch.requestPaused') {
      const { requestId, request } = message.params;
      const url = new URL(request.url);
      const allowed = ['127.0.0.1', 'localhost', 'www.gstatic.com', 'fonts.gstatic.com']
        .includes(url.hostname);
      if (!allowed) {
        unexpectedRequests.push(request.url);
        console.error('Refusing non-test request:', request.url);
      }
      socket.send(JSON.stringify({
        id: ++sequence,
        method: allowed ? 'Fetch.continueRequest' : 'Fetch.failRequest',
        params: allowed ? { requestId } : { requestId, errorReason: 'BlockedByClient' },
      }));
    } else if (message.method === 'Runtime.exceptionThrown') {
      const details = message.params.exceptionDetails;
      console.error('Browser exception:', details.exception?.description ?? details.text);
    } else if (message.method === 'Log.entryAdded' &&
               message.params.entry.level === 'error') {
      console.error('Browser log:', message.params.entry.text, message.params.entry.url ?? '');
    }
  });
  return {
    socket,
    unexpectedRequests,
    send(method, params = {}) {
      return bounded(new Promise((resolve, reject) => {
        const id = ++sequence;
        pending.set(id, { resolve, reject });
        socket.send(JSON.stringify({ id, method, params }));
      }), 10000, method);
    },
  };
}

async function browser(origin, profile, phase, id) {
  const chrome = process.env.CHROME_EXECUTABLE ||
    (process.platform === 'win32'
      ? path.join(process.env.PROGRAMFILES || 'C:\\Program Files', 'Google', 'Chrome', 'Application', 'chrome.exe')
      : 'google-chrome');
  const child = spawn(chrome, [
    '--headless=new', '--remote-debugging-port=0', `--user-data-dir=${profile}`,
    '--no-first-run', '--no-default-browser-check', 'about:blank',
  ], { stdio: ['ignore', 'ignore', 'pipe'] });
  let diagnostics = '';
  child.stderr.on('data', (chunk) => { diagnostics += chunk; });
  let client;
  try {
    const endpoint = await bounded((async () => {
      for (;;) {
        if (child.exitCode !== null) throw new Error(`Chrome exited: ${diagnostics}`);
        const match = /DevTools listening on (ws:\/\/[^\s]+)/.exec(diagnostics);
        if (match) return new URL(match[1]);
        await sleep(100);
      }
    })(), 15000, 'Chrome startup');
    const targets = await (await fetch(`http://${endpoint.host}/json/list`)).json();
    const target = targets.find((entry) => entry.type === 'page');
    client = await cdp(target.webSocketDebuggerUrl);
    await client.send('Runtime.enable');
    await client.send('Log.enable');
    await client.send('Fetch.enable', { patterns: [
      { urlPattern: 'http://*' }, { urlPattern: 'https://*' },
    ] });
    if (phase === 'restart') {
      await client.send('Network.enable');
      await client.send('Network.setBlockedURLs', {
        urls: ['*://127.0.0.1:8185/*', '*://localhost:8185/*'],
      });
    }
    await client.send('Page.navigate', {
      url: `${origin}/?phase=${phase}${id ? `&id=${encodeURIComponent(id)}` : ''}`,
    });
    const result = await bounded((async () => {
      for (;;) {
        if (child.exitCode !== null) throw new Error(`Chrome exited: ${diagnostics}`);
        const { result } = await client.send('Runtime.evaluate', {
          expression: 'globalThis.offlineTestResult || null', returnByValue: true,
        });
        if (result.value) return JSON.parse(result.value);
        // The restart's cached/pending snapshot must be observed before unblocking
        // reconnect. Dart explicitly asks for this after its offline assertions.
        const ready = await client.send('Runtime.evaluate', {
          expression: 'globalThis.offlineTestReconnect === true', returnByValue: true,
        });
        if (ready.result.value) {
          await client.send('Network.setBlockedURLs', { urls: [] });
          await client.send('Runtime.evaluate', {
            expression: 'globalThis.offlineTestReconnect = false',
          });
        }
        await sleep(200);
      }
    })(), 100000, `${phase} assertions`);
    if (!result.passed) throw new Error(`${phase}: ${result.error}\n${result.stack}`);
    if (client.unexpectedRequests.length) {
      throw new Error(`Non-test network access attempted: ${client.unexpectedRequests.join(', ')}`);
    }
    console.log(`PASS ${phase}: ${phase === 'seed'
      ? 'repository cache, queued write, reconnect acknowledgement, cross-owner read/write denial; persisted pending write'
      : 'fresh Chrome process, offline IndexedDB cache + pending write, repository read, replay and owner isolation'}`);
    const closed = once(child, 'close');
    await client.send('Browser.close').catch(() => {});
    await bounded(closed, 10000, 'Chrome graceful shutdown');
    return result.id;
  } finally {
    client?.socket.close();
    await stop(child);
  }
}

async function inner() {
  if (process.env.GCLOUD_PROJECT !== 'demo-actechs-offline-test' ||
      process.env.FIRESTORE_EMULATOR_HOST !== '127.0.0.1:8185' ||
      process.env.FIREBASE_AUTH_EMULATOR_HOST !== '127.0.0.1:9198') {
    throw new Error('Refusing to run without the isolated demo Auth/Firestore emulators.');
  }
  const types = { '.js': 'application/javascript', '.wasm': 'application/wasm',
    '.html': 'text/html', '.json': 'application/json' };
  const server = createServer(async (req, res) => {
    try {
      const pathname = decodeURIComponent(new URL(req.url, 'http://localhost').pathname);
      const file = path.resolve(web, `.${pathname === '/' ? '/index.html' : pathname}`);
      if (!file.startsWith(`${web}${path.sep}`)) throw new Error('Invalid path');
      res.setHeader('Content-Type', types[path.extname(file)] || 'application/octet-stream');
      res.end(await fs.readFile(file));
    } catch {
      res.writeHead(404).end();
    }
  });
  await new Promise((resolve) => server.listen(0, '127.0.0.1', resolve));
  // One fixed origin for both Chrome processes, one unique profile per run.
  const origin = `http://127.0.0.1:${server.address().port}`;
  const profile = path.join(work, `profile-${process.pid}`);
  try {
    const id = await browser(origin, profile, 'seed');
    await browser(origin, profile, 'restart', id);
    console.log(success);
  } finally {
    await new Promise((resolve) => server.close(resolve));
    await fs.rm(profile, { recursive: true, force: true, maxRetries: 5, retryDelay: 200 });
  }
}

async function main() {
  if (process.argv.includes('--inner')) return inner();
  // A test-only entry point avoids Flutter's Windows web-test path/asset loader.
  const build = await command(
    'flutter build web --no-pub --debug --no-wasm-dry-run --no-web-resources-cdn ' +
    '--dart-define=OFFLINE_RUNTIME_HARNESS=true ' +
    '--target=test/runtime/offline_persistence_test.dart --output=build/offline-runtime/web',
    240000,
  );
  if (build.code !== 0) throw new Error(`Offline harness compilation failed (${build.code})`);
  const result = await command(
    'scripts\\node_modules\\.bin\\firebase emulators:exec --config firebase.offline-test.json ' +
    '--only auth,firestore --project demo-actechs-offline-test ' +
    '"node scripts/tests/offline_runtime_runner.js --inner"',
    240000,
  );
  // Windows may report success outside after an inner failure (or SIGINT after
  // success). Require both the inner assertions and Firebase's own inner result.
  if (!result.output.includes(success) ||
      !/Script exited successfully \(code 0\)/.test(result.output) ||
      /maximum of 1000 expressions|expression limit/i.test(result.output)) {
    throw new Error(`Offline runtime gate failed (outer exit ${result.code}); inner success required.`);
  }
  console.log('Offline runtime gate passed (verified inner result).');
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
