import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:ac_techs/features/invoices/services/invoice_image_exporter.dart';

class _MemoryRasterPage implements InvoiceRasterPage {
  const _MemoryRasterPage(this._bytes);

  final Uint8List _bytes;

  @override
  int get width => 1;

  @override
  int get height => 1;

  @override
  Future<Uint8List> toPng() async => _bytes;
}

void main() {
  test('rasterized pages have an opaque white paper background', () async {
    final transparent = img.Image(width: 1, height: 1, numChannels: 4);
    img.fill(transparent, color: img.ColorRgba8(0, 0, 0, 0));
    final sourceBytes = Uint8List.fromList(img.encodePng(transparent));

    final pages = await InvoiceImageExporter.renderPng(
      Uint8List(0),
      rasterizer: (pdfBytes, {required dpi}) async* {
        yield _MemoryRasterPage(sourceBytes);
      },
    );

    final rendered = img.decodePng(pages.single);
    expect(rendered, isNotNull);
    final pixel = rendered!.getPixel(0, 0);
    expect(pixel.aNormalized, 1);
    expect(pixel.r.toInt(), 255);
    expect(pixel.g.toInt(), 255);
    expect(pixel.b.toInt(), 255);
  });
}
