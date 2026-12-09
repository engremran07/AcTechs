const test = require('node:test');
const assert = require('node:assert/strict');
const {validateFeatureTestMatrix} = require('./feature_test_matrix_validator');

const exists = (file) => file === 'test/example_test.dart' || file === 'scripts/example_rules_test.js';
function matrix(overrides = {}) {
  return {
    schemaVersion: 1,
    features: [{
      id: 'example-feature',
      feature: 'Example feature',
      boundary: 'firebase',
      status: 'covered',
      tests: ['test/example_test.dart'],
      emulatorTests: ['scripts/example_rules_test.js'],
      ...overrides,
    }],
    selectedUserStories: [{story: 'Example story.', featureId: 'example-feature'}],
  };
}

test('accepts a fully evidenced Firebase feature and matching user story', () => {
  assert.deepEqual(
    validateFeatureTestMatrix(matrix(), ['Example feature'], exists),
    [],
  );
});

test('requires a feature-specific emulator reference for covered Firebase features', () => {
  const failures = validateFeatureTestMatrix(
    matrix({emulatorTests: []}),
    ['Example feature'],
    exists,
  );
  assert.ok(failures.includes('covered Firebase feature example-feature needs emulator-test evidence'));
});

test('strict release mode blocks partial and missing feature coverage', () => {
  const failures = validateFeatureTestMatrix(
    matrix({status: 'partial', gap: 'Needs an additional scenario.'}),
    ['Example feature'],
    exists,
    {strictCoverage: true},
  );
  assert.ok(failures.includes('release blocked: example-feature has partial test coverage'));
});

test('rejects missing tests, broken paths, and unreported coverage gaps', () => {
  const failures = validateFeatureTestMatrix(
    matrix({status: 'partial', tests: ['test/missing_test.dart'], emulatorTests: [], gap: ''}),
    ['Example feature'],
    exists,
  );
  assert.ok(failures.includes('feature example-feature references missing test path test/missing_test.dart'));
  assert.ok(failures.includes('incomplete feature example-feature needs a specific coverage gap'));
});

test('requires exact inventory parity with the PRD and valid story links', () => {
  const candidate = matrix();
  candidate.selectedUserStories[0].featureId = 'unknown-feature';
  const failures = validateFeatureTestMatrix(candidate, ['Another feature'], exists);
  assert.ok(failures.includes('PRD feature is missing from matrix: Another feature'));
  assert.ok(failures.includes('matrix feature is not in PRD inventory: Example feature'));
  assert.ok(failures.includes('selected user story 1 references missing feature unknown-feature'));
});
