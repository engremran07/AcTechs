const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('fs');
const path = require('path');
const { spawnSync } = require('child_process');
const { mergePending, extractPlaceholders } = require('../merge_pending_l10n.js');
const { prune } = require('../prune_obsolete_l10n.js');

const scriptsDir = path.resolve(__dirname, '..');
const workRoot = path.join(scriptsDir, '..', 'build', 'l10n_tools_tests');

function sandbox() {
  fs.mkdirSync(workRoot, { recursive: true });
  const root = fs.mkdtempSync(path.join(workRoot, 'case-'));
  const l10nDir = path.join(root, 'lib', 'l10n');
  const pendingDir = path.join(l10nDir, 'pending');
  const libDir = path.join(root, 'lib');
  fs.mkdirSync(pendingDir, { recursive: true });
  const base = {
    en: '{\r\n  "@@locale": "en",\r\n  "hello": "Hello",\r\n  "minChars": "Min {count} characters",\r\n  "@minChars": {\r\n    "placeholders": { "count": { "type": "int" } }\r\n  },\r\n  "zeta": "Zeta"\r\n}\r\n',
    ur: '{\r\n  "@@locale": "ur",\r\n  "hello": "ہیلو",\r\n  "minChars": "کم از کم {count} حروف",\r\n  "zeta": "زیٹا"\r\n}\r\n',
    ar: '{\r\n  "@@locale": "ar",\r\n  "hello": "مرحبا",\r\n  "minChars": "الحد الأدنى {count} أحرف",\r\n  "zeta": "زيتا"\r\n}\r\n',
  };
  for (const [locale, text] of Object.entries(base)) {
    fs.writeFileSync(path.join(l10nDir, `app_${locale}.arb`), text);
  }
  return { root, l10nDir, pendingDir, libDir };
}

function cleanup(box) {
  fs.rmSync(box.root, { recursive: true, force: true });
}

function writePending(box, name, data) {
  fs.writeFileSync(path.join(box.pendingDir, name), JSON.stringify(data, null, 2));
}

function readArbFile(box, locale) {
  return fs.readFileSync(path.join(box.l10nDir, `app_${locale}.arb`), 'utf8');
}

function arb(box, locale) {
  return JSON.parse(readArbFile(box, locale));
}

function pendingEntry(key, en, ur, ar) {
  return { en: { [key]: en }, ur: { [key]: ur }, ar: { [key]: ar } };
}

function merge(box, extra = {}) {
  return mergePending({ l10nDir: box.l10nDir, pendingDir: box.pendingDir, ...extra });
}

function runCli(script, args) {
  return spawnSync(process.execPath, [path.join(scriptsDir, script), ...args], { encoding: 'utf8' });
}

test('extractPlaceholders reads simple and ICU plural arguments', () => {
  const found = extractPlaceholders('{count, plural, one {1 job} other {{count} jobs for {name}}}');
  assert.deepEqual([...found.entries()].sort(), [['count', 'plural'], ['name', 'simple']]);
  assert.throws(() => extractPlaceholders('broken {name'), /unbalanced/);
});

test('merge appends new keys sorted with metadata and keeps existing order and CRLF', () => {
  const box = sandbox();
  try {
    writePending(box, 'a.json', {
      en: { rosterTitle: 'Technicians', jobsCount: '{count} jobs for {name}' },
      ur: { rosterTitle: 'ٹیکنیشنز', jobsCount: '{name} کے لیے {count} کام' },
      ar: { rosterTitle: 'الفنيون', jobsCount: '{count} مهام لـ {name}' },
      meta: { rosterTitle: { description: 'Roster screen title' } },
    });
    const report = merge(box);
    assert.deepEqual(report.errors, []);
    assert.deepEqual(report.added, ['jobsCount', 'rosterTitle']);
    assert.ok(report.written);

    const en = arb(box, 'en');
    assert.deepEqual(Object.keys(en), [
      '@@locale', 'hello', 'minChars', '@minChars', 'zeta',
      'jobsCount', '@jobsCount', 'rosterTitle', '@rosterTitle',
    ]);
    assert.deepEqual(en['@jobsCount'], {
      placeholders: { count: { type: 'int' }, name: { type: 'String' } },
    });
    assert.deepEqual(en['@rosterTitle'], { description: 'Roster screen title' });
    assert.deepEqual(en['@minChars'], { placeholders: { count: { type: 'int' } } });
    for (const locale of ['ur', 'ar']) {
      assert.deepEqual(
        Object.keys(arb(box, locale)).filter((k) => !k.startsWith('@')),
        Object.keys(en).filter((k) => !k.startsWith('@')),
      );
    }
    assert.ok(readArbFile(box, 'en').includes('\r\n'));
    assert.ok(!/[^\r]\n/.test(readArbFile(box, 'en')));
  } finally {
    cleanup(box);
  }
});

test('merge is idempotent and does not touch ARBs on re-run', () => {
  const box = sandbox();
  try {
    writePending(box, 'a.json', pendingEntry('rosterTitle', 'Technicians', 'ٹیکنیشنز', 'الفنيون'));
    assert.ok(merge(box).written);
    const snapshot = ['en', 'ur', 'ar'].map((l) => readArbFile(box, l));
    const second = merge(box);
    assert.deepEqual(second.added, []);
    assert.deepEqual(second.changed, []);
    assert.equal(second.written, false);
    assert.deepEqual(['en', 'ur', 'ar'].map((l) => readArbFile(box, l)), snapshot);
  } finally {
    cleanup(box);
  }
});

test('dry-run reports additions without writing', () => {
  const box = sandbox();
  try {
    const before = readArbFile(box, 'en');
    writePending(box, 'a.json', pendingEntry('rosterTitle', 'Technicians', 'ٹیکنیشنز', 'الفنيون'));
    const result = runCli('merge_pending_l10n.js', [
      '--dry-run', '--l10n-dir', box.l10nDir, '--pending-dir', box.pendingDir,
    ]);
    assert.equal(result.status, 0, result.stderr);
    assert.match(result.stdout, /added 1 key\(s\): rosterTitle/);
    assert.equal(readArbFile(box, 'en'), before);
  } finally {
    cleanup(box);
  }
});

test('pending text wins over an existing ARB value and the change is reported', () => {
  const box = sandbox();
  try {
    writePending(box, 'a.json', pendingEntry('hello', 'Hi there', 'سلام', 'أهلا'));
    const report = merge(box);
    assert.deepEqual(report.added, []);
    assert.deepEqual(report.changed.map((c) => `${c.locale}.${c.key}`), ['en.hello', 'ur.hello', 'ar.hello']);
    assert.equal(report.changed[0].from, 'Hello');
    assert.equal(arb(box, 'en').hello, 'Hi there');
    assert.equal(arb(box, 'ur').hello, 'سلام');
    assert.deepEqual(Object.keys(arb(box, 'en')).slice(0, 3), ['@@locale', 'hello', 'minChars']);
  } finally {
    cleanup(box);
  }
});

test('a changed message gets metadata regenerated for its new placeholders', () => {
  const box = sandbox();
  try {
    writePending(box, 'a.json', pendingEntry('minChars', 'At least {count} of {total}', 'کم از کم {count} از {total}', 'على الأقل {count} من {total}'));
    merge(box);
    assert.deepEqual(arb(box, 'en')['@minChars'], {
      placeholders: { count: { type: 'int' }, total: { type: 'int' } },
    });
  } finally {
    cleanup(box);
  }
});

test('invalid pending content fails with named problems and writes nothing', () => {
  const box = sandbox();
  try {
    const before = readArbFile(box, 'en');
    writePending(box, 'missing.json', {
      en: { onlyEn: 'x' }, ur: {}, ar: {},
    });
    writePending(box, 'bad.json', {
      en: { Bad_Key: 'x', emptyText: ' ', phMismatch: 'Hi {name}', digits: 'Call 123' },
      ur: { Bad_Key: 'x', emptyText: 'x', phMismatch: 'ہیلو {user}', digits: 'کال ۱۲۳' },
      ar: { Bad_Key: 'x', emptyText: 'x', phMismatch: 'مرحبا {name}', digits: 'اتصل ١٢٣' },
    });
    const result = runCli('merge_pending_l10n.js', ['--l10n-dir', box.l10nDir, '--pending-dir', box.pendingDir]);
    assert.equal(result.status, 1);
    assert.match(result.stderr, /missing\.json: key "onlyEn" is missing in ur, ar/);
    assert.match(result.stderr, /bad\.json: key "Bad_Key" is not camelCase/);
    assert.match(result.stderr, /bad\.json: en\.emptyText must be a non-empty string/);
    assert.match(result.stderr, /bad\.json: key "phMismatch" placeholders differ/);
    assert.match(result.stderr, /bad\.json: ur\.digits contains non-Western digits/);
    assert.match(result.stderr, /bad\.json: ar\.digits contains non-Western digits/);
    assert.equal(readArbFile(box, 'en'), before);
  } finally {
    cleanup(box);
  }
});

test('conflicting duplicate keys name both files; identical duplicates are accepted', () => {
  const box = sandbox();
  try {
    writePending(box, 'a.json', pendingEntry('sharedKey', 'One', 'ایک', 'واحد'));
    writePending(box, 'b.json', pendingEntry('sharedKey', 'One', 'ایک', 'واحد'));
    assert.deepEqual(merge(box, { dryRun: true }).errors, []);

    writePending(box, 'b.json', pendingEntry('sharedKey', 'Uno', 'ایک', 'واحد'));
    const errors = merge(box, { dryRun: true }).errors;
    assert.equal(errors.length, 1);
    assert.match(errors[0], /"sharedKey".*a\.json and b\.json/);
  } finally {
    cleanup(box);
  }
});

test('merge with no pending files is a no-op', () => {
  const box = sandbox();
  try {
    const before = readArbFile(box, 'en');
    const report = merge(box);
    assert.deepEqual([report.errors, report.written], [[], false]);
    assert.equal(readArbFile(box, 'en'), before);
  } finally {
    cleanup(box);
  }
});

function writeObsolete(box, data) {
  const file = path.join(box.root, 'obsolete.json');
  fs.writeFileSync(file, JSON.stringify(data));
  return file;
}

function seedPrune(box) {
  const en = { '@@locale': 'en', teamMembers: 'Team', '@teamMembers': { description: 'x' }, sharedInstall: 'Shared', sharedInstallHint: 'Hint', workspaceName: 'Workspace', keepMe: 'Keep', unusedOne: 'Unused', teamLabelGeneric: 'Not listed' };
  for (const locale of ['en', 'ur', 'ar']) {
    const data = { ...en, '@@locale': locale };
    if (locale !== 'en') delete data['@teamMembers'];
    fs.writeFileSync(path.join(box.l10nDir, `app_${locale}.arb`), JSON.stringify(data, null, 2));
  }
  fs.mkdirSync(path.join(box.libDir, 'features'), { recursive: true });
  fs.writeFileSync(
    path.join(box.libDir, 'features', 'screen.dart'),
    'final a = context.l10n.keepMe;\nfinal b = l10n.sharedInstallHint;\nfinal c = l10n?.teamLabelGeneric;\n',
  );
  fs.writeFileSync(path.join(box.l10nDir, 'app_localizations_en.dart'), 'String get workspaceName => l10n.workspaceName;\n');
}

test('prune removes only listed keys that are unreferenced, in all ARBs with metadata', () => {
  const box = sandbox();
  try {
    seedPrune(box);
    const obsoleteFile = writeObsolete(box, {
      keys: ['teamMembers'],
      patterns: ['shared[A-Z]\\w*', 'workspace\\w*', 'team'],
    });
    const options = { l10nDir: box.l10nDir, libDir: box.libDir, obsoleteFile, pendingDir: box.pendingDir };

    const dry = prune({ ...options, dryRun: true });
    assert.deepEqual(dry.removable, ['sharedInstall', 'teamMembers', 'workspaceName']);
    assert.deepEqual(dry.stillReferenced, ['sharedInstallHint']);
    assert.equal(dry.written, false);
    assert.ok('teamMembers' in arb(box, 'en'));

    const result = prune(options);
    assert.ok(result.written);
    for (const locale of ['en', 'ur', 'ar']) {
      assert.deepEqual(
        Object.keys(arb(box, locale)),
        ['@@locale', 'sharedInstallHint', 'keepMe', 'unusedOne', 'teamLabelGeneric'],
      );
    }
    assert.deepEqual(result.unusedNotListed, ['unusedOne']);
  } finally {
    cleanup(box);
  }
});

test('prune keeps listed keys that a pending file defines and anchors patterns to the whole key', () => {
  const box = sandbox();
  try {
    seedPrune(box);
    writePending(box, 'roster.json', pendingEntry('workspaceName', 'Name', 'نام', 'اسم'));
    const obsoleteFile = writeObsolete(box, { patterns: ['team', 'workspace'] });
    const result = prune({
      l10nDir: box.l10nDir, libDir: box.libDir, obsoleteFile, pendingDir: box.pendingDir,
    });
    assert.deepEqual(result.removable, []);
    assert.deepEqual(result.protectedListed, []);
    assert.ok('teamMembers' in arb(box, 'en'));

    const wide = writeObsolete(box, { patterns: ['workspace\\w*'] });
    const protectedRun = prune({
      l10nDir: box.l10nDir, libDir: box.libDir, obsoleteFile: wide, pendingDir: box.pendingDir,
    });
    assert.deepEqual(protectedRun.protectedListed, ['workspaceName']);
    assert.ok('workspaceName' in arb(box, 'en'));
  } finally {
    cleanup(box);
  }
});

test('prune --report lists referenced obsolete and unused unlisted keys without writing', () => {
  const box = sandbox();
  try {
    seedPrune(box);
    const obsoleteFile = writeObsolete(box, { keys: ['teamMembers'], patterns: ['sharedInstall\\w*'] });
    const before = readArbFile(box, 'en');
    const result = runCli('prune_obsolete_l10n.js', [
      '--report', '--l10n-dir', box.l10nDir, '--lib-dir', box.libDir, '--obsolete', obsoleteFile,
    ]);
    assert.equal(result.status, 0, result.stderr);
    assert.match(result.stdout, /still referenced in lib\/ \(1\):\s+sharedInstallHint/);
    assert.match(result.stdout, /not listed as obsolete \(2\):\s+unusedOne\s+workspaceName/);
    assert.equal(readArbFile(box, 'en'), before);
  } finally {
    cleanup(box);
  }
});

test('prune fails on a malformed obsolete list', () => {
  const box = sandbox();
  try {
    const obsoleteFile = writeObsolete(box, { keys: ['Not_Camel'] });
    const result = runCli('prune_obsolete_l10n.js', [
      '--l10n-dir', box.l10nDir, '--lib-dir', box.libDir, '--obsolete', obsoleteFile,
    ]);
    assert.equal(result.status, 1);
    assert.match(result.stderr, /invalid key name/);
  } finally {
    cleanup(box);
  }
});

test('shipped obsolete list is valid and only names real, non-generic keys', () => {
  const list = JSON.parse(fs.readFileSync(path.join(scriptsDir, 'l10n_obsolete_keys.json'), 'utf8'));
  const generic = ['pending', 'approved', 'rejected', 'markAsPaid', 'unpaid', 'paid', 'technician', 'technicians', 'jobs', 'companies', 'settings', 'reports', 'today'];
  assert.ok(list.keys.length > 0 && list.patterns.length > 0);
  for (const key of list.keys) assert.ok(!generic.includes(key), `${key} is generic`);
  for (const pattern of list.patterns) {
    const re = new RegExp(`^(?:${pattern})$`);
    for (const key of generic) assert.ok(!re.test(key), `${pattern} matches generic ${key}`);
  }
});
