const fs = require('fs');
const path = require('path');
const {validateFeatureTestMatrix} = require('./feature_test_matrix_validator');

const repoRoot = path.resolve(__dirname, '../..');
const matrixPath = path.join(repoRoot, 'docs/governance/FEATURE_TEST_MATRIX.json');
const prdPath = path.join(repoRoot, 'docs/PRD.md');

try {
  const matrix = JSON.parse(fs.readFileSync(matrixPath, 'utf8'));
  const prd = fs.readFileSync(prdPath, 'utf8');
  const featureSection = prd.split(/^## 4\./m)[0];
  const prdFeatures = Array.from(
    featureSection.matchAll(/^\|\s*([^|]+?)\s*\|\s*(?:✅|❌|🟡)/gm),
    (match) => match[1].trim(),
  );
  const failures = validateFeatureTestMatrix(
    matrix,
    prdFeatures,
    (testPath) => fs.existsSync(path.resolve(repoRoot, testPath)),
    {strictCoverage: process.argv.includes('--strict')},
  );

  if (failures.length > 0) {
    console.error('Feature test matrix validation failed:');
    for (const failure of failures) console.error(`- ${failure}`);
    process.exitCode = 1;
  } else {
    const counts = matrix.features.reduce((result, feature) => {
      result[feature.status] = (result[feature.status] || 0) + 1;
      return result;
    }, {});
    console.log(
      `Feature test matrix validated: ${matrix.features.length} PRD features; ` +
      `${counts.covered || 0} covered, ${counts.partial || 0} partial, ` +
      `${counts.missing || 0} missing, ${counts['not-shipped'] || 0} not shipped.`,
    );
    const open = matrix.features.filter(
      (feature) => feature.status === 'partial' || feature.status === 'missing',
    );
    if (open.length > 0) {
      console.log(`Coverage gaps remain for ${open.length} features; see ${path.relative(repoRoot, matrixPath)}.`);
    }
  }
} catch (error) {
  console.error(`Feature test matrix could not be read: ${error.message}`);
  process.exitCode = 1;
}
