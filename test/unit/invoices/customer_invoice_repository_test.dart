import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/features/invoices/data/invoice_repository.dart';

void main() {
  late OwnerPaths paths;
  late InvoiceRepository repository;

  const line = InvoiceLine(
    description: 'Extra pipes',
    descriptionAr: 'أنابيب إضافية',
    quantity: 2,
    unitPrice: 100,
    discount: 10,
  );
  const draft = InvoiceModel(
    kind: InvoiceKind.simplifiedInvoice,
    linkedJobId: 'job-1',
    customerName: 'Customer',
    lines: [line],
  );

  setUp(() async {
    paths = OwnerPaths(FakeFirebaseFirestore(), 'owner-1');
    repository = InvoiceRepository(paths);
    await paths.jobs.doc('job-1').set({
      'clientName': 'Customer',
      'invoiceNumber': 'SOURCE-1',
      'isDeleted': false,
    });
    await paths.invoiceProfileDoc.set(
      const InvoiceProfile(
        sellerNameEn: 'Cooling Services',
        sellerNameAr: 'خدمات التبريد',
        vatRegistered: true,
        vatNumber: '300000000000003',
        invoicePrefix: 'CUSTOM',
      ).toFirestore(),
    );
  });

  test('new customer drafts require an existing active job/customer', () async {
    for (final candidate in [
      draft.copyWith(linkedJobId: ''),
      draft.copyWith(linkedJobId: 'missing'),
      draft.copyWith(customerName: ' '),
      draft.copyWith(kind: InvoiceKind.cashReceipt),
      draft.copyWith(kind: InvoiceKind.creditNote),
    ]) {
      await expectLater(
        repository.saveCustomerDraft(candidate),
        throwsA(isA<InvoiceException>()),
      );
    }
    expect((await paths.invoices.get()).docs, isEmpty);
    await paths.jobs.doc('job-1').update({'isDeleted': true});
    await expectLater(
      repository.saveCustomerDraft(draft),
      throwsA(isA<InvoiceException>()),
    );
    await paths.jobs.doc('job-1').update({
      'isDeleted': false,
      'clientName': '',
    });
    await expectLater(
      repository.saveCustomerDraft(draft),
      throwsA(isA<InvoiceException>()),
    );
  });

  test(
    'VAT extras use existing rounding, numbering and hash-chain safeguards',
    () async {
      final saved = await repository.saveCustomerDraft(draft);
      expect(saved.subtotal, 200);
      expect(saved.discountTotal, 10);
      expect(saved.taxableAmount, 190);
      expect(saved.vatAmount, 28.5);
      expect(saved.total, 218.5);
      final issued = await repository.issue(
        saved.id,
        now: DateTime(2026, 12, 8),
      );
      expect(issued.number, 'CUSTOM-2026-000001');
      expect(issued.linkedCompanyInvoiceNumber, 'SOURCE-1');
      expect(issued.icv, 1);
      expect(issued.invoiceHash, isNotEmpty);
      expect(issued.qrBase64, isNotEmpty);
      await expectLater(
        repository.saveCustomerDraft(issued),
        throwsA(isA<InvoiceException>()),
      );
      expect((await repository.getById(issued.id))!.total, 218.5);
    },
  );

  test(
    'non-VAT extras never enter the VAT chain or require VAT registration',
    () async {
      await paths.invoiceProfileDoc.update({
        'vatRegistered': false,
        'vatNumber': '',
      });
      final saved = await repository.saveCustomerDraft(
        draft.copyWith(
          kind: InvoiceKind.nonVatInvoice,
          vatMode: 'nonVat',
          language: 'ur',
        ),
      );
      final issued = await repository.issue(saved.id);
      expect(issued.total, 190);
      expect(issued.vatAmount, 0);
      expect(issued.icv, 0);
      expect(issued.qrBase64, isEmpty);
      expect(issued.invoiceHash, isEmpty);
      expect(issued.language, 'ar');
      expect(issued.lines.single.descriptionAr, 'أنابيب إضافية');
    },
  );

  test('archiving a selected job before issue prevents issuance', () async {
    final saved = await repository.saveCustomerDraft(draft);
    await paths.jobs.doc('job-1').update({'isDeleted': true});
    await expectLater(
      repository.issue(saved.id),
      throwsA(isA<InvoiceException>()),
    );
    expect((await repository.getById(saved.id))!.isDraft, isTrue);
    expect((await paths.invoiceSequenceDoc.get()).exists, isFalse);
  });

  test('the original full-tax buyer-VAT safeguard remains enforced', () async {
    final saved = await repository.saveCustomerDraft(
      draft.copyWith(kind: InvoiceKind.taxInvoice, customerVat: '123'),
    );
    await expectLater(
      repository.issue(saved.id),
      throwsA(isA<InvoiceException>()),
    );
  });

  test(
    'a different owner cannot link a job stored only in this subtree',
    () async {
      final other = InvoiceRepository(OwnerPaths(paths.firestore, 'owner-2'));
      await expectLater(
        other.saveCustomerDraft(draft),
        throwsA(isA<InvoiceException>()),
      );
    },
  );

  test('legacy note/receipt records remain readable, not rewritten', () async {
    for (final kind in [
      InvoiceKind.creditNote,
      InvoiceKind.debitNote,
      InvoiceKind.cashReceipt,
    ]) {
      final id = 'legacy-${kind.name}';
      final legacy = draft.copyWith(
        kind: kind,
        status: InvoiceStatus.issued,
        total: 123.45,
        linkedJobId: '',
        number: 'OLD-${kind.name}',
        language: 'ur',
      );
      await paths.invoices.doc(id).set(legacy.toFirestore());
      final loaded = await repository.getById(id);
      expect(loaded!.kind, kind);
      expect(loaded.total, 123.45);
      expect(loaded.language, 'ur');
      expect((await paths.invoices.doc(id).get()).data()!['total'], 123.45);
    }
  });
}
