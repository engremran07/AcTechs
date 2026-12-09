const TASK_ID_PATTERN = /^[a-z0-9]+(?:-[a-z0-9]+)*$/;
const PRIORITIES = new Set(['P0', 'P1', 'P2']);
const STATUSES = new Set(['pending', 'in_progress', 'blocked', 'done']);

function validateWorkQueue(workQueue, decisionIds) {
  const failures = [];
  if (!workQueue || workQueue.schemaVersion !== 1 || !Array.isArray(workQueue.tasks)) {
    return ['unsupported schema or missing tasks array'];
  }

  const taskIds = new Set();
  for (const task of workQueue.tasks) {
    if (!task || typeof task !== 'object' || Array.isArray(task)) {
      failures.push('each task must be an object');
      continue;
    }

    const taskId = typeof task.id === 'string' ? task.id : '<unknown>';
    if (!TASK_ID_PATTERN.test(taskId)) {
      failures.push(`task ${taskId} has an invalid kebab-case id`);
    } else if (taskIds.has(taskId)) {
      failures.push(`duplicate task id ${taskId}`);
    } else {
      taskIds.add(taskId);
    }
    if (typeof task.title !== 'string' || task.title.trim() === '') {
      failures.push(`task ${taskId} has no title`);
    }
    if (!PRIORITIES.has(task.priority)) {
      failures.push(`task ${taskId} has invalid priority`);
    }
    if (!STATUSES.has(task.status)) {
      failures.push(`task ${taskId} has invalid status`);
    }
    if (typeof task.source !== 'string' || task.source.trim() === '') {
      failures.push(`task ${taskId} has no source`);
    }
    if (!Array.isArray(task.acceptanceCriteria) || task.acceptanceCriteria.length === 0) {
      failures.push(`task ${taskId} has no acceptance criteria`);
    }
    if (!Array.isArray(task.dependsOn) ||
        !Array.isArray(task.relatedDecisions) ||
        !Array.isArray(task.validation)) {
      failures.push(`task ${taskId} has invalid link fields`);
    }
    if (task.status === 'blocked' &&
        (typeof task.blocker !== 'string' || task.blocker.trim() === '')) {
      failures.push(`blocked task ${taskId} needs a blocker`);
    }
  }

  const taskById = new Map(
    workQueue.tasks
      .filter((task) => task && typeof task.id === 'string')
      .map((task) => [task.id, task]),
  );
  for (const task of taskById.values()) {
    for (const dependencyId of Array.isArray(task.dependsOn) ? task.dependsOn : []) {
      if (!taskById.has(dependencyId)) {
        failures.push(`${task.id} depends on missing task ${dependencyId}`);
      }
      if (dependencyId === task.id) {
        failures.push(`${task.id} cannot depend on itself`);
      }
    }
    for (const decisionId of Array.isArray(task.relatedDecisions) ? task.relatedDecisions : []) {
      if (!decisionIds.includes(decisionId)) {
        failures.push(`${task.id} references missing decision ${decisionId}`);
      }
    }
  }

  const visitedTasks = new Set();
  const activeTasks = new Set();
  function visitTask(taskId) {
    if (activeTasks.has(taskId)) {
      failures.push(`dependency cycle includes ${taskId}`);
      return;
    }
    if (visitedTasks.has(taskId)) return;
    activeTasks.add(taskId);
    const dependencies = taskById.get(taskId)?.dependsOn;
    for (const dependencyId of Array.isArray(dependencies) ? dependencies : []) {
      if (taskById.has(dependencyId)) visitTask(dependencyId);
    }
    activeTasks.delete(taskId);
    visitedTasks.add(taskId);
  }
  for (const taskId of taskById.keys()) visitTask(taskId);

  return failures;
}

module.exports = {validateWorkQueue};
