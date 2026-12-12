// Emulator tests for the owner-subtree Firestore rules (D-008, SOLO_CONTRACT §3).
//
// Query/index map (collection scope, owner subtree `users/{uid}/...`):
//   jobs           orderBy(date desc)                         single-field (automatic)
//                  where(technicianId) orderBy(date desc)     composite
//                  where(companyId) orderBy(date desc)        composite
//                  where(paymentStatus) orderBy(date desc)    composite
//                  where(status) orderBy(date desc)           composite
//                  where(invoiceNumber) orderBy(date desc)    composite
//   daily_invoices where(status) orderBy(date desc)           composite
//   invoices       where(kind|status) orderBy(issueDate desc)       composite
//   invoices       orderBy(issueDate desc)                    single-field (automatic)
//   import_batches orderBy(createdAt desc)                    single-field (automatic)
//   expenses, earnings, ac_installs  orderBy/range on date    single-field (automatic)
//   technicians, companies, invoice_claims, import_presets    equality / doc-id only (automatic)
// firestore.indexes.json must contain exactly the composites above.
const fs = require('fs');
const path = require('path');
const assert = require('node:assert/strict');
const {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} = require('@firebase/rules-unit-testing');
const { serverTimestamp, deleteField } = require('firebase/firestore');

const projectId = 'demo-actechs-rules-test';
const rules = fs.readFileSync(path.resolve(__dirname, '../../firestore.rules'), 'utf8');

const OWNER = 'owner-1';
const OTHER = 'owner-2';
const T0 = new Date('2026-09-18T08:00:00Z');
const T1 = new Date('2026-09-19T08:00:00Z');
const traceRules = process.env.AC_TECHS_RULES_TRACE === '1';

let testEnv;
let passed = 0;
const failures = [];

async function check(name, fn) {
  if (traceRules) console.error(`[rules-test:start] ${name}`);
  try {
    await fn();
    passed += 1;
    if (traceRules) console.error(`[rules-test:pass] ${name}`);
  } catch (error) {
    const message = String(error.message || error).split('\n')[0];
    failures.push(`${name}: ${message}`);
    if (traceRules) console.error(`[rules-test:fail] ${name}: ${message}`);
  }
}

const ok = (name, fn) => check(`[allow] ${name}`, () => assertSucceeds(fn()));
const denied = (name, fn) => check(`[deny]  ${name}`, () => assertFails(fn()));

const verified = (uid) => testEnv.authenticatedContext(uid, { email_verified: true }).firestore();
const unverified = (uid) => testEnv.authenticatedContext(uid, { email_verified: false }).firestore();
const anonymous = () => testEnv.unauthenticatedContext().firestore();

const docPath = (uid, col, id) => `users/${uid}/${col}/${id}`;
const colPath = (uid, col) => `users/${uid}/${col}`;

async function seed(pathName, data) {
  await testEnv.withSecurityRulesDisabled((ctx) => ctx.firestore().doc(pathName).set(data));
}

async function exists(pathName) {
  let found;
  await testEnv.withSecurityRulesDisabled(async (ctx) => {
    found = (await ctx.firestore().doc(pathName).get()).exists;
  });
  return found;
}

const str = (length) => 'x'.repeat(length);

// ---- Valid fixtures (one per collection) -----------------------------------
const unit = (type = 'Split AC', quantity = 2) => ({ type, quantity });

const makeJob = () => ({
  companyId: 'company-1',
  companyName: 'AC Co',
  invoiceNumber: '1001',
  clientName: 'Client',
  clientContact: '+966500000000',
  customerCity: 'Lahore',
  customerArea: 'DHA',
  jobType: 'installation',
  acUnits: [unit(), unit('Window AC', 1)],
  charges: {
    acBracket: true,
    bracketCount: 2,
    bracketAmount: 40.5,
    deliveryCharge: false,
    deliveryAmount: 0,
    deliveryNote: '',
  },
  date: T0,
  technicianId: 'tech-1',
  technicianName: 'Tech One',
  technicianPhone: '+966500000001',
  status: 'open',
  paymentStatus: 'unpaid',
  paidAt: null,
  unitsPending: 0,
  pendingReason: '',
  visits: [{ at: T0, technicianId: 'tech-1', kind: 'install', unitsDone: 1, note: '' }],
  assignmentLog: [],
  technicianShares: [
    { technicianId: 'tech-1', technicianName: 'Tech One', technicianPhone: '+966500000001', units: [unit()], bracketCount: 1 },
  ],
  expenses: 12.5,
  expenseNote: 'petrol',
  note: 'first visit',
  sourceDailyInvoiceId: '',
  importMeta: { sheet: 'Sep' },
  createdAt: T0,
  updatedAt: T0,
  isDeleted: false,
  deletedAt: null,
});

const makeTechnician = () => ({
  name: 'Tech One',
  phones: [
    { e164: '+966500000001', country: 'SA', isPrimary: true },
    { e164: '+923001234567', country: 'PK', isPrimary: false },
  ],
  note: '',
  archived: false,
  createdAt: T0,
  updatedAt: T0,
});

const makeCompany = () => ({
  name: 'AC Co',
  invoicePeriodStartDay: 1,
  invoicePeriodEndDay: 31,
  isActive: true,
  logoBase64: '',
  createdAt: T0,
  updatedAt: T0,
});

const makeClaim = () => ({
  invoiceNumber: '1001',
  companyId: 'company-1',
  companyName: 'AC Co',
  reuseMode: 'solo',
  activeJobCount: 1,
  createdBy: OWNER,
  jobId: 'job-1',
  technicianId: 'tech-1',
  createdAt: T0,
  updatedAt: T0,
});

const makeDaily = () => ({
  companyId: 'company-1',
  companyName: 'AC Co',
  invoiceNumber: '2001',
  clientName: 'Client',
  clientContact: '',
  unitsExpected: 3,
  date: T0,
  technicianId: 'tech-1',
  technicianName: 'Tech One',
  technicianPhone: '+966500000001',
  status: 'pending',
  jobId: '',
  source: 'manual',
  note: '',
  createdAt: T0,
  updatedAt: T0,
});

const makeInstall = () => ({
  technicianId: '',
  technicianName: '',
  splitTotal: 4,
  splitShare: 2,
  windowTotal: 1,
  windowShare: 1,
  freestandingTotal: 0,
  freestandingShare: 0,
  note: '',
  date: T0,
  createdAt: T0,
  updatedAt: T0,
  isDeleted: false,
  deletedAt: null,
});

const makeExpense = () => ({
  technicianId: '',
  technicianName: '',
  category: 'Petrol',
  amount: 35,
  note: '',
  expenseType: 'work',
  date: T0,
  createdAt: T0,
  updatedAt: T0,
  isDeleted: false,
  deletedAt: null,
});

const makeEarning = () => ({
  technicianId: '',
  technicianName: '',
  category: 'Scrap sale',
  amount: 120.75,
  note: '',
  paymentType: 'regular',
  date: T0,
  createdAt: T0,
  updatedAt: T0,
  isDeleted: false,
  deletedAt: null,
});

const makeUser = () => ({
  uid: OWNER,
  name: 'Owner',
  email: 'owner@example.com',
  language: 'en',
  themeMode: 'dark',
  phone: '',
  deletionState: '',
  createdAt: T0,
});

const makeBranding = () => ({ companyName: 'AC Co', phoneNumber: '+966500000000', logoBase64: '', updatedAt: T0 });

const makeLine = () => ({
  description: 'AC installation',
  descriptionAr: 'تركيب مكيف',
  quantity: 2,
  unit: 'unit',
  unitPrice: 150,
  discount: 0,
  vatRate: 15,
  vatCategory: 'S',
  exemptionReason: '',
});

const makeInvoice = () => ({
  number: 'INV-2026-000001',
  kind: 'taxInvoice',
  status: 'draft',
  vatMode: 'vat',
  issueDate: T0,
  supplyDate: T0,
  dueDate: T1,
  customerName: 'Al Noor Trading',
  customerNameAr: 'النور للتجارة',
  customerVat: '300000000000003',
  customerPhone: '+966500000010',
  customerAddress: 'Riyadh',
  issuerTechnicianId: 'tech-1',
  issuerTechnicianName: 'Tech One',
  linkedJobId: 'job-1',
  linkedCompanyInvoiceNumber: '1001',
  referenceInvoiceId: '',
  referenceReason: '',
  lines: [makeLine()],
  subtotal: 300,
  discountTotal: 0,
  taxableAmount: 300,
  vatAmount: 45,
  total: 345,
  amountPaid: 0,
  writtenOffAmount: 0,
  writtenOffAt: null,
  writeOffReason: '',
  paymentMethod: 'cash',
  language: 'ar',
  uuid: '11111111-1111-4111-8111-111111111111',
  icv: 1,
  previousHash: '',
  invoiceHash: 'abc=',
  qrBase64: 'QR==',
  zatcaStatus: 'ready',
  note: '',
  createdAt: T0,
  updatedAt: T0,
  isDeleted: false,
  deletedAt: null,
});

const makeIssued = () => ({ ...makeInvoice(), status: 'issued' });

const makePreset = () => ({
  companyId: 'company-1',
  companyName: 'AC Co',
  name: 'Monthly sheet',
  sheetName: 'Sheet1',
  headerRow: 2,
  fingerprint: 'date|invoice|client',
  mappings: { date: 'Date', invoiceNumber: 'Inv #', clientName: 'Customer' },
  defaults: { status: 'completed' },
  dateFormat: 'auto',
  hasTotalsRow: false,
  createdAt: T0,
  updatedAt: T0,
  lastUsedAt: T0,
});

const makeBatch = () => ({
  companyId: 'company-1',
  companyName: 'AC Co',
  fileName: 'sept.xlsx',
  fileSha: 'a'.repeat(64),
  presetId: 'preset-1',
  rowCount: 5,
  importedCount: 4,
  skippedCount: 1,
  jobIds: ['job-1', 'job-2', 'job-3', 'job-4'],
  rolledBack: false,
  createdAt: T0,
  rolledBackAt: null,
});

const makeProfile = () => ({
  sellerNameEn: 'AC Techs',
  sellerNameAr: 'إيه سي تكس',
  vatNumber: '300000000000003',
  vatRegistered: true,
  crNumber: '1010000000',
  streetEn: 'King Fahd Rd',
  streetAr: 'طريق الملك فهد',
  buildingNumber: '1234',
  districtEn: 'Olaya',
  districtAr: 'العليا',
  cityEn: 'Riyadh',
  cityAr: 'الرياض',
  postalCode: '12211',
  country: 'SA',
  phone: '+966500000000',
  email: 'billing@example.com',
  bankName: 'Bank',
  iban: 'SA0000000000000000000000',
  termsEn: 'Net 15',
  termsAr: 'صافي 15',
  footerEn: 'Thanks',
  footerAr: 'شكرا',
  defaultVatRate: 15,
  invoicePrefix: 'INV',
  receiptPrefix: 'RCT',
  creditPrefix: 'CN',
  debitPrefix: 'DN',
  defaultLanguage: 'ar',
  zatcaPhase2Enabled: false,
  updatedAt: T0,
});

const makeSequence = () => ({
  invoiceNext: 5,
  receiptNext: 3,
  creditNext: 2,
  debitNext: 1,
  icv: 4,
  lastHash: 'q1w2e3==',
  year: 2026,
  updatedAt: T0,
});

// ---- Per-collection specs ----------------------------------------------------
// edit: valid change; bad: [label, mutator] pairs that must be rejected on create
// and on update; immutable: fields whose change must be rejected on update only.
const arr = (length, make) => Array.from({ length }, (_, i) => make(i));
const maxJob = () => ({
  ...makeJob(),
  acUnits: arr(20, (i) => unit(`Type ${i}`, 10000)),
  technicianShares: arr(10, (i) => ({
    technicianId: `t${i}`,
    technicianName: str(200),
    technicianPhone: str(40),
    units: arr(8, () => unit()),
    bracketCount: 10000,
  })),
  visits: arr(50, (i) => ({ at: T0, technicianId: `t${i}`, kind: 'install', unitsDone: 1, note: str(500) })),
  assignmentLog: arr(50, () => ({ at: T0, fromTechnicianId: 'a', toTechnicianId: 'b' })),
  importMeta: Object.fromEntries(arr(30, (i) => [`k${i}`, i])),
  note: str(2000),
  expenseNote: str(1000),
  pendingReason: str(500),
  clientName: str(200),
  invoiceNumber: str(200),
});

const specs = [
  {
    col: 'jobs',
    make: makeJob,
    edit: (d) => ({ ...d, status: 'completed', updatedAt: T1 }),
    archive: (d) => ({ ...d, isDeleted: true, deletedAt: T1, updatedAt: T1 }),
    bad: [
      ['status not in enum', (d) => ({ ...d, status: 'pending' })],
      ['paymentStatus not in enum', (d) => ({ ...d, paymentStatus: 'settled' })],
      ['status wrong type', (d) => ({ ...d, status: 1 })],
      ['jobType not in enum', (d) => ({ ...d, jobType: 'repair' })],
      ['jobType wrong type', (d) => ({ ...d, jobType: 1 })],
      ['customerCity too long', (d) => ({ ...d, customerCity: str(121) })],
      ['customerArea wrong type', (d) => ({ ...d, customerArea: 1 })],
      ['maintenance with shared allocation', (d) => ({ ...d, jobType: 'maintenance' })],
      ['empty invoiceNumber', (d) => ({ ...d, invoiceNumber: '' })],
      ['invoiceNumber too long', (d) => ({ ...d, invoiceNumber: str(201) })],
      ['clientName too long', (d) => ({ ...d, clientName: str(201) })],
      ['note too long', (d) => ({ ...d, note: str(2001) })],
      ['pendingReason too long', (d) => ({ ...d, pendingReason: str(501) })],
      ['note wrong type', (d) => ({ ...d, note: 5 })],
      ['date wrong type', (d) => ({ ...d, date: '2026-09-18' })],
      ['createdAt wrong type', (d) => ({ ...d, createdAt: 'now' })],
      ['unitsPending fractional', (d) => ({ ...d, unitsPending: 1.5 })],
      ['unitsPending negative', (d) => ({ ...d, unitsPending: -1 })],
      ['expenses negative', (d) => ({ ...d, expenses: -1 })],
      ['expenses unbounded', (d) => ({ ...d, expenses: 1e12 })],
      ['expenses NaN', (d) => ({ ...d, expenses: NaN })],
      ['expenses string', (d) => ({ ...d, expenses: '12' })],
      ['isDeleted wrong type', (d) => ({ ...d, isDeleted: 'no' })],
      ['acUnits 21 entries', (d) => ({ ...d, acUnits: arr(21, () => unit()) })],
      ['acUnits not a list', (d) => ({ ...d, acUnits: 'x' })],
      ['visits 51 entries', (d) => ({ ...d, visits: arr(51, () => ({ at: T0 })) })],
      ['visits not a list', (d) => ({ ...d, visits: {} })],
      ['assignmentLog 51 entries', (d) => ({ ...d, assignmentLog: arr(51, () => ({ at: T0 })) })],
      ['technicianShares 11 entries', (d) => ({ ...d, technicianShares: arr(11, () => ({ technicianId: 'x' })) })],
      ['share unknown key', (d) => ({ ...d, technicianShares: [{ technicianId: 'x', payout: 1 }] })],
      ['share not a map', (d) => ({ ...d, technicianShares: ['x'] })],
      ['importMeta 31 keys', (d) => ({ ...d, importMeta: Object.fromEntries(arr(31, (i) => [`k${i}`, i])) })],
      ['charges unknown key', (d) => ({ ...d, charges: { ...d.charges, discount: 1 } })],
      ['charges amount negative', (d) => ({ ...d, charges: { ...d.charges, bracketAmount: -1 } })],
      ['charges wrong type', (d) => ({ ...d, charges: 'free' })],
      ['legacy approval key', (d) => ({ ...d, approvedBy: 'someone' })],
      ['legacy techId key', (d) => ({ ...d, techId: 'tech-1' })],
    ],
    missing: ['invoiceNumber', 'clientName', 'date', 'status', 'paymentStatus', 'createdAt'],
    immutable: [],
  },
  {
    col: 'technicians',
    make: makeTechnician,
    edit: (d) => ({ ...d, note: 'senior', updatedAt: T1 }),
    archive: (d) => ({ ...d, archived: true, updatedAt: T1 }),
    restore: { archived: false },
    bad: [
      ['name empty', (d) => ({ ...d, name: '' })],
      ['name too long', (d) => ({ ...d, name: str(201) })],
      ['note too long', (d) => ({ ...d, note: str(1001) })],
      ['archived wrong type', (d) => ({ ...d, archived: 'yes' })],
      ['5 phones', (d) => ({ ...d, phones: arr(5, () => ({ e164: '+966500000001', country: 'SA' })) })],
      ['phones not a list', (d) => ({ ...d, phones: '+966500000001' })],
      ['phone country lowercase', (d) => ({ ...d, phones: [{ e164: '+971500000001', country: 'ae' }] })],
      ['phone country 3 letters', (d) => ({ ...d, phones: [{ e164: '+971500000001', country: 'ARE' }] })],
      ['phone not E.164', (d) => ({ ...d, phones: [{ e164: '0500000001', country: 'SA' }] })],
      ['phone too long', (d) => ({ ...d, phones: [{ e164: `+${'9'.repeat(16)}`, country: 'SA' }] })],
      ['phone unknown key', (d) => ({ ...d, phones: [{ e164: '+966500000001', country: 'SA', label: 'x' }] })],
      ['phone isPrimary wrong type', (d) => ({ ...d, phones: [{ e164: '+966500000001', country: 'SA', isPrimary: 1 }] })],
      ['role key', (d) => ({ ...d, role: 'technician' })],
    ],
    missing: ['name', 'createdAt'],
    immutable: [],
  },
  {
    col: 'companies',
    make: makeCompany,
    edit: (d) => ({ ...d, name: 'AC Co 2', isActive: false, updatedAt: T1 }),
    bad: [
      ['name empty', (d) => ({ ...d, name: '' })],
      ['name too long', (d) => ({ ...d, name: str(201) })],
      ['retired company prefix', (d) => ({ ...d, invoicePrefix: 'AC' })],
      ['start day 0', (d) => ({ ...d, invoicePeriodStartDay: 0 })],
      ['end day 32', (d) => ({ ...d, invoicePeriodEndDay: 32 })],
      ['end day fractional', (d) => ({ ...d, invoicePeriodEndDay: 30.5 })],
      ['isActive wrong type', (d) => ({ ...d, isActive: 'true' })],
      ['logo too large', (d) => ({ ...d, logoBase64: str(300001) })],
      ['supervisor key', (d) => ({ ...d, supervisorId: 's1' })],
    ],
    missing: ['name', 'createdAt'],
    immutable: [],
  },
  {
    col: 'invoice_claims',
    make: makeClaim,
    edit: (d) => ({ ...d, activeJobCount: 0, updatedAt: T1 }),
    bad: [
      ['invoiceNumber empty', (d) => ({ ...d, invoiceNumber: '' })],
      ['invoiceNumber too long', (d) => ({ ...d, invoiceNumber: str(201) })],
      ['activeJobCount negative', (d) => ({ ...d, activeJobCount: -1 })],
      ['activeJobCount string', (d) => ({ ...d, activeJobCount: '1' })],
      ['reuseMode too long', (d) => ({ ...d, reuseMode: str(21) })],
      ['jobId wrong type', (d) => ({ ...d, jobId: 7 })],
      ['techId key', (d) => ({ ...d, techId: 'tech-1' })],
    ],
    missing: ['invoiceNumber', 'createdAt'],
    immutable: [['invoiceNumber', '9999'], ['companyId', 'company-2']],
  },
  {
    col: 'daily_invoices',
    make: makeDaily,
    edit: (d) => ({ ...d, status: 'converted', jobId: 'job-9', updatedAt: T1 }),
    bad: [
      ['status not in enum', (d) => ({ ...d, status: 'assigned' })],
      ['status wrong type', (d) => ({ ...d, status: true })],
      ['source not in enum', (d) => ({ ...d, source: 'fax' })],
      ['jobType not in enum', (d) => ({ ...d, jobType: 'repair' })],
      ['jobType wrong type', (d) => ({ ...d, jobType: 1 })],
      ['invoiceNumber empty', (d) => ({ ...d, invoiceNumber: '' })],
      ['unitsExpected negative', (d) => ({ ...d, unitsExpected: -1 })],
      ['unitsExpected huge', (d) => ({ ...d, unitsExpected: 10001 })],
      ['note too long', (d) => ({ ...d, note: str(2001) })],
      ['date wrong type', (d) => ({ ...d, date: 1758182400000 })],
      ['assignedTechId legacy key', (d) => ({ ...d, assignedTechId: 'tech-1' })],
    ],
    missing: ['invoiceNumber', 'date', 'status', 'createdAt'],
    immutable: [],
  },
  {
    col: 'ac_installs',
    make: makeInstall,
    edit: (d) => ({ ...d, splitShare: 3, updatedAt: T1 }),
    archive: (d) => ({ ...d, isDeleted: true, deletedAt: T1, updatedAt: T1 }),
    bad: [
      ['splitTotal negative', (d) => ({ ...d, splitTotal: -1 })],
      ['windowShare fractional', (d) => ({ ...d, windowShare: 1.5 })],
      ['freestandingTotal huge', (d) => ({ ...d, freestandingTotal: 10001 })],
      ['splitTotal string', (d) => ({ ...d, splitTotal: '4' })],
      ['note too long', (d) => ({ ...d, note: str(1001) })],
      ['isDeleted wrong type', (d) => ({ ...d, isDeleted: 'no' })],
      ['deletedAt wrong type', (d) => ({ ...d, deletedAt: 'today' })],
      ['status key', (d) => ({ ...d, status: 'approved' })],
      ['techId key', (d) => ({ ...d, techId: 'tech-1' })],
    ],
    missing: ['date', 'createdAt'],
    immutable: [],
  },
  {
    col: 'expenses',
    make: makeExpense,
    edit: (d) => ({ ...d, amount: 40, note: 'fuel', updatedAt: T1 }),
    archive: (d) => ({ ...d, isDeleted: true, deletedAt: T1, updatedAt: T1 }),
    bad: [
      ['amount negative', (d) => ({ ...d, amount: -5 })],
      ['amount unbounded', (d) => ({ ...d, amount: 10000001 })],
      ['amount NaN', (d) => ({ ...d, amount: NaN })],
      ['amount string', (d) => ({ ...d, amount: '35' })],
      ['category empty', (d) => ({ ...d, category: '' })],
      ['category too long', (d) => ({ ...d, category: str(101) })],
      ['expenseType not in enum', (d) => ({ ...d, expenseType: 'other' })],
      ['note too long', (d) => ({ ...d, note: str(1001) })],
      ['isDeleted wrong type', (d) => ({ ...d, isDeleted: 1 })],
      ['approval status key', (d) => ({ ...d, status: 'approved' })],
    ],
    missing: ['category', 'amount', 'date', 'createdAt'],
    immutable: [],
  },
  {
    col: 'earnings',
    make: makeEarning,
    edit: (d) => ({ ...d, amount: 200, updatedAt: T1 }),
    archive: (d) => ({ ...d, isDeleted: true, deletedAt: T1, updatedAt: T1 }),
    bad: [
      ['amount negative', (d) => ({ ...d, amount: -0.01 })],
      ['amount unbounded', (d) => ({ ...d, amount: 1e9 })],
      ['amount NaN', (d) => ({ ...d, amount: NaN })],
      ['category too long', (d) => ({ ...d, category: str(101) })],
      ['paymentType too long', (d) => ({ ...d, paymentType: str(31) })],
      ['note wrong type', (d) => ({ ...d, note: ['x'] })],
      ['reviewedBy key', (d) => ({ ...d, reviewedBy: 'admin' })],
    ],
    missing: ['category', 'amount', 'date', 'createdAt'],
    immutable: [],
  },
  {
    col: 'invoices',
    make: makeInvoice,
    orderField: 'issueDate',
    edit: (d) => ({ ...d, note: 'revised draft', total: 400, updatedAt: T1 }),
    archive: (d) => ({ ...d, isDeleted: true, deletedAt: T1, updatedAt: T1 }),
    bad: [
      ['kind not in enum', (d) => ({ ...d, kind: 'proforma' })],
      ['status not in enum', (d) => ({ ...d, status: 'paid' })],
      ['status wrong type', (d) => ({ ...d, status: 1 })],
      ['vatMode not in enum', (d) => ({ ...d, vatMode: 'exempt' })],
      ['paymentMethod not in enum', (d) => ({ ...d, paymentMethod: 'crypto' })],
      ['language not in enum', (d) => ({ ...d, language: 'fr' })],
      ['zatcaStatus not in enum', (d) => ({ ...d, zatcaStatus: 'approved' })],
      ['number too long', (d) => ({ ...d, number: str(41) })],
      ['note too long', (d) => ({ ...d, note: str(2001) })],
      ['customerName too long', (d) => ({ ...d, customerName: str(201) })],
      ['issuerTechnicianId wrong type', (d) => ({ ...d, issuerTechnicianId: 1 })],
      ['issuerTechnicianName too long', (d) => ({ ...d, issuerTechnicianName: str(201) })],
      ['writtenOffAmount negative', (d) => ({ ...d, writtenOffAmount: -1 })],
      ['writtenOffAmount wrong type', (d) => ({ ...d, writtenOffAmount: '10' })],
      ['writtenOffAt wrong type', (d) => ({ ...d, writtenOffAt: 'today' })],
      ['writeOffReason too long', (d) => ({ ...d, writeOffReason: str(501) })],
      ['uuid too long', (d) => ({ ...d, uuid: str(65) })],
      ['qrBase64 too long', (d) => ({ ...d, qrBase64: str(2001) })],
      ['invoiceHash too long', (d) => ({ ...d, invoiceHash: str(89) })],
      ['lines 201 entries', (d) => ({ ...d, lines: arr(201, makeLine) })],
      ['lines not a list', (d) => ({ ...d, lines: 'x' })],
      ['total string', (d) => ({ ...d, total: '345' })],
      ['total NaN', (d) => ({ ...d, total: NaN })],
      ['total unbounded', (d) => ({ ...d, total: 1e12 })],
      ['icv negative', (d) => ({ ...d, icv: -1 })],
      ['icv fractional', (d) => ({ ...d, icv: 1.5 })],
      ['issueDate wrong type', (d) => ({ ...d, issueDate: '2026-09-18' })],
      ['dueDate wrong type', (d) => ({ ...d, dueDate: 5 })],
      ['unknown key', (d) => ({ ...d, discountCode: 'X' })],
    ],
    missing: ['kind', 'status', 'issueDate', 'createdAt'],
    immutable: [],
  },
  {
    col: 'import_presets',
    make: makePreset,
    orderField: 'createdAt',
    edit: (d) => ({ ...d, name: 'Renamed', lastUsedAt: T1, updatedAt: T1 }),
    bad: [
      ['name empty', (d) => ({ ...d, name: '' })],
      ['name too long', (d) => ({ ...d, name: str(201) })],
      ['headerRow negative', (d) => ({ ...d, headerRow: -1 })],
      ['headerRow fractional', (d) => ({ ...d, headerRow: 1.5 })],
      ['mappings 41 keys', (d) => ({ ...d, mappings: Object.fromEntries(arr(41, (i) => [`f${i}`, 'H'])) })],
      ['mappings not a map', (d) => ({ ...d, mappings: ['a'] })],
      ['defaults 41 keys', (d) => ({ ...d, defaults: Object.fromEntries(arr(41, (i) => [`f${i}`, 'v'])) })],
      ['hasTotalsRow wrong type', (d) => ({ ...d, hasTotalsRow: 'yes' })],
      ['fingerprint too long', (d) => ({ ...d, fingerprint: str(501) })],
      ['lastUsedAt wrong type', (d) => ({ ...d, lastUsedAt: 'today' })],
      ['unknown key', (d) => ({ ...d, shared: true })],
    ],
    missing: ['name', 'createdAt'],
    immutable: [],
  },
  {
    col: 'import_batches',
    make: makeBatch,
    orderField: 'createdAt',
    touch: { skippedCount: 2 },
    edit: (d) => ({ ...d, rolledBack: true, rolledBackAt: T1 }),
    bad: [
      ['rowCount negative', (d) => ({ ...d, rowCount: -1 })],
      ['rowCount fractional', (d) => ({ ...d, rowCount: 1.5 })],
      ['importedCount string', (d) => ({ ...d, importedCount: '4' })],
      ['jobIds 2001 entries', (d) => ({ ...d, jobIds: arr(2001, (i) => `j${i}`) })],
      ['jobIds not a list', (d) => ({ ...d, jobIds: 'j1' })],
      ['fileName too long', (d) => ({ ...d, fileName: str(301) })],
      ['fileSha wrong type', (d) => ({ ...d, fileSha: 123 })],
      ['rolledBack wrong type', (d) => ({ ...d, rolledBack: 'no' })],
      ['rolledBackAt wrong type', (d) => ({ ...d, rolledBackAt: 'now' })],
      ['unknown key', (d) => ({ ...d, retries: 1 })],
    ],
    missing: ['createdAt'],
    immutable: [],
    // Import batches carry no updatedAt field (see ImportBatchRepository).
    serverTimestampFields: ['createdAt'],
  },
];

async function runCollectionSpec(spec) {
  const { col, make } = spec;
  const id = 'doc-1';
  const mine = docPath(OWNER, col, id);
  const otherDoc = docPath(OTHER, col, id);
  const touch = spec.touch || { updatedAt: T1 };
  const orderField = spec.orderField || 'date';
  const label = (text) => `${col}: ${text}`;

  // Positive paths by the verified owner.
  await ok(label('create'), () => verified(OWNER).doc(mine).set(make()));
  const stDoc = { ...make() };
  for (const field of spec.serverTimestampFields || ['createdAt', 'updatedAt']) {
    stDoc[field] = serverTimestamp();
  }
  await ok(label('create with server timestamps'), () => verified(OWNER).doc(docPath(OWNER, col, 'st')).set(stDoc));
  await seed(mine, make());
  await ok(label('get own doc'), () => verified(OWNER).doc(mine).get());
  await ok(label('list own collection with limit'), () => verified(OWNER).collection(colPath(OWNER, col)).limit(10).get());
  await ok(label('list ordered by default field'), () => verified(OWNER).collection(colPath(OWNER, col)).orderBy(orderField, 'desc').limit(10).get());
  await ok(label('replace-update with valid change'), () => verified(OWNER).doc(mine).set(spec.edit(make())));
  await ok(label('partial update keeping createdAt'), () => verified(OWNER).doc(mine).update(touch));
  if (spec.archive) {
    await ok(label('archive (isDeleted + deletedAt)'), () => verified(OWNER).doc(mine).set(spec.archive(make())));
    await ok(label('restore from archive'), () => verified(OWNER).doc(mine).update(spec.restore || { isDeleted: false, deletedAt: null }));
  }
  await ok(label('delete'), () => verified(OWNER).doc(mine).delete());
  await seed(mine, make());

  // Unauthenticated.
  await denied(label('anonymous get'), () => anonymous().doc(mine).get());
  await denied(label('anonymous list'), () => anonymous().collection(colPath(OWNER, col)).limit(5).get());
  await denied(label('anonymous create'), () => anonymous().doc(docPath(OWNER, col, 'anon')).set(make()));
  await denied(label('anonymous update'), () => anonymous().doc(mine).update(touch));
  await denied(label('anonymous delete'), () => anonymous().doc(mine).delete());

  // Cross-user access (OTHER is verified but is not the owner).
  await seed(otherDoc, make());
  await denied(label('cross-user get'), () => verified(OTHER).doc(mine).get());
  await denied(label('cross-user list'), () => verified(OTHER).collection(colPath(OWNER, col)).limit(5).get());
  await denied(label('cross-user create'), () => verified(OTHER).doc(docPath(OWNER, col, 'x')).set(make()));
  await denied(label('cross-user update'), () => verified(OTHER).doc(mine).update(touch));
  await denied(label('cross-user delete'), () => verified(OTHER).doc(mine).delete());
  await denied(label('owner cannot read other user doc'), () => verified(OWNER).doc(otherDoc).get());
  await denied(label('owner cannot list other user collection'), () => verified(OWNER).collection(colPath(OTHER, col)).limit(5).get());
  await denied(label('owner cannot write other user doc'), () => verified(OWNER).doc(docPath(OTHER, col, 'y')).set(make()));
  await denied(label('collection-group query'), () => verified(OWNER).collectionGroup(col).limit(5).get());
  await denied(label('root-level create'), () => verified(OWNER).doc(`${col}/${id}`).set(make()));
  await denied(label('root-level read'), () => verified(OWNER).doc(`${col}/${id}`).get());

  // Unverified email: can read own data, cannot create or update.
  await ok(label('unverified owner can read'), () => unverified(OWNER).doc(mine).get());
  await denied(label('unverified create'), () => unverified(OWNER).doc(docPath(OWNER, col, 'unv')).set(make()));
  await denied(label('unverified update'), () => unverified(OWNER).doc(mine).update(touch));
  await denied(label('unverified replace'), () => unverified(OWNER).doc(mine).set(spec.edit(make())));

  // Unknown keys.
  await denied(label('create with unknown key'), () => verified(OWNER).doc(docPath(OWNER, col, 'k')).set({ ...make(), isAdmin: true }));
  await denied(label('update adding unknown key'), () => verified(OWNER).doc(mine).update({ workspaceId: 'w1' }));

  // createdAt rules.
  await denied(label('forged createdAt change on replace'), () => verified(OWNER).doc(mine).set({ ...make(), createdAt: T1 }));
  await denied(label('forged createdAt change on update'), () => verified(OWNER).doc(mine).update({ createdAt: T1 }));
  await denied(label('createdAt as serverTimestamp on update'), () => verified(OWNER).doc(mine).update({ createdAt: serverTimestamp() }));
  await denied(label('createdAt removed on replace'), () => {
    const { createdAt, ...rest } = make();
    return verified(OWNER).doc(mine).set(rest);
  });

  // Required keys.
  for (const key of spec.missing) {
    await denied(label(`create without ${key}`), () => {
      const doc = make();
      delete doc[key];
      return verified(OWNER).doc(docPath(OWNER, col, `m-${key}`)).set(doc);
    });
  }

  // Immutable fields (update only).
  for (const [field, value] of spec.immutable) {
    await denied(label(`update changing immutable ${field}`), () => verified(OWNER).doc(mine).set({ ...make(), [field]: value }));
  }

  // Bad values, on create and on update.
  for (const [what, mutate] of spec.bad) {
    await denied(label(`create: ${what}`), () => verified(OWNER).doc(docPath(OWNER, col, 'bad')).set(mutate(make())));
    await denied(label(`update: ${what}`), () => verified(OWNER).doc(mine).set(mutate(make())));
  }
}

async function runImportContactCases() {
  const col = 'jobs';
  await ok('jobs: maximal valid job fits expression budget', () => verified(OWNER).doc(docPath(OWNER, col, 'max')).set(maxJob()));
  for (const key of ['invoiceNumber', 'clientName', 'date', 'status', 'paymentStatus', 'createdAt']) {
    const incomplete = makeJob();
    delete incomplete[key];
    await denied(`jobs: complete-schema document without ${key} is rejected`, () =>
      verified(OWNER).doc(docPath(OWNER, col, `missing-${key}`)).set(incomplete));
  }
  await ok('jobs: sparse contact-only import remains valid', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'sparse-contact-only')).set({
      invoiceNumber: 'sparse-import',
      clientName: '',
      clientContact: '+966500000001',
      importMeta: { source: 'import' },
      date: T0,
      status: 'open',
      paymentStatus: 'unpaid',
      createdAt: T0,
    }));
  await denied('jobs: sparse named import still requires contact', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'sparse-named-import-no-contact')).set({
      invoiceNumber: 'sparse-import-no-contact',
      clientName: 'Client',
      clientContact: '',
      importMeta: { source: 'import' },
      date: T0,
      status: 'open',
      paymentStatus: 'unpaid',
      createdAt: T0,
    }));
  const contactOnlyJob = {
    ...makeJob(),
    clientName: '',
    clientContact: '+966500000001',
    importMeta: { source: 'import' },
  };
  await ok('jobs: owner can create a contact-only historical job', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'contact-only')).set(contactOnlyJob));
  await denied('jobs: another owner cannot create a contact-only historical job', () =>
    verified(OTHER).doc(docPath(OWNER, col, 'contact-only-other')).set(contactOnlyJob));
  await denied('jobs: contact-only name requires imported source metadata', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'contact-only-manual')).set({
      ...contactOnlyJob,
      importMeta: { source: 'manual' },
    }));
  await denied('jobs: contact-only import still requires contact', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'contact-only-no-contact')).set({
      ...contactOnlyJob,
      clientContact: '',
    }));
  await ok('jobs: manual named job can omit contact', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'manual-no-contact')).set({
      ...makeJob(),
      clientContact: '',
    }));
  await denied('jobs: named import still requires contact', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'named-import-no-contact')).set({
      ...makeJob(),
      clientContact: '',
      importMeta: { source: 'import' },
    }));
  await ok('jobs: named import with contact remains valid', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'named-import-with-contact')).set({
      ...makeJob(),
      importMeta: { source: 'import' },
    }));
  await ok('jobs: general update preserves named import contact', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'named-import-with-contact')).update({
      note: 'reviewed',
      updatedAt: T1,
    }));
  const legacyNamedImportWithoutContact = {
    ...makeJob(),
    clientContact: '',
    importMeta: { source: 'import' },
  };
  await seed(docPath(OWNER, col, 'legacy-named-import-no-contact-general'), legacyNamedImportWithoutContact);
  await denied('jobs: general update cannot preserve a contactless import', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'legacy-named-import-no-contact-general')).update({
      note: 'reviewed',
      updatedAt: T1,
    }));
  await seed(docPath(OWNER, col, 'legacy-named-import-no-contact'), legacyNamedImportWithoutContact);
  await denied('jobs: payment-only update cannot preserve a contactless import', () =>
    verified(OWNER).doc(docPath(OWNER, col, 'legacy-named-import-no-contact')).update({
      paymentStatus: 'paid',
      paidAt: T1,
      updatedAt: T1,
    }));
  await ok('jobs: append visit by partial update', () => verified(OWNER).doc(docPath(OWNER, col, 'max')).update({ visits: arr(50, () => ({ at: T1 })) }));
  await denied('jobs: partial update exceeding the visits cap', () => verified(OWNER).doc(docPath(OWNER, col, 'max')).update({ visits: arr(51, () => ({ at: T1 })) }));
}

async function runExtraJobCases() {
  const col = 'jobs';
  await require('./company_payment_rules_cases')({
    ok, denied, verified, unverified, anonymous, seed, makeJob,
    owner: OWNER, other: OTHER, t0: T0, t1: T1,
  });
  const maintenance = { ...makeJob(), jobType: 'maintenance', acUnits: [], technicianShares: [] };
  await ok('jobs: owner ingests unitless maintenance', () => verified(OWNER).doc(docPath(OWNER, col, 'maintenance')).set(maintenance));
  await denied('jobs: cross-owner maintenance ingestion', () => verified(OTHER).doc(docPath(OWNER, col, 'maintenance-other')).set(maintenance));
  await denied('jobs: cross-owner maintenance read', () => verified(OTHER).doc(docPath(OWNER, col, 'maintenance')).get());
  await ok('companies: legacy prefix removed on user edit', async () => {
    const at = docPath(OWNER, 'companies', 'legacy-prefix');
    const before = { ...makeCompany(), invoicePrefix: 'AC', logoBase64: 'logo' };
    await seed(at, before);
    await assertSucceeds(verified(OWNER).doc(at).update({
      invoicePrefix: deleteField(),
      name: 'Updated', updatedAt: T1,
    }));
    const after = (await verified(OWNER).doc(at).get()).data();
    assert.strictEqual(after.invoicePrefix, undefined);
    assert.strictEqual(after.logoBase64, 'logo');
    assert.strictEqual(after.createdAt.toMillis(), T0.getTime());
  });
  await ok('jobs: minimal required-only job', () => verified(OWNER).doc(docPath(OWNER, col, 'min')).set({
    invoiceNumber: '5', clientName: 'C', date: T0, status: 'open', paymentStatus: 'unpaid', createdAt: T0,
  }));
  await runImportContactCases();
  for (const status of ['open', 'completed', 'partial', 'postponed', 'cancelled']) {
    await ok(`jobs: status ${status}`, () => verified(OWNER).doc(docPath(OWNER, col, `s-${status}`)).set({ ...makeJob(), status }));
  }
  for (const paymentStatus of ['unpaid', 'paid']) {
    if (paymentStatus === 'paid') {
      await seed(docPath(OWNER, col, 'p-paid'), { ...makeJob(), paymentStatus, paidAt: T0 });
      await ok('jobs: persisted legacy paid remains readable', () => verified(OWNER).doc(docPath(OWNER, col, 'p-paid')).get());
    } else {
      await ok(`jobs: paymentStatus ${paymentStatus}`, () => verified(OWNER).doc(docPath(OWNER, col, `p-${paymentStatus}`)).set({ ...makeJob(), paymentStatus }));
    }
  }
  await ok('jobs: invoice lookup query', () => verified(OWNER).collection(colPath(OWNER, col)).where('invoiceNumber', '==', '1001').limit(5).get());
  await ok('jobs: technician filtered query', () => verified(OWNER).collection(colPath(OWNER, col)).where('technicianId', '==', 'tech-1').orderBy('date', 'desc').limit(5).get());
  await ok('jobs: unpaid filtered query', () => verified(OWNER).collection(colPath(OWNER, col)).where('paymentStatus', '==', 'unpaid').orderBy('date', 'desc').limit(5).get());
}

async function runInvoiceCases() {
  const col = 'invoices';
  const at = (id) => docPath(OWNER, col, id);
  const own = () => verified(OWNER);

  await ok('invoices: draft -> issued (full edit while draft)', async () => {
    await seed(at('flow'), makeInvoice());
    await assertSucceeds(own().doc(at('flow')).set({ ...makeIssued(), updatedAt: T1 }));
  });
  await ok('invoices: create directly as issued', () => own().doc(at('direct')).set(makeIssued()));
  await ok('invoices: every kind', async () => {
    for (const kind of ['taxInvoice', 'simplifiedInvoice', 'nonVatInvoice', 'creditNote', 'debitNote', 'cashReceipt']) {
      await assertSucceeds(own().doc(at(`k-${kind}`)).set({ ...makeInvoice(), kind }));
    }
  });
  await ok('invoices: every zatca status', async () => {
    for (const zatcaStatus of ['notApplicable', 'ready', 'pendingClearance', 'cleared', 'reported', 'rejected']) {
      await assertSucceeds(own().doc(at(`z-${zatcaStatus}`)).set({ ...makeInvoice(), zatcaStatus }));
    }
  });
  await ok('invoices: minimal required-only invoice', () => own().doc(at('min')).set({
    kind: 'cashReceipt', status: 'draft', issueDate: T0, createdAt: T0,
  }));
  await ok('invoices: maximal invoice (200 lines, long strings)', () => own().doc(at('max')).set({
    ...makeInvoice(),
    lines: arr(200, makeLine),
    note: str(2000),
    customerName: str(200),
    customerNameAr: str(200),
    customerAddress: str(500),
    qrBase64: str(2000),
    invoiceHash: str(88),
    previousHash: str(88),
    uuid: str(64),
    number: str(40),
  }));
  await ok('invoices: kind query', () => own().collection(colPath(OWNER, col)).where('kind', '==', 'taxInvoice').orderBy('issueDate', 'desc').limit(5).get());
  await ok('invoices: status query', () => own().collection(colPath(OWNER, col)).where('status', '==', 'issued').orderBy('issueDate', 'desc').limit(5).get());
  await ok('invoices: draft can be cancelled', async () => {
    await seed(at('draft-cancel'), makeInvoice());
    await assertSucceeds(own().doc(at('draft-cancel')).update({ status: 'cancelled', updatedAt: T1 }));
  });

  // Issued invoice: only the contract's keys may change.
  const issuedId = 'issued-1';
  await seed(at(issuedId), makeIssued());
  const issued = () => own().doc(at(issuedId));
  await ok('invoices: issued -> amountPaid update', () => issued().update({ amountPaid: 345, updatedAt: T1 }));
  await ok('invoices: issued -> bad-debt write-off fields update', () => issued().update({
    amountPaid: 100,
    writtenOffAmount: 245,
    writtenOffAt: T1,
    writeOffReason: 'Uncollectible balance',
    updatedAt: T1,
  }));
  await ok('invoices: issued -> zatcaStatus update', () => issued().update({ zatcaStatus: 'cleared', updatedAt: T1 }));
  await ok('invoices: issued -> note update', () => issued().update({ note: 'paid by transfer', updatedAt: T1 }));
  await ok('invoices: issued -> archive flags', () => issued().update({ isDeleted: true, deletedAt: T1, updatedAt: T1 }));
  await ok('invoices: issued -> restore flags', () => issued().update({ isDeleted: false, deletedAt: null, updatedAt: T1 }));
  const frozen = {
    total: 1,
    subtotal: 1,
    vatAmount: 0,
    taxableAmount: 1,
    discountTotal: 5,
    number: 'INV-2026-999999',
    kind: 'creditNote',
    vatMode: 'nonVat',
    issueDate: T1,
    supplyDate: T1,
    dueDate: T0,
    customerName: 'Someone else',
    customerVat: '300000000000004',
    customerAddress: 'Elsewhere',
    issuerTechnicianId: 'tech-2',
    issuerTechnicianName: 'Other Tech',
    lines: [{ ...makeLine(), unitPrice: 1 }],
    uuid: '22222222-2222-4222-8222-222222222222',
    icv: 2,
    previousHash: 'abc=',
    invoiceHash: 'zzz=',
    qrBase64: 'ZZ==',
    paymentMethod: 'bank',
    language: 'ur',
    linkedJobId: 'job-2',
    referenceInvoiceId: 'inv-0',
    createdAt: T1,
  };
  for (const [field, value] of Object.entries(frozen)) {
    await denied(`invoices: issued -> cannot change ${field}`, () => issued().update({ [field]: value, updatedAt: T1 }));
  }
  await denied('invoices: issued -> cannot revert to draft', () => issued().update({ status: 'draft', updatedAt: T1 }));
  await denied('invoices: issued -> cannot add unknown key', () => issued().update({ discountCode: 'X' }));
  await denied('invoices: issued -> allowed key with bad type', () => issued().update({ amountPaid: 'all' }));
  await denied('invoices: issued -> full replace with different financials', () => issued().set({ ...makeIssued(), total: 1 }));
  await ok('invoices: issued -> full replace with identical financials and new note', () => issued().set({ ...makeIssued(), note: 'same numbers', updatedAt: T1 }));
  await denied('invoices: issued -> unverified owner cannot cancel', () => unverified(OWNER).doc(at(issuedId)).update({ status: 'cancelled' }));
  await denied('invoices: issued -> other user cannot cancel', () => verified(OTHER).doc(at(issuedId)).update({ status: 'cancelled' }));

  // Cancellation is terminal.
  await ok('invoices: issued -> cancelled', () => issued().update({ status: 'cancelled', updatedAt: T1 }));
  await ok('invoices: cancelled -> note/amountPaid still editable', () => issued().update({ note: 'void', amountPaid: 0, updatedAt: T1 }));
  await denied('invoices: cancelled -> cannot be re-issued', () => issued().update({ status: 'issued' }));
  await denied('invoices: cancelled -> cannot return to draft', () => issued().update({ status: 'draft' }));
  await denied('invoices: cancelled -> financials stay frozen', () => issued().update({ total: 1 }));
  await denied('invoices: cancelled -> lines stay frozen', () => issued().update({ lines: [] }));
  await ok('invoices: owner can delete an issued invoice (account wipe)', () => issued().delete());
  await denied('invoices: unverified owner cannot create', () => unverified(OWNER).doc(at('unv-new')).set(makeInvoice()));
}

async function runSettingsCases() {
  const profile = docPath(OWNER, 'settings', 'invoice_profile');
  const sequence = docPath(OWNER, 'settings', 'invoice_sequence');
  const phoneCountry = docPath(OWNER, 'settings', 'phone_country_preference');
  const own = () => verified(OWNER);

  await ok('phone country preference: owner creates', () => own().doc(phoneCountry).set({
    defaultPhoneCountry: 'SA', updatedAt: serverTimestamp(),
  }));
  await ok('phone country preference: other supported country', () => own().doc(phoneCountry).set({
    defaultPhoneCountry: 'US', updatedAt: serverTimestamp(),
  }));
  await ok('phone country preference: owner updates', () => own().doc(phoneCountry).set({
    defaultPhoneCountry: 'PK', updatedAt: serverTimestamp(),
  }));
  await ok('phone country preference: owner reads', () => own().doc(phoneCountry).get());
  await denied('phone country preference: anonymous read', () => anonymous().doc(phoneCountry).get());
  await denied('phone country preference: cross-user read', () => verified(OTHER).doc(phoneCountry).get());
  await denied('phone country preference: cross-user write', () => verified(OTHER).doc(phoneCountry).set({
    defaultPhoneCountry: 'PK', updatedAt: serverTimestamp(),
  }));
  await denied('phone country preference: unverified write', () => unverified(OWNER).doc(phoneCountry).set({
    defaultPhoneCountry: 'PK', updatedAt: serverTimestamp(),
  }));
  await denied('phone country preference: invalid country shape', () => own().doc(phoneCountry).set({
    defaultPhoneCountry: 'pk', updatedAt: serverTimestamp(),
  }));
  await denied('phone country preference: unsupported country code', () => own().doc(phoneCountry).set({
    defaultPhoneCountry: 'ZZ', updatedAt: serverTimestamp(),
  }));
  await denied('phone country preference: unknown key', () => own().doc(phoneCountry).set({
    defaultPhoneCountry: 'PK', updatedAt: serverTimestamp(), rawPhone: '5551234',
  }));

  await ok('invoice_profile: owner creates', () => own().doc(profile).set(makeProfile()));
  await ok('invoice_profile: owner merge update', () => own().doc(profile).set({ termsEn: 'Net 30', updatedAt: serverTimestamp() }, { merge: true }));
  await ok('invoice_profile: owner reads', () => own().doc(profile).get());
  await ok('invoice_profile: empty vat/building/postal allowed (unregistered seller)', () => own().doc(profile).set({
    ...makeProfile(), vatNumber: '', vatRegistered: false, buildingNumber: '', postalCode: '',
  }));
  await ok('invoice_profile: Urdu default language', () => own().doc(profile).set({ ...makeProfile(), defaultLanguage: 'ur' }));
  await ok('invoice_profile: owner deletes', () => own().doc(profile).delete());
  await seed(profile, makeProfile());
  await denied('invoice_profile: anonymous read', () => anonymous().doc(profile).get());
  await denied('invoice_profile: cross-user read', () => verified(OTHER).doc(profile).get());
  await denied('invoice_profile: cross-user write', () => verified(OTHER).doc(profile).set(makeProfile()));
  await denied('invoice_profile: unverified write', () => unverified(OWNER).doc(profile).set(makeProfile()));
  const badProfiles = [
    ['vat 14 digits', { vatNumber: '30000000000003' }],
    ['vat not starting with 3', { vatNumber: '400000000000003' }],
    ['vat not ending with 3', { vatNumber: '300000000000004' }],
    ['vat letters', { vatNumber: '3000000000000a3' }],
    ['building 3 digits', { buildingNumber: '123' }],
    ['postal 6 digits', { postalCode: '123456' }],
    ['country 3 letters', { country: 'SAU' }],
    ['defaultLanguage en', { defaultLanguage: 'en' }],
    ['defaultVatRate above 100', { defaultVatRate: 101 }],
    ['defaultVatRate negative', { defaultVatRate: -1 }],
    ['defaultVatRate string', { defaultVatRate: '15' }],
    ['prefix too long', { invoicePrefix: str(11) }],
    ['seller name too long', { sellerNameEn: str(201) }],
    ['terms too long', { termsEn: str(2001) }],
    ['vatRegistered wrong type', { vatRegistered: 'yes' }],
    ['zatcaPhase2Enabled wrong type', { zatcaPhase2Enabled: 1 }],
    ['unknown key', { apiToken: 'secret' }],
  ];
  for (const [what, patch] of badProfiles) {
    await denied(`invoice_profile: ${what}`, () => own().doc(profile).set({ ...makeProfile(), ...patch }));
  }

  // Sequence counters never move backwards (inside a year); ICV never.
  await ok('invoice_sequence: owner creates', () => own().doc(sequence).set(makeSequence()));
  await seed(sequence, makeSequence());
  await ok('invoice_sequence: reads', () => own().doc(sequence).get());
  await ok('invoice_sequence: advance invoice counter + icv + hash', () => own().doc(sequence).update({ invoiceNext: 6, icv: 5, lastHash: 'new==', updatedAt: T1 }));
  await seed(sequence, makeSequence());
  await ok('invoice_sequence: same values (idempotent write)', () => own().doc(sequence).set(makeSequence()));
  await ok('invoice_sequence: advance every counter', () => own().doc(sequence).update({ invoiceNext: 9, receiptNext: 9, creditNext: 9, debitNext: 9, icv: 9 }));
  await seed(sequence, makeSequence());
  await ok('invoice_sequence: new year may restart numbering', () => own().doc(sequence).update({ year: 2027, invoiceNext: 1, receiptNext: 1, creditNext: 1, debitNext: 1 }));
  await seed(sequence, makeSequence());
  await ok('invoice_sequence: atomic transaction-style increment', () => own().doc(sequence).update({ invoiceNext: 6 }));
  const decreases = [
    ['invoiceNext decrease', { invoiceNext: 4 }],
    ['receiptNext decrease', { receiptNext: 2 }],
    ['creditNext decrease', { creditNext: 1 }],
    ['icv decrease', { icv: 3 }],
    ['icv decrease even in a new year', { year: 2027, icv: 3 }],
    ['year decrease', { year: 2025, invoiceNext: 99 }],
    ['counter decrease in same year with icv up', { invoiceNext: 1, icv: 9 }],
  ];
  for (const [what, patch] of decreases) {
    await seed(sequence, makeSequence());
    await denied(`invoice_sequence: ${what}`, () => own().doc(sequence).update(patch));
  }
  await seed(sequence, { ...makeSequence(), debitNext: 4 });
  await denied('invoice_sequence: debitNext decrease', () => own().doc(sequence).update({ debitNext: 3 }));
  await seed(sequence, makeSequence());
  await denied('invoice_sequence: replace-set lowering counter', () => own().doc(sequence).set({ ...makeSequence(), invoiceNext: 2 }));
  await denied('invoice_sequence: invoiceNext zero', () => own().doc(sequence).update({ invoiceNext: 0 }));
  await denied('invoice_sequence: invoiceNext fractional', () => own().doc(sequence).update({ invoiceNext: 6.5 }));
  await denied('invoice_sequence: invoiceNext string', () => own().doc(sequence).update({ invoiceNext: '6' }));
  await denied('invoice_sequence: lastHash too long', () => own().doc(sequence).update({ lastHash: str(89) }));
  await denied('invoice_sequence: unknown key', () => own().doc(sequence).update({ extra: 1 }));
  await denied('invoice_sequence: create with zero counter', () => verified('owner-8').doc(docPath('owner-8', 'settings', 'invoice_sequence')).set({ ...makeSequence(), invoiceNext: 0 }));
  await ok('invoice_sequence: create with valid counters for a fresh owner', () => verified('owner-8').doc(docPath('owner-8', 'settings', 'invoice_sequence')).set(makeSequence()));
  await denied('invoice_sequence: cross-user update', () => verified(OTHER).doc(sequence).update({ invoiceNext: 50 }));
  await denied('invoice_sequence: cross-user read', () => verified(OTHER).doc(sequence).get());
  await denied('invoice_sequence: anonymous read', () => anonymous().doc(sequence).get());
  await denied('invoice_sequence: unverified update', () => unverified(OWNER).doc(sequence).update({ invoiceNext: 6 }));
  await ok('invoice_sequence: owner delete (account wipe)', () => own().doc(sequence).delete());

  await ok('settings: owner can list settings (wipe pass)', () => own().collection(colPath(OWNER, 'settings')).limit(10).get());
  await denied('settings: owner cannot write unknown settings doc', () => own().doc(docPath(OWNER, 'settings', 'approval_config')).set({ a: 1 }));
  await denied('settings: other user cannot list settings', () => verified(OTHER).collection(colPath(OWNER, 'settings')).limit(10).get());
}

async function runExtraCases() {
  await runExtraJobCases();
  await runInvoiceCases();
  await runSettingsCases();

  for (const type of ['Split AC', 'Window AC', 'Freestanding AC', 'Cassette AC']) {
    await ok(`jobs: unit type ${type}`, () => verified(OWNER).doc(docPath(OWNER, 'jobs', `u-${type}`)).set({ ...makeJob(), acUnits: [unit(type, 1)] }));
  }
  await ok('technicians: no phones', () => verified(OWNER).doc(docPath(OWNER, 'technicians', 'np')).set({ ...makeTechnician(), phones: [] }));
  await ok('technicians: four phones', () => verified(OWNER).doc(docPath(OWNER, 'technicians', 'fp')).set({
    ...makeTechnician(), phones: arr(4, (i) => ({ e164: `+96650000000${i}`, country: i % 2 ? 'PK' : 'SA' })),
  }));
  await ok('technicians: duplicate names allowed', () => verified(OWNER).doc(docPath(OWNER, 'technicians', 'dup')).set(makeTechnician()));
  for (const phone of [
    { e164: '+971501234567', country: 'AE' },
    { e164: '+14155550123', country: 'US' },
    { e164: '+447911123456', country: 'GB' },
  ]) {
    await ok(`technicians: global phone ${phone.country}`, () => verified(OWNER).doc(docPath(OWNER, 'technicians', `g-${phone.country}`)).set({ ...makeTechnician(), phones: [phone] }));
  }
  await ok('daily_invoices: status filtered query', () => verified(OWNER).collection(colPath(OWNER, 'daily_invoices')).where('status', '==', 'pending').orderBy('date', 'desc').limit(5).get());
  for (const status of ['pending', 'converted', 'dismissed']) {
    await ok(`daily_invoices: status ${status}`, () => verified(OWNER).doc(docPath(OWNER, 'daily_invoices', `s-${status}`)).set({ ...makeDaily(), status }));
  }
  await ok('daily_invoices: maintenance type', () => verified(OWNER).doc(docPath(OWNER, 'daily_invoices', 'maintenance')).set({ ...makeDaily(), jobType: 'maintenance', unitsExpected: 0 }));
  await denied('daily_invoices: cross-owner maintenance', () => verified(OTHER).doc(docPath(OWNER, 'daily_invoices', 'maintenance-other')).set({ ...makeDaily(), jobType: 'maintenance' }));
  for (const source of ['manual', 'excel', 'ocr']) {
    await ok(`daily_invoices: source ${source}`, () => verified(OWNER).doc(docPath(OWNER, 'daily_invoices', `src-${source}`)).set({ ...makeDaily(), source }));
  }
  await ok('expenses: home expense type', () => verified(OWNER).doc(docPath(OWNER, 'expenses', 'home')).set({ ...makeExpense(), expenseType: 'home' }));
  await ok('daily_invoices: customer details with per-type units', () => verified(OWNER).doc(docPath(OWNER, 'daily_invoices', 'cust')).set({
    ...makeDaily(),
    clientName: 'Imran',
    clientContact: '+923001234567',
    customerCity: 'Lahore',
    customerArea: 'DHA Phase 5',
    acUnits: [
      unit('Split AC', 2), unit('Window AC', 3), unit('Freestanding AC', 1),
      unit('Duct AC', 1), unit('Uninstallation Cassette', 1),
      unit('Uninstallation Duct', 1),
    ],
  }));
  await denied('daily_invoices: customerCity too long', () => verified(OWNER).doc(docPath(OWNER, 'daily_invoices', 'cust-bad')).set({ ...makeDaily(), customerCity: str(121) }));
  await denied('daily_invoices: acUnits not a list', () => verified(OWNER).doc(docPath(OWNER, 'daily_invoices', 'cust-bad2')).set({ ...makeDaily(), acUnits: 'Split AC' }));
  await ok('earnings: zero amount', () => verified(OWNER).doc(docPath(OWNER, 'earnings', 'zero')).set({ ...makeEarning(), amount: 0 }));
}

async function runUserAndSettingsCases() {
  const me = `users/${OWNER}`;
  const others = `users/${OTHER}`;

  await ok('users: verified owner creates profile', () => verified(OWNER).doc(me).set(makeUser()));
  await ok('users: create without optional uid', () => {
    const { uid, ...rest } = makeUser();
    return verified(OTHER).doc(others).set(rest);
  });
  await ok('users: owner reads profile', () => verified(OWNER).doc(me).get());
  await ok('users: owner updates language/theme', () => verified(OWNER).doc(me).update({ language: 'ur', themeMode: 'light' }));
  await ok('users: owner marks deletionState wiping', () => verified(OWNER).doc(me).update({ deletionState: 'wiping' }));
  for (const language of ['en', 'ur', 'ar']) {
    await ok(`users: language ${language}`, () => verified(OWNER).doc(me).update({ language }));
  }

  await denied('users: anonymous read', () => anonymous().doc(me).get());
  await denied('users: anonymous create', () => anonymous().doc('users/anon').set(makeUser()));
  await denied('users: unverified create', () => unverified('owner-3').doc('users/owner-3').set({ ...makeUser(), uid: 'owner-3' }));
  await denied('users: unverified update', () => unverified(OWNER).doc(me).update({ language: 'en' }));
  await ok('users: unverified owner can still read profile', () => unverified(OWNER).doc(me).get());
  await denied('users: cross-user read', () => verified(OTHER).doc(me).get());
  await denied('users: cross-user create', () => verified(OTHER).doc('users/owner-9').set({ ...makeUser(), uid: 'owner-9' }));
  await denied('users: cross-user update', () => verified(OTHER).doc(me).update({ name: 'Hacked' }));
  await denied('users: cross-user delete', () => verified(OTHER).doc(me).delete());
  await denied('users: list all users', () => verified(OWNER).collection('users').limit(5).get());
  await denied('users: uid field must match auth uid', () => verified('owner-4').doc('users/owner-4').set({ ...makeUser(), uid: OWNER }));
  await denied('users: unknown key (role)', () => verified('owner-5').doc('users/owner-5').set({ ...makeUser(), uid: 'owner-5', role: 'admin' }));
  await denied('users: update adds unknown key', () => verified(OWNER).doc(me).update({ role: 'admin' }));
  await denied('users: language not in enum', () => verified(OWNER).doc(me).update({ language: 'fr' }));
  await denied('users: themeMode not in enum', () => verified(OWNER).doc(me).update({ themeMode: 'neon' }));
  await denied('users: deletionState not in enum', () => verified(OWNER).doc(me).update({ deletionState: 'gone' }));
  await denied('users: name too long', () => verified(OWNER).doc(me).update({ name: str(201) }));
  await denied('users: name wrong type', () => verified(OWNER).doc(me).update({ name: 5 }));
  await denied('users: phone too long', () => verified(OWNER).doc(me).update({ phone: str(41) }));
  await denied('users: createdAt forged on update', () => verified(OWNER).doc(me).update({ createdAt: T1 }));
  await denied('users: create without createdAt', () => {
    const { createdAt, ...rest } = makeUser();
    return verified('owner-6').doc('users/owner-6').set({ ...rest, uid: 'owner-6' });
  });
  await denied('users: create without name', () => {
    const { name, ...rest } = makeUser();
    return verified('owner-7').doc('users/owner-7').set({ ...rest, uid: 'owner-7' });
  });

  // settings/branding
  const branding = docPath(OWNER, 'settings', 'branding');
  await ok('branding: owner creates', () => verified(OWNER).doc(branding).set(makeBranding()));
  await ok('branding: owner merges update', () => verified(OWNER).doc(branding).set({ companyName: 'New', updatedAt: serverTimestamp() }, { merge: true }));
  await ok('branding: owner reads', () => verified(OWNER).doc(branding).get());
  await ok('branding: owner deletes', () => verified(OWNER).doc(branding).delete());
  await seed(branding, makeBranding());
  await denied('branding: anonymous read', () => anonymous().doc(branding).get());
  await denied('branding: cross-user read', () => verified(OTHER).doc(branding).get());
  await denied('branding: cross-user write', () => verified(OTHER).doc(branding).set(makeBranding()));
  await denied('branding: unverified write', () => unverified(OWNER).doc(branding).set(makeBranding()));
  await denied('branding: other doc id', () => verified(OWNER).doc(docPath(OWNER, 'settings', 'other')).set(makeBranding()));
  await denied('branding: unknown key', () => verified(OWNER).doc(branding).set({ ...makeBranding(), theme: 'x' }));
  await denied('branding: companyName too long', () => verified(OWNER).doc(branding).set({ ...makeBranding(), companyName: str(201) }));
  await denied('branding: phoneNumber too long', () => verified(OWNER).doc(branding).set({ ...makeBranding(), phoneNumber: str(41) }));
  await denied('branding: logo too large', () => verified(OWNER).doc(branding).set({ ...makeBranding(), logoBase64: str(300001) }));
  await denied('branding: wrong type', () => verified(OWNER).doc(branding).set({ ...makeBranding(), companyName: 7 }));
}

async function runRootAndDefaultDenyCases() {
  const roots = ['jobs', 'expenses', 'earnings', 'ac_installs', 'companies', 'invoice_claims',
    'technicians', 'daily_invoices', 'customers', 'invoices', 'import_presets', 'import_batches',
    'app_settings', 'workspaces', 'shared_install_aggregates', 'settings'];
  for (const name of roots) {
    await denied(`root /${name}: owner write`, () => verified(OWNER).doc(`${name}/doc`).set({ a: 1 }));
    await denied(`root /${name}: owner read`, () => verified(OWNER).doc(`${name}/doc`).get());
    await denied(`root /${name}: owner list`, () => verified(OWNER).collection(name).limit(3).get());
  }
  await denied('unknown subcollection under owner: write', () => verified(OWNER).doc(docPath(OWNER, 'notes', 'n1')).set({ a: 1 }));
  await denied('unknown subcollection under owner: read', () => verified(OWNER).doc(docPath(OWNER, 'notes', 'n1')).get());
  await denied('nested sub-subcollection under a job: write', () => verified(OWNER).doc(`${docPath(OWNER, 'jobs', 'doc-1')}/history/h1`).set({ a: 1 }));
  await denied('nested sub-subcollection under a job: read', () => verified(OWNER).doc(`${docPath(OWNER, 'jobs', 'doc-1')}/history/h1`).get());
}

async function runWipeCases() {
  const cols = specs.map((spec) => ({ col: spec.col, make: spec.make }));
  const seedUser = (uid) => testEnv.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await db.doc(`users/${uid}`).set({ ...makeUser(), uid });
    await db.doc(docPath(uid, 'settings', 'branding')).set(makeBranding());
    await db.doc(docPath(uid, 'settings', 'invoice_profile')).set(makeProfile());
    await db.doc(docPath(uid, 'settings', 'invoice_sequence')).set(makeSequence());
    await db.doc(docPath(uid, 'settings', 'phone_country_preference')).set({
      defaultPhoneCountry: 'PK',
      updatedAt: T1,
    });
    for (const { col, make } of cols) {
      for (let i = 0; i < 3; i += 1) await db.doc(docPath(uid, col, `w${i}`)).set(make());
    }
  });
  await seedUser('wipe-1');
  await seedUser('wipe-2');

  const db = verified('wipe-1');
  await ok('wipe: owner batch-deletes every subcollection doc', async () => {
    const batch = db.batch();
    for (const { col } of cols) {
      for (let i = 0; i < 3; i += 1) batch.delete(db.doc(docPath('wipe-1', col, `w${i}`)));
    }
    batch.delete(db.doc(docPath('wipe-1', 'settings', 'branding')));
    batch.delete(db.doc(docPath('wipe-1', 'settings', 'invoice_profile')));
    batch.delete(db.doc(docPath('wipe-1', 'settings', 'invoice_sequence')));
    batch.delete(db.doc(docPath('wipe-1', 'settings', 'phone_country_preference')));
    await batch.commit();
  });
  await check('wipe: owner subtree is empty afterwards', async () => {
    for (const { col } of cols) {
      for (let i = 0; i < 3; i += 1) {
        if (await exists(docPath('wipe-1', col, `w${i}`))) throw new Error(`${col}/w${i} still exists`);
      }
    }
    for (const id of ['branding', 'invoice_profile', 'invoice_sequence', 'phone_country_preference']) {
      if (await exists(docPath('wipe-1', 'settings', id))) throw new Error(`settings/${id} still exists`);
    }
  });
  await ok('wipe: owner deletes profile last', () => db.doc('users/wipe-1').delete());
  await check('wipe: other user data untouched', async () => {
    for (const { col } of cols) {
      if (!(await exists(docPath('wipe-2', col, 'w0')))) throw new Error(`${col}/w0 of other user was deleted`);
    }
  });
  await denied('wipe: other user cannot batch-delete a subtree they do not own', async () => {
    const other = verified('wipe-1');
    const batch = other.batch();
    batch.delete(other.doc(docPath('wipe-2', 'jobs', 'w1')));
    await batch.commit();
  });
  await ok('wipe: unverified owner can still delete own data (never blocked)', () => unverified('wipe-2').doc(docPath('wipe-2', 'jobs', 'w2')).delete());
  await denied('wipe: anonymous cannot delete', () => anonymous().doc(docPath('wipe-2', 'jobs', 'w1')).delete());
}

(async () => {
  testEnv = await initializeTestEnvironment({
    projectId,
    firestore: { rules },
  });

  try {
    if (process.argv.includes('--import-contact-only')) {
      await testEnv.clearFirestore();
      await runImportContactCases();
    } else if (process.argv.includes('--payments-only') ||
        process.env.AC_TECHS_RULES_SCOPE === 'payments') {
      await testEnv.clearFirestore();
      await runCollectionSpec(specs.find((spec) => spec.col === 'jobs'));
      await testEnv.clearFirestore();
      await runExtraJobCases();
    } else {
    for (const spec of specs) {
      await testEnv.clearFirestore();
      await runCollectionSpec(spec);
    }
    await testEnv.clearFirestore();
    await runExtraCases();
    await testEnv.clearFirestore();
    await runUserAndSettingsCases();
    await testEnv.clearFirestore();
    await seed(docPath(OWNER, 'jobs', 'doc-1'), makeJob());
    await runRootAndDefaultDenyCases();
    await testEnv.clearFirestore();
    await runWipeCases();
    }
  } finally {
    await testEnv.cleanup();
  }

  console.log(`Firestore rules tests: ${passed} passed, ${failures.length} failed.`);
  if (failures.length > 0) {
    failures.forEach((failure) => console.error(`  FAIL ${failure}`));
    process.exit(1);
  }
})().catch((error) => {
  console.error(error);
  process.exit(1);
});
