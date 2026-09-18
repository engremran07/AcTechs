const fs = require('fs');
const path = require('path');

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

  for (const locale of ['en', 'ur', 'ar']) {
    const localeBlock = whatsNew.match(
      new RegExp(`['"]${escapeRegex(versionName)}['"]\\s*:\\s*\\{([\\s\\S]*?)\\n\\s*\\},`),
    );
    if (!localeBlock || !new RegExp(`['"]${locale}['"]\\s*:`).test(localeBlock[1])) {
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
