const assert = require('node:assert/strict');
const test = require('node:test');

const {validateWorkQueue} = require('./work_queue_validator');

function queueWith(tasks) {
  return {schemaVersion: 1, tasks};
}

function task(id, overrides = {}) {
  return {
    id,
    title: `Task ${id}`,
    priority: 'P1',
    status: 'pending',
    source: 'Test request',
    acceptanceCriteria: ['A measurable outcome exists'],
    dependsOn: [],
    relatedDecisions: [],
    validation: ['Focused test'],
    ...overrides,
  };
}

test('accepts a valid queue and known dependency links', () => {
  const queue = queueWith([
    task('base-task'),
    task('dependent-task', {
      dependsOn: ['base-task'],
      relatedDecisions: ['D-001'],
    }),
  ]);

  assert.deepEqual(validateWorkQueue(queue, ['D-001']), []);
});

test('rejects duplicate IDs, missing dependencies, and invalid decisions', () => {
  const queue = queueWith([
    task('repeated-task'),
    task('repeated-task', {
      dependsOn: ['missing-task'],
      relatedDecisions: ['D-999'],
    }),
  ]);

  const failures = validateWorkQueue(queue, ['D-001']);
  assert.ok(failures.some((failure) => failure.includes('duplicate task id')));
  assert.ok(failures.some((failure) => failure.includes('missing task')));
  assert.ok(failures.some((failure) => failure.includes('missing decision')));
});

test('rejects cycles and blocked tasks without an explanation', () => {
  const queue = queueWith([
    task('first-task', {status: 'blocked', dependsOn: ['second-task']}),
    task('second-task', {dependsOn: ['first-task']}),
  ]);

  const failures = validateWorkQueue(queue, []);
  assert.ok(failures.some((failure) => failure.includes('dependency cycle')));
  assert.ok(failures.some((failure) => failure.includes('needs a blocker')));
});

test('rejects unsupported schemas and missing acceptance criteria', () => {
  assert.ok(
    validateWorkQueue({schemaVersion: 2, tasks: []}, []).some(
      (failure) => failure.includes('unsupported schema'),
    ),
  );
  assert.ok(
    validateWorkQueue(
      queueWith([task('incomplete-task', {acceptanceCriteria: []})]),
      [],
    ).some((failure) => failure.includes('no acceptance criteria')),
  );
});
