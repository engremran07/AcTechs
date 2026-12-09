// Fixtures used by the canonical positive and negative payment cases.
function paymentFixtures(makeJob, t0) {
  const solo = {
    ...makeJob(), payoutsVersioned: true, technicianPayouts: {},
    activeTechnicianPayouts: {},
    paidTechnicianIds: [], companyReceivedAt: null, companyReceiptReference: '',
  };
  const shared = {
    ...solo,
    technicianShares: [{ technicianId: 'tech-1' }, { technicianId: 'tech-2' }],
    activeTechnicianPayouts: { 'tech-1': t0 },
    paidTechnicianIds: ['tech-1'],
  };
  return { solo, shared };
}

// Invoked by the existing isolated emulator harness; never targets production.
module.exports = async function companyPaymentCases({
  ok, denied, verified, unverified, anonymous, seed, makeJob, owner, other, t0, t1,
}) {
  const at = (id) => `users/${owner}/jobs/company-payments-${id}`;
  const { solo, shared } = paymentFixtures(makeJob, t0);
  await ok('payments: legacy job remains readable/writable', () =>
    verified(owner).doc(at('legacy')).set(makeJob()));
  await ok('payments: record shared receipt before payouts', () =>
    verified(owner).doc(at('shared')).set({
      ...shared, status: 'completed', companyReceivedAt: t0,
      activeTechnicianPayouts: {}, paidTechnicianIds: [],
    }));
  await ok('payments: shared one paid leaves aggregate unpaid', () =>
    verified(owner).doc(at('shared')).update({
      activeTechnicianPayouts: shared.activeTechnicianPayouts,
      paidTechnicianIds: shared.paidTechnicianIds,
    }));
  await ok('payments: record receipt before all-technician payout', () =>
    verified(owner).doc(at('all')).set({
      ...solo, technicianShares: shared.technicianShares,
      status: 'completed', companyReceivedAt: t0,
    }));
  await ok('payments: all assigned technicians paid', () =>
    verified(owner).doc(at('all')).update({
      activeTechnicianPayouts: { 'tech-1': t0, 'tech-2': t1 },
      paidTechnicianIds: ['tech-1', 'tech-2'], paymentStatus: 'paid', paidAt: t1,
    }));
  await ok('payments: receipt recorded before lifecycle changes', () =>
    verified(owner).doc(at('open')).set({
      ...solo, status: 'completed', companyReceivedAt: t0,
    }));
  await ok('payments: payout after receipt independent of later open lifecycle', () =>
    verified(owner).doc(at('open')).update({
      status: 'open', activeTechnicianPayouts: { 'tech-1': t0 },
      paidTechnicianIds: ['tech-1'],
      paymentStatus: 'paid', paidAt: t0,
    }));
  await ok('payments: receipt alone never requires a payout', () =>
    verified(owner).doc(at('receipt')).set({
      ...solo, status: 'completed', companyReceivedAt: t1, companyReceiptReference: 'R-1',
    }));
  await ok('payments: payout history is owner-scoped', () =>
    verified(owner).doc(`users/${owner}/technician_payout_history/history-1`).set({
      jobId: 'company-payments-history', technicianId: 'departed',
      paidAt: t0, createdAt: t0, updatedAt: t0,
    }));
  const historyRef = verified(owner).doc(
    `users/${owner}/technician_payout_history/history-1`,
  );
  await denied('payments: cross-owner payout-history read', () =>
    verified(other).doc(
      `users/${owner}/technician_payout_history/history-1`,
    ).get());
  await denied('payments: cross-owner payout-history write', () =>
    verified(other).doc(
      `users/${owner}/technician_payout_history/foreign`,
    ).set({
      jobId: 'company-payments-history', technicianId: 'departed',
      paidAt: t0, createdAt: t0,
    }));
  await denied('payments: unverified payout-history write', () =>
    unverified(owner).doc(
      `users/${owner}/technician_payout_history/unverified`,
    ).set({
      jobId: 'company-payments-history', technicianId: 'departed',
      paidAt: t0, createdAt: t0,
    }));
  await denied('payments: payout-history createdAt is immutable', () =>
    historyRef.update({ createdAt: t1 }));
  await seed(at('legacy-history'), {
    ...makeJob(), technicianPayouts: { departed: t0 },
  });
  await denied('payments: legacy embedded payout evidence cannot be removed', () =>
    verified(owner).doc(at('legacy-history')).update({ technicianPayouts: {} }));
  await ok('payments: unrelated job edits preserve legacy payout evidence', async () => {
    await verified(owner).doc(at('legacy-history')).update({ note: 'kept' });
    const saved = await verified(owner).doc(at('legacy-history')).get();
    if (saved.data()?.technicianPayouts?.departed == null) {
      throw new Error('Legacy payout evidence was not preserved.');
    }
  });
  for (const [name, data] of Object.entries({
    inconsistentPaid: { ...shared, paymentStatus: 'paid', paidAt: t0 },
    inconsistentUnpaid: {
      ...solo, technicianPayouts: { 'tech-1': t0 }, paidTechnicianIds: ['tech-1'],
    },
    missingTimestamp: { ...solo, paidTechnicianIds: ['tech-1'] },
    nonTimestamp: { ...solo, technicianPayouts: { 'tech-1': 'yesterday' } },
    invalidActivePayoutType: { ...solo, activeTechnicianPayouts: [] },
    invalidActivePayoutTimestamp: {
      ...solo, activeTechnicianPayouts: { 'tech-1': 'yesterday' },
    },
    wrongPayoutType: { ...solo, technicianPayouts: [] },
    malformedPayoutKey: { ...solo, technicianPayouts: { [' '.repeat(129)]: t0 } },
    wrongActiveType: { ...solo, paidTechnicianIds: 'tech-1' },
    wrongSharedTechnicianType: { ...solo, technicianShares: [{ technicianId: 7 }] },
    oversizedSharedTechnician: {
      ...solo, technicianShares: [{ technicianId: 'x'.repeat(129) }],
    },
    unknownTechnician: {
      ...solo, activeTechnicianPayouts: { stranger: t0 },
      paidTechnicianIds: ['stranger'],
    },
    duplicatedActive: {
      ...solo, activeTechnicianPayouts: { 'tech-1': t0 },
      paidTechnicianIds: ['tech-1', 'tech-1'],
    },
    legacyFields: { ...solo, payoutsVersioned: false, technicianPayouts: { 'tech-1': t0 } },
    paidWithoutAssignee: { ...solo, technicianId: '', paymentStatus: 'paid', paidAt: t0 },
    unpaidWithPaidAt: { ...solo, paidAt: t0 },
    invalidVersion: { ...solo, payoutsVersioned: 'true' },
    invalidReceiptType: { ...solo, companyReceivedAt: true },
    invalidReferenceType: { ...solo, companyReceiptReference: 12 },
    oversizedReference: { ...solo, companyReceiptReference: 'x'.repeat(201) },
    oversizedHistory: {
      ...solo, technicianPayouts: Object.fromEntries(Array.from({ length: 51 }, (_, i) => [`t${i}`, t0])),
    },
    oversizedHistoryKey: { ...solo, technicianPayouts: { ['x'.repeat(129)]: t0 } },
    unfinishedReceipt: { ...solo, companyReceivedAt: t0 },
    receiptWithoutCompany: { ...solo, companyId: '', status: 'completed', companyReceivedAt: t0 },
    partialReceipt: { ...solo, status: 'partial', companyReceivedAt: t0 },
    maintenanceReceipt: {
      ...solo, status: 'completed', jobType: 'maintenance', companyReceivedAt: t0,
    },
    forgedOwner: { ...solo, ownerId: other },
    unknownField: { ...solo, amountPaid: 123 },
  })) {
    await denied(`payments: ${name}`, () => verified(owner).doc(at(name)).set(data));
  }
  await denied('payments: cross-owner create', () => verified(other).doc(at('foreign')).set(solo));
  await ok('payments: unreceived job created unpaid', () =>
    verified(owner).doc(at('no-receipt')).set(solo));
  const firstPayout = {
    activeTechnicianPayouts: { 'tech-1': t1 }, paidTechnicianIds: ['tech-1'],
    paymentStatus: 'paid', paidAt: t1,
  };
  await denied('payments: new payout without receipt', () =>
    verified(owner).doc(at('no-receipt')).update(firstPayout));
  await denied('payments: receipt and first payout cannot be combined', () =>
    verified(owner).doc(at('no-receipt')).update({
      ...firstPayout, status: 'completed', companyReceivedAt: t1,
    }));
  await denied('payments: new paid job bypassing sequence', () =>
    verified(owner).doc(at('paid-create')).set({
      ...solo, ...firstPayout, status: 'completed', companyReceivedAt: t0,
    }));
  await denied('payments: legacy paid create cannot bypass sequence', () =>
    verified(owner).doc(at('legacy-paid-create')).set({
      ...makeJob(), paymentStatus: 'paid', paidAt: t0,
    }));
  await denied('payments: inconsistent paid aggregate after receipt', () =>
    verified(owner).doc(at('shared')).update({ paymentStatus: 'paid', paidAt: t1 }));
  await denied('payments: inconsistent unpaid aggregate after receipt', () =>
    verified(owner).doc(at('all')).update({ paymentStatus: 'unpaid', paidAt: null }));
  await denied('payments: cross-owner payout update', () =>
    verified(other).doc(at('shared')).update({ paidTechnicianIds: [] }));
  await denied('payments: cross-owner receipt read', () =>
    verified(other).doc(at('receipt')).get());
  await denied('payments: anonymous write', () => anonymous().doc(at('anon')).set(solo));
  await denied('payments: unverified receipt write', () =>
    unverified(owner).doc(at('unverified')).set({ ...solo, status: 'completed', companyReceivedAt: t0 }));
  await denied('payments: unverified payout update', () =>
    unverified(owner).doc(at('shared')).update({ paidTechnicianIds: [] }));
  await denied('payments: no downgrade to legacy', () =>
    verified(owner).doc(at('shared')).update({
      payoutsVersioned: false, technicianPayouts: {}, paidTechnicianIds: [],
    }));
  await denied('payments: no direct legacy aggregate toggle', () =>
    verified(owner).doc(at('legacy')).update({ paymentStatus: 'paid', paidAt: t1 }));
  await denied('payments: no silent removal of active payout history', () =>
    verified(owner).doc(at('shared')).update({
      activeTechnicianPayouts: {}, paidTechnicianIds: [],
    }));
  await denied('payments: immutable receipt date', () =>
    verified(owner).doc(at('receipt')).update({ companyReceivedAt: null }));
  await denied('payments: receipt cannot move to another company', () =>
    verified(owner).doc(at('receipt')).update({ companyId: 'another-company' }));
  await denied('payments: createdAt immutable', () =>
    verified(owner).doc(at('shared')).update({ createdAt: t1 }));
  await ok('payments: lifecycle can change after receipt', () =>
    verified(owner).doc(at('receipt')).update({ status: 'postponed' }));
  await ok('payments: ten current-assignee timestamps fit the job document', async () => {
    const ref = verified(owner).doc(at('max-active'));
    const ids = Array.from({ length: 10 }, (_, i) => `t${i}`);
    await seed(at('max-active'), {
      companyId: 'company-1', companyName: 'AC Co',
      invoiceNumber: 'max-active', clientName: 'Client',
      date: t0, technicianId: ids[0], technicianName: '',
      technicianPhone: '', status: 'completed', paymentStatus: 'unpaid',
      paidAt: null, createdAt: t0,
      payoutsVersioned: true, technicianPayouts: {},
      activeTechnicianPayouts: {}, paidTechnicianIds: [],
      companyReceivedAt: t0, companyReceiptReference: '',
      technicianShares: ids.map((technicianId) => ({ technicianId })),
    });
    await ref.update({
      activeTechnicianPayouts: Object.fromEntries(ids.map((id) => [id, t0])),
      paidTechnicianIds: ids, paymentStatus: 'paid', paidAt: t1,
    });
  });
  await denied('payments: current-assignee timestamps are capped at ten', () =>
    verified(owner).doc(at('too-many-active')).set({
      ...solo,
      activeTechnicianPayouts: Object.fromEntries(
        Array.from({ length: 11 }, (_, i) => [`t${i}`, t0]),
      ),
      technicianShares: Array.from({ length: 10 }, (_, i) => ({
        technicianId: `t${i}`,
      })),
    }));
  await ok('payments: fifty departed payout records fit separate documents', async () => {
    const firestore = verified(owner);
    const batch = firestore.batch();
    for (let i = 0; i < 50; i++) {
      batch.set(
        firestore.doc(`users/${owner}/technician_payout_history/max-${i}`),
        {
          jobId: 'company-payments-max-active',
          technicianId: `former-${i}`,
          paidAt: t0,
          createdAt: t0,
          updatedAt: t0,
        },
      );
    }
    await batch.commit();
  });
  await denied('payments: payout-history records enforce timestamp types', () =>
    verified(owner).doc(
      `users/${owner}/technician_payout_history/bad-timestamp`,
    ).set({
      jobId: 'company-payments-history', technicianId: 'former',
      paidAt: 'not-a-timestamp', createdAt: t0,
    }));
  await denied('payments: payout-history records enforce ID length', () =>
    verified(owner).doc(
      `users/${owner}/technician_payout_history/oversized-id`,
    ).set({
      jobId: 'company-payments-history', technicianId: 'x'.repeat(129),
      paidAt: t0, createdAt: t0,
    }));
  const allTypes = [
    'Split AC', 'Window AC', 'Freestanding AC', 'Cassette AC', 'Duct AC',
    'Uninstallation (Old AC)', 'Uninstallation Split', 'Uninstallation Window',
    'Uninstallation Freestanding', 'Uninstallation Cassette', 'Uninstallation Duct',
  ];
  await ok('payments: shared allocation permits all 11 AC types including uninstallation', () =>
    verified(owner).doc(at('all-ac-types')).set({
      ...solo, acUnits: allTypes.map((type) => ({ type, quantity: 3 })),
      technicianShares: [
        { technicianId: 'tech-1', units: allTypes.map((type) => ({ type, quantity: 1 })) },
        { technicianId: 'tech-2', units: allTypes.map((type) => ({ type, quantity: 2 })) },
      ],
    }));
  await seed(at('legacy-paid'), {
    ...makeJob(), paymentStatus: 'paid', paidAt: t0,
    technicianPayouts: { 'tech-1': t0 },
  });
  await ok('payments: legacy aggregate migrates explicitly', () =>
    verified(owner).doc(at('legacy-paid')).update({
      payoutsVersioned: true,
      activeTechnicianPayouts: { 'tech-1': t0 },
      paidTechnicianIds: ['tech-1'],
    }));
};
