import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

import 'package:ac_techs/core/utils/base64_image_codec.dart';
import 'package:ac_techs/features/settings/presentation/branding_logo_processor.dart';

Uint8List _opaqueJpegSource({int width = 8, int height = 8}) {
  final image = img.Image(width: width, height: height);
  img.fill(image, color: img.ColorRgb8(10, 120, 200));
  return Uint8List.fromList(img.encodePng(image));
}

Uint8List _transparentPngSource({int width = 8, int height = 8}) {
  final image = img.Image(width: width, height: height, numChannels: 4);
  img.fill(image, color: img.ColorRgba8(10, 120, 200, 128));
  return Uint8List.fromList(img.encodePng(image));
}

Uint8List _decode(BrandingLogoResult result) {
  expect(result, isA<BrandingLogoEncoded>());
  final base64 = (result as BrandingLogoEncoded).base64;
  expect(base64, isNotEmpty);
  expect(base64.length, lessThanOrEqualTo(kBrandingLogoMaxEncodedChars));
  return Base64ImageCodec.decode(base64);
}

void main() {
  test('opaque images are encoded as JPEG', () {
    final bytes = _decode(processBrandingLogo(_opaqueJpegSource()));
    expect(bytes[0], 0xFF);
    expect(bytes[1], 0xD8);
  });

  test('images with transparency are encoded as PNG', () {
    final bytes = _decode(processBrandingLogo(_transparentPngSource()));
    expect(bytes[0], 0x89);
    expect(bytes[1], 0x50);
    expect(bytes[2], 0x4E);
    expect(bytes[3], 0x47);
  });

  test('fully opaque images with an alpha channel still use JPEG', () {
    final image = img.Image(width: 8, height: 8, numChannels: 4);
    img.fill(image, color: img.ColorRgba8(10, 120, 200, 255));
    final source = Uint8List.fromList(img.encodePng(image));

    final bytes = _decode(processBrandingLogo(source));
    expect(bytes[0], 0xFF);
    expect(bytes[1], 0xD8);
  });

  test('large images are resized to fit within 512x512', () {
    final bytes = _decode(
      processBrandingLogo(_opaqueJpegSource(width: 1024, height: 256)),
    );
    final resized = img.decodeImage(bytes);
    expect(resized, isNotNull);
    expect(resized!.width, 512);
    expect(resized.height, 128);
  });

  test('small images keep their dimensions', () {
    final bytes = _decode(
      processBrandingLogo(_opaqueJpegSource(width: 40, height: 24)),
    );
    final resized = img.decodeImage(bytes);
    expect(resized!.width, 40);
    expect(resized.height, 24);
  });

  test('returns too-large when the cap is exceeded after compression', () {
    final result = processBrandingLogo(
      _opaqueJpegSource(),
      maxEncodedChars: 10,
    );
    expect(result, isA<BrandingLogoTooLarge>());
  });

  test('returns unreadable for non-image bytes', () {
    final result = processBrandingLogo(Uint8List.fromList([0, 1, 2, 3]));
    expect(result, isA<BrandingLogoUnreadable>());
  });
}
