const ID_PATTERN = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
const STATUSES = new Set(['covered', 'partial', 'missing', 'not-shipped']);
const BOUNDARIES = new Set(['firebase', 'local', 'runtime', 'external-provider', 'not-shipped']);

function validateFeatureTestMatrix(
  matrix,
  prdFeatures,
  pathExists,
  {strictCoverage = false} = {},
) {
  const failures = [];
  if (!matrix || matrix.schemaVersion !== 1 || !Array.isArray(matrix.features)) {
    return ['unsupported schema or missing features array'];
  }

  const ids = new Set();
  const names = new Set();
  for (const feature of matrix.features) {
    if (!feature || typeof feature !== 'object' || Array.isArray(feature)) {
      failures.push('each feature must be an object');
      continue;
    }

    const id = typeof feature.id === 'string' ? feature.id : '<unknown>';
    if (!ID_PATTERN.test(id)) failures.push(`feature ${id} has an invalid kebab-case id`);
    if (ids.has(id)) failures.push(`duplicate feature id ${id}`);
    ids.add(id);

    const name = typeof feature.feature === 'string' ? feature.feature.trim() : '';
    if (name.length === 0) failures.push(`feature ${id} has no PRD feature name`);
    if (names.has(name)) failures.push(`duplicate PRD feature name ${name}`);
    names.add(name);

    if (!STATUSES.has(feature.status)) failures.push(`feature ${id} has invalid status`);
    if (!BOUNDARIES.has(feature.boundary)) failures.push(`feature ${id} has invalid boundary`);
    if (!Array.isArray(feature.tests) || !Array.isArray(feature.emulatorTests)) {
      failures.push(`feature ${id} must have tests and emulatorTests arrays`);
      continue;
    }
    if (feature.status === 'covered' && feature.tests.length === 0) {
      failures.push(`covered feature ${id} needs behavior-test evidence`);
    }
    if (feature.status === 'covered' && feature.boundary === 'firebase' &&
        feature.emulatorTests.length === 0) {
      failures.push(`covered Firebase feature ${id} needs emulator-test evidence`);
    }
    if (feature.status === 'partial' && feature.tests.length === 0) {
      failures.push(`partial feature ${id} needs existing test evidence`);
    }
    if (feature.status !== 'covered' && feature.status !== 'not-shipped' &&
        (typeof feature.gap !== 'string' || feature.gap.trim().length === 0)) {
      failures.push(`incomplete feature ${id} needs a specific coverage gap`);
    }

    for (const testPath of [...feature.tests, ...feature.emulatorTests]) {
      if (typeof testPath !== 'string' || !pathExists(testPath)) {
        failures.push(`feature ${id} references missing test path ${testPath}`);
      }
    }
  }

  const expectedNames = new Set(prdFeatures);
  for (const name of expectedNames) {
    if (!names.has(name)) failures.push(`PRD feature is missing from matrix: ${name}`);
  }
  for (const name of names) {
    if (!expectedNames.has(name)) failures.push(`matrix feature is not in PRD inventory: ${name}`);
  }

  const featureIds = new Set(matrix.features.map((feature) => feature?.id));
  if (strictCoverage) {
    for (const feature of matrix.features) {
      if (feature?.status === 'partial' || feature?.status === 'missing') {
        failures.push(
          `release blocked: ${feature.id} has ${feature.status} test coverage`,
        );
      }
    }
  }
  if (!Array.isArray(matrix.selectedUserStories)) {
    failures.push('selectedUserStories must be an array');
  } else {
    for (const [index, story] of matrix.selectedUserStories.entries()) {
      if (typeof story?.story !== 'string' || story.story.trim().length === 0) {
        failures.push(`selected user story ${index + 1} has no description`);
      }
      if (!featureIds.has(story?.featureId)) {
        failures.push(`selected user story ${index + 1} references missing feature ${story?.featureId}`);
      }
    }
  }

  return failures;
}

module.exports = {validateFeatureTestMatrix};
