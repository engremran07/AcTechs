import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/jobs/data/invoice_claim_service.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/payments/data/payment_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late OwnerPaths paths;
  late PaymentRepository repo;
  final month = DateTime(2026, 11);
  final oldPaidAt = DateTime(2026, 11, 1);
  const shares = [
    TechnicianShare(
      technicianId: 'a',
      units: [AcUnit(type: 'Split')],
    ),
    TechnicianShare(
      technicianId: 'b',
      units: [AcUnit(type: 'Split')],
    ),
  ];

  setUp(() {
    paths = OwnerPaths(FakeFirebaseFirestore(), 'owner');
    repo = PaymentRepository(paths);
  });

  Future<void> seed(
    String id, {
    JobStatus status = JobStatus.completed,
    JobPaymentStatus payment = JobPaymentStatus.unpaid,
    List<TechnicianShare> allotted = const [],
    bool claim = true,
    String company = 'co',
    bool versioned = false,
  }) async {
    await paths.jobs
        .doc(id)
        .set(
          JobModel(
            invoiceNumber: id,
            clientName: 'Client',
            companyId: company,
            technicianId: 'a',
            technicianName: 'A',
            technicianShares: allotted,
            acUnits: const [AcUnit(type: 'Split', quantity: 2)],
            date: month,
            createdAt: month,
            status: status,
            paymentStatus: payment,
            paidAt: payment == JobPaymentStatus.paid ? oldPaidAt : null,
            payoutsVersioned: versioned,
          ).toFirestore(),
        );
    if (claim) {
      await paths.invoiceClaims
          .doc(InvoiceClaimService.claimId(company, id))
          .set({'companyId': company, 'jobId': id});
    }
  }

  Future<JobModel> read(String id) async =>
      JobModel.fromFirestore(await paths.jobs.doc(id).get());

  test(
    'receipt confirmation never pays any technician or changes lifecycle',
    () async {
      await seed('1', allotted: shares);
      expect(await repo.confirmReceipts('co', {'1': '1'}, reference: 'R'), 1);
      final job = await read('1');
      expect(job.companyReceivedAt, isNotNull);
      expect(job.companyReceiptReference, 'R');
      expect(job.isPaid, isFalse);
      expect(job.technicianIsPaid('a'), isFalse);
      expect(job.status, JobStatus.completed);
      expect(
        await repo.confirmReceipts('co', {'1': '1'}, reference: 'another'),
        0,
      );
      expect((await read('1')).companyReceiptReference, 'R');
    },
  );

  test(
    'shared payout aggregate is paid only when every assigned tech is paid',
    () async {
      await seed('1', allotted: shares);
      await repo.confirmReceipts('co', {'1': '1'}, reference: 'R');
      await repo.setTechnicianPaid('1', 'a', paid: true);
      expect((await read('1')).isPaid, isFalse);
      expect((await read('1')).technicianIsPaid('a'), isTrue);
      await repo.setTechnicianPaid('1', 'b', paid: true);
      expect((await read('1')).isPaid, isTrue);
      expect((await read('1')).paidAt, isNotNull);
      expect((await read('1')).companyReceivedAt, isNotNull);
      await repo.setTechnicianPaid('1', 'a', paid: false);
      final undone = await read('1');
      expect(undone.isPaid, isFalse);
      expect(undone.paidAt, isNull);
      expect(undone.activeTechnicianPayouts.containsKey('a'), isTrue);
      expect(undone.technicianIsPaid('b'), isTrue);
    },
  );

  test('payout rejects advances before company receipt', () async {
    await seed('1', status: JobStatus.open);
    await expectLater(
      repo.setTechnicianPaid('1', 'a', paid: true),
      throwsA(isA<AppException>()),
    );
    expect((await read('1')).isPaid, isFalse);
    expect((await read('1')).technicianPayouts, isEmpty);
    expect((await read('1')).companyReceivedAt, isNull);
  });

  test(
    'receipt-before-payout remains independent of later lifecycle changes',
    () async {
      await seed('1');
      await repo.confirmReceipts('co', {'1': '1'}, reference: 'R');
      await JobRepository(paths).setStatus('1', JobStatus.open);
      await repo.setTechnicianPaid('1', 'a', paid: true);
      final job = await read('1');
      expect(job.isPaid, isTrue);
      expect(job.status, JobStatus.open);
      expect(job.companyReceivedAt, isNotNull);
    },
  );

  test(
    'legacy paid shared job migrates both old payouts before undo',
    () async {
      await seed('1', allotted: shares, payment: JobPaymentStatus.paid);
      await repo.setTechnicianPaid('1', 'a', paid: false);
      final job = await read('1');
      expect(job.payoutsVersioned, isTrue);
      expect(job.technicianIsPaid('a'), isFalse);
      expect(job.technicianIsPaid('b'), isTrue);
      expect(job.technicianPaidAt('b'), oldPaidAt);
      expect(job.isPaid, isFalse);
    },
  );

  test(
    'reassignment preserves history but new/returning tech is never auto-paid',
    () async {
      await seed('1', payment: JobPaymentStatus.paid);
      final jobs = JobRepository(paths);
      await jobs.reassignTechnician(
        jobId: '1',
        to: const TechnicianProfile(id: 'b', name: 'B'),
      );
      var job = await read('1');
      expect(job.isPaid, isFalse);
      expect(job.activeTechnicianPayouts, isEmpty);
      expect(job.technicianIsPaid('b'), isFalse);
      expect(job.assignmentLog, hasLength(1));
      final history = await paths.technicianPayoutHistoryDoc('1', 'a').get();
      expect(history.exists, isTrue);
      await jobs.reassignTechnician(
        jobId: '1',
        to: const TechnicianProfile(id: 'a', name: 'A'),
      );
      job = await read('1');
      expect(job.technicianIsPaid('a'), isFalse);
      expect(job.activeTechnicianPayouts, isEmpty);
      expect(job.assignmentLog, hasLength(2));
    },
  );

  test(
    'share edits keep unchanged paid tech and require payout for added tech',
    () async {
      await seed('1', payment: JobPaymentStatus.paid);
      await JobRepository(paths).updateShares('1', shares);
      final job = await read('1');
      expect(job.technicianIsPaid('a'), isTrue);
      expect(job.technicianIsPaid('b'), isFalse);
      expect(job.isPaid, isFalse);
      expect(job.assignmentLog.last.toTechnicianId, 'b');
    },
  );

  test('stale generic edit cannot erase newer receipt or payout', () async {
    await seed('1');
    final stale = await read('1');
    await repo.confirmReceipts('co', {'1': '1'}, reference: 'R');
    await repo.setTechnicianPaid('1', 'a', paid: true);
    await JobRepository(paths).updateJob(stale.copyWith(note: 'updated'));
    final updated = await read('1');
    expect(updated.isPaid, isTrue);
    expect(updated.companyReceiptReference, 'R');
    expect(updated.note, 'updated');
  });

  test(
    'rejects shared aggregate compatibility action and bulk payout',
    () async {
      await seed('1', allotted: shares);
      await expectLater(
        repo.setJobsPaid(['1'], paid: true),
        throwsA(isA<AppException>()),
      );
      // ignore: deprecated_member_use_from_same_package
      await expectLater(
        repo.markMonthPaid(month, paid: true),
        throwsA(isA<AppException>()),
      );
      expect((await read('1')).isPaid, isFalse);
    },
  );

  for (final status in [
    JobStatus.open,
    JobStatus.partial,
    JobStatus.cancelled,
  ]) {
    test('receipt rejects unfinished $status atomically', () async {
      await seed('valid');
      await seed('bad', status: status);
      await expectLater(
        repo.confirmReceipts('co', {
          'valid': 'valid',
          'bad': 'bad',
        }, reference: ''),
        throwsA(isA<AppException>()),
      );
      expect((await read('valid')).companyReceivedAt, isNull);
    });
  }

  test(
    'rejects wrong company, stale invoice, missing claim and unassigned payout',
    () async {
      await seed('1', claim: false);
      for (final input in [
        ('foreign', {'1': '1'}),
        ('co', {'1': 'changed'}),
        ('co', {'1': '1'}),
      ]) {
        await expectLater(
          repo.confirmReceipts(input.$1, input.$2, reference: ''),
          throwsA(isA<AppException>()),
        );
      }
      await expectLater(
        repo.setTechnicianPaid('1', 'stranger', paid: true),
        throwsA(isA<AppException>()),
      );
      expect((await read('1')).companyReceivedAt, isNull);
    },
  );

  test('writes and reads stay owner scoped', () async {
    await seed('1');
    final otherPaths = OwnerPaths(paths.firestore, 'other');
    await otherPaths.jobs.doc('1').set((await read('1')).toFirestore());
    await repo.confirmReceipts('co', {'1': '1'}, reference: 'R');
    await repo.setTechnicianPaid('1', 'a', paid: true);
    expect(
      (await otherPaths.jobs.doc('1').get()).data()!['paymentStatus'],
      'unpaid',
    );
  });

  test('receipt selection over cap fails before writes', () async {
    await expectLater(
      repo.confirmReceipts('co', {
        for (var i = 0; i <= PaymentRepository.maxConfirmJobs; i++) '$i': '$i',
      }, reference: ''),
      throwsA(isA<AppException>()),
    );
  });

  test(
    'page explicitly exposes truncation, month tally refuses partial results',
    () async {
      for (var i = 0; i < PaymentRepository.pageSize + 1; i++) {
        await seed('$i', claim: false);
      }
      final page = await repo.fetchPage(month, companyId: 'co');
      expect(page.jobs, hasLength(PaymentRepository.pageSize));
      expect(page.mayHaveMore, isTrue);
      final next = await repo.fetchPage(
        month,
        companyId: 'co',
        after: page.cursor,
      );
      expect(next.jobs, hasLength(1));
      await expectLater(
        repo.monthSummary(month, companyId: 'co'),
        throwsA(isA<AppException>()),
      );
    },
  );

  test('timestamp serialization and missing fields round trip', () async {
    final legacy = JobModel.fromJson({'invoiceNumber': '1', 'clientName': 'C'});
    expect(legacy.companyReceivedAt, isNull);
    expect(legacy.technicianPayouts, isEmpty);
    expect(legacy.payoutsVersioned, isFalse);
    final model = legacy.copyWith(
      payoutsVersioned: true,
      technicianPayouts: {'a': Timestamp.fromDate(oldPaidAt)},
      paidTechnicianIds: ['a'],
      companyReceivedAt: oldPaidAt,
    );
    final parsed = JobModel.fromJson(model.toFirestore());
    expect(parsed.companyReceivedAt, oldPaidAt);
    expect(parsed.technicianPaidAt('a'), oldPaidAt);
  });

  test('payout history reads are owner-scoped and paginated', () async {
    for (var i = 0; i < PaymentRepository.pageSize + 1; i++) {
      await paths.technicianPayoutHistory.doc('history-$i').set({
        'jobId': '1',
        'technicianId': 'former-$i',
        'paidAt': Timestamp.fromDate(oldPaidAt),
        'createdAt': Timestamp.fromDate(oldPaidAt),
      });
    }
    await paths.technicianPayoutHistory.doc('other-job').set({
      'jobId': '2',
      'technicianId': 'former',
      'paidAt': Timestamp.fromDate(oldPaidAt),
      'createdAt': Timestamp.fromDate(oldPaidAt),
    });

    final first = await repo.fetchPayoutHistory('1');
    expect(first.records, hasLength(PaymentRepository.pageSize));
    expect(first.mayHaveMore, isTrue);
    final second = await repo.fetchPayoutHistory('1', after: first.cursor);
    expect(second.records, hasLength(1));
    expect(second.mayHaveMore, isFalse);
    expect(
      [
        ...first.records,
        ...second.records,
      ].map((record) => record.jobId).toSet(),
      {'1'},
    );
    expect(first.records.every((record) => record.paidAt == oldPaidAt), isTrue);
  });

  test('payout history rejects an invalid job id', () async {
    await expectLater(
      repo.fetchPayoutHistory('bad/id'),
      throwsA(isA<AppException>()),
    );
  });

  test('payout history model defaults and omits its document id', () {
    final old = TechnicianPayoutHistory.fromJson({});
    expect(old.jobId, isEmpty);
    expect(old.technicianId, isEmpty);
    expect(old.paidAt, isNull);

    final record = TechnicianPayoutHistory(
      id: 'history-id',
      jobId: 'job-id',
      technicianId: 'former-tech',
      paidAt: oldPaidAt,
      createdAt: oldPaidAt,
    );
    final data = record.toFirestore();
    expect(data.containsKey('id'), isFalse);
    final parsed = TechnicianPayoutHistory.fromJson(data);
    expect(parsed.jobId, 'job-id');
    expect(parsed.technicianId, 'former-tech');
    expect(parsed.paidAt, oldPaidAt);
  });

  test('all 11 AC types support exact whole-unit per-type shares', () async {
    final units = [
      for (final type in AppConstants.acUnitTypes)
        AcUnit(type: type, quantity: 3),
    ];
    final id = await JobRepository(paths).createJob(
      JobModel(
        invoiceNumber: 'all-types',
        clientName: 'C',
        companyId: 'co',
        technicianId: 'a',
        technicianName: 'A',
        date: month,
        acUnits: units,
      ),
    );
    final allocated = [
      TechnicianShare(
        technicianId: 'a',
        units: [
          for (final type in AppConstants.acUnitTypes)
            AcUnit(type: type, quantity: 1),
        ],
      ),
      TechnicianShare(
        technicianId: 'b',
        units: [
          for (final type in AppConstants.acUnitTypes)
            AcUnit(type: type, quantity: 2),
        ],
      ),
    ];
    await JobRepository(paths).updateShares(id, allocated);
    expect((await read(id)).sharesMatchUnits, isTrue);
    // Same total count, different AC types: must still fail.
    final wrong = allocated[1].copyWith(
      units: [AcUnit(type: AppConstants.acUnitTypes.first, quantity: 22)],
    );
    await expectLater(
      JobRepository(paths).updateShares(id, [allocated[0], wrong]),
      throwsA(isA<AppException>()),
    );
    expect((await read(id)).technicianShares, allocated);
  });
}
