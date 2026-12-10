const fs = require('fs');
const path = require('path');
const {validateWorkQueue} = require('./work_queue_validator');

const repoRoot = path.resolve(__dirname, '../..');
const failures = [];

function read(relativePath) {
  const filePath = path.join(repoRoot, relativePath);
  if (!fs.existsSync(filePath)) {
    failures.push(`${relativePath}: file not found`);
    return '';
  }
  return fs.readFileSync(filePath, 'utf8');
}

function requireMatch(content, pattern, description) {
  if (!pattern.test(content)) failures.push(description);
}

function escapeRegex(value) {
  return value.replace(/[.*+?^${}()|[\]\\]/g, '\\$&');
}

const requiredGovernanceFiles = [
  '.github/copilot-instructions.md',
  '.github/instructions/governance.instructions.md',
  '.github/agents/governance-coordinator.agent.md',
  '.github/skills/governance-change-control/SKILL.md',
  '.github/skills/prompt-intake/SKILL.md',
  '.github/prompts/governance-remediation.prompt.md',
  'docs/governance/WORK_QUEUE.json',
  'docs/governance/FEATURE_TEST_MATRIX.json',
  'scripts/tests/work_queue_validator.js',
  'scripts/tests/work_queue_validator.test.js',
  'scripts/tests/feature_test_matrix_validator.js',
  'scripts/tests/feature_test_matrix_validator.test.js',
  'scripts/tests/feature_test_matrix_check.js',
  'scripts/tests/coverage_scope_contract.test.js',
  'docs/governance/MODERNIZATION_GOVERNANCE.md',
  'docs/governance/DECISION_REGISTER.md',
  'docs/governance/CUSTOMIZATION_CATALOG.md',
  'docs/governance/ZERO_TOLERANCE_SIGNOFF.md',
  'REGRESSION_REGISTRY.md',
  '.github/instructions/release-surface-sync.instructions.md',
  'scripts/tests/release_install_policy.test.js',
];

for (const relativePath of requiredGovernanceFiles) {
  const content = read(relativePath);
  if (content.trim().length === 0) {
    failures.push(`${relativePath}: required governance file is empty`);
  }
}

const workspaceInstructions = read('.github/copilot-instructions.md');
requireMatch(
  workspaceInstructions,
  /\[prompt-intake workflow\]\(skills\/prompt-intake\/SKILL\.md\)/,
  '.github/copilot-instructions.md: prompt-intake workflow is not linked',
);

const promptDirectory = path.join(repoRoot, '.github', 'prompts');
if (fs.existsSync(promptDirectory)) {
  for (const entry of fs.readdirSync(promptDirectory, {withFileTypes: true})) {
    if (!entry.isFile() || !entry.name.endsWith('.prompt.md')) continue;
    const relativePath = `.github/prompts/${entry.name}`;
    const content = read(relativePath);
    if (!/^---\r?\n[\s\S]*?^description:\s*.+\r?\n[\s\S]*?^---\s*$/m.test(content)) {
      failures.push(`${relativePath}: missing description in YAML frontmatter`);
    }
    if (!content.includes('../skills/prompt-intake/SKILL.md')) {
      failures.push(`${relativePath}: must link the prompt-intake workflow`);
    }
  }
}

const decisionRegister = read('docs/governance/DECISION_REGISTER.md');
const decisionIds = Array.from(
  decisionRegister.matchAll(/^### (D-\d{3}) — /gm),
  (match) => match[1],
);
if (decisionIds.length === 0) {
  failures.push('DECISION_REGISTER.md: no stable decision IDs found');
}
if (new Set(decisionIds).size !== decisionIds.length) {
  failures.push('DECISION_REGISTER.md: duplicate decision IDs found');
}
for (const section of decisionRegister.split(/^### D-\d{3} — /gm).slice(1)) {
  for (const field of ['Status', 'Decision owner', 'Evidence', 'Guard']) {
    if (!new RegExp(`^- \\*\\*${field}:\\*\\*`, 'm').test(section)) {
      failures.push(`DECISION_REGISTER.md: decision is missing ${field}`);
    }
  }
}

const workQueuePath = 'docs/governance/WORK_QUEUE.json';
const workQueueContent = read(workQueuePath);
if (workQueueContent.trim().length > 0) {
  try {
    const workQueue = JSON.parse(workQueueContent);
    failures.push(
      ...validateWorkQueue(workQueue, decisionIds)
        .map((failure) => `${workQueuePath}: ${failure}`),
    );
  } catch (error) {
    failures.push(`${workQueuePath}: invalid JSON (${error.message})`);
  }
}

const regressionRegistry = read('REGRESSION_REGISTRY.md');
const regressionIds = Array.from(
  regressionRegistry.matchAll(/^\| (REG-\d{3}) \|/gm),
  (match) => match[1],
);
if (new Set(regressionIds).size !== regressionIds.length) {
  failures.push('REGRESSION_REGISTRY.md: duplicate regression IDs found');
}

const auditIndexPath = 'docs/audits/README.md';
const auditIndex = read(auditIndexPath);
for (const match of auditIndex.matchAll(/\]\(([^)]+)\)/g)) {
  const target = match[1].split('#')[0];
  if (!target || /^[a-z][a-z0-9+.-]*:/i.test(target)) continue;
  const resolvedTarget = path.resolve(path.dirname(path.join(repoRoot, auditIndexPath)), target);
  if (!fs.existsSync(resolvedTarget)) {
    failures.push(`${auditIndexPath}: broken local link ${target}`);
  }
}

const pubspec = read('pubspec.yaml');
const versionMatch = pubspec.match(/^version:\s*([^\r\n]+)/m);
if (!versionMatch) {
  failures.push('pubspec.yaml: version field not found');
  process.exitCode = 1;
} else {
  const fullVersion = versionMatch[1].trim();
  const separator = fullVersion.indexOf('+');
  const versionName = separator >= 0
    ? fullVersion.slice(0, separator)
    : fullVersion;

  const changelog = read('CHANGELOG.md');
  requireMatch(
    changelog,
    new RegExp(`^## ${escapeRegex(fullVersion)}$`, 'm'),
    `CHANGELOG.md: missing ## ${fullVersion} entry`,
  );

  const blueprint = read('MASTER_BLUEPRINT.md');
  requireMatch(
    blueprint,
    new RegExp(`Current app version:\\s*${escapeRegex(fullVersion)}`),
    `MASTER_BLUEPRINT.md: Current app version is not ${fullVersion}`,
  );

  const prd = read('docs/PRD.md');
  requireMatch(
    prd,
    new RegExp(`\\*\\*Version:\\*\\*\\s*${escapeRegex(fullVersion)}`),
    `docs/PRD.md: version is not ${fullVersion}`,
  );

  const sessionLog = read('SESSION_LOG.md');
  requireMatch(
    sessionLog,
    new RegExp(escapeRegex(fullVersion)),
    `SESSION_LOG.md: no entry mentions ${fullVersion}`,
  );

  const whatsNew = read('lib/core/widgets/whats_new_dialog.dart');
  requireMatch(
    whatsNew,
    new RegExp(`['"]${escapeRegex(versionName)}['"]\\s*:`),
    `whats_new_dialog.dart: missing ${versionName} changelog key`,
  );

  // The changelog maps versionName to a list of WhatsNewEntry(icon, en, ur, ar).
  const versionBlock = whatsNew.match(
    new RegExp(`['"]${escapeRegex(versionName)}['"]\\s*:\\s*\\[([\\s\\S]*?)\\n  \\],`),
  );
  for (const locale of ['en', 'ur', 'ar']) {
    if (!versionBlock || !new RegExp(`\\b${locale}\\s*:\\s*['"]`).test(versionBlock[1])) {
      failures.push(`whats_new_dialog.dart: ${versionName} lacks ${locale} changelog coverage`);
    }
  }
}

if (failures.length > 0) {
  console.error('Governance synchronization check failed:');
  for (const failure of failures) console.error(`- ${failure}`);
  process.exitCode = 1;
} else {
  console.log('Governance synchronization check passed.');
}
