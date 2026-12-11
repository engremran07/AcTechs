import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/invoices/data/invoice_repository.dart';

/// A selected job can seed customer identity; standalone customer details are
/// also valid. Company installation prices/payments are never invoice lines.
class CustomerInvoiceDraft {
  const CustomerInvoiceDraft._();

  static bool canSelect(JobModel job) =>
      job.id.trim().isNotEmpty &&
      !job.isDeleted &&
      (job.clientName.trim().isNotEmpty || job.clientContact.trim().isNotEmpty);

  static InvoiceModel fromJob(JobModel job, {InvoiceModel? draft}) {
    if (!canSelect(job)) throw InvoiceRules.jobRequired;
    return (draft ?? const InvoiceModel()).copyWith(
      linkedJobId: job.id,
      linkedCompanyInvoiceNumber: job.invoiceNumber.trim(),
      customerName: job.clientName.trim(),
      customerNameAr: '',
      customerPhone: job.clientContact.trim(),
      customerAddress: [
        job.customerArea.trim(),
        job.customerCity.trim(),
      ].where((part) => part.isNotEmpty).join(', '),
      customerVat: '',
      language: 'ar', // English + Arabic; not an app-locale preference.
    );
  }
}
