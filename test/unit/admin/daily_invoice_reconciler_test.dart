import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_reconciler.dart';

void main() {
  JobModel job({
    required String id,
    required String invoice,
    required String techId,
    bool shared = true,
    bool deleted = false,
  }) {
    return JobModel(
      id: id,
      techId: techId,
      techName: techId.isEmpty ? 'Outside technician' : techId,
      companyId: 'company-1',
      companyName: 'AC Co',
      invoiceNumber: invoice,
      clientName: 'Client',
      isSharedInstall: shared,
      isDeleted: deleted,
      acUnits: const [AcUnit(type: 'Split AC', quantity: 1)],
    );
  }

  test('matches one daily invoice to multiple shared job submissions', () {
    const assignment = DailyInvoiceAssignmentModel(
      companyId: 'company-1',
      invoiceNumber: 'INV-100',
      assignmentMode: DailyInvoiceAssignmentMode.nameOnly,
      assignedTechName: 'Mixed team',
      splitInstallUnits: 2,
      splitUninstallUnits: 1,
      windowInstallUnits: 1,
      freestandingUninstallUnits: 1,
    );

    final result = DailyInvoiceReconciler.reconcile(
      assignments: [assignment],
      jobs: [
        job(id: 'job-internal', invoice: '100', techId: 'tech-1'),
        job(id: 'job-external', invoice: 'INV-100', techId: '', shared: true),
      ],
    );

    expect(result.rows.single.jobs, hasLength(2));
    expect(result.rows.single.hasSharedSubmission, isTrue);
    expect(
      result.rows.single.linkedJobIds,
      containsAll(['job-internal', 'job-external']),
    );
    expect(result.submittedCount, 1);
    expect(result.extraJobs, isEmpty);
  });

  test('keeps an intake row pending when no technician job exists', () {
    final result = DailyInvoiceReconciler.reconcile(
      assignments: const [
        DailyInvoiceAssignmentModel(
          companyId: 'company-1',
          invoiceNumber: '200',
          assignmentMode: DailyInvoiceAssignmentMode.nameOnly,
          assignedTechName: 'Outside technician',
          assignedTechPhone: '0555000000',
        ),
      ],
      jobs: const [],
    );

    expect(result.missingCount, 1);
    expect(result.rows.single.hasSubmission, isFalse);
  });

  test(
    'does not match jobs from another company and reports them as extra',
    () {
      const otherCompanyJob = JobModel(
        id: 'job-other-company',
        techId: 'tech-2',
        techName: 'Tech Two',
        companyId: 'company-2',
        companyName: 'Other Co',
        invoiceNumber: '300',
        clientName: 'Client',
      );

      const assignments = [
        DailyInvoiceAssignmentModel(
          companyId: 'company-1',
          invoiceNumber: '300',
        ),
      ];
      final result = DailyInvoiceReconciler.reconcile(
        assignments: assignments,
        jobs: [otherCompanyJob],
      );

      expect(result.rows.single.hasSubmission, isFalse);
      expect(result.extraJobs, hasLength(1));
    },
  );
}
