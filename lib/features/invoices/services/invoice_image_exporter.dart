import 'dart:typed_data';

import 'package:image/image.dart' as img;
import 'package:printing/printing.dart';

import 'package:ac_techs/core/models/app_exception.dart';

/// One rasterized PDF page.
abstract class InvoiceRasterPage {
  int get width;
  int get height;
  Future<Uint8List> toPng();
}

/// Rasterizer seam; the default implementation uses `Printing.raster`.
typedef InvoiceRasterizer =
    Stream<InvoiceRasterPage> Function(
      Uint8List pdfBytes, {
      required double dpi,
    });

class _PrintingRasterPage implements InvoiceRasterPage {
  const _PrintingRasterPage(this._raster);

  final PdfRaster _raster;

  @override
  int get width => _raster.width;

  @override
  int get height => _raster.height;

  @override
  Future<Uint8List> toPng() => _raster.toPng();
}

/// Lossless PNG export of invoice PDFs. Pages are rendered at the requested
/// dpi and never downscaled afterwards; no lossy format is involved.
class InvoiceImageExporter {
  InvoiceImageExporter._();

  /// PDF user space is 72 units per inch; this is the native size.
  static const double minDpi = 72;
  static const int defaultDpi = 300;
  static const double maxDpi = 450;

  static Stream<InvoiceRasterPage> _printingRasterizer(
    Uint8List pdfBytes, {
    required double dpi,
  }) => Printing.raster(pdfBytes, dpi: dpi).map(_PrintingRasterPage.new);

  /// [dpi] clamped to [minDpi]..[maxDpi].
  static double clampDpi(num dpi) =>
      dpi.isNaN ? defaultDpi.toDouble() : dpi.clamp(minDpi, maxDpi).toDouble();

  /// Renders every page of [pdfBytes] to a lossless PNG at [dpi] (default 300,
  /// at most 450). [rasterizer] replaces `Printing.raster` (tests). Throws
  /// [InvoiceException.exportFailed] when rasterizing fails or yields nothing.
  static Future<List<Uint8List>> renderPng(
    Uint8List pdfBytes, {
    int dpi = defaultDpi,
    InvoiceRasterizer? rasterizer,
  }) => _render(pdfBytes, dpi, rasterizer, firstOnly: false);

  /// Renders only page 1 (used by the on-screen preview).
  static Future<Uint8List> renderFirstPagePng(
    Uint8List pdfBytes, {
    int dpi = defaultDpi,
    InvoiceRasterizer? rasterizer,
  }) async => (await _render(pdfBytes, dpi, rasterizer, firstOnly: true)).first;

  static Future<List<Uint8List>> _render(
    Uint8List pdfBytes,
    int dpi,
    InvoiceRasterizer? rasterizer, {
    required bool firstOnly,
  }) async {
    final effective = clampDpi(dpi);
    final raster = rasterizer ?? _printingRasterizer;
    try {
      final pages = <Uint8List>[];
      await for (final page in raster(pdfBytes, dpi: effective)) {
        pages.add(_withWhitePaper(await page.toPng()));
        if (firstOnly) break;
      }
      if (pages.isEmpty) throw InvoiceException.exportFailed();
      return pages;
    } on InvoiceException {
      rethrow;
    } on Object {
      throw InvoiceException.exportFailed();
    }
  }

  static Uint8List _withWhitePaper(Uint8List pngBytes) {
    final page = img.decodePng(pngBytes);
    if (page == null) throw InvoiceException.exportFailed();
    if (!page.hasAlpha) return pngBytes;

    final paper = img.Image(
      width: page.width,
      height: page.height,
      numChannels: 3,
    );
    img.fill(paper, color: img.ColorRgb8(255, 255, 255));
    img.compositeImage(paper, page, blend: img.BlendMode.alpha);
    return Uint8List.fromList(img.encodePng(paper));
  }
}
