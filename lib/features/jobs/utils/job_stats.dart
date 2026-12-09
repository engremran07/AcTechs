import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/job_model.dart';

/// Aggregates over a list of jobs. Pure; archived jobs are always ignored.
///
/// - `byStatus` / `paidCount` / `unpaidCount` count every non-archived job.
/// - Units, pending units, brackets and charge amounts skip cancelled jobs,
///   because a cancelled job produces no billable work.
/// - "Amounts" are the extra charges on the job (`JobModel.totalCharges`:
///   bracket + delivery); a job has no other money field.
class JobStats {
  const JobStats({
    required this.total,
    required this.byStatus,
    required this.paidCount,
    required this.unpaidCount,
    required this.paidAmount,
    required this.unpaidAmount,
    required this.unitsByType,
    required this.totalUnits,
    required this.pendingUnits,
    required this.bracketCount,
  });

  factory JobStats.from(Iterable<JobModel> jobs) {
    final byStatus = {for (final s in JobStatus.values) s: 0};
    final units = {for (final type in AppConstants.acUnitTypes) type: 0};
    var total = 0;
    var paid = 0;
    var unpaid = 0;
    var paidAmount = 0.0;
    var unpaidAmount = 0.0;
    var totalUnits = 0;
    var pendingUnits = 0;
    var brackets = 0;

    for (final job in jobs) {
      if (job.isDeleted) continue;
      total += 1;
      byStatus[job.status] = (byStatus[job.status] ?? 0) + 1;
      if (job.isPaid) {
        paid += 1;
      } else {
        unpaid += 1;
      }
      if (job.isCancelled) continue;

      job.unitsByType.forEach((type, quantity) {
        units[type] = (units[type] ?? 0) + quantity;
      });
      totalUnits += job.totalUnits;
      pendingUnits += job.unitsPending;
      brackets += job.effectiveBracketCount;
      if (job.isPaid) {
        paidAmount += job.totalCharges;
      } else {
        unpaidAmount += job.totalCharges;
      }
    }

    return JobStats(
      total: total,
      byStatus: Map.unmodifiable(byStatus),
      paidCount: paid,
      unpaidCount: unpaid,
      paidAmount: paidAmount,
      unpaidAmount: unpaidAmount,
      unitsByType: Map.unmodifiable(units),
      totalUnits: totalUnits,
      pendingUnits: pendingUnits,
      bracketCount: brackets,
    );
  }

  static const JobStats empty = JobStats(
    total: 0,
    byStatus: <JobStatus, int>{},
    paidCount: 0,
    unpaidCount: 0,
    paidAmount: 0,
    unpaidAmount: 0,
    unitsByType: <String, int>{},
    totalUnits: 0,
    pendingUnits: 0,
    bracketCount: 0,
  );

  final int total;

  /// Every [JobStatus] is present (0 when none).
  final Map<JobStatus, int> byStatus;
  final int paidCount;
  final int unpaidCount;
  final double paidAmount;
  final double unpaidAmount;

  /// Every [AppConstants.acUnitTypes] entry is present (0 when none); unknown
  /// types found on jobs are added.
  final Map<String, int> unitsByType;
  final int totalUnits;

  /// Sum of `unitsPending` (units still to be done on partial/postponed jobs).
  final int pendingUnits;
  final int bracketCount;

  int countFor(JobStatus status) => byStatus[status] ?? 0;
  int unitsFor(String type) => unitsByType[type] ?? 0;

  int get splitUnits => unitsFor(AppConstants.unitTypeSplitAc);
  int get windowUnits => unitsFor(AppConstants.unitTypeWindowAc);
  int get freestandingUnits => unitsFor(AppConstants.unitTypeFreestandingAc);
  int get cassetteUnits => unitsFor(AppConstants.unitTypeCassetteAc);
  int get uninstallUnits =>
      unitsFor(AppConstants.unitTypeUninstallOld) +
      unitsFor(AppConstants.unitTypeUninstallSplit) +
      unitsFor(AppConstants.unitTypeUninstallWindow) +
      unitsFor(AppConstants.unitTypeUninstallFreestanding);

  /// Groups by `technicianId`; unassigned jobs form one group with key `''`,
  /// listed last. Groups are sorted by label.
  static List<JobGroup> groupByTechnician(Iterable<JobModel> jobs) => _group(
    jobs,
    keyOf: (job) => job.technicianId.trim(),
    labelOf: (job) => job.technicianName.trim(),
  );

  /// Groups by `companyId`; jobs without a company form one group with key
  /// `''`, listed last. Groups are sorted by label.
  static List<JobGroup> groupByCompany(Iterable<JobModel> jobs) => _group(
    jobs,
    keyOf: (job) => job.companyId.trim(),
    labelOf: (job) => job.companyName.trim(),
  );

  static List<JobGroup> _group(
    Iterable<JobModel> jobs, {
    required String Function(JobModel) keyOf,
    required String Function(JobModel) labelOf,
  }) {
    final byKey = <String, List<JobModel>>{};
    for (final job in jobs) {
      if (job.isDeleted) continue;
      byKey.putIfAbsent(keyOf(job), () => <JobModel>[]).add(job);
    }
    final groups = byKey.entries.map((entry) {
      final label = entry.value
          .map(labelOf)
          .firstWhere((name) => name.isNotEmpty, orElse: () => '');
      return JobGroup(
        key: entry.key,
        label: label,
        jobs: List.unmodifiable(entry.value),
        stats: JobStats.from(entry.value),
      );
    }).toList();
    groups.sort((a, b) {
      if (a.key.isEmpty != b.key.isEmpty) return a.key.isEmpty ? 1 : -1;
      return a.label.toLowerCase().compareTo(b.label.toLowerCase());
    });
    return groups;
  }
}

/// One bucket of [JobStats.groupByTechnician] / [JobStats.groupByCompany].
/// [label] is the first non-empty name snapshot found on the group's jobs.
class JobGroup {
  const JobGroup({
    required this.key,
    required this.label,
    required this.jobs,
    required this.stats,
  });

  final String key;
  final String label;
  final List<JobModel> jobs;
  final JobStats stats;

  bool get isUnassigned => key.isEmpty;
}
