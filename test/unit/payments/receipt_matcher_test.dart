import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/payments/data/receipt_matcher.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  JobModel job(
    String id,
    String invoice, {
    String company = 'co',
    JobStatus status = JobStatus.completed,
  }) => JobModel(
    id: id,
    invoiceNumber: invoice,
    clientName: 'C',
    companyId: company,
    status: status,
  );

  test(
    'Westernizes digits and uses frozen company-scoped claim normalization',
    () {
      final result = ReceiptMatcher.preview(
        'co',
        ['INV-۱۲۳'],
        [job('1', '123'), job('foreign', '123', company: 'other')],
      );
      expect(result.single.status, ReceiptMatchStatus.ready);
      expect(result.single.job!.id, '1');
    },
  );

  test('all normalized duplicate input rows rejected, not just later rows', () {
    final result = ReceiptMatcher.preview(
      'co',
      ['123', 'INV-123', '۱۲۳'],
      [job('1', '123')],
    );
    expect(
      result.every((r) => r.status == ReceiptMatchStatus.duplicate),
      isTrue,
    );
  });

  test('ambiguity, unfinished, unmatched and received are never ready', () {
    final result = ReceiptMatcher.preview(
      'co',
      ['dup', 'open', 'missing', 'received'],
      [
        job('1', 'dup'),
        job('2', 'INV-dup'),
        job('3', 'open', status: JobStatus.partial),
        job('4', 'received').copyWith(companyReceivedAt: DateTime(2026)),
      ],
    );
    expect(result.map((r) => r.status), [
      ReceiptMatchStatus.ambiguous,
      ReceiptMatchStatus.unfinished,
      ReceiptMatchStatus.unmatched,
      ReceiptMatchStatus.received,
    ]);
  });

  test(
    'archived and maintenance jobs cannot match as completed installations',
    () {
      final result = ReceiptMatcher.preview(
        'co',
        ['a', 'b'],
        [
          job('1', 'a').copyWith(isDeleted: true),
          job('2', 'b').copyWith(jobType: JobType.maintenance),
        ],
      );
      expect(result[0].status, ReceiptMatchStatus.unmatched);
      expect(result[1].status, ReceiptMatchStatus.unfinished);
    },
  );
}
