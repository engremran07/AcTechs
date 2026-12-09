const crypto = require('node:crypto');
const fs = require('node:fs');
const path = require('node:path');
const os = require('node:os');
const {execFileSync} = require('node:child_process');
const {once} = require('node:events');
const readline = require('node:readline');
const {
  applicationDefault,
  deleteApp,
  initializeApp,
} = require('firebase-admin/app');
const {
  getAuth,
} = require('firebase-admin/auth');
const {
  FieldPath,
  GeoPoint,
  Timestamp,
  getFirestore,
} = require('firebase-admin/firestore');

const REPOSITORY_ROOT = path.resolve(__dirname, '..', '..');
const PRODUCTION_PROJECT = 'actechs-d415e';
const DEMO_PROJECT = 'demo-actechs-cutover';
const FORMAT_TAG = '__acTechsBackupType';
const FIRESTORE_FILE = 'firestore.ndjson';
const AUTH_FILE = 'auth-users.json';
const MANIFEST_FILE = 'manifest.json';
const PAGE_SIZE = 200;
const BATCH_SIZE = 300;

function assertProductionExport(options) {
  if (options.project !== PRODUCTION_PROJECT ||
      options['confirm-production-export'] !== PRODUCTION_PROJECT) {
    throw new Error(
      `Production export requires --project and --confirm-production-export ${PRODUCTION_PROJECT}.`,
    );
  }
}

function assertDemoEmulators(projectId, env = process.env) {
  if (projectId !== DEMO_PROJECT) {
    throw new Error(`Emulator operation requires --project ${DEMO_PROJECT}.`);
  }
  for (const [name, endpoint] of [
    ['FIRESTORE_EMULATOR_HOST', env.FIRESTORE_EMULATOR_HOST],
    ['FIREBASE_AUTH_EMULATOR_HOST', env.FIREBASE_AUTH_EMULATOR_HOST],
  ]) {
    if (!endpoint || !/^(localhost|127\.0\.0\.1|\[::1\]):\d{2,5}$/.test(endpoint)) {
      throw new Error(`${name} must point to a loopback emulator; refusing remote access.`);
    }
  }
}

function assertOutsideRepository(directory) {
  const resolved = path.resolve(directory);
  const relative = path.relative(REPOSITORY_ROOT, resolved);
  if (relative === '' || (!relative.startsWith(`..${path.sep}`) && relative !== '..' && !path.isAbsolute(relative))) {
    throw new Error('Backup output must be outside the repository.');
  }
  return resolved;
}

function defaultBackupRoot() {
  const base = process.env.LOCALAPPDATA || path.join(os.homedir(), 'AppData', 'Local');
  return path.join(base, 'AcTechs', 'backups');
}

function assertPrivateBackupRoot(directory) {
  const resolved = assertOutsideRepository(directory);
  const localRoot = path.resolve(
    process.env.LOCALAPPDATA || path.join(os.homedir(), 'AppData', 'Local'),
  );
  const relative = path.relative(localRoot, resolved);
  if (relative === '..' || relative.startsWith(`..${path.sep}`) || path.isAbsolute(relative)) {
    throw new Error('Production backup output must remain under the current user local application data folder.');
  }
  return resolved;
}

function encodeFirestoreValue(value) {
  if (value instanceof Timestamp) {
    return {[FORMAT_TAG]: 'timestamp', seconds: value.seconds, nanoseconds: value.nanoseconds};
  }
  if (value instanceof GeoPoint) {
    return {[FORMAT_TAG]: 'geoPoint', latitude: value.latitude, longitude: value.longitude};
  }
  if (value && typeof value.toUint8Array === 'function') {
    const bytes = value.toUint8Array();
    if (!(bytes instanceof Uint8Array)) throw new Error('Firestore bytes value is invalid.');
    return {[FORMAT_TAG]: 'bytes', base64: Buffer.from(bytes).toString('base64')};
  }
  if (Buffer.isBuffer(value) || value instanceof Uint8Array) {
    return {[FORMAT_TAG]: 'bytes', base64: Buffer.from(value).toString('base64')};
  }
  if (value && typeof value.path === 'string' &&
      typeof value.get === 'function' && typeof value.collection === 'function') {
    return {[FORMAT_TAG]: 'reference', path: value.path};
  }
  if (Array.isArray(value)) {
    return {[FORMAT_TAG]: 'array', values: value.map(encodeFirestoreValue)};
  }
  if (value && typeof value === 'object') {
    return {
      [FORMAT_TAG]: 'map',
      entries: Object.entries(value)
        .sort(([left], [right]) => left.localeCompare(right))
        .map(([key, entry]) => [key, encodeFirestoreValue(entry)]),
    };
  }
  if (value === null || ['string', 'number', 'boolean'].includes(typeof value)) {
    return value;
  }
  throw new Error(`Unsupported Firestore value type: ${typeof value}`);
}

function decodeFirestoreValue(value, db) {
  if (value === null || typeof value !== 'object') return value;
  const kind = value[FORMAT_TAG];
  if (kind === 'timestamp') return new Timestamp(value.seconds, value.nanoseconds);
  if (kind === 'geoPoint') return new GeoPoint(value.latitude, value.longitude);
  if (kind === 'bytes') return Buffer.from(value.base64, 'base64');
  if (kind === 'reference') return db.doc(value.path);
  if (kind === 'array') return value.values.map((entry) => decodeFirestoreValue(entry, db));
  if (kind === 'map') {
    return Object.fromEntries(
      value.entries.map(([key, entry]) => [key, decodeFirestoreValue(entry, db)]),
    );
  }
  throw new Error('Backup contains an invalid or unknown Firestore value marker.');
}

function assertDocumentPath(documentPath) {
  const segments = documentPath.split('/');
  if (segments.length < 2 || segments.length % 2 !== 0 ||
      segments.some((segment) => segment === '')) {
    throw new Error(`Invalid Firestore document path in backup: ${documentPath}`);
  }
}

function authExportUsers(authExport) {
  if (!authExport || !Array.isArray(authExport.users)) {
    throw new Error('Auth export must contain a users array.');
  }
  for (const user of authExport.users) {
    if (!user || typeof (user.localId || user.uid) !== 'string') {
      throw new Error('Auth export contains a user without a stable UID.');
    }
  }
  return authExport.users;
}

function authImportRecord(user) {
  const record = {uid: user.localId || user.uid};
  for (const [source, target] of [
    ['email', 'email'],
    ['emailVerified', 'emailVerified'],
    ['displayName', 'displayName'],
    ['phoneNumber', 'phoneNumber'],
    ['photoURL', 'photoURL'],
    ['photoUrl', 'photoURL'],
    ['disabled', 'disabled'],
  ]) {
    if (user[source] !== undefined && record[target] === undefined) {
      record[target] = user[source];
    }
  }
  if (typeof user.customAttributes === 'string' && user.customAttributes !== '') {
    const claims = JSON.parse(user.customAttributes);
    if (!claims || typeof claims !== 'object' || Array.isArray(claims)) {
      throw new Error(`Auth custom attributes are invalid for UID ${record.uid}.`);
    }
    record.customClaims = claims;
  }
  return record;
}

async function sha256File(filePath) {
  const hash = crypto.createHash('sha256');
  for await (const chunk of fs.createReadStream(filePath)) hash.update(chunk);
  return hash.digest('hex');
}

async function scanFirestore(db, stream) {
  const collectionCounts = {};
  let total = 0;
  const hash = crypto.createHash('sha256');

  async function visit(collection) {
    let cursor = null;
    while (true) {
      let query = collection.orderBy(FieldPath.documentId()).limit(PAGE_SIZE);
      if (cursor) query = query.startAfter(cursor);
      const page = await query.get();
      if (page.empty) return;
      collectionCounts[collection.path] = (collectionCounts[collection.path] || 0) + page.size;
      total += page.size;
      for (const document of page.docs) {
        const record = {
          path: document.ref.path,
          data: encodeFirestoreValue(document.data()),
        };
        const line = `${JSON.stringify(record)}\n`;
        hash.update(line);
        if (stream && !stream.write(line)) await once(stream, 'drain');
        const children = (await document.ref.listCollections())
          .sort((left, right) => left.id.localeCompare(right.id));
        for (const child of children) await visit(child);
      }
      cursor = page.docs[page.docs.length - 1];
      if (page.size < PAGE_SIZE) return;
    }
  }

  const collections = (await db.listCollections()).sort((left, right) => left.id.localeCompare(right.id));
  for (const collection of collections) await visit(collection);
  return {total, collections: sortCounts(collectionCounts), sha256: hash.digest('hex')};
}

async function countFirestoreDocuments(db) {
  const {total, collections} = await scanFirestore(db);
  return {total, collections};
}

function sortCounts(counts) {
  return Object.fromEntries(Object.entries(counts).sort(([left], [right]) => left.localeCompare(right)));
}

function countsMatch(left, right) {
  return left.total === right.total &&
    JSON.stringify(left.collections) === JSON.stringify(right.collections);
}

function firebaseCliEntry() {
  const cli = path.join(REPOSITORY_ROOT, 'scripts', 'node_modules', 'firebase-tools', 'lib', 'bin', 'firebase.js');
  if (!fs.existsSync(cli)) throw new Error('Local Firebase CLI is not installed under scripts/node_modules.');
  return cli;
}

function runAuthExport(outputFile, projectId) {
  execFileSync(process.execPath, [
    firebaseCliEntry(),
    'auth:export',
    outputFile,
    '--format=json',
    '--project',
    projectId,
  ], {cwd: REPOSITORY_ROOT, stdio: 'pipe', windowsHide: true});
}

async function exportProductionBackup(options) {
  assertProductionExport(options);
  const root = assertPrivateBackupRoot(options.output || defaultBackupRoot());
  await fs.promises.mkdir(root, {recursive: true});
  const timestamp = new Date().toISOString().replace(/[:.]/g, '-');
  const outputDirectory = path.join(root, `actechs-d415e-${timestamp}`);
  await fs.promises.mkdir(outputDirectory, {recursive: false, mode: 0o700});

  const app = initializeApp({
    credential: applicationDefault(),
    projectId: PRODUCTION_PROJECT,
  }, `backup-export-${crypto.randomUUID()}`);
  const db = getFirestore(app);
  const firestorePath = path.join(outputDirectory, FIRESTORE_FILE);
  const authPath = path.join(outputDirectory, AUTH_FILE);
  const stream = fs.createWriteStream(firestorePath, {flags: 'wx', mode: 0o600});

  try {
    const exportedFirestore = await scanFirestore(db, stream);
    stream.end();
    await once(stream, 'finish');
    runAuthExport(authPath, PRODUCTION_PROJECT);
    const authUsers = authExportUsers(JSON.parse(await fs.promises.readFile(authPath, 'utf8')));
    const sourceFirestore = await scanFirestore(db);
    const sourceAuthUsers = await listAllAuthUsers(getAuth(app));
    const firestoreFileHash = await sha256File(firestorePath);
    if (!countsMatch(sourceFirestore, exportedFirestore) ||
        sourceFirestore.sha256 !== exportedFirestore.sha256 ||
        firestoreFileHash !== exportedFirestore.sha256 ||
        sourceAuthUsers.length !== authUsers.length) {
      throw new Error('Production data changed during export; rerun after writes are paused.');
    }
    const manifest = {
      schemaVersion: 1,
      projectId: PRODUCTION_PROJECT,
      exportedAt: new Date().toISOString(),
      firestore: {
        documentCount: exportedFirestore.total,
        collectionCounts: exportedFirestore.collections,
        file: FIRESTORE_FILE,
        sha256: firestoreFileHash,
      },
      auth: {
        userCount: authUsers.length,
        file: AUTH_FILE,
        sha256: await sha256File(authPath),
      },
      sourceFirestoreContentVerifiedAfterExport: true,
      sourceFirestoreCountsVerifiedAfterExport: true,
      sourceAuthCountVerifiedAfterExport: true,
    };
    await fs.promises.writeFile(
      path.join(outputDirectory, MANIFEST_FILE),
      `${JSON.stringify(manifest, null, 2)}\n`,
      {flag: 'wx', mode: 0o600},
    );
    await verifyBackupDirectory(outputDirectory);
    return {outputDirectory, manifest};
  } finally {
    stream.destroy();
    await deleteApp(app);
  }
}

async function verifyBackupDirectory(directory) {
  const resolved = path.resolve(directory);
  const manifestPath = path.join(resolved, MANIFEST_FILE);
  const manifest = JSON.parse(await fs.promises.readFile(manifestPath, 'utf8'));
  if (manifest.schemaVersion !== 1 || manifest.projectId !== PRODUCTION_PROJECT) {
    throw new Error('Backup manifest has an unsupported schema or project.');
  }
  if (manifest.sourceFirestoreContentVerifiedAfterExport !== true ||
      manifest.sourceFirestoreCountsVerifiedAfterExport !== true ||
      manifest.sourceAuthCountVerifiedAfterExport !== true) {
    throw new Error('Backup manifest does not prove post-export source verification.');
  }

  if (manifest.firestore.file !== FIRESTORE_FILE || manifest.auth.file !== AUTH_FILE ||
      !Number.isInteger(manifest.firestore.documentCount) ||
      !Number.isInteger(manifest.auth.userCount)) {
    throw new Error('Backup manifest contains invalid file names or counts.');
  }
  const firestorePath = path.join(resolved, FIRESTORE_FILE);
  const authPath = path.join(resolved, AUTH_FILE);
  if (await sha256File(firestorePath) !== manifest.firestore.sha256 ||
      await sha256File(authPath) !== manifest.auth.sha256) {
    throw new Error('Backup checksum verification failed.');
  }

  const collectionCounts = {};
  let documentCount = 0;
  const input = readline.createInterface({
    input: fs.createReadStream(firestorePath, 'utf8'),
    crlfDelay: Infinity,
  });
  for await (const line of input) {
    if (line.trim() === '') continue;
    const record = JSON.parse(line);
    assertDocumentPath(record.path);
    if (!record.data || record.data[FORMAT_TAG] !== 'map') {
      throw new Error(`Invalid document data in backup: ${record.path}`);
    }
    const pathSegments = record.path.split('/');
    const collectionPath = pathSegments.slice(0, -1).join('/');
    collectionCounts[collectionPath] = (collectionCounts[collectionPath] || 0) + 1;
    documentCount += 1;
  }
  const authUsers = authExportUsers(JSON.parse(await fs.promises.readFile(authPath, 'utf8')));
  if (documentCount !== manifest.firestore.documentCount ||
      JSON.stringify(sortCounts(collectionCounts)) !== JSON.stringify(manifest.firestore.collectionCounts) ||
      authUsers.length !== manifest.auth.userCount) {
    throw new Error('Backup record counts do not match the manifest.');
  }
  return {manifest, documentCount, collectionCounts: sortCounts(collectionCounts), authUserCount: authUsers.length};
}

function initializeEmulatorApp(projectId) {
  return initializeApp({projectId}, `emulator-safety-${crypto.randomUUID()}`);
}

async function assertEmulatorEmpty(db, auth) {
  const firestoreCounts = await countFirestoreDocuments(db);
  const authPage = await auth.listUsers(1);
  if (firestoreCounts.total !== 0 || authPage.users.length !== 0 || authPage.pageToken) {
    throw new Error('Refusing to restore: demo emulator is not empty.');
  }
}

async function restoreBackupToEmulator(directory, projectId) {
  assertDemoEmulators(projectId);
  const safeDirectory = assertPrivateBackupRoot(directory);
  const verified = await verifyBackupDirectory(safeDirectory);
  const app = initializeEmulatorApp(projectId);
  const db = getFirestore(app);
  const auth = getAuth(app);
  try {
    await assertEmulatorEmpty(db, auth);
    const authExport = JSON.parse(await fs.promises.readFile(
      path.join(safeDirectory, verified.manifest.auth.file),
      'utf8',
    ));
    const users = authExportUsers(authExport).map(authImportRecord);
    for (let offset = 0; offset < users.length; offset += 1000) {
      const result = await auth.importUsers(users.slice(offset, offset + 1000));
      if (result.failureCount > 0) {
        throw new Error(`Auth emulator restore rejected ${result.failureCount} user records.`);
      }
    }

    let batch = db.batch();
    let batchSize = 0;
    const flush = async () => {
      if (batchSize === 0) return;
      await batch.commit();
      batch = db.batch();
      batchSize = 0;
    };
    const input = readline.createInterface({
      input: fs.createReadStream(path.join(safeDirectory, verified.manifest.firestore.file), 'utf8'),
      crlfDelay: Infinity,
    });
    for await (const line of input) {
      if (line.trim() === '') continue;
      const record = JSON.parse(line);
      assertDocumentPath(record.path);
      batch.set(db.doc(record.path), decodeFirestoreValue(record.data, db));
      batchSize += 1;
      if (batchSize === BATCH_SIZE) await flush();
    }
    await flush();

    const restored = await scanFirestore(db);
    const restoredAuth = await listAllAuthUsers(auth);
    const expectedUids = users.map((user) => user.uid).sort();
    const restoredUids = restoredAuth.map((user) => user.uid).sort();
    if (restored.total !== verified.manifest.firestore.documentCount ||
        JSON.stringify(restored.collections) !== JSON.stringify(verified.manifest.firestore.collectionCounts) ||
        restored.sha256 !== verified.manifest.firestore.sha256 ||
        JSON.stringify(restoredUids) !== JSON.stringify(expectedUids) ||
        restoredAuth.length !== verified.manifest.auth.userCount) {
      throw new Error('Restored emulator counts do not match the verified backup.');
    }
    const result = {
      firestore: restored,
      authUserCount: restoredAuth.length,
      backupSha256: {
        firestore: verified.manifest.firestore.sha256,
        auth: verified.manifest.auth.sha256,
      },
      authPasswordCredentialsRestored: false,
    };
    const evidencePath = path.join(
      safeDirectory,
      `emulator-restore-${new Date().toISOString().replace(/[:.]/g, '-')}.json`,
    );
    await fs.promises.writeFile(evidencePath, `${JSON.stringify({
      schemaVersion: 1,
      projectId,
      verifiedAt: new Date().toISOString(),
      firestoreDocumentCount: restored.total,
      collectionCounts: restored.collections,
      firestoreContentMatches: restored.sha256 === verified.manifest.firestore.sha256,
      authUserCount: restoredAuth.length,
      authUserIdsMatch: true,
      authPasswordCredentialsRestored: false,
      backupSha256: result.backupSha256,
    }, null, 2)}\n`, {flag: 'wx', mode: 0o600});
    return {...result, evidencePath};
  } finally {
    await deleteApp(app);
  }
}

async function listAllAuthUsers(auth) {
  const users = [];
  let pageToken;
  do {
    const page = await auth.listUsers(1000, pageToken);
    users.push(...page.users);
    pageToken = page.pageToken;
  } while (pageToken);
  return users;
}

async function wipeEmulatorData(db, auth, maxBatches = Infinity) {
  const state = {firestoreBatches: 0, deletedDocuments: 0, deletedAuthUsers: 0};

  async function emptyCollection(collection) {
    while (true) {
      const page = await collection.orderBy(FieldPath.documentId()).limit(PAGE_SIZE).get();
      if (page.empty) return true;
      for (const document of page.docs) {
        for (const child of await document.ref.listCollections()) {
          if (!await emptyCollection(child)) return false;
        }
      }
      const batch = db.batch();
      for (const document of page.docs) batch.delete(document.ref);
      await batch.commit();
      state.firestoreBatches += 1;
      state.deletedDocuments += page.size;
      if (state.firestoreBatches >= maxBatches) return false;
    }
  }

  for (const collection of await db.listCollections()) {
    if (!await emptyCollection(collection)) return {...state, complete: false};
  }
  const users = await listAllAuthUsers(auth);
  for (let offset = 0; offset < users.length; offset += 1000) {
    const result = await auth.deleteUsers(users.slice(offset, offset + 1000).map((user) => user.uid));
    state.deletedAuthUsers += result.successCount;
    if (result.failureCount > 0) {
      throw new Error(`Emulator Auth cleanup failed for ${result.failureCount} users; rerun to resume.`);
    }
  }
  return {...state, complete: true};
}

async function seedRehearsalFixtures(db, auth) {
  const suffix = crypto.randomUUID();
  const ownerId = `rehearsal-owner-${suffix}`;
  await auth.createUser({uid: ownerId, email: `${suffix}@example.test`});
  await auth.createUser({uid: `rehearsal-second-${suffix}`, email: `second-${suffix}@example.test`});
  await db.doc(`users/${ownerId}`).set({fixture: true});
  await db.doc(`users/${ownerId}/jobs/job-${suffix}`).set({fixture: true});
  await db.doc(`wipe_fixture/${suffix}`).set({fixture: true});
  await db.doc(`legacy_fixture/${suffix}`).set({fixture: true});
}

async function runEmulatorRehearsal(directory, projectId, options) {
  assertDemoEmulators(projectId);
  if (options['confirm-demo-wipe'] !== DEMO_PROJECT) {
    throw new Error(`Rehearsal requires --confirm-demo-wipe ${DEMO_PROJECT}.`);
  }
  const restored = await restoreBackupToEmulator(directory, projectId);
  const app = initializeEmulatorApp(projectId);
  const db = getFirestore(app);
  const auth = getAuth(app);
  try {
    await seedRehearsalFixtures(db, auth);
    const beforeWipe = await countFirestoreDocuments(db);
    const beforeAuth = await listAllAuthUsers(auth);
    const interrupted = await wipeEmulatorData(db, auth, 1);
    const afterInterruption = await countFirestoreDocuments(db);
    const authAfterInterruption = await listAllAuthUsers(auth);
    if (interrupted.complete || afterInterruption.total === 0 && authAfterInterruption.length === 0) {
      throw new Error('Interruption check did not leave resumable emulator data.');
    }

    const resumed = await wipeEmulatorData(db, auth);
    const finalFirestore = await countFirestoreDocuments(db);
    const finalAuth = await listAllAuthUsers(auth);
    if (!resumed.complete || finalFirestore.total !== 0 || finalAuth.length !== 0) {
      throw new Error('Resumed emulator wipe did not reach zero documents and users.');
    }
    const evidence = {
      schemaVersion: 1,
      projectId,
      completedAt: new Date().toISOString(),
      restoredBackup: {
        firestoreDocuments: restored.firestore.total,
        authUsers: restored.authUserCount,
        sha256: restored.backupSha256,
      },
      rehearsal: {
        firestoreDocumentsBeforeWipe: beforeWipe.total,
        authUsersBeforeWipe: beforeAuth.length,
        firstPassCompleted: interrupted.complete,
        remainingDocumentsAfterInterruption: afterInterruption.total,
        remainingAuthUsersAfterInterruption: authAfterInterruption.length,
        resumedCompleted: resumed.complete,
        finalFirestoreDocuments: finalFirestore.total,
        finalAuthUsers: finalAuth.length,
      },
    };
    const evidencePath = path.join(directory, 'emulator-wipe-rehearsal.json');
    await fs.promises.writeFile(evidencePath, `${JSON.stringify(evidence, null, 2)}\n`, {
      flag: 'wx',
      mode: 0o600,
    });
    return {evidencePath, evidence};
  } finally {
    await deleteApp(app);
  }
}

function parseArguments(argv) {
  const [command, ...args] = argv;
  const options = {};
  for (let index = 0; index < args.length; index += 1) {
    const argument = args[index];
    if (!argument.startsWith('--')) throw new Error(`Unexpected argument: ${argument}`);
    const name = argument.slice(2);
    const value = args[index + 1];
    if (!value || value.startsWith('--')) {
      options[name] = true;
    } else {
      options[name] = value;
      index += 1;
    }
  }
  return {command, options};
}

async function main(argv) {
  const {command, options} = parseArguments(argv);
  if (command === 'export') {
    const result = await exportProductionBackup(options);
    console.log(JSON.stringify({
      outputDirectory: result.outputDirectory,
      firestoreDocumentCount: result.manifest.firestore.documentCount,
      authUserCount: result.manifest.auth.userCount,
      manifestSha256: await sha256File(path.join(result.outputDirectory, MANIFEST_FILE)),
    }, null, 2));
    return;
  }
  if (command === 'verify') {
    const result = await verifyBackupDirectory(options.backup);
    console.log(JSON.stringify({
      projectId: result.manifest.projectId,
      firestoreDocumentCount: result.documentCount,
      collectionPathCount: Object.keys(result.collectionCounts).length,
      authUserCount: result.authUserCount,
      checksums: 'passed',
    }, null, 2));
    return;
  }
  if (command === 'restore') {
    if (options['confirm-demo-restore'] !== DEMO_PROJECT) {
      throw new Error(`Restore requires --confirm-demo-restore ${DEMO_PROJECT}.`);
    }
    const result = await restoreBackupToEmulator(options.backup, options.project);
    console.log(JSON.stringify({
      firestoreDocumentCount: result.firestore.total,
      collectionPathCount: Object.keys(result.firestore.collections).length,
      authUserCount: result.authUserCount,
      firestoreContentMatches: result.firestore.sha256 === result.backupSha256.firestore,
      authUserIdsMatch: true,
      authPasswordCredentialsRestored: result.authPasswordCredentialsRestored,
      evidencePath: result.evidencePath,
      checksums: 'passed',
    }, null, 2));
    return;
  }
  if (command === 'wipe') {
    assertDemoEmulators(options.project);
    if (options['confirm-demo-wipe'] !== DEMO_PROJECT) {
      throw new Error(`Wipe requires --confirm-demo-wipe ${DEMO_PROJECT}.`);
    }
    const app = initializeEmulatorApp(options.project);
    try {
      const result = await wipeEmulatorData(getFirestore(app), getAuth(app));
      const firestore = await countFirestoreDocuments(getFirestore(app));
      const authUsers = await listAllAuthUsers(getAuth(app));
      if (!result.complete || firestore.total !== 0 || authUsers.length !== 0) {
        throw new Error('Emulator wipe verification failed.');
      }
      console.log(JSON.stringify({...result, remainingDocuments: firestore.total, remainingAuthUsers: authUsers.length}, null, 2));
    } finally {
      await deleteApp(app);
    }
    return;
  }
  if (command === 'rehearse') {
    const result = await runEmulatorRehearsal(options.backup, options.project, options);
    console.log(JSON.stringify(result, null, 2));
    return;
  }
  throw new Error('Use export, verify, restore, wipe, or rehearse.');
}

if (require.main === module) {
  main(process.argv.slice(2)).catch((error) => {
    console.error(`Cutover safety command failed: ${error.message}`);
    process.exitCode = 1;
  });
}

module.exports = {
  assertDemoEmulators,
  assertDocumentPath,
  assertOutsideRepository,
  assertPrivateBackupRoot,
  assertProductionExport,
  authExportUsers,
  authImportRecord,
  countFirestoreDocuments,
  countsMatch,
  DEMO_PROJECT,
  decodeFirestoreValue,
  encodeFirestoreValue,
  parseArguments,
  PRODUCTION_PROJECT,
  verifyBackupDirectory,
};
