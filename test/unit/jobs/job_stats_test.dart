import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/jobs/utils/job_stats.dart';
import 'package:flutter_test/flutter_test.dart';

JobModel job({
  String id = 'j',
  JobStatus status = JobStatus.open,
  JobPaymentStatus payment = JobPaymentStatus.unpaid,
  List<AcUnit> units = const [],
  int unitsPending = 0,
  String technicianId = '',
  String technicianName = '',
  String companyId = '',
  String companyName = '',
  InvoiceCharges? charges,
  bool isDeleted = false,
}) => JobModel(
  id: id,
  invoiceNumber: id,
  clientName: 'c',
  status: status,
  paymentStatus: payment,
  acUnits: units,
  unitsPending: unitsPending,
  technicianId: technicianId,
  technicianName: technicianName,
  companyId: companyId,
  companyName: companyName,
  charges: charges,
  isDeleted: isDeleted,
);

void main() {
  test('empty input yields zeros and every status/unit type key', () {
    final stats = JobStats.from(const []);
    expect(stats.total, 0);
    expect(stats.byStatus.keys, JobStatus.values);
    expect(stats.unitsByType.keys, AppConstants.acUnitTypes);
    expect(stats.totalUnits, 0);
  });

  test('counts statuses and payment, ignores archived jobs', () {
    final stats = JobStats.from([
      job(id: 'a', status: JobStatus.completed, payment: JobPaymentStatus.paid),
      job(id: 'b', status: JobStatus.completed),
      job(id: 'c', status: JobStatus.partial),
      job(id: 'd', status: JobStatus.cancelled),
      job(id: 'e', status: JobStatus.postponed),
      job(id: 'f'),
      job(id: 'g', status: JobStatus.completed, isDeleted: true),
    ]);
    expect(stats.total, 6);
    expect(stats.countFor(JobStatus.completed), 2);
    expect(stats.countFor(JobStatus.partial), 1);
    expect(stats.countFor(JobStatus.cancelled), 1);
    expect(stats.countFor(JobStatus.postponed), 1);
    expect(stats.countFor(JobStatus.open), 1);
    expect(stats.paidCount, 1);
    expect(stats.unpaidCount, 5);
  });

  test('sums units by type, pending units and charges; skips cancelled', () {
    final stats = JobStats.from([
      job(
        id: 'a',
        payment: JobPaymentStatus.paid,
        units: const [
          AcUnit(type: AppConstants.unitTypeSplitAc, quantity: 2),
          AcUnit(type: AppConstants.unitTypeSplitAc, quantity: 1),
          AcUnit(type: AppConstants.unitTypeUninstallOld),
        ],
        charges: const InvoiceCharges(deliveryCharge: true, deliveryAmount: 30),
      ),
      job(
        id: 'b',
        status: JobStatus.partial,
        unitsPending: 2,
        units: const [
          AcUnit(type: AppConstants.unitTypeWindowAc, quantity: 3),
          AcUnit(type: AppConstants.unitTypeUninstallSplit, quantity: 2),
        ],
        charges: const InvoiceCharges(
          acBracket: true,
          bracketCount: 2,
          bracketAmount: 50,
        ),
      ),
      job(
        id: 'c',
        status: JobStatus.cancelled,
        unitsPending: 9,
        units: const [AcUnit(type: AppConstants.unitTypeSplitAc, quantity: 9)],
      ),
      job(
        id: 'd',
        units: const [AcUnit(type: 'Mystery AC', quantity: 4)],
      ),
    ]);
    expect(stats.splitUnits, 3);
    expect(stats.windowUnits, 3);
    expect(stats.uninstallUnits, 3);
    expect(stats.unitsFor('Mystery AC'), 4);
    expect(stats.totalUnits, 13);
    expect(stats.pendingUnits, 2);
    expect(stats.bracketCount, 2);
    expect(stats.paidAmount, 30);
    expect(stats.unpaidAmount, 50);
  });

  test('groupByTechnician buckets, labels and sorts with unassigned last', () {
    final groups = JobStats.groupByTechnician([
      job(id: 'a', technicianId: 't2', technicianName: 'Zed'),
      job(id: 'b'),
      job(id: 'c', technicianId: 't1', technicianName: 'amir'),
      job(id: 'd', technicianId: 't2', technicianName: 'Zed'),
      job(id: 'e', technicianId: 't1', technicianName: 'amir', isDeleted: true),
    ]);
    expect(groups.map((g) => g.key), ['t1', 't2', '']);
    expect(groups.map((g) => g.label), ['amir', 'Zed', '']);
    expect(groups.map((g) => g.jobs.length), [1, 2, 1]);
    expect(groups.last.isUnassigned, isTrue);
    expect(groups[1].stats.total, 2);
  });

  test('groupByCompany uses company id and name', () {
    final groups = JobStats.groupByCompany([
      job(id: 'a', companyId: 'c1', companyName: 'STC'),
      job(id: 'b', companyId: 'c1', companyName: 'STC'),
      job(id: 'c'),
    ]);
    expect(groups.map((g) => g.key), ['c1', '']);
    expect(groups.first.stats.total, 2);
    expect(groups.first.label, 'STC');
  });
}
