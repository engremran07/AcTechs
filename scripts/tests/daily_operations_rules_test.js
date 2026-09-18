const fs = require('fs');
const path = require('path');
const assert = require('assert');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');

const projectId = 'demo-actechs-rules-test';
const rules = fs.readFileSync(path.resolve(__dirname, '../../firestore.rules'), 'utf8');

const dispatch = {
  companyId: 'company-1',
  companyName: 'AC Co',
  invoiceNumber: 'INV-100',
  customerName: 'Client',
  customerPhone: '0500000000',
  location: 'Building 4',
  description: 'Service request',
  requestType: 'servicing',
  scheduledDate: new Date('2026-09-18T00:00:00Z'),
  assignmentMode: 'registered',
  assignedTechId: 'tech-1',
  assignedTechName: 'Tech One',
  assignedTechPhone: '0500000001',
  status: 'assigned',
  failureReason: null,
  statusNote: '',
  rescheduledDate: null,
  linkedJobId: '',
  createdBy: 'admin-1',
  createdByName: 'Admin',
  createdAt: new Date('2026-09-18T00:00:00Z'),
  updatedBy: 'admin-1',
  updatedByName: 'Admin',
  updatedAt: new Date('2026-09-18T00:00:00Z'),
  acceptedAt: null,
  startedAt: null,
  completedAt: null,
  isDeleted: false,
  deletedAt: null,
};

const deviceIntake = {
  companyId: 'company-1',
  companyName: 'AC Co',
  invoiceNumber: 'INV-200',
  customerName: 'Client Two',
  customerPhone: '0500000002',
  location: 'Gate 2',
  deviceInfo: 'Split AC',
  intakeDate: new Date('2026-09-18T00:00:00Z'),
  status: 'pending',
  remarks: '',
  matchedJobId: '',
  createdBy: 'admin-1',
  createdAt: new Date('2026-09-18T00:00:00Z'),
  updatedAt: new Date('2026-09-18T00:00:00Z'),
  isDeleted: false,
  deletedAt: null,
};

async function main() {
  const testEnv = await initializeTestEnvironment({
    projectId,
    firestore: { rules },
  });

  try {
    await testEnv.withSecurityRulesDisabled(async (context) => {
      await context.firestore().doc('users/admin-1').set({
        name: 'Admin',
        email: 'admin@example.com',
        role: 'admin',
        isActive: true,
      });
      await context.firestore().doc('users/tech-1').set({
        name: 'Tech One',
        email: 'tech1@example.com',
        role: 'technician',
        isActive: true,
      });
      await context.firestore().doc('users/tech-2').set({
        name: 'Tech Two',
        email: 'tech2@example.com',
        role: 'technician',
        isActive: true,
      });
    });

    const admin = testEnv.authenticatedContext('admin-1').firestore();
    const tech = testEnv.authenticatedContext('tech-1').firestore();
    const otherTech = testEnv.authenticatedContext('tech-2').firestore();
    const dispatchRef = admin.doc('daily_invoice_assignments/dispatch-1');
    const intakeRef = admin.doc('device_intake/intake-1');

    await assertSucceeds(dispatchRef.set(dispatch));
    await assertSucceeds(tech.doc(dispatchRef.path).get());
    await assertFails(otherTech.doc(dispatchRef.path).get());
    await assertSucceeds(tech.doc(dispatchRef.path).update({
      status: 'accepted',
      updatedBy: 'tech-1',
      updatedByName: 'Tech One',
      updatedAt: new Date('2026-09-18T01:00:00Z'),
    }));
    await assertFails(tech.doc(dispatchRef.path).update({
      companyName: 'Hacked',
    }));
    await assertFails(tech.doc(dispatchRef.path).update({
      status: 'completed',
      updatedBy: 'tech-1',
      updatedByName: 'Tech One',
      updatedAt: new Date('2026-09-18T02:00:00Z'),
    }));
    await assertFails(admin.doc(dispatchRef.path).delete());

    await assertSucceeds(intakeRef.set(deviceIntake));
    await assertFails(intakeRef.delete());
    await assertSucceeds(intakeRef.update({
      location: 'Gate 3',
      updatedAt: new Date('2026-09-18T03:00:00Z'),
    }));
    await assertFails(intakeRef.update({
      invoiceNumber: 'INV-CHANGED',
      updatedAt: new Date('2026-09-18T04:00:00Z'),
    }));
    await assertFails(admin.doc('device_intake/invalid').set({
      companyId: 'company-1',
      invoiceNumber: 'INV-INVALID',
      status: 'invalid',
      intakeDate: new Date('2026-09-18T00:00:00Z'),
      isDeleted: false,
    }));

    console.log('Daily operations rules tests passed.');
  } finally {
    await testEnv.cleanup();
  }
}

main().catch((error) => {
  console.error(error);
  process.exitCode = 1;
});
