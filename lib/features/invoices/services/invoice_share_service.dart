import 'dart:convert';
import 'dart:typed_data';

import 'package:printing/printing.dart';
import 'package:share_plus/share_plus.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/features/invoices/services/invoice_labels.dart';
import 'package:ac_techs/features/invoices/services/invoice_layout_model.dart';

/// Platform seam for [InvoiceShareService] (tests inject a fake).
abstract class InvoiceShareSink {
  Future<void> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subject,
    String? text,
  });

  Future<void> printPdf({required Uint8List bytes, required String jobName});
}

/// Default sink: system share sheet via `share_plus`, printing via `printing`.
class PlatformInvoiceShareSink implements InvoiceShareSink {
  const PlatformInvoiceShareSink();

  @override
  Future<void> shareFile({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    String? subject,
    String? text,
  }) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, mimeType: mimeType, name: fileName)],
        fileNameOverrides: [fileName],
        subject: subject,
        text: text,
      ),
    );
  }

  @override
  Future<void> printPdf({
    required Uint8List bytes,
    required String jobName,
  }) async {
    await Printing.layoutPdf(onLayout: (_) => bytes, name: jobName);
  }
}

/// Shares, prints and names invoice exports.
class InvoiceShareService {
  const InvoiceShareService({
    InvoiceShareSink sink = const PlatformInvoiceShareSink(),
  }) : _sink = sink;

  final InvoiceShareSink _sink;

  static const String noVat = 'NOVAT';

  /// `{vatNumber or NOVAT}_{yyyyMMddTHHmmss}_{invoiceNumber}` without an
  /// extension. Non-VAT documents carry no VAT number, so they use `NOVAT`.
  static String baseFileName(InvoiceModel invoice, InvoiceProfile seller) {
    final vat = invoice.isVat ? seller.vatNumber.trim() : '';
    final stamp = _stamp(
      invoice.issueDate ?? invoice.createdAt ?? DateTime.now(),
    );
    final number = _safe(invoice.number);
    return '${vat.isEmpty ? noVat : _safe(vat)}_${stamp}_'
        '${number.isEmpty ? 'DRAFT' : number}';
  }

  static String pdfFileName(InvoiceModel invoice, InvoiceProfile seller) =>
      '${baseFileName(invoice, seller)}.pdf';

  static String pngFileName(
    InvoiceModel invoice,
    InvoiceProfile seller, {
    int? page,
  }) => page == null
      ? '${baseFileName(invoice, seller)}.png'
      : '${baseFileName(invoice, seller)}_p${page + 1}.png';

  static String xmlFileName(InvoiceModel invoice, InvoiceProfile seller) =>
      '${baseFileName(invoice, seller)}.xml';

  static String _stamp(DateTime value) {
    String two(int n) => n.toString().padLeft(2, '0');
    return '${value.year.toString().padLeft(4, '0')}${two(value.month)}'
        '${two(value.day)}T${two(value.hour)}${two(value.minute)}'
        '${two(value.second)}';
  }

  static String _safe(String value) => NumeralNormalizer.normalizeForDisplay(
    value.trim(),
  ).replaceAll(RegExp(r'[^A-Za-z0-9._-]+'), '_');

  /// Short bilingual summary for a WhatsApp or text share.
  static String whatsAppShareText(
    InvoiceModel invoice,
    InvoiceProfile seller, {
    InvoiceLanguage? language,
  }) {
    final lang = language ?? InvoiceLanguage.fromCode(invoice.language);
    final title = InvoiceLabels.titleKey(invoice.kind);
    final sellerName = seller.sellerNameEn.trim().isNotEmpty
        ? seller.sellerNameEn.trim()
        : seller.sellerNameAr.trim();
    final issue = invoice.issueDate;
    final date = issue == null
        ? ''
        : '${issue.day.toString().padLeft(2, '0')}/'
              '${issue.month.toString().padLeft(2, '0')}/${issue.year}';
    final balance = invoice.balanceDue;
    final lines = <String>[
      '${InvoiceLabels.english(title)} / ${InvoiceLabels.inLanguage(title, lang)}',
      if (sellerName.isNotEmpty) sellerName,
      if (invoice.number.isNotEmpty) '#${invoice.number}',
      if (date.isNotEmpty) date,
      'SAR ${InvoiceLayoutModel.money(invoice.total)}',
      if (balance >= 0.005)
        '${InvoiceLabels.english(InvoiceLabel.balanceDue)}: '
            'SAR ${InvoiceLayoutModel.money(balance)}',
      if (invoice.isVat && seller.vatNumber.trim().isNotEmpty)
        '${InvoiceLabels.english(InvoiceLabel.vatNumber)}: '
            '${seller.vatNumber.trim()}',
    ];
    return NumeralNormalizer.normalizeForDisplay(lines.join('\n'));
  }

  Future<void> sharePdf(
    Uint8List bytes,
    InvoiceModel invoice,
    InvoiceProfile seller,
  ) => _share(
    bytes: bytes,
    fileName: pdfFileName(invoice, seller),
    mimeType: 'application/pdf',
    invoice: invoice,
    seller: seller,
  );

  /// Shares one PNG file per page.
  Future<void> sharePng(
    List<Uint8List> pages,
    InvoiceModel invoice,
    InvoiceProfile seller,
  ) async {
    for (var i = 0; i < pages.length; i++) {
      await _share(
        bytes: pages[i],
        fileName: pngFileName(
          invoice,
          seller,
          page: pages.length > 1 ? i : null,
        ),
        mimeType: 'image/png',
        invoice: invoice,
        seller: seller,
      );
    }
  }

  Future<void> shareXml(
    String xml,
    InvoiceModel invoice,
    InvoiceProfile seller,
  ) => _share(
    bytes: Uint8List.fromList(utf8.encode(xml)),
    fileName: xmlFileName(invoice, seller),
    mimeType: 'application/xml',
    invoice: invoice,
    seller: seller,
  );

  Future<void> printInvoice(
    Uint8List pdfBytes,
    InvoiceModel invoice,
    InvoiceProfile seller,
  ) async {
    try {
      await _sink.printPdf(
        bytes: pdfBytes,
        jobName: baseFileName(invoice, seller),
      );
    } on Object {
      throw InvoiceException.exportFailed();
    }
  }

  Future<void> _share({
    required Uint8List bytes,
    required String fileName,
    required String mimeType,
    required InvoiceModel invoice,
    required InvoiceProfile seller,
  }) async {
    try {
      await _sink.shareFile(
        bytes: bytes,
        fileName: fileName,
        mimeType: mimeType,
        subject: InvoiceLabels.english(InvoiceLabels.titleKey(invoice.kind)),
        text: whatsAppShareText(invoice, seller),
      );
    } on Object {
      throw InvoiceException.exportFailed();
    }
  }
}
