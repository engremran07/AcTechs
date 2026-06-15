import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/jobs/presentation/monthly_statement_screen.dart';

void main() {
  JobModel job({
    required String id,
    JobStatus status = JobStatus.approved,
    JobSettlementStatus settlement = JobSettlementStatus.unpaid,
    double settlementAmount = 0.0,
    bool isDeleted = false,
  }) {
    return JobModel(
      id: id,
      techId: 'tech-1',
      techName: 'Ali',
      invoiceNumber: 'INV-$id',
      clientName: 'Client',
      status: status,
      settlementStatus: settlement,
      settlementAmount: settlementAmount,
      isDeleted: isDeleted,
    );
  }

  group('StatementBuckets.fromJobs', () {
    test('classifies approved jobs into the correct settlement buckets', () {
      final buckets = StatementBuckets.fromJobs([
        job(id: '1', settlement: JobSettlementStatus.unpaid),
        job(id: '2', settlement: JobSettlementStatus.awaitingTechnician),
        job(id: '3', settlement: JobSettlementStatus.correctionRequired),
        job(
          id: '4',
          settlement: JobSettlementStatus.confirmed,
          settlementAmount: 500,
        ),
        job(id: '5', settlement: JobSettlementStatus.disputedFinal),
      ]);

      expect(buckets.pendingPayment.map((j) => j.id), ['1']);
      expect(buckets.awaiting.map((j) => j.id), ['2']);
      expect(buckets.correction.map((j) => j.id), ['3']);
      expect(buckets.paid.map((j) => j.id), ['4']);
      expect(buckets.disputed.map((j) => j.id), ['5']);
      expect(buckets.notApproved, isEmpty);
    });

    test(
      'groups pending, awaiting and correction into pendingReconciliation',
      () {
        final buckets = StatementBuckets.fromJobs([
          job(id: '1', settlement: JobSettlementStatus.unpaid),
          job(id: '2', settlement: JobSettlementStatus.awaitingTechnician),
          job(id: '3', settlement: JobSettlementStatus.correctionRequired),
          job(id: '4', settlement: JobSettlementStatus.confirmed),
        ]);

        expect(buckets.pendingReconciliation.map((j) => j.id), ['1', '2', '3']);
      },
    );

    test('non-approved jobs land in notApproved regardless of settlement', () {
      final buckets = StatementBuckets.fromJobs([
        job(id: '1', status: JobStatus.pending),
        job(id: '2', status: JobStatus.rejected),
        job(id: '3', status: JobStatus.approved),
      ]);

      expect(buckets.notApproved.map((j) => j.id), ['1', '2']);
      expect(buckets.pendingPayment.map((j) => j.id), ['3']);
    });

    test('ignores soft-deleted jobs entirely', () {
      final buckets = StatementBuckets.fromJobs([
        job(id: '1', settlement: JobSettlementStatus.unpaid),
        job(id: '2', settlement: JobSettlementStatus.unpaid, isDeleted: true),
        job(id: '3', status: JobStatus.pending, isDeleted: true),
      ]);

      expect(buckets.pendingPayment.map((j) => j.id), ['1']);
      expect(buckets.notApproved, isEmpty);
    });

    test('settledAmount sums only confirmed settlement amounts', () {
      final buckets = StatementBuckets.fromJobs([
        job(
          id: '1',
          settlement: JobSettlementStatus.confirmed,
          settlementAmount: 300,
        ),
        job(
          id: '2',
          settlement: JobSettlementStatus.confirmed,
          settlementAmount: 200,
        ),
        // unpaid amount must NOT be counted
        job(
          id: '3',
          settlement: JobSettlementStatus.unpaid,
          settlementAmount: 999,
        ),
      ]);

      expect(buckets.settledAmount, 500);
    });

    test('empty input yields all empty buckets and zero settled amount', () {
      final buckets = StatementBuckets.fromJobs(const []);

      expect(buckets.pendingPayment, isEmpty);
      expect(buckets.awaiting, isEmpty);
      expect(buckets.correction, isEmpty);
      expect(buckets.paid, isEmpty);
      expect(buckets.disputed, isEmpty);
      expect(buckets.notApproved, isEmpty);
      expect(buckets.settledAmount, 0);
    });
  });
}
