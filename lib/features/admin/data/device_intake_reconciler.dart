import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';

/// Outcome of reconciling a single device-intake row against technician jobs.
class DeviceIntakeReconciledRow {
  const DeviceIntakeReconciledRow({
    required this.intake,
    required this.matchedJob,
  });

  final DeviceIntakeModel intake;

  /// The technician [JobModel] whose invoice matches this intake, or null.
  final JobModel? matchedJob;

  bool get isInstalled => matchedJob != null;

  /// Effective status: an existing match always wins; otherwise fall back to
  /// the stored status (which an admin may have set to `unsuccessful`).
  DeviceIntakeStatus get effectiveStatus {
    if (matchedJob != null) return DeviceIntakeStatus.installed;
    return intake.status;
  }
}

/// Aggregated reconciliation result for a company + period.
class DeviceIntakeReconciliation {
  const DeviceIntakeReconciliation({
    required this.rows,
    required this.installed,
    required this.pending,
    required this.unsuccessful,
    required this.extraJobs,
  });

  /// One reconciled row per intake record.
  final List<DeviceIntakeReconciledRow> rows;

  /// Intake rows matched to a technician job.
  final int installed;

  /// Intake rows with no matching job and not yet marked unsuccessful.
  final int pending;

  /// Intake rows the admin marked as unsuccessful.
  final int unsuccessful;

  /// Technician jobs in the period with no corresponding intake row
  /// (work done that the company did not list).
  final List<JobModel> extraJobs;

  int get total => rows.length;
}

/// Pure, dependency-free reconciliation engine. Given the day's device-intake
/// records (what the company expected) and the technician jobs for the same
/// period (what was actually submitted), it matches them by normalised invoice
/// number and reports installed / pending / unsuccessful / extra.
///
/// No Flutter or Firestore imports → fully unit-testable.
class DeviceIntakeReconciler {
  const DeviceIntakeReconciler._();

  static DeviceIntakeReconciliation reconcile({
    required List<DeviceIntakeModel> intake,
    required List<JobModel> jobs,
  }) {
    // Index jobs by normalised invoice for O(1) lookup.
    final jobsByInvoice = <String, JobModel>{};
    final matchedJobIds = <String>{};
    for (final job in jobs) {
      if (job.isDeleted) continue;
      final key = InvoiceUtils.normalize(job.invoiceNumber).toLowerCase();
      if (key.isEmpty) continue;
      jobsByInvoice.putIfAbsent(key, () => job);
    }

    final rows = <DeviceIntakeReconciledRow>[];
    var installed = 0;
    var pending = 0;
    var unsuccessful = 0;

    for (final record in intake) {
      final key = InvoiceUtils.normalize(record.invoiceNumber).toLowerCase();
      final match = key.isEmpty ? null : jobsByInvoice[key];
      if (match != null) matchedJobIds.add(match.id);

      final row = DeviceIntakeReconciledRow(intake: record, matchedJob: match);
      rows.add(row);

      switch (row.effectiveStatus) {
        case DeviceIntakeStatus.installed:
          installed++;
        case DeviceIntakeStatus.unsuccessful:
          unsuccessful++;
        case DeviceIntakeStatus.pending:
          pending++;
      }
    }

    final extraJobs = jobs
        .where((j) => !j.isDeleted && !matchedJobIds.contains(j.id))
        .toList();

    return DeviceIntakeReconciliation(
      rows: rows,
      installed: installed,
      pending: pending,
      unsuccessful: unsuccessful,
      extraJobs: extraJobs,
    );
  }
}
