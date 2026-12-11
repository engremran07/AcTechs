import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/invoices/data/invoice_repository.dart';
import 'package:ac_techs/features/invoices/domain/zatca_hash_chain.dart';

/// The fake runs transactions without isolation. Real Firestore retries a
/// conflicting transaction, so concurrent transactions behave as if run one
/// after another; this subclass reproduces that outcome.
class _SerialFirestore extends FakeFirebaseFirestore {
  Future<void> _tail = Future<void>.value();

  @override
  Future<T> runTransaction<T>(
    TransactionHandler<T> transactionHandler, {
    Duration timeout = const Duration(seconds: 30),
    int maxAttempts = 5,
  }) {
    final result = _tail.then(
      (_) => super.runTransaction(
        transactionHandler,
        timeout: timeout,
        maxAttempts: maxAttempts,
      ),
    );
    _tail = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}

void main() {
  late FakeFirebaseFirestore firestore;
  late OwnerPaths paths;
  late InvoiceRepository repo;

  final when = DateTime(2026, 12, 8, 10, 30, 15);
  const sellerVat = '310123456789013';
  const buyerVat = '399999999900003';

  const line = InvoiceLine(
    description: 'AC install',
    descriptionAr: 'تركيب مكيف',
    quantity: 2,
    unitPrice: 100,
  );

  InvoiceModel draft({
    InvoiceKind kind = InvoiceKind.simplifiedInvoice,
    String vatMode = 'vat',
    String customerName = 'Walk-in',
    String customerVat = '',
    List<InvoiceLine> lines = const [line],
    String linkedJobId = '',
  }) => InvoiceModel(
    kind: kind,
    vatMode: vatMode,
    customerName: customerName,
    customerVat: customerVat,
    lines: lines,
    linkedJobId: linkedJobId,
    issuerTechnicianId: 'tech-1',
    issuerTechnicianName: 'Technician One',
  );

  Future<void> seedProfile({bool vatRegistered = true}) async {
    await paths.invoiceProfileDoc.set(
      InvoiceProfile(
        sellerNameEn: 'AC Techs',
        sellerNameAr: 'إيه سي تيكس',
        vatNumber: sellerVat,
        vatRegistered: vatRegistered,
      ).toFirestore(),
    );
  }

  Future<InvoiceModel> draftAndIssue(InvoiceModel d, {DateTime? now}) async {
    final saved = await repo.saveDraft(d);
    return repo.issue(saved.id, now: now ?? when);
  }

  Future<InvoiceSequence> sequence() async =>
      InvoiceSequence.fromFirestore(await paths.invoiceSequenceDoc.get());

  setUp(() async {
    firestore = _SerialFirestore();
    paths = OwnerPaths(firestore, 'owner-1');
    repo = InvoiceRepository(paths);
    await seedProfile();
  });

  group('saveDraft', () {
    test('creates a draft with computed totals and no number', () async {
      final saved = await repo.saveDraft(draft());
      expect(saved.id, isNotEmpty);
      expect(saved.number, isEmpty);
      expect(saved.status, InvoiceStatus.draft);
      expect(saved.subtotal, 200);
      expect(saved.vatAmount, 30);
      expect(saved.total, 230);
      expect((await repo.getById(saved.id))!.total, 230);
    });

    test('stores an issueDate so the rules accept the draft', () async {
      final saved = await repo.saveDraft(draft());
      final data = (await paths.invoices.doc(saved.id).get()).data()!;
      expect(data['issueDate'], isA<Timestamp>());
      expect(data['createdAt'], isA<Timestamp>());
      expect(saved.issueDate, isNotNull);
    });

    test('updates an existing draft and recomputes totals', () async {
      final saved = await repo.saveDraft(draft());
      final updated = await repo.saveDraft(
        saved.copyWith(lines: [line.copyWith(quantity: 4)]),
      );
      expect(updated.id, saved.id);
      expect(updated.total, 460);
      expect((await paths.invoices.get()).docs, hasLength(1));
    });

    test('an issued document cannot be changed by saveDraft', () async {
      final issued = await draftAndIssue(draft());
      await expectLater(
        repo.saveDraft(issued.copyWith(lines: [line.copyWith(quantity: 9)])),
        throwsA(
          isA<InvoiceException>().having(
            (e) => e.code,
            'code',
            InvoiceException.alreadyIssued().code,
          ),
        ),
      );
      final stored = (await repo.getById(issued.id))!;
      expect(stored.total, issued.total);
      expect(stored.number, issued.number);
    });
  });

  group('issue', () {
    test('assigns sequential gap-free numbers per kind', () async {
      final a = await draftAndIssue(draft());
      final b = await draftAndIssue(draft());
      final r = await draftAndIssue(draft(kind: InvoiceKind.cashReceipt));
      final n1 = int.parse(a.number.split('-').last);
      final n2 = int.parse(b.number.split('-').last);
      expect(n2, n1 + 1);
      expect(a.number, startsWith('INV-2026-'));
      expect(r.number, startsWith('RCT-2026-'));
      final seq = await sequence();
      expect(seq.invoiceNext, n2 + 1);
      expect(seq.receiptNext, 2);
    });

    test('VAT invoices get uuid, icv, hash chain and QR', () async {
      final a = await draftAndIssue(draft());
      final b = await draftAndIssue(draft());
      expect(a.status, InvoiceStatus.issued);
      expect(a.uuid, matches(RegExp(r'^[0-9a-f-]{36}$')));
      expect(a.icv, 1);
      expect(a.previousHash, ZatcaHashChain.firstInvoiceSeed);
      expect(a.invoiceHash, isNotEmpty);
      expect(a.qrBase64, isNotEmpty);
      expect(a.zatcaStatus, ZatcaStatus.ready);
      expect(b.icv, 2);
      expect(b.previousHash, a.invoiceHash);
      expect(b.uuid, isNot(a.uuid));
      final seq = await sequence();
      expect(seq.icv, 2);
      expect(seq.lastHash, b.invoiceHash);
    });

    test('non-VAT invoices skip uuid, icv and the chain', () async {
      final a = await draftAndIssue(draft());
      final n = await draftAndIssue(
        draft(kind: InvoiceKind.nonVatInvoice, vatMode: 'nonVat'),
      );
      expect(n.number, isNotEmpty);
      expect(n.uuid, isEmpty);
      expect(n.icv, 0);
      expect(n.invoiceHash, isEmpty);
      expect(n.vatAmount, 0);
      expect(n.total, 200);
      expect(n.zatcaStatus, ZatcaStatus.notApplicable);
      final seq = await sequence();
      expect(seq.icv, 1);
      expect(seq.lastHash, a.invoiceHash);
    });

    test('numbers are {prefix}-{year}-{6 digits} without gaps', () async {
      final a = await draftAndIssue(draft());
      final n = await draftAndIssue(
        draft(kind: InvoiceKind.nonVatInvoice, vatMode: 'nonVat'),
      );
      final b = await draftAndIssue(draft());
      expect(a.number, 'INV-2026-000001');
      expect(n.number, 'INV-2026-000002');
      expect(b.number, 'INV-2026-000003');
      expect((await sequence()).invoiceNext, 4);
    });

    test('a VAT kind issued in non-VAT mode leaves the ICV chain', () async {
      final a = await draftAndIssue(draft());
      final n = await draftAndIssue(draft(vatMode: 'nonVat'));
      expect(n.icv, 0);
      expect(n.uuid, isEmpty);
      expect(n.invoiceHash, isEmpty);
      expect(n.vatAmount, 0);
      expect(n.zatcaStatus, ZatcaStatus.notApplicable);
      expect((await sequence()).icv, 1);
      final b = await draftAndIssue(draft());
      expect(b.icv, 2);
      expect(b.previousHash, a.invoiceHash);
    });

    test('two concurrent issues get distinct numbers and a chain', () async {
      final d1 = await repo.saveDraft(draft());
      final d2 = await repo.saveDraft(draft());
      final results = await Future.wait([
        repo.issue(d1.id, now: when),
        repo.issue(d2.id, now: when),
      ]);
      expect(results[0].number, isNot(results[1].number));
      final ordered = [...results]..sort((a, b) => a.icv.compareTo(b.icv));
      expect(ordered.map((i) => i.icv), [1, 2]);
      expect(ordered[0].previousHash, ZatcaHashChain.firstInvoiceSeed);
      expect(ordered[1].previousHash, ordered[0].invoiceHash);
      expect((await sequence()).lastHash, ordered[1].invoiceHash);
    });

    test('validation failures leave the sequence untouched', () async {
      final empty = await repo.saveDraft(draft(lines: const []));
      await expectLater(repo.issue(empty.id), throwsA(isA<InvoiceException>()));

      final noCustomer = await repo.saveDraft(
        draft(kind: InvoiceKind.taxInvoice, customerName: ''),
      );
      await expectLater(
        repo.issue(noCustomer.id),
        throwsA(isA<InvoiceException>()),
      );

      final badBuyerVat = await repo.saveDraft(
        draft(kind: InvoiceKind.taxInvoice, customerVat: '123'),
      );
      await expectLater(
        repo.issue(badBuyerVat.id),
        throwsA(isA<InvoiceException>()),
      );

      expect((await paths.invoiceSequenceDoc.get()).exists, isFalse);
      for (final id in [empty.id, noCustomer.id, badBuyerVat.id]) {
        final stored = (await repo.getById(id))!;
        expect(stored.status, InvoiceStatus.draft);
        expect(stored.number, isEmpty);
      }
    });

    test(
      'VAT kinds need a VAT-registered seller with a valid number',
      () async {
        await seedProfile(vatRegistered: false);
        final saved = await repo.saveDraft(draft());
        await expectLater(
          repo.issue(saved.id),
          throwsA(
            isA<InvoiceException>().having(
              (e) => e.code,
              'code',
              InvoiceException.invalidVatNumber().code,
            ),
          ),
        );
        expect((await paths.invoiceSequenceDoc.get()).exists, isFalse);
      },
    );

    test('tax invoice with customer VAT issues', () async {
      final issued = await draftAndIssue(
        draft(
          kind: InvoiceKind.taxInvoice,
          customerName: 'Buyer LLC',
          customerVat: buyerVat,
        ),
      );
      expect(issued.number, startsWith('INV-'));
      expect(issued.icv, 1);
    });

    test('issuing twice is rejected and does not consume a number', () async {
      final issued = await draftAndIssue(draft());
      await expectLater(
        repo.issue(issued.id),
        throwsA(isA<InvoiceException>()),
      );
      expect((await sequence()).invoiceNext, 2);
    });

    test(
      'linked job must exist and supplies the company invoice number',
      () async {
        final missing = await repo.saveDraft(draft(linkedJobId: 'ghost'));
        await expectLater(
          repo.issue(missing.id),
          throwsA(isA<InvoiceException>()),
        );
        expect((await paths.invoiceSequenceDoc.get()).exists, isFalse);

        await paths.jobs.doc('job-1').set({'invoiceNumber': 'CO-778'});
        final linked = await draftAndIssue(draft(linkedJobId: 'job-1'));
        expect(linked.linkedCompanyInvoiceNumber, 'CO-778');
      },
    );
  });

  group('after issue', () {
    test('credit note links to the original and joins the chain', () async {
      final original = await draftAndIssue(draft());
      final note = await repo.issueCreditNote(
        originalInvoiceId: original.id,
        lines: [line.copyWith(quantity: 1)],
        reason: 'Returned unit',
        now: when,
      );
      expect(note.kind, InvoiceKind.creditNote);
      expect(note.referenceInvoiceId, original.id);
      expect(note.referenceReason, 'Returned unit');
      expect(note.number, startsWith('CN-2026-'));
      expect(note.total, 115);
      expect(note.icv, 2);
      expect(note.previousHash, original.invoiceHash);
      expect((await sequence()).creditNext, 2);
    });

    test('debit note uses its own counter', () async {
      final original = await draftAndIssue(draft());
      final note = await repo.issueDebitNote(
        originalInvoiceId: original.id,
        lines: [line],
        now: when,
      );
      expect(note.number, startsWith('DN-2026-'));
      expect(note.kind, InvoiceKind.debitNote);
    });

    test('a note against a draft is rejected without leftovers', () async {
      final saved = await repo.saveDraft(draft());
      await expectLater(
        repo.issueCreditNote(originalInvoiceId: saved.id, lines: [line]),
        throwsA(isA<InvoiceException>()),
      );
      expect((await paths.invoices.get()).docs, hasLength(1));
    });

    test('recordPayment touches only payment fields', () async {
      final issued = await draftAndIssue(draft());
      expect(issued.amountPaid, issued.total);
      await repo.setPaymentAmount(issued.id, 0);
      final before = (await paths.invoices.doc(issued.id).get()).data()!;
      await repo.recordPayment(issued.id, 100, 'bank');
      final after = (await paths.invoices.doc(issued.id).get()).data()!;
      final changed = {
        for (final key in {...before.keys, ...after.keys})
          if ('${before[key]}' != '${after[key]}') key,
      };
      // Rules freeze issued invoices except status/amountPaid/zatcaStatus/
      // note/updatedAt/archive flags, so the method is not rewritten.
      expect(changed, {'amountPaid', 'updatedAt'});
      expect(after['amountPaid'], 100);
      expect(after['paymentMethod'], before['paymentMethod']);

      await repo.recordPayment(issued.id, 130, 'cash');
      expect((await repo.getById(issued.id))!.isPaid, isTrue);
      await expectLater(
        repo.recordPayment(issued.id, 1, 'cash'),
        throwsA(isA<InvoiceException>()),
      );
      await expectLater(
        repo.recordPayment(issued.id, 0, 'cash'),
        throwsA(isA<InvoiceException>()),
      );
    });

    test(
      'setPaymentAmount replaces state and clears a previous write-off',
      () async {
        final issued = await draftAndIssue(draft());
        final partial = await repo.setPaymentAmount(issued.id, 100);
        expect(partial.amountPaid, 100);
        expect(partial.paymentState, InvoicePaymentState.partiallyPaid);
        final unpaid = await repo.setPaymentAmount(issued.id, 0);
        expect(unpaid.paymentState, InvoicePaymentState.unpaid);
        final paid = await repo.setPaymentAmount(issued.id, issued.total);
        expect(paid.paymentState, InvoicePaymentState.paid);
        expect(paid.isPaid, isTrue);
      },
    );

    test(
      'bad-debt write-off records actual receipt and leaves legal total',
      () async {
        final issued = await draftAndIssue(draft());
        final writtenOff = await repo.writeOffBadDebt(
          issued.id,
          amountPaid: 100,
          reason: 'Customer balance is uncollectible',
          now: when,
        );
        expect(writtenOff.total, issued.total);
        expect(writtenOff.amountPaid, 100);
        expect(writtenOff.writtenOffAmount, 130);
        expect(writtenOff.writtenOffAt, when);
        expect(writtenOff.writeOffReason, 'Customer balance is uncollectible');
        expect(writtenOff.balanceDue, 130);
        expect(writtenOff.receivableBalanceDue, 0);
        expect(writtenOff.paymentState, InvoicePaymentState.badDebt);
        await expectLater(
          repo.recordPayment(issued.id, 1, 'cash'),
          throwsA(isA<InvoiceException>()),
        );
      },
    );

    test('recordPayment rejects drafts', () async {
      final saved = await repo.saveDraft(draft());
      await expectLater(
        repo.recordPayment(saved.id, 10, 'cash'),
        throwsA(isA<InvoiceException>()),
      );
    });

    test('issued documents change only rule-allowed fields', () async {
      const allowed = {
        'status',
        'amountPaid',
        'zatcaStatus',
        'note',
        'updatedAt',
        'isDeleted',
        'deletedAt',
      };
      final issued = await draftAndIssue(draft());
      await repo.setPaymentAmount(issued.id, 0);
      final before = (await paths.invoices.doc(issued.id).get()).data()!;
      await repo.recordPayment(issued.id, 50, 'card');
      await repo.cancelIssued(issued.id);
      final after = (await paths.invoices.doc(issued.id).get()).data()!;
      final changed = {
        for (final key in {...before.keys, ...after.keys})
          if ('${before[key]}' != '${after[key]}') key,
      };
      expect(changed.difference(allowed), isEmpty);
      expect(after['status'], InvoiceStatus.cancelled.name);
    });

    test('a note that fails to issue is archived, not deleted', () async {
      final original = await draftAndIssue(draft());
      await seedProfile(vatRegistered: false);
      await expectLater(
        repo.issueCreditNote(originalInvoiceId: original.id, lines: [line]),
        throwsA(isA<InvoiceException>()),
      );
      final docs = (await paths.invoices.get()).docs;
      expect(docs, hasLength(2));
      final note = docs
          .map(InvoiceModel.fromFirestore)
          .firstWhere((i) => i.id != original.id);
      expect(note.isDeleted, isTrue);
      expect(note.isDraft, isTrue);
      expect(note.number, isEmpty);
      expect((await sequence()).creditNext, 1);
    });

    test('cancel keeps financials and chain values', () async {
      final issued = await draftAndIssue(draft());
      await repo.cancelIssued(issued.id);
      final stored = (await repo.getById(issued.id))!;
      expect(stored.status, InvoiceStatus.cancelled);
      expect(stored.total, issued.total);
      expect(stored.vatAmount, issued.vatAmount);
      expect(stored.number, issued.number);
      expect(stored.invoiceHash, issued.invoiceHash);
      expect(stored.icv, issued.icv);
      expect((await sequence()).invoiceNext, 2);
    });

    test('cancel rejects drafts', () async {
      final saved = await repo.saveDraft(draft());
      await expectLater(
        repo.cancelIssued(saved.id),
        throwsA(isA<InvoiceException>()),
      );
    });

    test('archive works on drafts only', () async {
      final saved = await repo.saveDraft(draft());
      final issued = await draftAndIssue(draft());
      await repo.archive(saved.id);
      await expectLater(
        repo.archive(issued.id),
        throwsA(isA<InvoiceException>()),
      );
      final recent = await repo.watchRecent().first;
      expect(recent.map((i) => i.id), [issued.id]);
    });
  });

  group('queries', () {
    test('fetchMonth returns only that month, newest first', () async {
      final dec = await draftAndIssue(draft(), now: DateTime(2026, 12, 8));
      final later = await draftAndIssue(draft(), now: DateTime(2026, 12, 20));
      await draftAndIssue(draft(), now: DateTime(2027, 1, 2));
      final month = await repo.fetchMonth(DateTime(2026, 12, 15));
      expect(month.map((i) => i.id), [later.id, dec.id]);
    });

    test('getById returns null for a missing invoice', () async {
      expect(await repo.getById('ghost'), isNull);
    });
  });

  group('exportXml', () {
    test('rebuilds XML for VAT kinds and returns null otherwise', () async {
      final vat = await draftAndIssue(draft());
      final nonVat = await draftAndIssue(
        draft(kind: InvoiceKind.nonVatInvoice, vatMode: 'nonVat'),
      );
      final xml = await repo.exportXml(vat.id);
      expect(xml, isNotNull);
      expect(xml, contains(vat.uuid));
      expect(ZatcaHashChain.hashInvoice(xml!), vat.invoiceHash);
      expect(await repo.exportXml(nonVat.id), isNull);
    });

    test('drafts cannot be exported', () async {
      final saved = await repo.saveDraft(draft());
      await expectLater(
        repo.exportXml(saved.id),
        throwsA(isA<InvoiceException>()),
      );
    });
  });

  test('generateUuidV4 yields version-4 variant-1 ids', () {
    final id = generateUuidV4();
    expect(id[14], '4');
    expect('89ab'.contains(id[19]), isTrue);
    expect(id, isNot(generateUuidV4()));
  });
}
