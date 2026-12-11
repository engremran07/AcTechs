import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late FakeFirebaseFirestore firestore;

  setUp(() => firestore = FakeFirebaseFirestore());

  Future<DocumentSnapshot<Map<String, dynamic>>> store(
    DocumentReference<Map<String, dynamic>> ref,
    Map<String, dynamic> data,
  ) async {
    await ref.set(data);
    return ref.get();
  }

  group('OwnerPaths invoicing', () {
    test('new collections and settings docs live under users/{uid}', () {
      final paths = OwnerPaths(firestore, 'o1');
      expect(paths.invoices.path, 'users/o1/invoices');
      expect(paths.importPresets.path, 'users/o1/import_presets');
      expect(paths.importBatches.path, 'users/o1/import_batches');
      expect(paths.invoiceProfileDoc.path, 'users/o1/settings/invoice_profile');
      expect(
        paths.invoiceSequenceDoc.path,
        'users/o1/settings/invoice_sequence',
      );
    });
  });

  group('InvoiceProfile', () {
    test('empty document loads with contract defaults', () async {
      final paths = OwnerPaths(firestore, 'o1');
      final snap = await store(paths.invoiceProfileDoc, {});
      final profile = InvoiceProfile.fromFirestore(snap);
      expect(profile.country, 'SA');
      expect(profile.defaultVatRate, 15.0);
      expect(profile.invoicePrefix, 'INV');
      expect(profile.receiptPrefix, 'RCT');
      expect(profile.creditPrefix, 'CN');
      expect(profile.debitPrefix, 'DN');
      expect(profile.defaultLanguage, 'ar');
      expect(profile.vatRegistered, isFalse);
      expect(profile.zatcaPhase2Enabled, isFalse);
    });

    test('round-trips and accepts integer VAT rate', () async {
      final paths = OwnerPaths(firestore, 'o1');
      final profile = InvoiceProfile(
        sellerNameEn: 'AC Co',
        sellerNameAr: 'شركة',
        vatNumber: '300000000000003',
        vatRegistered: true,
        updatedAt: DateTime(2026, 5, 1),
      );
      final snap = await store(paths.invoiceProfileDoc, {
        ...profile.toFirestore(),
        'defaultVatRate': 5,
      });
      final loaded = InvoiceProfile.fromFirestore(snap);
      expect(loaded, profile.copyWith(defaultVatRate: 5.0));
      expect(loaded.updatedAt, DateTime(2026, 5, 1));
    });

    test('VAT number validation requires 15 digits starting/ending with 3', () {
      expect(isValidSaudiVatNumber('300000000000003'), isTrue);
      expect(isValidSaudiVatNumber(''), isFalse);
      expect(isValidSaudiVatNumber('400000000000003'), isFalse);
      expect(isValidSaudiVatNumber('30000000000003'), isFalse);
      expect(isValidSaudiVatNumber('3000000000000A3'), isFalse);
      expect(
        const InvoiceProfile(vatNumber: '300000000000003').hasValidVatNumber,
        isTrue,
      );
    });
  });

  group('InvoiceSequence', () {
    test('defaults start counters at 1 with an empty hash chain', () {
      final seq = InvoiceSequence.fromJson(const {});
      expect(seq.invoiceNext, 1);
      expect(seq.receiptNext, 1);
      expect(seq.creditNext, 1);
      expect(seq.debitNext, 1);
      expect(seq.icv, 0);
      expect(seq.lastHash, '');
    });

    test('round-trips through Firestore', () async {
      final paths = OwnerPaths(firestore, 'o1');
      final seq = InvoiceSequence(
        invoiceNext: 8,
        icv: 7,
        lastHash: 'abc=',
        year: 2026,
        updatedAt: DateTime(2026, 3, 2),
      );
      final snap = await store(paths.invoiceSequenceDoc, seq.toFirestore());
      expect(InvoiceSequence.fromFirestore(snap), seq);
    });
  });

  group('InvoiceLine', () {
    test('integer JSON numbers decode to doubles with defaults', () {
      final line = InvoiceLine.fromJson(const {
        'description': 'Install',
        'quantity': 2,
        'unitPrice': 100,
      });
      expect(line.quantity, 2.0);
      expect(line.unitPrice, 100.0);
      expect(line.vatRate, 15.0);
      expect(line.vatCategory, 'S');
      expect(line.unit, 'unit');
      expect(line.discount, 0.0);
    });
  });

  group('InvoiceModel', () {
    InvoiceModel sample({
      InvoiceKind kind = InvoiceKind.taxInvoice,
      InvoiceStatus status = InvoiceStatus.issued,
      String vatMode = 'vat',
      double total = 115,
      double amountPaid = 0,
      double writtenOffAmount = 0,
    }) => InvoiceModel(
      kind: kind,
      status: status,
      vatMode: vatMode,
      total: total,
      amountPaid: amountPaid,
      writtenOffAmount: writtenOffAmount,
    );

    test('round-trips with lines and timestamps', () async {
      final ref = OwnerPaths(firestore, 'o1').invoices.doc('i1');
      final invoice = InvoiceModel(
        number: 'INV-2026-000001',
        kind: InvoiceKind.simplifiedInvoice,
        status: InvoiceStatus.issued,
        issueDate: DateTime(2026, 4, 5),
        dueDate: DateTime(2026, 5, 5),
        customerName: 'Ali',
        issuerTechnicianId: 'tech-1',
        issuerTechnicianName: 'Tech One',
        writtenOffAmount: 10,
        writtenOffAt: DateTime(2026, 4, 6, 9),
        writeOffReason: 'Uncollectible balance',
        lines: const [
          InvoiceLine(description: 'Install', unitPrice: 100, quantity: 2),
          InvoiceLine(
            description: 'Export',
            vatRate: 0,
            vatCategory: 'Z',
            exemptionReason: 'export',
          ),
        ],
        subtotal: 200,
        taxableAmount: 200,
        vatAmount: 30,
        total: 230,
        zatcaStatus: ZatcaStatus.reported,
        createdAt: DateTime(2026, 4, 5, 10),
      );
      final data = invoice.toFirestore();
      expect(data.containsKey('id'), isFalse);
      expect(data['kind'], 'simplifiedInvoice');
      expect(data['zatcaStatus'], 'reported');
      final loaded = InvoiceModel.fromFirestore(await store(ref, data));
      expect(loaded, invoice.copyWith(id: 'i1'));
      expect(loaded.lines, hasLength(2));
      expect(loaded.dueDate, DateTime(2026, 5, 5));
      expect(loaded.issuerTechnicianId, 'tech-1');
      expect(loaded.issuerTechnicianName, 'Tech One');
      expect(loaded.writtenOffAmount, 10);
      expect(loaded.writtenOffAt, DateTime(2026, 4, 6, 9));
      expect(loaded.writeOffReason, 'Uncollectible balance');
    });

    test('empty legacy document loads as an empty draft tax invoice', () {
      final invoice = InvoiceModel.fromJson(const {});
      expect(invoice.kind, InvoiceKind.taxInvoice);
      expect(invoice.status, InvoiceStatus.draft);
      expect(invoice.zatcaStatus, ZatcaStatus.notApplicable);
      expect(invoice.vatMode, 'vat');
      expect(invoice.paymentMethod, 'cash');
      expect(invoice.language, 'ar');
      expect(invoice.lines, isEmpty);
      expect(invoice.isDeleted, isFalse);
      expect(invoice.isDraft, isTrue);
      expect(invoice.issuerTechnicianId, isEmpty);
      expect(invoice.issuerTechnicianName, isEmpty);
      expect(invoice.writtenOffAmount, 0);
      expect(invoice.writtenOffAt, isNull);
      expect(invoice.writeOffReason, isEmpty);
    });

    test('unknown enum values decode to safe defaults', () {
      final invoice = InvoiceModel.fromJson(const {
        'kind': 'bogus',
        'status': 'bogus',
        'zatcaStatus': 'bogus',
      });
      expect(invoice.kind, InvoiceKind.taxInvoice);
      expect(invoice.status, InvoiceStatus.draft);
      expect(invoice.zatcaStatus, ZatcaStatus.notApplicable);
    });

    test('status extensions', () {
      expect(sample().isIssued, isTrue);
      expect(sample(status: InvoiceStatus.draft).isDraft, isTrue);
      expect(sample(status: InvoiceStatus.cancelled).isCancelled, isTrue);
      expect(sample(status: InvoiceStatus.cancelled).isIssued, isFalse);
    });

    test('isVat excludes non-VAT invoices, cash receipts, and nonVat mode', () {
      expect(sample().isVat, isTrue);
      expect(sample(kind: InvoiceKind.simplifiedInvoice).isVat, isTrue);
      expect(sample(kind: InvoiceKind.creditNote).isVat, isTrue);
      expect(sample(kind: InvoiceKind.nonVatInvoice).isVat, isFalse);
      expect(sample(kind: InvoiceKind.cashReceipt).isVat, isFalse);
      expect(sample(vatMode: 'nonVat').isVat, isFalse);
    });

    test('isCreditOrDebitNote', () {
      expect(sample(kind: InvoiceKind.creditNote).isCreditOrDebitNote, isTrue);
      expect(sample(kind: InvoiceKind.debitNote).isCreditOrDebitNote, isTrue);
      expect(sample().isCreditOrDebitNote, isFalse);
    });

    test('balanceDue and isPaid', () {
      expect(sample(amountPaid: 15).balanceDue, 100);
      expect(sample(amountPaid: 15).isPaid, isFalse);
      expect(sample(amountPaid: 115).balanceDue, 0);
      expect(sample(amountPaid: 115).isPaid, isTrue);
      expect(sample(amountPaid: 120).isPaid, isTrue);
      expect(sample(amountPaid: 114.999).isPaid, isTrue);
      expect(sample(amountPaid: 114).isPaid, isFalse);
    });

    test(
      'payment state keeps bad debt separate from payment and lifecycle',
      () {
        expect(sample().paymentState, InvoicePaymentState.unpaid);
        expect(
          sample(amountPaid: 15).paymentState,
          InvoicePaymentState.partiallyPaid,
        );
        expect(sample(amountPaid: 115).paymentState, InvoicePaymentState.paid);
        final writtenOff = sample(amountPaid: 15, writtenOffAmount: 100);
        expect(writtenOff.paymentState, InvoicePaymentState.badDebt);
        expect(writtenOff.isPaid, isFalse);
        expect(writtenOff.balanceDue, 100);
        expect(writtenOff.receivableBalanceDue, 0);
      },
    );
  });

  group('ImportField', () {
    test('keeps stable mapping keys including geography and duct units', () {
      expect(ImportField.values.map((f) => f.key).toList(), const [
        'date',
        'invoiceNumber',
        'clientName',
        'clientContact',
        'customerCity',
        'customerArea',
        'address',
        'technicianName',
        'technicianPhone',
        'companyName',
        'splitUnits',
        'windowUnits',
        'freestandingUnits',
        'ductUnits',
        'cassetteUnits',
        'uninstallUnits',
        'totalUnits',
        'bracketCount',
        'deliveryAmount',
        'expenses',
        'status',
        'paymentStatus',
        'paidAt',
        'note',
      ]);
    });

    test('synonyms are lower-case, non-empty, and unique across fields', () {
      final seen = <String, ImportField>{};
      for (final field in ImportField.values) {
        expect(field.synonyms, isNotEmpty, reason: field.key);
        expect(field.labelKey, isNotEmpty);
        for (final word in field.synonyms) {
          expect(word, word.toLowerCase());
          expect(word, word.trim());
          expect(
            seen[word],
            isNull,
            reason: '"$word" is in both ${seen[word]?.key} and ${field.key}',
          );
          seen[word] = field;
        }
      }
    });

    test('covers English, Arabic, and Urdu header words', () {
      expect(ImportField.invoiceNumber.synonyms, contains('invoice no'));
      expect(ImportField.invoiceNumber.synonyms, contains('رقم الفاتورة'));
      expect(ImportField.invoiceNumber.synonyms, contains('انوائس نمبر'));
      expect(ImportField.clientName.synonyms, contains('اسم العميل'));
      expect(ImportField.date.synonyms, contains('تاريخ'));
      expect(ImportField.technicianName.synonyms, contains('فني'));
    });

    test('fromKey resolves stored keys and ignores stale ones', () {
      expect(ImportField.fromKey('splitUnits'), ImportField.splitUnits);
      expect(ImportField.fromKey('gone'), isNull);
      expect(ImportField.fromKey(null), isNull);
    });
  });

  group('ImportPreset', () {
    test('round-trips and toMap omits id', () async {
      final ref = OwnerPaths(firestore, 'o1').importPresets.doc('p1');
      final preset = ImportPreset(
        companyId: 'c1',
        companyName: 'Acme',
        name: 'Acme layout',
        sheetName: 'Sheet1',
        headerRow: 2,
        fingerprint: 'fp',
        mappings: const {'invoiceNumber': 'Inv #', 'clientName': 'Customer'},
        defaults: const {'status': 'completed'},
        hasTotalsRow: true,
        createdAt: DateTime(2026, 1, 1),
        lastUsedAt: DateTime(2026, 2, 1),
      );
      expect(preset.toMap().containsKey('id'), isFalse);
      final loaded = ImportPreset.fromFirestore(
        await store(ref, preset.toFirestore()),
      );
      expect(loaded, preset.copyWith(id: 'p1'));
      expect(loaded.headerFor(ImportField.invoiceNumber), 'Inv #');
      expect(loaded.headerFor(ImportField.note), isNull);
      expect(ImportPreset.fromMap(preset.toMap(), id: 'p1'), loaded);
    });

    test('tolerates missing and wrongly typed map values', () {
      final preset = ImportPreset.fromJson({
        'mappings': {'date': 5, 'note': null, 'clientName': 'Name'},
        'defaults': 'bad',
      });
      expect(preset.mappings, {'date': '5', 'clientName': 'Name'});
      expect(preset.defaults, isEmpty);
      expect(preset.dateFormat, 'auto');
      expect(preset.hasTotalsRow, isFalse);
      expect(preset.headerRow, 0);
    });
  });

  group('ImportBatch', () {
    test('round-trips and exposes rollback eligibility', () async {
      final ref = OwnerPaths(firestore, 'o1').importBatches.doc('b1');
      final batch = ImportBatch(
        companyId: 'c1',
        fileName: 'march.xlsx',
        rowCount: 10,
        importedCount: 8,
        skippedCount: 2,
        jobIds: const ['j1', 'j2'],
        createdAt: DateTime(2026, 3, 1),
      );
      final loaded = ImportBatch.fromFirestore(
        await store(ref, batch.toFirestore()),
      );
      expect(loaded, batch.copyWith(id: 'b1'));
      expect(loaded.canRollback, isTrue);
      final rolled = loaded.copyWith(
        rolledBack: true,
        rolledBackAt: DateTime(2026, 3, 2),
      );
      expect(rolled.canRollback, isFalse);
      expect(ImportBatch.fromJson(const {}).canRollback, isFalse);
    });
  });

  group('Invoice and import exceptions', () {
    test('every factory has three non-empty localized messages', () {
      final all = <AppException>[
        InvoiceException.saveFailed(),
        InvoiceException.loadFailed(),
        InvoiceException.notFound(),
        InvoiceException.invalidVatNumber(),
        InvoiceException.emptyLines(),
        InvoiceException.alreadyIssued(),
        InvoiceException.numberAllocationFailed(),
        InvoiceException.exportFailed(),
        ImportException.unreadableFile(),
        ImportException.noHeaderRow(),
        ImportException.mappingIncomplete(),
        ImportException.commitFailed(),
        ImportException.rollbackFailed(),
      ];
      expect(all.map((e) => e.code).toSet(), hasLength(all.length));
      for (final e in all) {
        expect(e.message('en'), isNotEmpty);
        expect(e.message('ur'), isNot(e.message('en')));
        expect(e.message('ar'), isNot(e.message('en')));
      }
    });

    test('limits are exposed as constants', () {
      expect(AppConstants.maxInvoiceLines, 200);
      expect(AppConstants.maxImportBatchJobIds, 2000);
      expect(AppConstants.maxImportCommitChunk, 200);
    });
  });
}
