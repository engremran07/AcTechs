import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/jobs/data/invoice_claim_service.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

JobModel _job({
  String invoice = '1001',
  String companyId = 'c1',
  int units = 2,
  String technicianId = '',
  String technicianName = '',
  List<TechnicianShare> shares = const [],
}) => JobModel(
  invoiceNumber: invoice,
  clientName: 'Client',
  companyId: companyId,
  companyName: 'Company $companyId',
  acUnits: [AcUnit(type: 'split', quantity: units)],
  technicianId: technicianId,
  technicianName: technicianName,
  technicianShares: shares,
  date: DateTime(2026, 12, 1),
);

void main() {
  late FakeFirebaseFirestore db;
  late OwnerPaths paths;
  late JobRepository repo;
  late InvoiceClaimService claims;
  var tick = 0;

  setUp(() {
    db = FakeFirebaseFirestore();
    paths = OwnerPaths(db, 'owner1');
    tick = 0;
    repo = JobRepository(
      paths,
      clock: () => DateTime(2026, 12, 8).add(Duration(minutes: tick++)),
    );
    claims = InvoiceClaimService(paths);
  });

  Future<int> claimCount() async => (await paths.invoiceClaims.get()).size;

  Future<JobModel> load(String id) async => (await repo.getJob(id))!;

  const tech1 = TechnicianProfile(
    id: 't1',
    name: 'Ali',
    phones: [TechnicianPhone(e164: '+923001234567', country: 'PK')],
  );
  const tech2 = TechnicianProfile(id: 't2', name: 'Bilal');

  group('createJob', () {
    test(
      'ingestion atomically records job, claim and converted source',
      () async {
        final input = _job().copyWith(
          customerCity: 'Lahore',
          customerArea: 'DHA',
          acUnits: const [
            AcUnit(type: AppConstants.unitTypeDuctAc, quantity: 2),
            AcUnit(type: AppConstants.unitTypeCassetteAc),
          ],
        );
        final id = await repo.createJob(input, recordIntake: true);
        final job = await load(id);
        final source = DailyInvoiceModel.fromFirestore(
          await paths.dailyInvoices.doc(job.sourceDailyInvoiceId).get(),
        );
        expect(source.jobId, id);
        expect(source.status, DailyInvoiceStatus.converted);
        expect(source.acUnits, job.acUnits);
        expect(source.customerCity, job.customerCity);
        expect(source.customerArea, job.customerArea);
        expect(source.jobType, JobType.installation);
        await expectLater(
          repo.createJob(input, recordIntake: true),
          throwsA(isA<JobException>()),
        );
        expect((await paths.dailyInvoices.get()).size, 1);
        expect((await paths.jobs.get()).size, 1);
        expect(await claimCount(), 1);
        await repo.updateJob(job.copyWith(customerArea: 'Gulberg'));
        expect(
          (await paths.dailyInvoices.doc(source.id).get())
              .data()!['customerArea'],
          'Gulberg',
        );
      },
    );

    test(
      'unitless maintenance completes but rejects shares and partial',
      () async {
        final input = _job().copyWith(
          jobType: JobType.maintenance,
          acUnits: const [],
        );
        final id = await repo.createJob(input, recordIntake: true);
        expect((await load(id)).jobType, JobType.maintenance);
        await expectLater(
          repo.setStatus(id, JobStatus.partial, unitsPending: 1),
          throwsA(isA<JobException>()),
        );
        await expectLater(
          repo.updateShares(id, const [TechnicianShare(technicianId: 't1')]),
          throwsA(isA<JobException>()),
        );
        await repo.setStatus(id, JobStatus.completed);
        expect((await load(id)).status, JobStatus.completed);
      },
    );

    test(
      'import rollback removes its linked intake and exclusive claim',
      () async {
        final id = await repo.createJob(
          _job().copyWith(importMeta: const {'source': 'import'}),
          recordIntake: true,
        );
        final sourceId = (await load(id)).sourceDailyInvoiceId;
        expect(
          (await paths.dailyInvoices.doc(sourceId).get()).data()!['source'],
          'excel',
        );
        await repo.deleteJobPermanently(id);
        expect((await paths.dailyInvoices.doc(sourceId).get()).exists, isFalse);
        expect(await repo.getJob(id), isNull);
        expect(await claimCount(), 0);
      },
    );

    test('permanent deletion removes owner-scoped payout history', () async {
      final id = await repo.createJob(_job(technicianId: 't1'));
      for (var i = 0; i < 3; i++) {
        await paths.technicianPayoutHistory.doc('history-$i').set({
          'jobId': id,
          'technicianId': 'former-$i',
          'paidAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
          'createdAt': Timestamp.fromDate(DateTime(2026, 12, 1)),
        });
      }

      await repo.deleteJobPermanently(id);

      final history = await paths.technicianPayoutHistory
          .where('jobId', isEqualTo: id)
          .get();
      expect(history.docs, isEmpty);
    });

    test('writes job and exclusive claim, snapshots technician', () async {
      final id = await repo.createJob(
        _job(invoice: 'INV-1001', technicianId: 't1', technicianName: ' Ali '),
      );
      final job = await load(id);
      expect(job.invoiceNumber, '1001');
      expect(job.technicianName, 'Ali');
      expect(job.createdAt, isNotNull);
      expect(job.updatedAt, job.createdAt);
      expect(job.isDeleted, isFalse);
      final claim = (await claims.fetchClaim('c1', '1001'))!;
      expect(claim.jobId, id);
      expect(claim.createdBy, 'owner1');
      expect(InvoiceClaimService.claimId('c1', 'INV-1001'), 'c1-1001');
    });

    test('fills snapshot from roster when only id is given', () async {
      await paths.technicians.doc('t1').set(tech1.toFirestore());
      final id = await repo.createJob(_job(technicianId: 't1'));
      final job = await load(id);
      expect(job.technicianName, 'Ali');
      expect(job.technicianPhone, '+923001234567');
    });

    test('duplicate invoice+company is rejected, other company ok', () async {
      await repo.createJob(_job());
      await expectLater(
        repo.createJob(_job(invoice: 'inv 1001')),
        throwsA(
          isA<JobException>().having(
            (e) => e.code,
            'code',
            'job_duplicate_invoice',
          ),
        ),
      );
      await repo.createJob(_job(companyId: 'c2'));
      expect((await paths.jobs.get()).size, 2);
      expect(await claimCount(), 2);
    });

    test('rejects blank invoice, no units and share mismatch', () async {
      await expectLater(
        repo.createJob(_job(invoice: '  ')),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_no_invoice'),
        ),
      );
      await expectLater(
        repo.createJob(_job(units: 0)),
        throwsA(isA<JobException>().having((e) => e.code, 'c', 'job_no_units')),
      );
      await expectLater(
        repo.createJob(
          _job(
            shares: const [
              TechnicianShare(
                technicianId: 't1',
                units: [AcUnit(type: 'split', quantity: 1)],
              ),
            ],
          ),
        ),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_shares_mismatch'),
        ),
      );
      expect((await paths.jobs.get()).size, 0);
      expect(await claimCount(), 0);
    });

    test('accepts shares that add up to the units', () async {
      final id = await repo.createJob(
        _job(
          shares: const [
            TechnicianShare(
              technicianId: 't1',
              units: [AcUnit(type: 'split', quantity: 1)],
            ),
            TechnicianShare(
              technicianId: 't2',
              units: [AcUnit(type: 'split', quantity: 1)],
            ),
          ],
        ),
      );
      expect((await load(id)).technicianShares, hasLength(2));
    });

    test('converts the daily invoice in the same transaction', () async {
      await paths.dailyInvoices
          .doc('d1')
          .set(
            const DailyInvoiceModel(
              invoiceNumber: '1001',
              companyId: 'c1',
            ).toFirestore(),
          );
      final id = await repo.createJob(_job(), dailyInvoiceId: 'd1');
      final daily = DailyInvoiceModel.fromFirestore(
        await paths.dailyInvoices.doc('d1').get(),
      );
      expect(daily.status, DailyInvoiceStatus.converted);
      expect(daily.jobId, id);
      expect((await load(id)).sourceDailyInvoiceId, 'd1');

      await expectLater(
        repo.createJob(_job(invoice: '2002'), dailyInvoiceId: 'd1'),
        throwsA(isA<DailyInvoiceException>()),
      );
      expect(await claimCount(), 1, reason: 'failed create must not claim');
    });

    test('concurrent creates of one invoice: exactly one wins', () async {
      final results = await Future.wait(
        List.generate(
          4,
          (_) => repo
              .createJob(_job())
              .then<Object>((id) => id)
              .catchError((Object e) => e),
        ),
      );
      expect(results.whereType<String>(), hasLength(1));
      expect(results.whereType<JobException>(), hasLength(3));
      expect((await paths.jobs.get()).size, 1);
      expect(await claimCount(), 1);
    });

    test('concurrent restore and create of one invoice: one holder', () async {
      final archived = await repo.createJob(_job());
      await repo.archiveJob(archived);
      final results = await Future.wait<Object>([
        repo
            .restoreJob(archived)
            .then<Object>((_) => archived)
            .catchError((Object e) => e),
        repo
            .createJob(_job())
            .then<Object>((id) => id)
            .catchError((Object e) => e),
      ]);
      expect(results.whereType<JobException>(), hasLength(1));
      expect(await claimCount(), 1);
      final holder = (await claims.fetchClaim('c1', '1001'))!.jobId;
      expect(results, contains(holder));
      expect((await load(holder)).isDeleted, isFalse);
      final live = (await paths.jobs.get()).docs
          .map(JobModel.fromFirestore)
          .where((job) => !job.isDeleted);
      expect(live, hasLength(1));
    });

    test('concurrent edits onto one invoice: exactly one moves', () async {
      final a = await load(await repo.createJob(_job(invoice: '1')));
      final b = await load(await repo.createJob(_job(invoice: '2')));
      final results = await Future.wait<Object>([
        for (final job in [a, b])
          repo
              .updateJob(job.copyWith(invoiceNumber: '3'))
              .then<Object>((_) => job.id)
              .catchError((Object e) => e),
      ]);
      expect(results.whereType<JobException>(), hasLength(1));
      final winner = results.whereType<String>().single;
      expect((await claims.fetchClaim('c1', '3'))!.jobId, winner);
      final loser = winner == a.id ? b : a;
      expect((await load(loser.id)).invoiceNumber, loser.invoiceNumber);
      expect(
        (await claims.fetchClaim('c1', loser.invoiceNumber))!.jobId,
        loser.id,
      );
      expect(await claimCount(), 2);
    });
  });

  group('updateJob', () {
    test('moves the claim when invoice or company changes', () async {
      final id = await repo.createJob(_job());
      final created = await load(id);
      await repo.updateJob(created.copyWith(invoiceNumber: '2002'));
      expect(await claims.fetchClaim('c1', '1001'), isNull);
      expect((await claims.fetchClaim('c1', '2002'))!.jobId, id);

      await repo.updateJob(
        (await load(id)).copyWith(companyId: 'c9', companyName: 'Nine'),
      );
      expect(await claims.fetchClaim('c1', '2002'), isNull);
      expect((await claims.fetchClaim('c9', '2002'))!.companyName, 'Nine');
      expect(await claimCount(), 1);
      expect((await load(id)).createdAt, created.createdAt);
    });

    test('target taken by another job keeps old claim and data', () async {
      final a = await repo.createJob(_job());
      await repo.createJob(_job(invoice: '2002'));
      await expectLater(
        repo.updateJob((await load(a)).copyWith(invoiceNumber: '2002')),
        throwsA(isA<JobException>()),
      );
      expect((await load(a)).invoiceNumber, '1001');
      expect((await claims.fetchClaim('c1', '1001'))!.jobId, a);
      expect(await claimCount(), 2);
    });

    test('keeps assignment log and logs a technician change', () async {
      final id = await repo.createJob(
        _job(technicianId: 't1', technicianName: 'Ali'),
      );
      await repo.reassignTechnician(jobId: id, to: tech2);
      final edited = (await load(
        id,
      )).copyWith(assignmentLog: const [], note: 'edited');
      await repo.updateJob(edited);
      expect((await load(id)).assignmentLog, hasLength(1));

      await repo.updateJob(
        (await load(id)).copyWith(technicianId: 't1', technicianName: 'Ali'),
      );
      final job = await load(id);
      expect(job.assignmentLog, hasLength(2));
      expect(job.assignmentLog.last.toTechnicianId, 't1');
      expect(job.note, 'edited');
    });

    test('unknown job is not found', () async {
      await expectLater(
        repo.updateJob(_job().copyWith(id: 'missing')),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_not_found'),
        ),
      );
    });
  });

  group('archive / restore / delete', () {
    test('archive releases the claim; restore re-reserves it', () async {
      final id = await repo.createJob(_job());
      await repo.archiveJob(id);
      expect((await load(id)).isDeleted, isTrue);
      expect(await claimCount(), 0);

      await repo.archiveJob(id);
      await repo.restoreJob(id);
      expect((await load(id)).isDeleted, isFalse);
      expect((await claims.fetchClaim('c1', '1001'))!.jobId, id);
    });

    test(
      'restore fails with duplicateInvoice when invoice was reused',
      () async {
        final id = await repo.createJob(_job());
        await repo.archiveJob(id);
        await repo.createJob(_job());
        await expectLater(
          repo.restoreJob(id),
          throwsA(
            isA<JobException>().having(
              (e) => e.code,
              'c',
              'job_duplicate_invoice',
            ),
          ),
        );
        expect((await load(id)).isDeleted, isTrue);
      },
    );

    test('permanent delete releases a live job claim', () async {
      final id = await repo.createJob(_job());
      await repo.deleteJobPermanently(id);
      expect(await repo.getJob(id), isNull);
      expect(await claimCount(), 0);
    });

    test('permanent delete never releases another job\'s claim', () async {
      final old = await repo.createJob(_job());
      await repo.archiveJob(old);
      final current = await repo.createJob(_job());
      await repo.deleteJobPermanently(old);
      expect((await claims.fetchClaim('c1', '1001'))!.jobId, current);

      await repo.deleteJobPermanently(old);
      await repo.deleteJobPermanently(current);
      expect(await claimCount(), 0);
    });

    test('stale claim of a missing job is taken over', () async {
      await paths.invoiceClaims.doc('c1-1001').set({
        'invoiceNumber': '1001',
        'companyId': 'c1',
        'jobId': 'ghost',
        'activeJobCount': 1,
      });
      final id = await repo.createJob(_job());
      expect((await claims.fetchClaim('c1', '1001'))!.jobId, id);
    });
  });

  group('reassignTechnician', () {
    test(
      'appends history, snapshots, unassigns, and is a no-op if same',
      () async {
        final id = await repo.createJob(_job());
        await repo.reassignTechnician(jobId: id, to: tech1);
        var job = await load(id);
        expect(job.technicianId, 't1');
        expect(job.technicianPhone, '+923001234567');
        expect(job.assignmentLog.single.fromTechnicianId, '');
        expect(job.assignmentLog.single.toTechnicianName, 'Ali');
        final stamp = job.updatedAt;

        await repo.reassignTechnician(jobId: id, to: tech1);
        job = await load(id);
        expect(job.assignmentLog, hasLength(1));
        expect(job.updatedAt, stamp);

        await repo.reassignTechnician(jobId: id, to: tech2);
        await repo.reassignTechnician(jobId: id);
        job = await load(id);
        expect(job.assignmentLog, hasLength(3));
        expect(job.assignmentLog[1].fromTechnicianName, 'Ali');
        expect(job.hasTechnician, isFalse);
        expect(job.technicianName, '');
      },
    );

    test('trims the log to the newest entries', () async {
      final id = await repo.createJob(_job());
      for (var i = 0; i < AppConstants.maxAssignmentLogPerJob + 5; i++) {
        await repo.reassignTechnician(jobId: id, to: i.isEven ? tech1 : tech2);
      }
      final job = await load(id);
      expect(job.assignmentLog, hasLength(AppConstants.maxAssignmentLogPerJob));
      // 55 changes starting from unassigned: oldest 5 dropped, so the first
      // kept entry is the 6th (i=5 → t2) and the newest is i=54 → t1.
      expect(job.assignmentLog.first.toTechnicianId, 't2');
      expect(job.assignmentLog.last.toTechnicianId, 't1');
    });

    test('works on completed, paid and archived jobs', () async {
      final id = await repo.createJob(
        _job(technicianId: 't1', technicianName: 'Ali'),
      );
      await repo.setStatus(id, JobStatus.completed);
      final paidAt = DateTime.utc(2026, 12, 7);
      final paidStamp = Timestamp.fromDate(paidAt);
      // Existing aggregate-only records must migrate without paying the
      // incoming technician or discarding the departing technician's evidence.
      await paths.jobs.doc(id).update({
        'payoutsVersioned': false,
        'paymentStatus': 'paid',
        'paidAt': paidStamp,
      });
      await repo.reassignTechnician(jobId: id, to: tech2);
      final reassigned = await load(id);
      expect(reassigned.technicianId, 't2');
      expect(reassigned.isCompleted, isTrue);
      expect(reassigned.isPaid, isFalse);
      expect(reassigned.paidAt, isNull);
      expect(reassigned.payoutsVersioned, isTrue);
      expect(reassigned.paidTechnicianIds, isEmpty);
      expect(reassigned.technicianIsPaid('t2'), isFalse);
      expect(reassigned.activeTechnicianPayouts, isEmpty);
      expect(reassigned.technicianPayouts, isEmpty);
      final payoutRecord = await paths
          .technicianPayoutHistoryDoc(id, 't1')
          .get();
      expect(payoutRecord.exists, isTrue);
      expect(payoutRecord.data()!['jobId'], id);
      var history = await paths.technicianPayoutHistory
          .where('jobId', isEqualTo: id)
          .get();
      expect(history.docs, hasLength(1));
      expect(history.docs.single.data()['technicianId'], 't1');
      expect(history.docs.single.data()['paidAt'], paidStamp);
      expect(reassigned.assignmentLog.single.fromTechnicianId, 't1');
      expect(reassigned.assignmentLog.single.toTechnicianId, 't2');
      await repo.archiveJob(id);
      await repo.reassignTechnician(jobId: id, to: tech1);
      final job = await load(id);
      expect(job.technicianId, 't1');
      expect(job.isCompleted, isTrue);
      expect(job.isDeleted, isTrue);
      expect(job.isPaid, isFalse);
      expect(job.paidAt, isNull);
      expect(job.paidTechnicianIds, isEmpty);
      expect(job.technicianIsPaid('t1'), isFalse);
      expect(job.activeTechnicianPayouts, isEmpty);
      history = await paths.technicianPayoutHistory
          .where('jobId', isEqualTo: id)
          .get();
      expect(history.docs, hasLength(1));
      expect(job.assignmentLog, hasLength(2));
    });
  });

  group('updateShares', () {
    const half = TechnicianShare(
      technicianId: 't1',
      technicianName: 'Ali',
      units: [AcUnit(type: 'split', quantity: 1)],
    );

    test('persists shares that add up and stamps updatedAt', () async {
      final id = await repo.createJob(
        _job(technicianId: 't1', technicianName: 'Ali'),
      );
      final before = (await load(id)).updatedAt!;
      await repo.updateShares(id, const [
        TechnicianShare(
          technicianId: 't1',
          technicianName: 'Ali',
          units: [AcUnit(type: 'split', quantity: 1)],
          bracketCount: 1,
        ),
        TechnicianShare(
          technicianId: 't2',
          technicianName: 'Bilal',
          units: [AcUnit(type: 'split', quantity: 1)],
        ),
      ]);
      final job = await load(id);
      expect(job.technicianShares, hasLength(2));
      expect(job.technicianShares.first.bracketCount, 1);
      expect(job.technicianShares.last.technicianName, 'Bilal');
      expect(job.sharesMatchUnits, isTrue);
      expect(job.updatedAt!.isAfter(before), isTrue);
    });

    test('rejects sums that do not match the units per type', () async {
      final id = await repo.createJob(_job(units: 2));
      await expectLater(
        repo.updateShares(id, const [half]),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_shares_mismatch'),
        ),
      );
      await expectLater(
        repo.updateShares(id, const [
          half,
          TechnicianShare(
            technicianId: 't2',
            units: [AcUnit(type: 'window', quantity: 1)],
          ),
        ]),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_shares_mismatch'),
        ),
      );
      expect((await load(id)).technicianShares, isEmpty);
    });

    test('clearing to an empty list returns the job to solo work', () async {
      final id = await repo.createJob(_job(units: 1, shares: const [half]));
      expect((await load(id)).technicianShares, hasLength(1));
      await repo.updateShares(id, const []);
      final job = await load(id);
      expect(job.technicianShares, isEmpty);
      expect(job.sharesMatchUnits, isTrue);
    });

    test('caps the allotment at 10 technicians', () async {
      final id = await repo.createJob(_job());
      final crowd = List.generate(
        JobRepository.maxSharesPerJob + 1,
        (i) => TechnicianShare(technicianId: 't$i'),
      );
      await expectLater(
        repo.updateShares(id, crowd),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_shares_mismatch'),
        ),
      );
      expect((await load(id)).technicianShares, isEmpty);
    });

    test('missing job is not found', () async {
      await expectLater(
        repo.updateShares('nope', const []),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_not_found'),
        ),
      );
    });
  });

  group('setStatus', () {
    test('completed clears pending units', () async {
      final id = await repo.createJob(_job());
      await repo.setStatus(
        id,
        JobStatus.partial,
        unitsPending: 1,
        pendingReason: ' no pipe ',
      );
      var job = await load(id);
      expect(job.status, JobStatus.partial);
      expect(job.unitsPending, 1);
      expect(job.pendingReason, 'no pipe');

      await repo.setStatus(id, JobStatus.completed);
      job = await load(id);
      expect(job.unitsPending, 0);
      expect(job.pendingReason, '');
    });

    test('partial needs units within the job total', () async {
      final id = await repo.createJob(_job(units: 2));
      for (final pending in <int?>[null, 0, 3]) {
        await expectLater(
          repo.setStatus(id, JobStatus.partial, unitsPending: pending),
          throwsA(isA<JobException>()),
        );
      }
      expect((await load(id)).status, JobStatus.open);
    });

    test('postponed keeps its reason, reopening clears it', () async {
      final id = await repo.createJob(_job());
      await repo.setStatus(id, JobStatus.postponed, pendingReason: 'rain');
      await repo.setStatus(id, JobStatus.postponed);
      expect((await load(id)).pendingReason, 'rain');
      await repo.setStatus(id, JobStatus.open);
      final job = await load(id);
      expect(job.pendingReason, '');
      expect(job.unitsPending, 0);
    });

    test('missing job is not found', () async {
      await expectLater(
        repo.setStatus('nope', JobStatus.completed),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_not_found'),
        ),
      );
    });
  });

  group('addVisit', () {
    test('appends with defaults and enforces the cap', () async {
      final id = await repo.createJob(
        _job(technicianId: 't1', technicianName: 'Ali'),
      );
      await repo.addVisit(id, const JobVisit(unitsDone: 1));
      var job = await load(id);
      expect(job.visits.single.technicianName, 'Ali');
      expect(job.visits.single.at, isNotNull);

      for (var i = 1; i < AppConstants.maxVisitsPerJob; i++) {
        await repo.addVisit(id, JobVisit(kind: 'followup', unitsDone: i));
      }
      job = await load(id);
      expect(job.visits, hasLength(AppConstants.maxVisitsPerJob));
      await expectLater(
        repo.addVisit(id, const JobVisit()),
        throwsA(
          isA<JobException>().having((e) => e.code, 'c', 'job_too_many_visits'),
        ),
      );
      expect((await load(id)).visits, hasLength(AppConstants.maxVisitsPerJob));
    });
  });

  group('reads', () {
    test('getJob returns null for missing, watchJob streams changes', () async {
      expect(await repo.getJob('nope'), isNull);
      final id = await repo.createJob(_job());
      final emitted = <JobStatus?>[];
      final sub = repo.watchJob(id).listen((j) => emitted.add(j?.status));
      await Future<void>.delayed(Duration.zero);
      await repo.setStatus(id, JobStatus.completed);
      await Future<void>.delayed(Duration.zero);
      await sub.cancel();
      // fake_cloud_firestore can emit one stale pre-create snapshot on listen.
      final statuses = emitted.whereType<JobStatus>().toList();
      expect(statuses.first, JobStatus.open);
      expect(statuses.last, JobStatus.completed);
    });
  });

  test('FirebaseException is mapped, never leaked', () async {
    final failing = JobRepository(OwnerPaths(_ThrowingFirestore(), 'owner1'));
    await expectLater(failing.createJob(_job()), throwsA(isA<JobException>()));
    await expectLater(failing.archiveJob('x'), throwsA(isA<JobException>()));
  });
}

class _ThrowingFirestore extends FakeFirebaseFirestore {
  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) async {
    throw FirebaseException(plugin: 'cloud_firestore', code: 'aborted');
  }
}
