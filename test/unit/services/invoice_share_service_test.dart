import 'dart:convert';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/invoices/services/invoice_share_service.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/export_share_fake.dart';

typedef SharedInvoiceFile = ({
  Uint8List bytes,
  String name,
  String mime,
  String? subject,
  String? text,
});

class RecordingInvoiceSink implements InvoiceShareSink {
  final files = <SharedInvoiceFile>[];
  final printJobs = <({Uint8List bytes, String name})>[];
  Object? failure;

  @override
  Future<void> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subject,
    String? text,
  }) async {
    if (failure case final Object error) throw error;
    files.add((
      bytes: bytes,
      name: fileName,
      mime: mimeType,
      subject: subject,
      text: text,
    ));
  }

  @override
  Future<void> printPdf({
    required Uint8List bytes,
    required String jobName,
  }) async {
    if (failure case final Object error) throw error;
    printJobs.add((bytes: bytes, name: jobName));
  }
}

void main() {
  final invoice = InvoiceModel(
    number: 'INV/۱۲',
    issueDate: DateTime(2026, 12, 8, 9, 4, 5),
    total: 115.25,
    amountPaid: 15,
  );
  const seller = InvoiceProfile(
    sellerNameEn: '  AC ٢  ',
    vatNumber: '٣١٠٠٠٠٠٠٠٠٠٠٠٠٣',
  );
  late RecordingInvoiceSink sink;
  late InvoiceShareService service;
  final platformShare = ExportShareFake();

  setUpAll(platformShare.install);

  setUp(() {
    sink = RecordingInvoiceSink();
    service = InvoiceShareService(sink: sink);
    platformShare.reset();
  });

  test(
    'VAT export names westernize and sanitize invoice and seller numbers',
    () {
      expect(
        InvoiceShareService.pdfFileName(invoice, seller),
        '310000000000003_20261208T090405_INV_12.pdf',
      );
      expect(
        InvoiceShareService.xmlFileName(invoice, seller),
        '310000000000003_20261208T090405_INV_12.xml',
      );
    },
  );

  test(
    'non-VAT drafts use creation date and never leak seller VAT into names',
    () {
      final draft = InvoiceModel(
        kind: InvoiceKind.cashReceipt,
        createdAt: DateTime(2026, 1, 2, 3, 4, 5),
      );
      expect(
        InvoiceShareService.baseFileName(draft, seller),
        'NOVAT_20260102T030405_DRAFT',
      );
      expect(
        InvoiceShareService.baseFileName(
          invoice,
          const InvoiceProfile(vatNumber: '   '),
        ),
        startsWith('NOVAT_20261208T090405_'),
      );
    },
  );

  test(
    'share summary includes outstanding balance and westernizes all text',
    () {
      final text = InvoiceShareService.whatsAppShareText(invoice, seller);
      expect(text, contains('AC 2'));
      expect(text, contains('#INV/12'));
      expect(text, contains('08/12/2026'));
      expect(text, contains('SAR 115.25'));
      expect(text, contains('Balance due: SAR 100.25'));
      expect(text, contains('310000000000003'));
      expect(text, isNot(matches(RegExp('[٠-٩۰-۹０-９]'))));
    },
  );

  test('paid non-VAT summary omits balance, VAT and missing issue date', () {
    final text = InvoiceShareService.whatsAppShareText(
      const InvoiceModel(
        kind: InvoiceKind.nonVatInvoice,
        total: 100,
        amountPaid: 99.996,
        language: 'ur',
      ),
      const InvoiceProfile(
        sellerNameAr: 'شركة ٣',
        vatNumber: '310000000000003',
      ),
    );
    expect(text, contains('شركة 3'));
    expect(text, contains('SAR 100.00'));
    expect(text, isNot(contains('Balance due')));
    expect(text, isNot(contains('310000000000003')));
    expect(text, isNot(contains('#')));
    expect(text, isNot(contains('/2026')));
  });

  test(
    'PDF and UTF-8 XML retain bytes and attach a financial summary',
    () async {
      final pdf = Uint8List.fromList([37, 80, 68, 70, 45, 49]);
      const xml =
          '<invoice><name>شركة ٢</name><amount>115.25</amount></invoice>';
      await service.sharePdf(pdf, invoice, seller);
      await service.shareXml(xml, invoice, seller);

      expect(sink.files, hasLength(2));
      expect(sink.files.first.bytes, pdf);
      expect(sink.files.first.mime, 'application/pdf');
      expect(sink.files.first.name, endsWith('_INV_12.pdf'));
      expect(sink.files.first.subject, isNotEmpty);
      expect(sink.files.first.text, contains('100.25'));
      expect(utf8.decode(sink.files.last.bytes), xml);
      expect(sink.files.last.mime, 'application/xml');
      expect(sink.files.last.name, endsWith('_INV_12.xml'));
    },
  );

  test('multiple PNG pages are shared in order with one-based names', () async {
    final pages = [
      Uint8List.fromList([1, 2]),
      Uint8List.fromList([3, 4]),
    ];
    await service.sharePng(pages, invoice, seller);
    expect(sink.files.map((file) => file.name), [
      '310000000000003_20261208T090405_INV_12_p1.png',
      '310000000000003_20261208T090405_INV_12_p2.png',
    ]);
    expect(sink.files.map((file) => file.bytes), pages);
    expect(sink.files.every((file) => file.mime == 'image/png'), isTrue);
  });

  test(
    'single PNG has no page suffix and empty page list does not share',
    () async {
      await service.sharePng([], invoice, seller);
      expect(sink.files, isEmpty);
      await service.sharePng(
        [
          Uint8List.fromList([9]),
        ],
        invoice,
        seller,
      );
      expect(sink.files.single.name, endsWith('_INV_12.png'));
      expect(sink.files.single.name, isNot(contains('_p1')));
    },
  );

  test('printing sends the original PDF and extensionless job name', () async {
    final bytes = Uint8List.fromList([1, 2, 3]);
    await service.printInvoice(bytes, invoice, seller);
    expect(sink.files, isEmpty);
    expect(sink.printJobs.single.bytes, bytes);
    expect(
      sink.printJobs.single.name,
      '310000000000003_20261208T090405_INV_12',
    );
  });

  test(
    'native share adapter forwards bytes, explicit filename and metadata',
    () async {
      final bytes = Uint8List.fromList([37, 80, 68, 70]);
      await const PlatformInvoiceShareSink().shareFile(
        bytes: bytes,
        fileName: 'invoice-12.pdf',
        mimeType: 'application/pdf',
        subject: 'Customer invoice',
        text: 'Balance due: SAR 100.25',
      );
      final params = platformShare.calls.single;
      expect(await params.files!.single.readAsBytes(), bytes);
      expect(params.files!.single.mimeType, 'application/pdf');
      expect(params.fileNameOverrides, ['invoice-12.pdf']);
      expect(params.subject, 'Customer invoice');
      expect(params.text, 'Balance due: SAR 100.25');
    },
  );

  for (final operation in ['pdf', 'png', 'xml', 'print']) {
    test(
      '$operation platform failures become a safe InvoiceException',
      () async {
        sink.failure = PlatformException(
          code: 'private-platform-detail',
          message: 'sensitive device path',
        );
        final bytes = Uint8List.fromList([1]);
        final future = switch (operation) {
          'pdf' => service.sharePdf(bytes, invoice, seller),
          'png' => service.sharePng([bytes, bytes], invoice, seller),
          'xml' => service.shareXml('<invoice/>', invoice, seller),
          _ => service.printInvoice(bytes, invoice, seller),
        };
        await expectLater(
          future,
          throwsA(
            isA<InvoiceException>().having(
              (error) => error.code,
              'code',
              'invoice_export_failed',
            ),
          ),
        );
        expect(sink.files, isEmpty);
        expect(sink.printJobs, isEmpty);
      },
    );
  }
}
