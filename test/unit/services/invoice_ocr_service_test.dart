import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ac_techs/core/services/invoice_ocr_service.dart';

void main() {
  setUp(() {
    debugDefaultTargetPlatformOverride = TargetPlatform.windows;
  });

  tearDown(() {
    debugDefaultTargetPlatformOverride = null;
  });

  test('returns unsupported without invoking native OCR off mobile', () async {
    final service = InvoiceOcrService();

    final result = await service.scan(source: InvoiceImageSource.gallery);

    expect(result.status, InvoiceOcrStatus.unsupported);
    await service.dispose();
  });

  test('disposes safely when the native OCR plugin is unavailable', () async {
    final service = InvoiceOcrService();

    await expectLater(service.dispose(), completes);
  });
}
