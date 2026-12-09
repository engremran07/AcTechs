import 'dart:typed_data';

import 'package:ac_techs/core/utils/base64_image_codec.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Base64ImageCodec', () {
    test('round-trips image bytes', () {
      final bytes = Uint8List.fromList([0, 1, 127, 255]);

      expect(Base64ImageCodec.decode(Base64ImageCodec.encode(bytes)), bytes);
    });

    test('returns null for empty or malformed encoded bytes', () {
      expect(Base64ImageCodec.tryDecodeBytes(' \n '), isNull);
      expect(Base64ImageCodec.tryDecodeBytes('not base64'), isNull);
    });

    test('accepts SVG text and rejects empty, non-SVG, or invalid UTF-8', () {
      final svg = Uint8List.fromList('<svg viewBox="0 0 1 1"/>'.codeUnits);

      expect(Base64ImageCodec.tryDecodeSvgBytes(svg), startsWith('<svg'));
      expect(Base64ImageCodec.tryDecodeSvgBytes(Uint8List(0)), isNull);
      expect(
        Base64ImageCodec.tryDecodeSvgBytes(
          Uint8List.fromList('plain text'.codeUnits),
        ),
        isNull,
      );
      expect(
        Base64ImageCodec.tryDecodeSvgBytes(Uint8List.fromList([255])),
        isNull,
      );
    });

    test('checks the recommended logo size boundary', () {
      expect(
        Base64ImageCodec.isWithinRecommendedLogoLimit(
          Uint8List(Base64ImageCodec.recommendedMaxLogoBytes),
        ),
        isTrue,
      );
      expect(
        Base64ImageCodec.isWithinRecommendedLogoLimit(
          Uint8List(Base64ImageCodec.recommendedMaxLogoBytes + 1),
        ),
        isFalse,
      );
    });
  });
}
