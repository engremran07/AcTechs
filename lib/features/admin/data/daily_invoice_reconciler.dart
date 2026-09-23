import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';

class DailyInvoiceReconciledRow {
  const DailyInvoiceReconciledRow({
    required this.assignment,
    required this.jobs,
  });

  final DailyInvoiceAssignmentModel assignment;
  final List<JobModel> jobs;

  bool get hasSubmission => jobs.isNotEmpty;
  bool get hasSharedSubmission => jobs.any((job) => job.isSharedInstall);
  bool get isMixedTeam =>
      jobs.any((job) => job.techId.isNotEmpty) &&
      jobs.any((job) => job.techId.isEmpty);

  List<String> get linkedJobIds =>
      jobs.map((job) => job.id).where((id) => id.isNotEmpty).toList();
}

class DailyInvoiceReconciliation {
  const DailyInvoiceReconciliation({
    required this.rows,
    required this.extraJobs,
  });

  final List<DailyInvoiceReconciledRow> rows;
  final List<JobModel> extraJobs;

  int get submittedCount => rows.where((row) => row.hasSubmission).length;
  int get missingCount => rows.where((row) => !row.hasSubmission).length;
}

class DailyInvoiceReconciler {
  const DailyInvoiceReconciler._();

  static DailyInvoiceReconciliation reconcile({
    required List<DailyInvoiceAssignmentModel> assignments,
    required List<JobModel> jobs,
  }) {
    final jobsByKey = <String, List<JobModel>>{};
    for (final job in jobs.where((job) => !job.isDeleted)) {
      final key = _key(job.companyId, job.invoiceNumber);
      if (key.isEmpty) continue;
      jobsByKey.putIfAbsent(key, () => []).add(job);
    }

    final matchedIds = <String>{};
    final rows = assignments
        .map((assignment) {
          final matches =
              jobsByKey[_key(assignment.companyId, assignment.invoiceNumber)] ??
              const <JobModel>[];
          matchedIds.addAll(matches.map((job) => job.id));
          return DailyInvoiceReconciledRow(
            assignment: assignment,
            jobs: List<JobModel>.unmodifiable(matches),
          );
        })
        .toList(growable: false);

    return DailyInvoiceReconciliation(
      rows: rows,
      extraJobs: jobs
          .where((job) => !job.isDeleted && !matchedIds.contains(job.id))
          .toList(growable: false),
    );
  }

  static String _key(String companyId, String invoiceNumber) {
    final company = companyId.trim().toLowerCase();
    final invoice = InvoiceUtils.normalize(invoiceNumber).toLowerCase();
    if (company.isEmpty || invoice.isEmpty) return '';
    return '$company|$invoice';
  }
}
