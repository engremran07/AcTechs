import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/jobs/data/invoice_claim_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore db;
  late OwnerPaths paths;
  late InvoiceClaimService service;

  setUp(() {
    db = FakeFirebaseFirestore();
    paths = OwnerPaths(db, 'owner1');
    service = InvoiceClaimService(paths);
  });

  Future<void> reserve(String jobId, String company, String invoice) =>
      db.runTransaction((tx) async {
        final op = await service.prepareReserve(
          tx,
          jobId: jobId,
          companyId: company,
          companyName: 'Co $company',
          invoiceNumber: invoice,
          technicianId: 't1',
        );
        op.apply(tx);
      });

  Future<void> release(String jobId, String company, String invoice) =>
      db.runTransaction((tx) async {
        final op = await service.prepareRelease(
          tx,
          jobId: jobId,
          companyId: company,
          invoiceNumber: invoice,
        );
        op.apply(tx);
      });

  group('claimId', () {
    test('is companyId-normalized and case-insensitive', () {
      expect(InvoiceClaimService.claimId('C1', 'INV-AB12'), 'c1-ab12');
      expect(InvoiceClaimService.claimId('c1', ' inv 77 '), 'c1-77');
    });

    test('blank invoice has no id; slashes are escaped injectively', () {
      expect(InvoiceClaimService.claimId('c1', '  '), '');
      final slash = InvoiceClaimService.claimId('c1', 'A/1');
      expect(slash.contains('/'), isFalse);
      expect(slash, isNot(InvoiceClaimService.claimId('c1', 'A%2F1')));
    });

    test('missing company uses a fixed token', () {
      expect(InvoiceClaimService.claimId('', '55'), 'no-company-55');
    });
  });

  test('reserve writes an exclusive claim with owner metadata', () async {
    // The holder must be a live job, otherwise the claim is stale by design.
    await paths.jobs.doc('j1').set({
      'invoiceNumber': '500',
      'isDeleted': false,
    });
    await reserve('j1', 'c1', '500');
    final claim = (await service.fetchClaim('c1', '500'))!;
    expect(claim.jobId, 'j1');
    expect(claim.technicianId, 't1');
    expect(claim.createdBy, 'owner1');
    expect(claim.reuseMode, 'solo');
    expect(claim.activeJobCount, 1);

    await expectLater(reserve('j2', 'c1', '500'), throwsA(isA<JobException>()));
    expect(await service.fetchClaim('c1', '501'), isNull);
  });

  test('re-reserving by the same job is idempotent', () async {
    await reserve('j1', 'c1', '500');
    await reserve('j1', 'c1', '500');
    expect((await paths.invoiceClaims.get()).size, 1);
  });

  test('a claim held by a live job is not taken over', () async {
    await paths.jobs.doc('j1').set({
      'invoiceNumber': '500',
      'isDeleted': false,
    });
    await paths.invoiceClaims.doc('c1-500').set({
      'companyId': 'c1',
      'jobId': 'j1',
    });
    await expectLater(reserve('j2', 'c1', '500'), throwsA(isA<JobException>()));
  });

  test('a claim of an archived job is stale and replaced', () async {
    await paths.jobs.doc('j1').set({'invoiceNumber': '500', 'isDeleted': true});
    await paths.invoiceClaims.doc('c1-500').set({
      'companyId': 'c1',
      'jobId': 'j1',
    });
    await reserve('j2', 'c1', '500');
    expect((await service.fetchClaim('c1', '500'))!.jobId, 'j2');
  });

  test('stale takeover keeps createdAt, invoice and company (rules)', () async {
    final created = Timestamp.fromDate(DateTime(2026, 1, 2));
    await paths.jobs.doc('j1').set({
      'invoiceNumber': 'AB12',
      'isDeleted': true,
    });
    await paths.invoiceClaims.doc('c1-ab12').set({
      'invoiceNumber': 'AB12',
      'companyId': 'C1',
      'jobId': 'j1',
      'createdAt': created,
    });
    await reserve('j2', 'c1', 'ab12');
    final raw = (await paths.invoiceClaims.doc('c1-ab12').get()).data()!;
    expect(raw['jobId'], 'j2');
    expect(raw['createdAt'], created);
    expect(raw['invoiceNumber'], 'AB12');
    expect(raw['companyId'], 'C1');
    expect(raw['createdBy'], 'owner1');
  });

  test('runExclusive is FIFO per owner and survives a failing body', () async {
    final log = <String>[];
    Future<void> step(String name) => service.runExclusive(() async {
      log.add('$name start');
      await Future<void>.delayed(const Duration(milliseconds: 5));
      log.add('$name end');
    });
    final failing = service.runExclusive<void>(
      () async => throw StateError('boom'),
    );
    await Future.wait<void>([
      step('a'),
      expectLater(failing, throwsStateError),
      step('b'),
    ]);
    expect(log, ['a start', 'a end', 'b start', 'b end']);
  });

  test('release deletes only the owning job\'s claim', () async {
    await reserve('j1', 'c1', '500');
    await release('j2', 'c1', '500');
    expect(await service.fetchClaim('c1', '500'), isNotNull);
    await release('j1', 'c1', '500');
    expect(await service.fetchClaim('c1', '500'), isNull);
    await release('j1', 'c1', '500');
  });

  test('blank invoice cannot be reserved', () async {
    await expectLater(reserve('j1', 'c1', ' '), throwsA(isA<JobException>()));
  });
}
