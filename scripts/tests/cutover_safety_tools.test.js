const assert = require('node:assert/strict');
const crypto = require('node:crypto');
const fs = require('node:fs/promises');
const os = require('node:os');
const path = require('node:path');
const test = require('node:test');
const {GeoPoint, Timestamp} = require('firebase-admin/firestore');
const {
  assertDemoEmulators,
  assertDocumentPath,
  assertOutsideRepository,
  assertPrivateBackupRoot,
  assertProductionExport,
  authExportUsers,
  authImportRecord,
  decodeFirestoreValue,
  encodeFirestoreValue,
  PRODUCTION_PROJECT,
  verifyBackupDirectory,
} = require('../safety/cutover_safety');

const FORMAT_TAG = '__acTechsBackupType';

function checksum(contents) {
  return crypto.createHash('sha256').update(contents).digest('hex');
}

test('Firestore values round-trip without losing special types or marker-like map keys', () => {
  const timestamp = Timestamp.fromDate(new Date('2026-12-09T10:00:00.000Z'));
  const original = {
    createdAt: timestamp,
    location: new GeoPoint(24.7136, 46.6753),
    payload: Buffer.from([0, 1, 255]),
    firestoreBytes: {toUint8Array: () => new Uint8Array([5, 6])},
    nested: {[FORMAT_TAG]: 'ordinary user data', active: true},
    list: ['value', 12, null],
  };
  const encoded = encodeFirestoreValue(original);
  const decoded = decodeFirestoreValue(encoded, {doc: (documentPath) => ({path: documentPath})});

  assert.ok(decoded.createdAt.isEqual(timestamp));
  assert.equal(decoded.location.latitude, 24.7136);
  assert.equal(decoded.location.longitude, 46.6753);
  assert.deepEqual(decoded.payload, Buffer.from([0, 1, 255]));
  assert.deepEqual(decoded.firestoreBytes, Buffer.from([5, 6]));
  assert.deepEqual(decoded.nested, original.nested);
  assert.deepEqual(decoded.list, original.list);
});

test('production export requires the exact project and explicit confirmation', () => {
  assert.doesNotThrow(() => assertProductionExport({
    project: PRODUCTION_PROJECT,
    'confirm-production-export': PRODUCTION_PROJECT,
  }));
  assert.throws(() => assertProductionExport({
    project: 'demo-actechs-cutover',
    'confirm-production-export': 'demo-actechs-cutover',
  }), /requires --project and --confirm-production-export/);
});

test('restore and wipe reject remote hosts and non-dedicated emulator projects', () => {
  const local = {
    FIRESTORE_EMULATOR_HOST: '127.0.0.1:8080',
    FIREBASE_AUTH_EMULATOR_HOST: 'localhost:9099',
  };
  assert.doesNotThrow(() => assertDemoEmulators('demo-actechs-cutover', local));
  assert.throws(() => assertDemoEmulators(PRODUCTION_PROJECT, local), /requires --project/);
  assert.throws(() => assertDemoEmulators('demo-actechs-cutover', {
    ...local,
    FIRESTORE_EMULATOR_HOST: 'remote.example.test:443',
  }), /loopback emulator/);
});

test('backup output cannot be placed inside the repository', () => {
  assert.throws(
    () => assertOutsideRepository(path.join(__dirname, '..', 'private-backup')),
    /outside the repository/,
  );
  assert.equal(assertOutsideRepository(path.join(os.tmpdir(), 'actechs-safe-backup')),
    path.resolve(os.tmpdir(), 'actechs-safe-backup'));
});

test('production backup root must stay under the current user local data directory', () => {
  const previous = process.env.LOCALAPPDATA;
  const localRoot = path.join(os.tmpdir(), 'actechs-local-data');
  process.env.LOCALAPPDATA = localRoot;
  try {
    assert.equal(
      assertPrivateBackupRoot(path.join(localRoot, 'AcTechs', 'backups')),
      path.resolve(localRoot, 'AcTechs', 'backups'),
    );
    assert.throws(
      () => assertPrivateBackupRoot(path.join(os.tmpdir(), 'shared-backups')),
      /current user local application data folder/,
    );
  } finally {
    if (previous === undefined) delete process.env.LOCALAPPDATA;
    else process.env.LOCALAPPDATA = previous;
  }
});

test('Auth export parsing verifies stable UIDs and restore records omit password material', () => {
  const exported = {
    users: [{
      localId: 'owner-test',
      email: 'owner@example.test',
      emailVerified: true,
      displayName: 'Owner',
      passwordHash: 'never-copy-to-emulator',
      salt: 'never-copy-to-emulator',
      customAttributes: '{"plan":"solo"}',
    }],
  };
  assert.equal(authExportUsers(exported).length, 1);
  const imported = authImportRecord(exported.users[0]);
  assert.equal(imported.uid, 'owner-test');
  assert.equal(imported.customClaims.plan, 'solo');
  assert.equal('passwordHash' in imported, false);
  assert.equal('salt' in imported, false);
  assert.throws(() => authExportUsers({users: [{email: 'missing-uid@example.test'}]}), /stable UID/);
});

test('backup verification checks checksums and source document and Auth counts', async (t) => {
  const directory = await fs.mkdtemp(path.join(os.tmpdir(), 'actechs-backup-test-'));
  t.after(() => fs.rm(directory, {recursive: true, force: true}));
  const firestore = `${JSON.stringify({
    path: 'users/owner-test',
    data: encodeFirestoreValue({displayName: 'Owner'}),
  })}\n${JSON.stringify({
    path: 'users/owner-test/jobs/job-test',
    data: encodeFirestoreValue({status: 'open'}),
  })}\n`;
  const auth = JSON.stringify({users: [{localId: 'owner-test'}]});
  await fs.writeFile(path.join(directory, 'firestore.ndjson'), firestore);
  await fs.writeFile(path.join(directory, 'auth-users.json'), auth);
  await fs.writeFile(path.join(directory, 'manifest.json'), JSON.stringify({
    schemaVersion: 1,
    projectId: PRODUCTION_PROJECT,
    sourceFirestoreContentVerifiedAfterExport: true,
    sourceFirestoreCountsVerifiedAfterExport: true,
    sourceAuthCountVerifiedAfterExport: true,
    firestore: {
      documentCount: 2,
      collectionCounts: {users: 1, 'users/owner-test/jobs': 1},
      file: 'firestore.ndjson',
      sha256: checksum(firestore),
    },
    auth: {userCount: 1, file: 'auth-users.json', sha256: checksum(auth)},
  }));

  const result = await verifyBackupDirectory(directory);
  assert.equal(result.documentCount, 2);
  assert.equal(result.authUserCount, 1);
  assert.deepEqual(result.collectionCounts, {users: 1, 'users/owner-test/jobs': 1});

  const manifestPath = path.join(directory, 'manifest.json');
  const manifest = JSON.parse(await fs.readFile(manifestPath, 'utf8'));
  manifest.sourceAuthCountVerifiedAfterExport = false;
  await fs.writeFile(manifestPath, JSON.stringify(manifest));
  await assert.rejects(verifyBackupDirectory(directory), /post-export source verification/);
  manifest.sourceAuthCountVerifiedAfterExport = true;
  await fs.writeFile(manifestPath, JSON.stringify(manifest));

  await fs.appendFile(path.join(directory, 'firestore.ndjson'), '{"tampered":true}\n');
  await assert.rejects(verifyBackupDirectory(directory), /checksum verification failed/);
});

test('Firestore backup rejects invalid document paths', () => {
  assert.doesNotThrow(() => assertDocumentPath('users/owner-test/jobs/job-test'));
  assert.throws(() => assertDocumentPath('users/owner-test/jobs'), /Invalid Firestore document path/);
  assert.throws(() => assertDocumentPath('/users/owner-test'), /Invalid Firestore document path/);
});
