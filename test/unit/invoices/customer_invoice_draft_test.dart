import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/invoices/services/customer_invoice_draft.dart';

void main() {
  const job = JobModel(
    id: 'job-1',
    invoiceNumber: ' SOURCE-1 ',
    clientName: ' Customer ',
    clientContact: ' +966500000001 ',
    customerArea: ' Olaya ',
    customerCity: ' Riyadh ',
    sourceDailyInvoiceId: 'intake-1',
    charges: InvoiceCharges(acBracket: true, bracketAmount: 999),
  );

  test('requires a real, active job with a customer', () {
    for (final invalid in [
      job.copyWith(id: ''),
      job.copyWith(isDeleted: true),
      job.copyWith(clientName: ' ', clientContact: ' '),
    ]) {
      expect(CustomerInvoiceDraft.canSelect(invalid), isFalse);
      expect(
        () => CustomerInvoiceDraft.fromJob(invalid),
        throwsA(isA<InvoiceException>()),
      );
    }
  });

  test(
    'prefills job/customer identity but never company charges as extras',
    () {
      final draft = CustomerInvoiceDraft.fromJob(job);
      expect(draft.linkedJobId, 'job-1');
      expect(draft.linkedCompanyInvoiceNumber, 'SOURCE-1');
      expect(draft.customerName, 'Customer');
      expect(draft.customerPhone, '+966500000001');
      expect(draft.customerAddress, 'Olaya, Riyadh');
      expect(draft.lines, isEmpty);
      expect(draft.language, 'ar');
    },
  );

  test('contact-only jobs can seed a draft; the owner can enter a name', () {
    final contactOnly = job.copyWith(clientName: ' ');

    expect(CustomerInvoiceDraft.canSelect(contactOnly), isTrue);
    final draft = CustomerInvoiceDraft.fromJob(contactOnly);
    expect(draft.customerName, isEmpty);
    expect(draft.customerPhone, '+966500000001');
  });

  test('changing a job preserves customized extra-service lines', () {
    const line = InvoiceLine(
      description: 'Labour',
      descriptionAr: 'أجور العمل',
      unitPrice: 125,
    );
    final seeded = CustomerInvoiceDraft.fromJob(
      job,
      draft: const InvoiceModel(lines: [line], language: 'ur'),
    );
    expect(seeded.lines, [line]);
    expect(seeded.language, 'ar');
  });
}
