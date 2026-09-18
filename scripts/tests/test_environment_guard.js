const fs = require('fs');
const path = require('path');

const root = path.resolve(__dirname, '..', '..');
const roots = [path.join(root, 'test'), path.join(root, 'scripts', 'tests')];
const forbidden = [
  /actechs-d415e/i,
  /firebaseio\.com/i,
  /googleapis\.com/i,
];

function filesIn(directory) {
  return fs.readdirSync(directory, {withFileTypes: true}).flatMap((entry) => {
    const entryPath = path.join(directory, entry.name);
    if (entry.isDirectory()) return filesIn(entryPath);
    return /\.(dart|js)$/.test(entry.name) ? [entryPath] : [];
  });
}

const violations = [];
for (const directory of roots) {
  for (const file of filesIn(directory)) {
    if (file === __filename) continue;
    const lines = fs.readFileSync(file, 'utf8').split(/\r?\n/);
    lines.forEach((line, index) => {
      if (forbidden.some((pattern) => pattern.test(line))) {
        violations.push(`${path.relative(root, file)}:${index + 1}`);
      }
    });
  }
}

if (violations.length > 0) {
  console.error('FAIL: tests reference production Firebase endpoints or project identifiers:');
  violations.forEach((violation) => console.error(`  ${violation}`));
  process.exit(1);
}

console.log('PASS: test sources contain no production Firebase endpoint references.');