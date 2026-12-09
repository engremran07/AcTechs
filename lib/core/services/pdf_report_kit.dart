import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show rootBundle;
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/services/pdf_report_labels.dart';
import 'package:ac_techs/core/services/report_branding.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/base64_image_codec.dart';

const _kBrandBlue = PdfColor.fromInt(0xFF00D4FF);
const _kBrandDark = PdfColor.fromInt(0xFF0D1117);
const kReportGreen = PdfColor.fromInt(0xFF00A844);
const kReportRed = PdfColor.fromInt(0xFFD50000);
const kReportAmber = PdfColor.fromInt(0xFFE69500);

/// One table cell: [text] (English or data) plus an optional second-language
/// line.
class ReportCell {
  const ReportCell(this.text, {this.local});

  final String text;
  final String? local;
}

class ReportColumn {
  const ReportColumn(this.label, {this.flex = 1, this.center = true});

  final ReportLabel label;
  final double flex;
  final bool center;
}

class ReportTable {
  const ReportTable({required this.columns, required this.rows, this.totals});

  final List<ReportColumn> columns;
  final List<List<ReportCell>> rows;
  final List<ReportCell>? totals;
}

class ReportStat {
  const ReportStat(this.label, this.value, {this.color});

  final ReportLabel label;
  final String value;
  final PdfColor? color;
}

/// Shared PDF building blocks: font cache, RTL shaping, page chrome, tables.
class PdfReportKit {
  PdfReportKit._();

  static const String _rtlFontAsset = 'assets/fonts/NotoNaskhArabic.ttf';
  static final RegExp _arabicScript = RegExp(
    r'[\u0600-\u06FF\u0750-\u077F\u08A0-\u08FF\uFB50-\uFDFF\uFE70-\uFEFF]',
    unicode: true,
  );

  // One shared Future so concurrent first callers never load the asset twice.
  static Future<Uint8List>? _rtlFontBytes;

  static Future<Uint8List> loadRtlFontBytes() {
    return _rtlFontBytes ??= _readRtlFont();
  }

  static Future<Uint8List> _readRtlFont() async {
    try {
      final data = await rootBundle.load(_rtlFontAsset);
      return data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes);
    } catch (_) {
      _rtlFontBytes = null;
      rethrow;
    }
  }

  @visibleForTesting
  static void resetFontCache() => _rtlFontBytes = null;

  static bool hasRtlScript(String text) => _arabicScript.hasMatch(text);

  static bool anyRtlScript(Iterable<String> values) => values.any(hasRtlScript);

  /// Font bytes to embed, or null when English-only content can use the
  /// built-in Latin font. An explicit [override] wins over the cache.
  static Future<Uint8List?> fontBytesFor({
    required ReportLanguage? language,
    required Iterable<String> dataText,
    Uint8List? override,
  }) async {
    if (override != null) return override;
    if (language == null && !anyRtlScript(dataText)) return null;
    return loadRtlFontBytes();
  }

  static pw.ThemeData? themeFor(Uint8List? fontBytes) {
    if (fontBytes == null) return null;
    final font = pw.Font.ttf(
      fontBytes.buffer.asByteData(fontBytes.offsetInBytes, fontBytes.length),
    );
    return pw.ThemeData.withFont(
      base: font,
      bold: font,
      italic: font,
      boldItalic: font,
      fontFallback: [pw.Font.helvetica()],
    );
  }

  /// Westernizes digits, trims, and shortens [value] for a report cell.
  static String clean(String? value, {int maxLength = 120}) {
    final cleaned = AppFormatters.safeText(value);
    if (cleaned.length <= maxLength) return cleaned;
    return '${cleaned.substring(0, maxLength - 3)}...';
  }

  static pw.Widget text(
    String value, {
    required pw.TextStyle style,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    final cleaned = clean(value, maxLength: 400);
    return pw.Text(
      // The PDF widget shapes logical RTL text. Pre-shaped lam-alef ligatures
      // expand during bidi normalization and corrupt its character indices.
      cleaned,
      style: style,
      textAlign: align,
      textDirection: hasRtlScript(cleaned)
          ? pw.TextDirection.rtl
          : pw.TextDirection.ltr,
    );
  }

  static pw.Widget bilingual(
    String en,
    String? local, {
    required pw.TextStyle style,
    pw.TextAlign align = pw.TextAlign.left,
  }) {
    final crossAxis = switch (align) {
      pw.TextAlign.center => pw.CrossAxisAlignment.center,
      pw.TextAlign.right => pw.CrossAxisAlignment.end,
      _ => pw.CrossAxisAlignment.start,
    };
    return pw.Column(
      crossAxisAlignment: crossAxis,
      mainAxisSize: pw.MainAxisSize.min,
      children: [
        text(en, style: style, align: align),
        if (local != null && local.trim().isNotEmpty)
          text(local, style: style, align: align),
      ],
    );
  }

  static pw.Widget label(
    ReportLabel label,
    ReportLanguage? language, {
    required pw.TextStyle style,
    pw.TextAlign align = pw.TextAlign.left,
  }) => bilingual(label.en, label.local(language), style: style, align: align);

  // Page chrome

  static ({pw.MemoryImage? image, String? svg}) _decodeLogo(String? base64) {
    if (base64 == null || base64.trim().isEmpty) {
      return (image: null, svg: null);
    }
    final bytes = Base64ImageCodec.tryDecodeBytes(base64);
    if (bytes == null) return (image: null, svg: null);
    final svg = Base64ImageCodec.tryDecodeSvgBytes(bytes);
    if (svg != null) return (image: null, svg: svg);
    return (image: pw.MemoryImage(bytes), svg: null);
  }

  static pw.Widget _brandPanel(ReportBrandIdentity identity, bool alignEnd) {
    final logo = _decodeLogo(identity.logoBase64);
    final hasLogo = logo.svg != null || logo.image != null;
    final logoWidget = hasLogo
        ? pw.Container(
            width: 34,
            height: 34,
            padding: const pw.EdgeInsets.all(4),
            decoration: pw.BoxDecoration(
              color: PdfColors.white,
              borderRadius: pw.BorderRadius.circular(10),
            ),
            child: logo.svg != null
                ? pw.SvgImage(svg: logo.svg!, fit: pw.BoxFit.contain)
                : pw.Image(logo.image!, fit: pw.BoxFit.contain),
          )
        : null;
    final align = alignEnd ? pw.TextAlign.right : pw.TextAlign.left;
    final name = identity.name.trim().isEmpty
        ? AppConstants.appName
        : identity.name;
    return pw.Row(
      mainAxisAlignment: alignEnd
          ? pw.MainAxisAlignment.end
          : pw.MainAxisAlignment.start,
      children: [
        if (!alignEnd && logoWidget != null) ...[
          logoWidget,
          pw.SizedBox(width: 8),
        ],
        pw.Flexible(
          child: pw.Column(
            crossAxisAlignment: alignEnd
                ? pw.CrossAxisAlignment.end
                : pw.CrossAxisAlignment.start,
            children: [
              text(
                name,
                align: align,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: _kBrandDark,
                ),
              ),
              if (identity.phoneNumber.trim().isNotEmpty)
                text(
                  identity.phoneNumber,
                  align: align,
                  style: const pw.TextStyle(
                    fontSize: 7.5,
                    color: PdfColors.grey700,
                  ),
                ),
            ],
          ),
        ),
        if (alignEnd && logoWidget != null) ...[
          pw.SizedBox(width: 8),
          logoWidget,
        ],
      ],
    );
  }

  static pw.Widget _header({
    required ReportLabel title,
    required ReportLanguage? language,
    required String? periodLabel,
    required ReportBrandingContext? branding,
  }) {
    final service =
        branding?.serviceCompany ??
        const ReportBrandIdentity(name: AppConstants.appName);
    final client = branding?.clientCompany;
    final titleStyle = pw.TextStyle(
      fontSize: 11,
      fontWeight: pw.FontWeight.bold,
      color: _kBrandDark,
    );
    return pw.Column(
      children: [
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: pw.BoxDecoration(
            color: PdfColors.grey50,
            borderRadius: pw.BorderRadius.circular(14),
            border: pw.Border.all(color: PdfColors.grey300, width: 0.5),
          ),
          child: pw.Row(
            children: [
              pw.Expanded(flex: 4, child: _brandPanel(service, false)),
              pw.SizedBox(width: 12),
              pw.Expanded(
                flex: 5,
                child: pw.Column(
                  children: [
                    label(
                      title,
                      language,
                      style: titleStyle,
                      align: pw.TextAlign.center,
                    ),
                    if (periodLabel != null && periodLabel.trim().isNotEmpty)
                      pw.Padding(
                        padding: const pw.EdgeInsets.only(top: 2),
                        child: text(
                          periodLabel,
                          align: pw.TextAlign.center,
                          style: const pw.TextStyle(
                            fontSize: 7.5,
                            color: PdfColors.grey700,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              pw.SizedBox(width: 12),
              pw.Expanded(
                flex: 4,
                child: client == null
                    ? pw.SizedBox()
                    : _brandPanel(client, true),
              ),
            ],
          ),
        ),
        pw.SizedBox(height: 8),
      ],
    );
  }

  static pw.Widget _footer(pw.Context ctx, ReportBrandingContext? branding) {
    final service = branding?.serviceCompany;
    final name = (service == null || service.name.trim().isEmpty)
        ? AppConstants.appName
        : service.name;
    const style = pw.TextStyle(fontSize: 7, color: PdfColors.grey600);
    return pw.Column(
      children: [
        pw.Divider(color: PdfColors.grey300, thickness: 0.5),
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            text(name, style: style),
            text(
              'Page ${ctx.pageNumber} of ${ctx.pagesCount}'
              '  |  ${AppFormatters.dateTime(DateTime.now())}',
              style: style,
            ),
          ],
        ),
      ],
    );
  }

  /// Builds a complete A4 document and returns its bytes.
  static Future<Uint8List> render({
    required Uint8List? fontBytes,
    required ReportLanguage? language,
    required ReportLabel title,
    required List<pw.Widget> Function(pw.Context context) body,
    String? periodLabel,
    ReportBrandingContext? branding,
    bool landscape = false,
  }) {
    final pdf = pw.Document(theme: themeFor(fontBytes));
    pdf.addPage(
      pw.MultiPage(
        pageFormat: landscape ? PdfPageFormat.a4.landscape : PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(20, 16, 20, 16),
        textDirection: pw.TextDirection.ltr,
        header: (ctx) => _header(
          title: title,
          language: language,
          periodLabel: periodLabel,
          branding: branding,
        ),
        footer: (ctx) => _footer(ctx, branding),
        build: body,
      ),
    );
    return pdf.save();
  }

  // Body widgets

  static pw.Widget statsBox(List<ReportStat> stats, ReportLanguage? language) {
    final cells = <pw.Widget>[];
    for (var i = 0; i < stats.length; i++) {
      if (i > 0) {
        cells.add(
          pw.Container(width: 0.5, height: 36, color: PdfColors.grey300),
        );
      }
      final stat = stats[i];
      cells.add(
        pw.Expanded(
          child: pw.Column(
            children: [
              label(
                stat.label,
                language,
                align: pw.TextAlign.center,
                style: const pw.TextStyle(
                  fontSize: 8,
                  color: PdfColors.grey700,
                ),
              ),
              pw.SizedBox(height: 2),
              text(
                stat.value,
                align: pw.TextAlign.center,
                style: pw.TextStyle(
                  fontSize: 11,
                  fontWeight: pw.FontWeight.bold,
                  color: stat.color ?? _kBrandBlue,
                ),
              ),
            ],
          ),
        ),
      );
    }
    return pw.Container(
      padding: const pw.EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: PdfColors.grey300),
        borderRadius: pw.BorderRadius.circular(4),
        color: PdfColors.grey50,
      ),
      child: pw.Row(children: cells),
    );
  }

  static pw.Widget sectionTitle(ReportLabel title, ReportLanguage? language) {
    return pw.Container(
      width: double.infinity,
      margin: const pw.EdgeInsets.only(top: 12, bottom: 4),
      padding: const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      color: PdfColors.grey200,
      child: label(
        title,
        language,
        style: pw.TextStyle(
          fontSize: 9,
          fontWeight: pw.FontWeight.bold,
          color: _kBrandDark,
        ),
      ),
    );
  }

  static pw.Widget infoLine(String value) => text(
    value,
    style: const pw.TextStyle(fontSize: 10, color: PdfColors.grey700),
  );

  static pw.Widget table(
    ReportTable data,
    ReportLanguage? language, {
    double fontSize = 7.5,
  }) {
    final cellStyle = pw.TextStyle(fontSize: fontSize);
    final boldStyle = pw.TextStyle(
      fontSize: fontSize,
      fontWeight: pw.FontWeight.bold,
    );
    final headerStyle = pw.TextStyle(
      fontSize: fontSize,
      fontWeight: pw.FontWeight.bold,
      color: PdfColors.white,
    );
    const padding = pw.EdgeInsets.symmetric(horizontal: 3, vertical: 3);

    pw.Widget cell(ReportCell value, ReportColumn column, pw.TextStyle style) {
      final align = column.center ? pw.TextAlign.center : pw.TextAlign.left;
      return pw.Padding(
        padding: padding,
        child: pw.Align(
          alignment: column.center
              ? pw.Alignment.center
              : pw.Alignment.centerLeft,
          child: bilingual(value.text, value.local, style: style, align: align),
        ),
      );
    }

    final rows = <pw.TableRow>[
      pw.TableRow(
        repeat: true,
        decoration: const pw.BoxDecoration(color: _kBrandBlue),
        children: [
          for (final column in data.columns)
            pw.Padding(
              padding: padding,
              child: label(
                column.label,
                language,
                style: headerStyle,
                align: column.center ? pw.TextAlign.center : pw.TextAlign.left,
              ),
            ),
        ],
      ),
      for (var r = 0; r < data.rows.length; r++)
        pw.TableRow(
          decoration: r.isOdd
              ? const pw.BoxDecoration(color: PdfColors.grey50)
              : null,
          children: [
            for (var c = 0; c < data.columns.length; c++)
              cell(data.rows[r][c], data.columns[c], cellStyle),
          ],
        ),
      if (data.totals != null)
        pw.TableRow(
          decoration: const pw.BoxDecoration(color: PdfColors.grey200),
          children: [
            for (var c = 0; c < data.columns.length; c++)
              cell(data.totals![c], data.columns[c], boldStyle),
          ],
        ),
    ];

    return pw.Table(
      border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
      columnWidths: {
        for (var i = 0; i < data.columns.length; i++)
          i: pw.FlexColumnWidth(data.columns[i].flex),
      },
      children: rows,
    );
  }
}
