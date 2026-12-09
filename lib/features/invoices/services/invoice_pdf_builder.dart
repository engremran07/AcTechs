import 'package:arabic_reshaper/arabic_reshaper.dart' as reshaper;
import 'package:bidi/bidi.dart' as bidi;
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/base64_image_codec.dart';
import 'package:ac_techs/features/invoices/services/invoice_labels.dart';
import 'package:ac_techs/features/invoices/services/invoice_layout_model.dart';

const _ink = PdfColor.fromInt(0xFF111827);
const _muted = PdfColor.fromInt(0xFF5B6472);
const _accent = PdfColor.fromInt(0xFF0B6E8A);
const _accentSoft = PdfColor.fromInt(0xFFE6F4F8);
const _rule = PdfColor.fromInt(0xFFC9D0D8);
const _zebra = PdfColor.fromInt(0xFFF6F8FA);

const double _pageMargin = 28;

/// Documents with more lines than this render in a background isolate.
const int kInvoicePdfIsolateLineThreshold = 40;

/// Loads the bundled Arabic-script font once; concurrent first callers share a
/// single in-flight load.
class InvoicePdfFont {
  InvoicePdfFont._();

  static const String asset = 'assets/fonts/NotoNaskhArabic.ttf';
  static Future<Uint8List>? _bytes;

  static Future<Uint8List> load() => _bytes ??= _read();

  static Future<Uint8List> _read() async {
    try {
      final data = await rootBundle.load(asset);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      _bytes = null;
      rethrow;
    }
  }

  @visibleForTesting
  static void reset() => _bytes = null;
}

/// Builds the bilingual (English and Arabic always, optionally also Urdu)
/// invoice PDF. Not a ZATCA-certified solution; Phase 1 level output.
class InvoicePdfBuilder {
  InvoicePdfBuilder._();

  /// Renders [invoice] as PDF bytes. [referenceNumber] is the original
  /// invoice number printed on credit and debit notes. [fontBytes] overrides
  /// the bundled Arabic-script font (tests).
  static Future<Uint8List> build({
    required InvoiceModel invoice,
    required InvoiceProfile seller,
    required AppBrandingConfig branding,
    InvoiceLanguage language = InvoiceLanguage.arabic,
    PdfPageFormat format = PdfPageFormat.a4,
    String referenceNumber = '',
    Uint8List? fontBytes,
  }) async {
    final font = fontBytes ?? await InvoicePdfFont.load();
    final request = _BuildRequest(
      invoice: invoice,
      seller: seller,
      branding: branding,
      language: language,
      format: format,
      referenceNumber: referenceNumber,
      fontBytes: font,
    );
    if (invoice.lines.length > kInvoicePdfIsolateLineThreshold) {
      return compute(_runRequest, request);
    }
    return _runRequest(request);
  }
}

class _BuildRequest {
  const _BuildRequest({
    required this.invoice,
    required this.seller,
    required this.branding,
    required this.language,
    required this.format,
    required this.referenceNumber,
    required this.fontBytes,
  });

  final InvoiceModel invoice;
  final InvoiceProfile seller;
  final AppBrandingConfig branding;
  final InvoiceLanguage language;
  final PdfPageFormat format;
  final String referenceNumber;
  final Uint8List fontBytes;
}

/// Top-level so `compute` can run it in an isolate.
Future<Uint8List> _runRequest(_BuildRequest request) {
  final model = InvoiceLayoutModel.from(
    request.invoice,
    request.seller,
    fallbackSellerName: request.branding.companyName,
    fallbackSellerPhone: request.branding.phoneNumber,
    referenceNumber: request.referenceNumber,
  );
  return _InvoicePage(
    model: model,
    language: request.language,
    format: request.format,
    logoBase64: request.branding.logoBase64,
    fontBytes: request.fontBytes,
  ).render();
}

class _InvoicePage {
  _InvoicePage({
    required this.model,
    required this.language,
    required this.format,
    required this.logoBase64,
    required Uint8List fontBytes,
  }) : _rtlFont = pw.Font.ttf(
         fontBytes.buffer.asByteData(fontBytes.offsetInBytes, fontBytes.length),
       ),
       _fallback = pw.Font.helvetica(),
       contentWidth = format.width - _pageMargin * 2;

  final InvoiceLayoutModel model;
  final InvoiceLanguage language;
  final PdfPageFormat format;
  final String logoBase64;
  final double contentWidth;
  final pw.Font _rtlFont;
  final pw.Font _fallback;

  static final reshaper.ArabicReshaper _reshaper = reshaper.ArabicReshaper();
  static final RegExp _arabicScript = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
    unicode: true,
  );

  bool get _urdu => language == InvoiceLanguage.urdu;

  Future<Uint8List> render() {
    final pdf = pw.Document(
      title: '${InvoiceLabels.english(model.titleKey)} ${model.number}',
      producer: 'AC Techs',
    );
    pdf.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: format,
          margin: const pw.EdgeInsets.all(_pageMargin),
          textDirection: pw.TextDirection.ltr,
          buildBackground: model.stamp == null ? null : _stamp,
        ),
        maxPages: 100,
        header: _runningHeader,
        footer: _footer,
        build: _body,
      ),
    );
    return pdf.save();
  }

  // Text primitives

  static bool _isRtl(String s) => _arabicScript.hasMatch(s);

  /// Joins Arabic-script letters and reorders to visual order.
  static String _shape(String s) {
    if (!_isRtl(s)) return s;
    return String.fromCharCodes(bidi.logicalToVisual(_reshaper.reshape(s)));
  }

  /// Greedy word wrap on logical text so each shaped line keeps reading order.
  static List<String> _wrapWords(String s, int maxChars) {
    final lines = <String>[];
    for (final paragraph in s.split('\n')) {
      var current = '';
      for (final word in paragraph.split(' ')) {
        final next = current.isEmpty ? word : '$current $word';
        if (next.length > maxChars && current.isNotEmpty) {
          lines.add(current);
          current = word;
        } else {
          current = next;
        }
      }
      lines.add(current);
    }
    return lines;
  }

  pw.TextStyle _style(double size, bool rtl, bool bold, PdfColor color) {
    if (rtl) {
      return pw.TextStyle(
        font: _rtlFont,
        fontFallback: [_fallback],
        fontSize: size,
        color: color,
      );
    }
    return pw.TextStyle(
      fontSize: size,
      color: color,
      fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );
  }

  /// A text run. Right-to-left runs are shaped and, when [width] is given,
  /// wrapped line by line; digits and Latin runs stay left-to-right.
  pw.Widget _t(
    String value, {
    double size = 8,
    bool bold = false,
    PdfColor color = _ink,
    pw.TextAlign align = pw.TextAlign.left,
    double? width,
  }) {
    // Urdu mode carries a third language, so compact the type slightly to
    // keep standard documents on one page.
    final effectiveSize = _urdu ? size * 0.92 : size;
    final rtl = _isRtl(value);
    final style = _style(effectiveSize, rtl, bold, color);
    final alignment = switch (align) {
      pw.TextAlign.center => pw.Alignment.center,
      pw.TextAlign.right => pw.Alignment.centerRight,
      _ => pw.Alignment.centerLeft,
    };
    final effectiveAlign = rtl && align == pw.TextAlign.left
        ? pw.TextAlign.right
        : align;
    final effectiveAlignment = rtl && align == pw.TextAlign.left
        ? pw.Alignment.centerRight
        : alignment;

    pw.Widget run(String s) => pw.Text(
      _shape(s),
      style: style,
      textAlign: effectiveAlign,
      textDirection: rtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
    );

    pw.Widget child;
    if (rtl && width != null && width > 0) {
      final maxChars = (width / (effectiveSize * 0.52)).floor().clamp(8, 400);
      final lines = _wrapWords(value, maxChars);
      child = lines.length <= 1
          ? run(value)
          : pw.Column(
              crossAxisAlignment: switch (effectiveAlign) {
                pw.TextAlign.center => pw.CrossAxisAlignment.center,
                pw.TextAlign.right => pw.CrossAxisAlignment.end,
                _ => pw.CrossAxisAlignment.start,
              },
              mainAxisSize: pw.MainAxisSize.min,
              children: [for (final l in lines) run(l)],
            );
    } else {
      child = run(value);
    }
    if (effectiveAlign == pw.TextAlign.left) return child;
    return pw.Align(alignment: effectiveAlignment, child: child);
  }

  pw.Widget _labelLines(
    InvoiceLabel key, {
    double size = 6.8,
    PdfColor color = _muted,
    pw.TextAlign align = pw.TextAlign.left,
    double? width,
  }) => pw.Column(
    mainAxisSize: pw.MainAxisSize.min,
    crossAxisAlignment: switch (align) {
      pw.TextAlign.center => pw.CrossAxisAlignment.center,
      pw.TextAlign.right => pw.CrossAxisAlignment.end,
      _ => pw.CrossAxisAlignment.start,
    },
    children: [
      for (final line in InvoiceLabels.lines(key, language))
        _t(line, size: size, color: color, align: align, width: width),
    ],
  );

  // Blocks

  pw.Widget? _logo() {
    final raw = logoBase64.trim();
    if (raw.isEmpty) return null;
    final bytes = Base64ImageCodec.tryDecodeBytes(raw);
    if (bytes == null) return null;
    final svg = Base64ImageCodec.tryDecodeSvgBytes(bytes);
    try {
      return pw.SizedBox(
        width: 62,
        height: 62,
        child: svg != null
            ? pw.SvgImage(svg: svg, fit: pw.BoxFit.contain)
            : pw.Image(pw.MemoryImage(bytes), fit: pw.BoxFit.contain),
      );
    } on Object {
      // An undecodable logo must not block printing the invoice.
      return null;
    }
  }

  pw.Widget _sellerColumn({required bool arabic, required double width}) {
    final name = arabic
        ? (model.sellerNameAr.isNotEmpty
              ? model.sellerNameAr
              : model.sellerNameEn)
        : (model.sellerNameEn.isNotEmpty
              ? model.sellerNameEn
              : model.sellerNameAr);
    final address = arabic ? model.sellerAddressAr : model.sellerAddressEn;
    final align = arabic ? pw.TextAlign.right : pw.TextAlign.left;
    String labelled(InvoiceLabel key, String value) =>
        '${arabic ? InvoiceLabels.arabic(key) : InvoiceLabels.english(key)}: '
        '$value';
    final items = <String>[
      if (address.isNotEmpty) address,
      if (model.showSellerVat)
        labelled(InvoiceLabel.vatNumber, model.sellerVat),
      if (model.sellerCr.isNotEmpty)
        labelled(InvoiceLabel.crNumber, model.sellerCr),
      if (model.sellerPhone.isNotEmpty)
        labelled(InvoiceLabel.phone, model.sellerPhone),
      if (!arabic && model.sellerEmail.isNotEmpty)
        labelled(InvoiceLabel.email, model.sellerEmail),
    ];
    return pw.SizedBox(
      width: width,
      child: pw.Column(
        crossAxisAlignment: arabic
            ? pw.CrossAxisAlignment.end
            : pw.CrossAxisAlignment.start,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          if (name.isNotEmpty)
            _t(name, size: 12, bold: true, align: align, width: width),
          pw.SizedBox(height: 2),
          for (final item in items)
            pw.Padding(
              padding: const pw.EdgeInsets.only(top: 1),
              child: _t(
                item,
                size: 7.5,
                color: _muted,
                align: align,
                width: width,
              ),
            ),
        ],
      ),
    );
  }

  pw.Widget _sellerHeader() {
    final logo = _logo();
    final logoSlot = logo == null ? 0.0 : 74.0;
    final side = (contentWidth - logoSlot) / 2;
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _sellerColumn(arabic: false, width: side),
        if (logo != null)
          pw.SizedBox(
            width: logoSlot,
            child: pw.Center(child: logo),
          ),
        _sellerColumn(arabic: true, width: side),
      ],
    );
  }

  pw.Widget _titleBar() {
    final title = model.titleKey;
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(top: 10, bottom: 8),
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: pw.BoxDecoration(
        color: _accent,
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _t(
            InvoiceLabels.english(title),
            size: 13,
            bold: true,
            color: PdfColors.white,
          ),
          if (_urdu)
            _t(InvoiceLabels.urdu(title), size: 13, color: PdfColors.white),
          _t(
            InvoiceLabels.arabic(title),
            size: 15,
            color: PdfColors.white,
            align: pw.TextAlign.right,
          ),
        ],
      ),
    );
  }

  /// Right-hand label cell: Arabic, with Urdu inline in Urdu mode.
  pw.Widget _rtlLabelCell(
    InvoiceLabel key, {
    required double size,
    required double width,
    PdfColor color = _ink,
  }) => _t(
    InvoiceLabels.rtlLine(key, language),
    size: size,
    color: color,
    align: pw.TextAlign.right,
    width: width,
  );

  pw.Widget _kvRow(
    InvoiceLabel key,
    List<String> values, {
    required double width,
    bool bold = false,
  }) {
    const labelWidth = 66.0;
    // The merged Arabic/Urdu label needs a wider cell to stay on one line.
    final rtlLabelWidth = _urdu ? 104.0 : labelWidth;
    final valueWidth = width - labelWidth - rtlLabelWidth - 16;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(vertical: 2.5),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _rule, width: 0.4)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.SizedBox(
            width: labelWidth,
            child: _t(
              InvoiceLabels.english(key),
              size: 6.8,
              color: _muted,
              width: labelWidth,
            ),
          ),
          pw.Expanded(
            child: pw.Column(
              mainAxisSize: pw.MainAxisSize.min,
              children: [
                for (final v in values)
                  _t(
                    v,
                    size: 8,
                    bold: bold,
                    align: pw.TextAlign.center,
                    width: valueWidth,
                  ),
              ],
            ),
          ),
          pw.SizedBox(
            width: rtlLabelWidth,
            child: _rtlLabelCell(
              key,
              size: 6.8,
              width: rtlLabelWidth,
              color: _muted,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _box(List<pw.Widget> rows, double width) => pw.Container(
    width: width,
    padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: pw.BoxDecoration(
      border: pw.Border.all(color: _rule, width: 0.6),
      borderRadius: pw.BorderRadius.circular(4),
    ),
    child: pw.Column(mainAxisSize: pw.MainAxisSize.min, children: rows),
  );

  pw.Widget _infoBoxes() {
    final half = (contentWidth - 10) / 2;
    final meta = <pw.Widget>[
      _kvRow(
        InvoiceLabel.invoiceNumber,
        [model.number.isEmpty ? '-' : model.number],
        width: half,
        bold: true,
      ),
      _kvRow(InvoiceLabel.issueDate, [model.issueDate], width: half),
      if (model.showSupplyDate)
        _kvRow(InvoiceLabel.supplyDate, [model.supplyDate], width: half),
      if (model.showDueDate)
        _kvRow(InvoiceLabel.dueDate, [model.dueDate], width: half),
      _kvRow(InvoiceLabel.paymentMethod, [
        InvoiceLabels.english(model.paymentMethodKey),
        InvoiceLabels.arabic(model.paymentMethodKey),
      ], width: half),
      if (model.showLinkedCompanyInvoice)
        _kvRow(InvoiceLabel.companyInvoiceNumber, [
          model.linkedCompanyInvoice,
        ], width: half),
      if (model.showReference) ...[
        if (model.referenceNumber.isNotEmpty)
          _kvRow(InvoiceLabel.referenceInvoice, [
            model.referenceNumber,
          ], width: half),
        if (model.referenceReason.isNotEmpty)
          _kvRow(InvoiceLabel.reason, [model.referenceReason], width: half),
      ],
    ];
    final customer = <pw.Widget>[
      if (model.customerName.isNotEmpty || model.customerNameAr.isNotEmpty)
        _kvRow(
          InvoiceLabel.customer,
          [
            if (model.customerName.isNotEmpty) model.customerName,
            if (model.customerNameAr.isNotEmpty) model.customerNameAr,
          ],
          width: half,
          bold: true,
        ),
      if (model.showCustomerVat)
        _kvRow(InvoiceLabel.customerVatNumber, [
          model.customerVat,
        ], width: half),
      if (model.customerPhone.isNotEmpty)
        _kvRow(InvoiceLabel.phone, [model.customerPhone], width: half),
      if (model.customerAddress.isNotEmpty)
        _kvRow(InvoiceLabel.address, [model.customerAddress], width: half),
    ];
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        _box(meta, half),
        pw.SizedBox(width: 10),
        if (model.showCustomer)
          _box(customer, half)
        else
          pw.SizedBox(width: half),
      ],
    );
  }

  // Line table

  List<double> _columnWidths() {
    if (model.hasVatColumn) {
      const fixed = [18.0, 36.0, 50.0, 42.0, 32.0, 44.0, 54.0];
      final desc = contentWidth - fixed.reduce((a, b) => a + b);
      return [fixed[0], desc, ...fixed.sublist(1)];
    }
    const fixed = [18.0, 40.0, 60.0, 52.0, 66.0];
    final desc = contentWidth - fixed.reduce((a, b) => a + b);
    return [fixed[0], desc, ...fixed.sublist(1)];
  }

  pw.Widget _lineTable() {
    final widths = _columnWidths();
    final keys = <InvoiceLabel>[
      InvoiceLabel.itemNumber,
      InvoiceLabel.description,
      InvoiceLabel.quantity,
      InvoiceLabel.unitPrice,
      InvoiceLabel.discount,
      if (model.hasVatColumn) ...[InvoiceLabel.vatRate, InvoiceLabel.vatAmount],
      InvoiceLabel.lineTotal,
    ];
    const pad = pw.EdgeInsets.symmetric(horizontal: 3, vertical: 3);
    final descWidth = widths[1] - 6;

    pw.Widget num(String s) => pw.Padding(
      padding: pad,
      child: _t(s, size: 7.5, align: pw.TextAlign.right),
    );

    final header = pw.TableRow(
      repeat: true,
      decoration: const pw.BoxDecoration(color: _accent),
      children: [
        for (var i = 0; i < keys.length; i++)
          pw.Padding(
            padding: pad,
            child: _labelLines(
              keys[i],
              size: 6.5,
              color: PdfColors.white,
              align: i == 1 ? pw.TextAlign.left : pw.TextAlign.center,
              width: widths[i] - 6,
            ),
          ),
      ],
    );

    final rows = <pw.TableRow>[
      for (var r = 0; r < model.lines.length; r++)
        pw.TableRow(
          decoration: r.isOdd ? const pw.BoxDecoration(color: _zebra) : null,
          children: [
            pw.Padding(
              padding: pad,
              child: _t(
                model.lines[r].index,
                size: 7.5,
                align: pw.TextAlign.center,
              ),
            ),
            pw.Padding(
              padding: pad,
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.stretch,
                mainAxisSize: pw.MainAxisSize.min,
                children: [
                  if (model.lines[r].description.isNotEmpty)
                    _t(model.lines[r].description, size: 7.8, width: descWidth),
                  if (model.lines[r].descriptionAr.isNotEmpty)
                    _t(
                      model.lines[r].descriptionAr,
                      size: 7.8,
                      align: pw.TextAlign.right,
                      width: descWidth,
                    ),
                ],
              ),
            ),
            num(model.lines[r].quantity),
            num(model.lines[r].unitPrice),
            num(model.lines[r].discount),
            if (model.hasVatColumn) ...[
              num(model.lines[r].vatRate),
              num(model.lines[r].vatAmount),
            ],
            num(model.lines[r].total),
          ],
        ),
    ];

    return pw.Table(
      border: pw.TableBorder.all(color: _rule, width: 0.4),
      columnWidths: {
        for (var i = 0; i < widths.length; i++)
          i: pw.FixedColumnWidth(widths[i]),
      },
      children: [header, ...rows],
    );
  }

  // Summary area

  pw.Widget _totalsRow(
    InvoiceLabel key,
    String value, {
    required double width,
    bool strong = false,
  }) {
    const valueWidth = 66.0;
    final labelSpace = width - valueWidth - 12;
    // In Urdu mode the merged RTL label is long, so give it the larger share.
    final enLabelWidth = _urdu ? labelSpace * 0.38 : labelSpace / 2;
    final rtlLabelWidth = labelSpace - enLabelWidth;
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 3),
      color: strong ? _accentSoft : null,
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: enLabelWidth,
            child: _t(
              InvoiceLabels.english(key),
              size: strong ? 8.5 : 7.5,
              bold: strong,
              width: enLabelWidth,
            ),
          ),
          pw.SizedBox(
            width: rtlLabelWidth,
            child: _rtlLabelCell(
              key,
              size: strong ? 8.5 : 7.5,
              width: rtlLabelWidth,
            ),
          ),
          pw.SizedBox(
            width: valueWidth,
            child: _t(
              value,
              size: strong ? 9.5 : 8,
              bold: strong,
              align: pw.TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _totalsBox(double width) {
    final rows = <pw.Widget>[
      _totalsRow(InvoiceLabel.subtotal, model.subtotal, width: width),
      if (model.showDiscountRow)
        _totalsRow(
          InvoiceLabel.discountTotal,
          model.discountTotal,
          width: width,
        ),
      if (model.hasVatSection) ...[
        _totalsRow(InvoiceLabel.taxableAmount, model.taxable, width: width),
        _totalsRow(InvoiceLabel.totalVat, model.vat, width: width),
      ],
      _totalsRow(InvoiceLabel.total, model.total, width: width, strong: true),
      _totalsRow(InvoiceLabel.amountPaid, model.paid, width: width),
      if (model.showBalanceRow)
        _totalsRow(InvoiceLabel.balanceDue, model.balance, width: width),
    ];
    return pw.Container(
      width: width,
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _rule, width: 0.6),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          ...rows,
          pw.Padding(
            padding: const pw.EdgeInsets.fromLTRB(6, 2, 6, 4),
            child: _labelLines(
              InvoiceLabel.currencyNote,
              size: 6,
              align: pw.TextAlign.center,
              width: width - 12,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _vatBreakdown(double width) {
    if (model.vatRows.isEmpty) return pw.SizedBox();
    final cols = [width * 0.34, width * 0.14, width * 0.26, width * 0.26];
    const pad = pw.EdgeInsets.symmetric(horizontal: 3, vertical: 2.5);
    pw.Widget head(InvoiceLabel key) => pw.Padding(
      padding: pad,
      child: _labelLines(
        key,
        size: 6,
        color: PdfColors.white,
        align: pw.TextAlign.center,
      ),
    );
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        _labelLines(
          InvoiceLabel.vatBreakdown,
          size: 7.5,
          color: _ink,
          width: width,
        ),
        pw.SizedBox(height: 3),
        pw.Table(
          border: pw.TableBorder.all(color: _rule, width: 0.4),
          columnWidths: {
            for (var i = 0; i < cols.length; i++)
              i: pw.FixedColumnWidth(cols[i]),
          },
          children: [
            pw.TableRow(
              decoration: const pw.BoxDecoration(color: _accent),
              children: [
                head(InvoiceLabel.category),
                head(InvoiceLabel.vatRate),
                head(InvoiceLabel.taxableAmount),
                head(InvoiceLabel.vatAmount),
              ],
            ),
            for (final row in model.vatRows)
              pw.TableRow(
                children: [
                  pw.Padding(
                    padding: pad,
                    child: _labelLines(
                      row.categoryKey,
                      size: 6.5,
                      color: _ink,
                      width: cols[0] - 6,
                    ),
                  ),
                  pw.Padding(
                    padding: pad,
                    child: _t(row.rate, size: 7.5, align: pw.TextAlign.center),
                  ),
                  pw.Padding(
                    padding: pad,
                    child: _t(
                      row.taxable,
                      size: 7.5,
                      align: pw.TextAlign.right,
                    ),
                  ),
                  pw.Padding(
                    padding: pad,
                    child: _t(row.vat, size: 7.5, align: pw.TextAlign.right),
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }

  pw.Widget _qrBlock() => pw.Column(
    mainAxisSize: pw.MainAxisSize.min,
    children: [
      pw.Container(
        padding: const pw.EdgeInsets.all(4),
        decoration: pw.BoxDecoration(
          border: pw.Border.all(color: _rule, width: 0.6),
          borderRadius: pw.BorderRadius.circular(4),
        ),
        child: pw.BarcodeWidget(
          barcode: pw.Barcode.qrCode(),
          data: model.qrBase64,
          width: 84,
          height: 84,
          drawText: false,
        ),
      ),
      pw.SizedBox(height: 2),
      _labelLines(
        InvoiceLabel.qrCode,
        size: 6,
        align: pw.TextAlign.center,
        width: 90,
      ),
    ],
  );

  pw.Widget _bankBlock(double width) => _box([
    if (model.bankName.isNotEmpty)
      _kvRow(InvoiceLabel.bankName, [model.bankName], width: width),
    if (model.iban.isNotEmpty)
      _kvRow(InvoiceLabel.iban, [model.iban], width: width, bold: true),
  ], width);

  pw.Widget _summary() {
    const totalsWidth = 232.0;
    final leftWidth = contentWidth - totalsWidth - 14;
    return pw.Row(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.SizedBox(
          width: leftWidth,
          child: pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              if (model.hasVatSection) ...[
                _vatBreakdown(leftWidth),
                pw.SizedBox(height: 8),
              ],
              if (model.showBank) ...[
                _bankBlock(leftWidth),
                pw.SizedBox(height: 8),
              ],
              if (model.hasQr) _qrBlock(),
            ],
          ),
        ),
        pw.SizedBox(width: 14),
        _totalsBox(totalsWidth),
      ],
    );
  }

  pw.Widget _textSection(InvoiceLabel key, String en, String ar) {
    final lineWidth = contentWidth - 16;
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(top: 10),
      padding: const pw.EdgeInsets.all(8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: _rule, width: 0.6),
        borderRadius: pw.BorderRadius.circular(4),
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        mainAxisSize: pw.MainAxisSize.min,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              _t(InvoiceLabels.english(key), size: 7.5, bold: true),
              _t(
                InvoiceLabels.arabic(key),
                size: 7.5,
                align: pw.TextAlign.right,
              ),
            ],
          ),
          pw.SizedBox(height: 3),
          if (en.isNotEmpty) _t(en, size: 7, color: _muted, width: lineWidth),
          if (ar.isNotEmpty)
            _t(
              ar,
              size: 7,
              color: _muted,
              align: pw.TextAlign.right,
              width: lineWidth,
            ),
        ],
      ),
    );
  }

  List<pw.Widget> _body(pw.Context context) => [
    _sellerHeader(),
    _titleBar(),
    _infoBoxes(),
    pw.SizedBox(height: 10),
    _lineTable(),
    pw.SizedBox(height: 10),
    _summary(),
    if (model.showTerms)
      _textSection(InvoiceLabel.terms, model.termsEn, model.termsAr),
    if (model.showNote) _textSection(InvoiceLabel.notes, model.note, ''),
  ];

  // Page chrome

  pw.Widget _runningHeader(pw.Context context) {
    if (context.pageNumber == 1) return pw.SizedBox();
    final title = model.titleKey;
    return pw.Container(
      margin: const pw.EdgeInsets.only(bottom: 8),
      padding: const pw.EdgeInsets.only(bottom: 4),
      decoration: const pw.BoxDecoration(
        border: pw.Border(bottom: pw.BorderSide(color: _rule, width: 0.5)),
      ),
      child: pw.Row(
        mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
        children: [
          _t(
            '${InvoiceLabels.english(title)}  ${model.number}',
            size: 8,
            bold: true,
          ),
          _t(InvoiceLabels.arabic(title), size: 8, align: pw.TextAlign.right),
        ],
      ),
    );
  }

  pw.Widget _footer(pw.Context context) {
    final width = contentWidth;
    final page = '${context.pageNumber}';
    final pages = '${context.pagesCount}';
    return pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      crossAxisAlignment: pw.CrossAxisAlignment.stretch,
      children: [
        pw.Divider(color: _rule, thickness: 0.5),
        if (model.footerEn.isNotEmpty)
          _t(
            model.footerEn,
            size: 7,
            color: _muted,
            align: pw.TextAlign.center,
            width: width,
          ),
        if (model.footerAr.isNotEmpty)
          _t(
            model.footerAr,
            size: 7,
            color: _muted,
            align: pw.TextAlign.center,
            width: width,
          ),
        pw.SizedBox(height: 2),
        _t(
          InvoiceLabels.disclaimerEn,
          size: 6.2,
          color: _muted,
          align: pw.TextAlign.center,
        ),
        _t(
          InvoiceLabels.arabic(InvoiceLabel.disclaimer),
          size: 6.2,
          color: _muted,
          align: pw.TextAlign.center,
          width: width,
        ),
        if (_urdu)
          _t(
            InvoiceLabels.urdu(InvoiceLabel.disclaimer),
            size: 6.2,
            color: _muted,
            align: pw.TextAlign.center,
            width: width,
          ),
        pw.SizedBox(height: 2),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            _t(
              '${InvoiceLabels.english(InvoiceLabel.page)} $page '
              '${InvoiceLabels.english(InvoiceLabel.pageOf)} $pages',
              size: 6.5,
              color: _muted,
            ),
            _t(
              '${InvoiceLabels.arabic(InvoiceLabel.page)} $page '
              '${InvoiceLabels.arabic(InvoiceLabel.pageOf)} $pages',
              size: 6.5,
              color: _muted,
              align: pw.TextAlign.right,
            ),
          ],
        ),
      ],
    );
  }

  pw.Widget _stamp(pw.Context context) {
    final key = model.stamp!;
    return pw.FullPage(
      ignoreMargins: true,
      child: pw.Center(
        child: pw.Transform.rotate(
          angle: 0.6,
          child: pw.Column(
            mainAxisSize: pw.MainAxisSize.min,
            children: [
              _t(
                InvoiceLabels.english(key),
                size: 64,
                bold: true,
                color: const PdfColor.fromInt(0xFFF1D6D6),
                align: pw.TextAlign.center,
              ),
              _t(
                InvoiceLabels.arabic(key),
                size: 48,
                color: const PdfColor.fromInt(0xFFF1D6D6),
                align: pw.TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
