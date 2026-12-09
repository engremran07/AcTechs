import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/jobs/data/invoice_claim_service.dart';
import 'package:ac_techs/features/payments/data/payment_repository.dart';
import 'package:ac_techs/features/payments/data/receipt_matcher.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late OwnerPaths paths;
  late PaymentRepository repo;

  setUp(() {
    paths = OwnerPaths(FakeFirebaseFirestore(), 'owner');
    repo = PaymentRepository(paths);
  });

  Future<void> seed(
    String id,
    String invoice, {
    DateTime? date,
    String company = 'co',
    JobStatus status = JobStatus.completed,
    bool claim = true,
  }) async {
    await paths.jobs
        .doc(id)
        .set(
          JobModel(
            invoiceNumber: invoice,
            clientName: 'C',
            companyId: company,
            date: date ?? DateTime(2026, 11),
            status: status,
            technicianId: 'tech',
          ).toFirestore(),
        );
    if (claim) {
      await paths.invoiceClaims
          .doc(InvoiceClaimService.claimId(company, invoice))
          .set({'companyId': company, 'invoiceNumber': invoice, 'jobId': id});
    }
  }

  test(
    'reference lookup matches jobs outside current month and later browse pages',
    () async {
      for (var i = 0; i < PaymentRepository.pageSize; i++) {
        await seed('browse-$i', 'browse-$i');
      }
      await seed('old-job', '900', date: DateTime(2024, 2));
      await seed('later-page-job', '901', date: DateTime(2026, 11, 30));
      final visible = await repo.fetchPage(DateTime(2026, 11), companyId: 'co');
      expect(visible.jobs.any((j) => j.id == 'old-job'), isFalse);
      expect(visible.jobs.any((j) => j.id == 'later-page-job'), isFalse);

      final matches = await repo.fetchReceiptMatches('co', ['INV-۹۰۰', '901']);
      expect(matches.map((m) => m.status), [
        ReceiptMatchStatus.ready,
        ReceiptMatchStatus.ready,
      ]);
      expect(matches.map((m) => m.job!.id), ['old-job', 'later-page-job']);
      expect(
        await repo.confirmReceipts('co', {
          for (final match in matches) match.job!.id: match.job!.invoiceNumber,
        }, reference: 'R'),
        2,
      );
      for (final id in ['old-job', 'later-page-job']) {
        final data = (await paths.jobs.doc(id).get()).data()!;
        expect(data['companyReceivedAt'], isA<Timestamp>());
        expect(data['paymentStatus'], 'unpaid');
      }
    },
  );

  test(
    'duplicate normalized references across batches are all rejected',
    () async {
      await seed('one', '1');
      final refs = [
        '1',
        'missing-a',
        'missing-b',
        'missing-c',
        'missing-d',
        'INV-۱',
      ];
      final first = await repo.fetchReceiptMatches('co', refs);
      final last = await repo.fetchReceiptMatches('co', refs, offset: 5);
      expect(first, hasLength(5));
      expect(last, hasLength(1));
      expect(first.first.status, ReceiptMatchStatus.duplicate);
      expect(last.single.status, ReceiptMatchStatus.duplicate);
      expect(
        (await paths.jobs.doc('one').get()).data()!['companyReceivedAt'],
        isNull,
      );
    },
  );

  test(
    'missing, corrupt and unfinished references cannot become selectable',
    () async {
      await paths.invoiceClaims
          .doc(InvoiceClaimService.claimId('co', 'gone'))
          .set({'companyId': 'co', 'jobId': 'deleted-job'});
      await seed('foreign-job', 'foreign', company: 'other');
      await paths.invoiceClaims
          .doc(InvoiceClaimService.claimId('co', 'foreign'))
          .set({'companyId': 'other', 'jobId': 'foreign-job'});
      await seed('wrong-job', 'different');
      await paths.invoiceClaims
          .doc(InvoiceClaimService.claimId('co', 'wrong'))
          .set({'companyId': 'co', 'jobId': 'wrong-job'});
      await seed('unfinished-job', 'unfinished', status: JobStatus.partial);
      final matches = await repo.fetchReceiptMatches('co', [
        'missing',
        'gone',
        'foreign',
        'wrong',
        'unfinished',
      ]);
      expect(matches.map((m) => m.status), [
        ReceiptMatchStatus.unmatched,
        ReceiptMatchStatus.unmatched,
        ReceiptMatchStatus.ambiguous,
        ReceiptMatchStatus.ambiguous,
        ReceiptMatchStatus.unfinished,
      ]);
    },
  );

  test('inconsistent multiple claims for one job are ambiguous', () async {
    await seed('one', '1');
    await paths.invoiceClaims
        .doc(InvoiceClaimService.claimId('co', 'alias'))
        .set({'companyId': 'co', 'jobId': 'one'});
    final matches = await repo.fetchReceiptMatches('co', ['1', 'alias']);
    expect(
      matches.every((m) => m.status == ReceiptMatchStatus.ambiguous),
      isTrue,
    );
  });

  test(
    'company and owner namespace never fall back to another claim',
    () async {
      await seed('foreign-company-job', '100', company: 'other');
      final otherPaths = OwnerPaths(paths.firestore, 'another-owner');
      await otherPaths.invoiceClaims
          .doc(InvoiceClaimService.claimId('co', '100'))
          .set({'companyId': 'co', 'jobId': 'foreign-owner-job'});
      expect(
        (await repo.fetchReceiptMatches('co', ['100'])).single.status,
        ReceiptMatchStatus.unmatched,
      );
    },
  );

  test(
    'oversized workbook and invalid offsets fail without silently slicing',
    () async {
      for (final refs in [
        <String>[],
        List.filled(PaymentRepository.maxWorkbookRows + 1, '1'),
      ]) {
        await expectLater(
          repo.fetchReceiptMatches('co', refs),
          throwsA(isA<AppException>()),
        );
      }
      for (final offset in [-1, 1, 5]) {
        await expectLater(
          repo.fetchReceiptMatches('co', ['1'], offset: offset),
          throwsA(isA<AppException>()),
        );
      }
    },
  );

  test(
    'blank references are represented, not dropped from row counts',
    () async {
      final matches = await repo.fetchReceiptMatches('co', ['', 'missing']);
      expect(matches, hasLength(2));
      expect(matches.first.invoice, '');
      expect(
        matches.every((m) => m.status == ReceiptMatchStatus.unmatched),
        isTrue,
      );
    },
  );
}
