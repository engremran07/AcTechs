import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() => firestore = FakeFirebaseFirestore());

  Future<DocumentSnapshot<Map<String, dynamic>>> roundTrip(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, dynamic> data,
  ) async {
    await ref.set(data);
    return ref.get();
  }

  group('OwnerPaths', () {
    test('every collection lives under users/{uid}', () {
      final paths = OwnerPaths(firestore, 'owner1');
      expect(paths.jobs.path, 'users/owner1/${AppConstants.jobsCollection}');
      expect(paths.technicians.path, 'users/owner1/technicians');
      expect(paths.invoiceClaims.path, 'users/owner1/invoice_claims');
      expect(paths.dailyInvoices.path, 'users/owner1/daily_invoices');
      expect(paths.brandingDoc.path, 'users/owner1/settings/branding');
    });
  });

  group('JobModel', () {
    test(
      'job type and geography default safely and round-trip Firestore',
      () async {
        final old = JobModel.fromJson({
          'invoiceNumber': '1',
          'clientName': 'Client',
        });
        expect(old.jobType, JobType.installation);
        expect(old.customerCity, isEmpty);
        expect(old.customerArea, isEmpty);
        final job = old.copyWith(
          jobType: JobType.maintenance,
          customerCity: 'Lahore',
          customerArea: 'DHA',
        );
        final snap = await roundTrip(
          firestore.collection('jobs').doc('maintenance'),
          job.toFirestore(),
        );
        final restored = JobModel.fromFirestore(snap);
        expect(restored.jobType, JobType.maintenance);
        expect(restored.customerCity, 'Lahore');
        expect(restored.customerArea, 'DHA');
        expect(DailyInvoiceModel.fromJson({}).jobType, JobType.installation);
        final intake = DailyInvoiceModel(
          jobType: job.jobType,
          customerCity: job.customerCity,
          customerArea: job.customerArea,
        );
        final intakeSnap = await roundTrip(
          firestore.collection('daily_invoices').doc('maintenance'),
          intake.toFirestore(),
        );
        expect(
          DailyInvoiceModel.fromFirestore(intakeSnap).jobType,
          JobType.maintenance,
        );
      },
    );

    final base = JobModel(
      invoiceNumber: 'INV-1',
      clientName: 'Client',
      acUnits: const [
        AcUnit(type: AppConstants.unitTypeSplitAc, quantity: 3),
        AcUnit(type: AppConstants.unitTypeWindowAc, quantity: 1),
      ],
      date: DateTime(2026, 5, 1),
      visits: [
        JobVisit(at: DateTime(2026, 5, 1, 9), technicianId: 't1', unitsDone: 2),
      ],
      assignmentLog: [
        TechnicianAssignmentEntry(
          at: DateTime(2026, 5, 2),
          toTechnicianId: 't2',
          toTechnicianName: 'Bilal',
        ),
      ],
    );

    test('survives a Firestore write/read round trip', () async {
      final job = base.copyWith(
        technicianId: 't1',
        technicianName: 'Ali',
        status: JobStatus.partial,
        paymentStatus: JobPaymentStatus.paid,
        paidAt: DateTime(2026, 5, 3),
        unitsPending: 1,
        charges: const InvoiceCharges(acBracket: true, bracketAmount: 40),
      );
      final snap = await roundTrip(
        firestore.collection('jobs').doc('j1'),
        job.toFirestore(),
      );
      final read = JobModel.fromFirestore(snap);

      expect(read.id, 'j1');
      expect(read.status, JobStatus.partial);
      expect(read.isPaid, isTrue);
      expect(read.visits.single.unitsDone, 2);
      expect(read.assignmentLog.single.toTechnicianName, 'Bilal');
      expect(read.charges?.bracketAmount, 40);
      expect(read.date, DateTime(2026, 5, 1));
      expect(read.toFirestore().containsKey('id'), isFalse);
    });

    test('tolerates legacy and partial documents', () async {
      final snap = await roundTrip(firestore.collection('jobs').doc('legacy'), {
        'status': 'approved',
        'settlementStatus': 'confirmed',
        'acUnits': [
          {'type': 'Split AC'},
        ],
      });
      final read = JobModel.fromFirestore(snap);

      expect(read.invoiceNumber, '');
      expect(read.clientName, '');
      expect(read.status, JobStatus.open);
      expect(read.paymentStatus, JobPaymentStatus.unpaid);
      expect(read.totalUnits, 1);
      expect(read.hasTechnician, isFalse);
    });

    test('unitsByType sums repeated lines and totalUnits adds them up', () {
      final job = base.copyWith(
        acUnits: const [
          AcUnit(type: 'Split AC', quantity: 2),
          AcUnit(type: 'Split AC', quantity: 1),
          AcUnit(type: 'Window AC', quantity: 4),
        ],
      );
      expect(job.unitsByType, {'Split AC': 3, 'Window AC': 4});
      expect(job.totalUnits, 7);
    });

    test('sharesMatchUnits is true without shares', () {
      expect(base.sharesMatchUnits, isTrue);
    });

    test('sharesMatchUnits checks shares per AC type', () {
      final matching = base.copyWith(
        technicianShares: const [
          TechnicianShare(
            technicianId: 'a',
            units: [AcUnit(type: 'Split AC', quantity: 2)],
          ),
          TechnicianShare(
            technicianId: 'b',
            units: [
              AcUnit(type: 'Split AC', quantity: 1),
              AcUnit(type: 'Window AC', quantity: 1),
            ],
          ),
        ],
      );
      expect(matching.sharesMatchUnits, isTrue);

      final wrongType = base.copyWith(
        technicianShares: const [
          TechnicianShare(
            technicianId: 'a',
            units: [
              AcUnit(type: 'Split AC', quantity: 3),
              AcUnit(type: 'Cassette AC', quantity: 1),
            ],
          ),
        ],
      );
      expect(wrongType.sharesMatchUnits, isFalse);

      final tooFew = base.copyWith(
        technicianShares: const [
          TechnicianShare(
            technicianId: 'a',
            units: [AcUnit(type: 'Split AC', quantity: 3)],
          ),
        ],
      );
      expect(tooFew.sharesMatchUnits, isFalse);
    });

    test('totalCharges counts only enabled charges', () {
      final job = base.copyWith(
        charges: const InvoiceCharges(
          acBracket: true,
          bracketAmount: 30,
          deliveryAmount: 99,
        ),
      );
      expect(job.totalCharges, 30);
    });
  });

  group('TechnicianProfile', () {
    const pk = TechnicianPhone(e164: '+923001234567', country: 'PK');
    const sa = TechnicianPhone(e164: '+966501234567', isPrimary: true);

    test('primaryPhone prefers the primary, then first, then empty', () {
      expect(
        const TechnicianProfile(name: 'Ali', phones: [pk, sa]).primaryPhone,
        '+966501234567',
      );
      expect(
        const TechnicianProfile(name: 'Ali', phones: [pk]).primaryPhone,
        '+923001234567',
      );
      const none = TechnicianProfile(name: 'Ali');
      expect(none.primaryPhone, '');
      expect(none.hasPhone, isFalse);
    });

    test('displayName falls back to the phone for blank names', () {
      expect(const TechnicianProfile(name: '  Ali ').displayName, 'Ali');
      expect(
        const TechnicianProfile(name: ' ', phones: [pk]).displayName,
        '+923001234567',
      );
    });

    test('round trips through Firestore with nested phones', () async {
      final profile = TechnicianProfile(
        name: 'Ali',
        phones: const [pk, sa],
        note: 'ladder',
        createdAt: DateTime(2026, 1, 1),
      );
      final snap = await roundTrip(
        firestore.collection('technicians').doc('t1'),
        profile.toFirestore(),
      );
      final read = TechnicianProfile.fromFirestore(snap);

      expect(read.id, 't1');
      expect(read.phones.map((p) => p.country), ['PK', 'SA']);
      expect(read.phones.last.isPrimary, isTrue);
      expect(read.archived, isFalse);
      expect(read.createdAt, DateTime(2026, 1, 1));
    });
  });

  group('Owner ledger models', () {
    test('expense, earning and install default to owner attribution', () async {
      final expense = ExpenseModel.fromFirestore(
        await roundTrip(firestore.collection('expenses').doc('e1'), {
          'category': 'Food',
          'amount': 12,
          'status': 'approved',
          'techId': 'old',
        }),
      );
      expect(expense.amount, 12.0);
      expect(expense.technicianId, '');
      expect(expense.isDeleted, isFalse);
      expect(expense.isHome, isFalse);
      expect(expense.toFirestore().containsKey('status'), isFalse);

      final earning = EarningModel.fromFirestore(
        await roundTrip(firestore.collection('earnings').doc('r1'), {
          'category': 'Sold Scrap',
          'amount': 5.5,
          'technicianId': 't1',
          'technicianName': 'Ali',
        }),
      );
      expect(earning.technicianName, 'Ali');

      final install = AcInstallModel.fromFirestore(
        await roundTrip(firestore.collection('ac_installs').doc('i1'), {
          'splitTotal': 4,
          'splitShare': 1,
          'windowTotal': 2,
          'windowShare': 2,
        }),
      );
      expect(install.totalInvoiceUnits, 6);
      expect(install.totalPersonalUnits, 3);
    });
  });

  group('Other models', () {
    test('UserModel has no role fields and flags a wipe in progress', () async {
      final user = UserModel.fromFirestore(
        await roundTrip(firestore.collection('users').doc('u1'), {
          'name': 'Owner',
          'email': 'o@example.com',
          'role': 'admin',
          'deletionState': 'wiping',
        }),
      );
      expect(user.uid, 'u1');
      expect(user.isWiping, isTrue);
      expect(user.language, 'en');
      expect(user.toFirestore().keys, isNot(contains('role')));
      expect(user.toFirestore().keys, isNot(contains('uid')));
    });

    test(
      'DailyInvoiceModel parses status and falls back on unknowns',
      () async {
        final daily = DailyInvoiceModel.fromFirestore(
          await roundTrip(firestore.collection('daily_invoices').doc('d1'), {
            'invoiceNumber': '77',
            'status': 'converted',
            'jobId': 'j1',
            'source': 'ocr',
          }),
        );
        expect(daily.isConverted, isTrue);
        expect(daily.source, 'ocr');

        final unknown = DailyInvoiceModel.fromFirestore(
          await roundTrip(firestore.collection('daily_invoices').doc('d2'), {
            'status': 'assigned',
          }),
        );
        expect(unknown.isPending, isTrue);
      },
    );

    test('CompanyModel tolerates a missing name', () async {
      final company = CompanyModel.fromFirestore(
        await roundTrip(firestore.collection('companies').doc('c1'), {
          'logoBase64': 'ABC',
        }),
      );
      expect(company.name, '');
      expect(company.isActive, isTrue);
    });

    test('InvoiceClaimModel carries job and technician references', () {
      final claim = InvoiceClaimModel.fromJson({
        'invoiceNumber': 'abc-1',
        'jobId': 'j1',
        'technicianId': 't1',
        'activeJobCount': 1,
      });
      expect(claim.isActive, isTrue);
      expect(claim.toFirestore()['jobId'], 'j1');
      expect(claim.toFirestore()['technicianId'], 't1');
    });

    test('NoOwnerSession localizes its message', () {
      const error = NoOwnerSession();
      expect(error.message('ar'), isNot(error.message('en')));
      expect(error.message('xx'), error.message('en'));
    });
  });
}
