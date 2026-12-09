// Solo-model structural gates (D-008, docs/governance/SOLO_CONTRACT.md).
//
// 1. owner-paths     — Firestore access in lib/ goes through OwnerPaths:
//                      no root-level collection(...) other than `users`,
//                      no collectionGroup(...), no string-literal collection names.
// 2. role-words      — no admin/supervisor/approval/workspace/tenant language in
//                      lib/ Dart or the ARB files.
// 3. deleted-names   — no reference to collections/doc ids removed by the pivot.
// 4. floating-bar    — a floating-bar widget test exists under test/.
//
// Exceptions live in scripts/tests/solo_gates_allowlist.json (path prefixes that
// are never scanned, plus per-file pattern exceptions that need a reason).
//
// Usage: node scripts/tests/solo_gates.js [--only=owner-paths,role-words,...]
const fs = require('fs');
const path = require('path');

const repoRoot = path.resolve(__dirname, '..', '..');
const allowlistPath = path.join(__dirname, 'solo_gates_allowlist.json');
const allowlist = fs.existsSync(allowlistPath)
  ? JSON.parse(fs.readFileSync(allowlistPath, 'utf8'))
  : {ignorePathPrefixes: [], exceptions: []};

const onlyArg = process.argv.find((arg) => arg.startsWith('--only='));
const only = onlyArg ? new Set(onlyArg.slice('--only='.length).split(',')) : null;

const generatedDart = [/\.g\.dart$/, /\.freezed\.dart$/, /^lib\/l10n\/app_localizations.*\.dart$/];

function walk(dir, predicate, out = []) {
  if (!fs.existsSync(dir)) return out;
  for (const entry of fs.readdirSync(dir, {withFileTypes: true})) {
    const full = path.join(dir, entry.name);
    if (entry.isDirectory()) walk(full, predicate, out);
    else if (predicate(full)) out.push(full);
  }
  return out;
}

function rel(file) {
  return path.relative(repoRoot, file).split(path.sep).join('/');
}

function isIgnored(relative) {
  return (allowlist.ignorePathPrefixes || []).some((prefix) => relative.startsWith(prefix));
}

function isExcepted(relative, text) {
  return (allowlist.exceptions || []).some(
    (exception) =>
      exception.file === relative && new RegExp(exception.pattern).test(text),
  );
}

const dartFiles = walk(path.join(repoRoot, 'lib'), (file) => file.endsWith('.dart'))
  .map((file) => ({file, relative: rel(file)}))
  .filter(({relative}) => !generatedDart.some((pattern) => pattern.test(relative)))
  .filter(({relative}) => relative !== 'lib/firebase_options.dart')
  .filter(({relative}) => !isIgnored(relative));

const arbFiles = walk(path.join(repoRoot, 'lib', 'l10n'), (file) => file.endsWith('.arb'))
  .map((file) => ({file, relative: rel(file)}))
  .filter(({relative}) => !isIgnored(relative));

// Replaces comments with blanks of the same length so offsets/line numbers hold.
function blankComments(source) {
  return source
    .replace(/\/\*[\s\S]*?\*\//g, (match) => match.replace(/[^\n]/g, ' '))
    .replace(/\/\/[^\n]*/g, (match) => ' '.repeat(match.length));
}

function lineOf(text, index) {
  return text.slice(0, index).split('\n').length;
}

function scan(files, regex, {stripComments = false, describe}) {
  const hits = [];
  for (const {file, relative} of files) {
    const raw = fs.readFileSync(file, 'utf8');
    const text = stripComments ? blankComments(raw) : raw;
    for (const match of text.matchAll(regex)) {
      if (isExcepted(relative, match[0])) continue;
      hits.push(`${relative}:${lineOf(text, match.index)}  ${describe(match)}`);
    }
  }
  return hits;
}

const gates = [];

gates.push({
  name: 'owner-paths',
  title: 'Firestore access uses OwnerPaths (no root-level data collections)',
  run() {
    const rootReceiver =
      '(?:FirebaseFirestore\\.instance|\\b_?(?:firestore|db|instance|firebaseFirestore))';
    const rootCollection = new RegExp(
      `${rootReceiver}\\s*\\.\\s*collection\\s*\\(\\s*([^)]*?)\\s*\\)`,
      'g',
    );
    const hits = scan(dartFiles, rootCollection, {
      stripComments: true,
      describe: (match) => `root collection(${match[1]})`,
    }).filter((hit) => !/collection\(AppConstants\.usersCollection\)$/.test(hit));
    hits.push(
      ...scan(dartFiles, /\.\s*collectionGroup\s*\(/g, {
        stripComments: true,
        describe: () => 'collectionGroup() is not allowed (owner subtree only)',
      }),
    );
    hits.push(
      ...scan(dartFiles, /\.\s*collection\s*\(\s*['"][^'"]*['"]\s*\)/g, {
        stripComments: true,
        describe: (match) => `string-literal collection name ${match[0].trim()}`,
      }),
    );
    return hits;
  },
});

const roleWord = new RegExp(
  '(?:(?<![A-Za-z])(?:admin|supervisor|approval|workspace|tenant|superadmin)' +
    '|(?:Admin|Supervisor|Approval|Workspace|Tenant|Superadmin)' +
    '|ADMIN|SUPERVISOR|APPROVAL|WORKSPACE|TENANT)s?(?![a-z])',
  'g',
);

gates.push({
  name: 'role-words',
  title: 'No role language (admin/supervisor/approval/workspace/tenant) in lib/',
  run() {
    const describe = (match) => `role word "${match[0]}"`;
    return [
      ...scan(dartFiles, roleWord, {describe}),
      ...scan(arbFiles, roleWord, {describe}),
    ];
  },
});

const deletedLiterals = [
  'workspaces',
  'app_settings',
  'shared_install_aggregates',
  'daily_invoice_assignments',
  'role_history',
  'month_closures',
  'approval_config',
  'company_branding',
];
const deletedIdentifiers = [
  'workspacesCollection',
  'appSettingsCollection',
  'sharedInstallAggregatesCollection',
  'dailyInvoiceAssignmentsCollection',
  'userRoleHistorySubCollection',
  'approvalConfigDocId',
  'monthClosuresDocId',
  'companyBrandingDocId',
];

gates.push({
  name: 'deleted-names',
  title: 'No reference to collections or doc ids deleted by the solo pivot',
  run() {
    const literal = new RegExp(`['"](?:${deletedLiterals.join('|')})['"]`, 'g');
    const identifier = new RegExp(`\\b(?:${deletedIdentifiers.join('|')})\\b`, 'g');
    const describe = (match) => `deleted name ${match[0]}`;
    return [
      ...scan(dartFiles, literal, {stripComments: true, describe}),
      ...scan(dartFiles, identifier, {stripComments: true, describe}),
    ];
  },
});

gates.push({
  name: 'floating-bar',
  title: 'Floating navigation bar widget test is present',
  run() {
    const tests = walk(path.join(repoRoot, 'test'), (file) => /floating.*\.dart$/i.test(file))
      .filter((file) => /\btestWidgets\s*\(/.test(fs.readFileSync(file, 'utf8')));
    return tests.length > 0
      ? []
      : ['no test/**/*floating*.dart file containing testWidgets(...) was found'];
  },
});

let failed = false;
for (const gate of gates) {
  if (only && !only.has(gate.name)) continue;
  const hits = gate.run();
  if (hits.length === 0) {
    console.log(`PASS  ${gate.name} — ${gate.title}`);
    continue;
  }
  failed = true;
  console.error(`FAIL  ${gate.name} — ${gate.title}`);
  for (const hit of hits.slice(0, 40)) console.error(`  ${hit}`);
  if (hits.length > 40) console.error(`  ... and ${hits.length - 40} more`);
}

process.exit(failed ? 1 : 0);
