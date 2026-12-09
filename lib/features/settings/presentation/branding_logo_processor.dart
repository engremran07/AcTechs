import 'dart:math' as math;
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import 'package:ac_techs/core/utils/base64_image_codec.dart';

/// Hard cap for the encoded logo string. Firestore rules allow 300k chars;
/// staying well under keeps the branding document free-tier friendly.
const int kBrandingLogoMaxEncodedChars = 200000;

/// Longest edge of the stored logo after client-side resizing.
const int kBrandingLogoMaxDimension = 512;

/// Returns raw image bytes picked by the user, or null when cancelled.
typedef BrandingLogoBytesPicker = Future<Uint8List?> Function();

/// Picks logo bytes from the gallery; tests override this with fake bytes.
final brandingLogoBytesPickerProvider = Provider<BrandingLogoBytesPicker>((
  ref,
) {
  return () async {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      // Pre-shrink on the platform side to bound decode memory; the processor
      // still enforces the final 512x512 fit.
      maxWidth: 1600,
      maxHeight: 1600,
    );
    return file?.readAsBytes();
  };
});

/// Formats picked bytes into a stored Base64 string; tests override outcomes.
typedef BrandingLogoProcess = BrandingLogoResult Function(Uint8List bytes);

final brandingLogoProcessorProvider = Provider<BrandingLogoProcess>(
  (ref) => processBrandingLogo,
);

/// Outcome of client-side logo formatting.
sealed class BrandingLogoResult {
  const BrandingLogoResult();
}

/// The logo was formatted successfully; [base64] is ready to persist.
class BrandingLogoEncoded extends BrandingLogoResult {
  const BrandingLogoEncoded(this.base64);

  final String base64;
}

/// The picked file is not a decodable raster image.
class BrandingLogoUnreadable extends BrandingLogoResult {
  const BrandingLogoUnreadable();
}

/// Even after resize and compression the encoded string exceeds the cap.
class BrandingLogoTooLarge extends BrandingLogoResult {
  const BrandingLogoTooLarge();
}

/// Intelligently formats a picked logo: decodes, bakes the EXIF orientation,
/// resizes to fit within [kBrandingLogoMaxDimension] square, then encodes PNG
/// when the image uses transparency (JPEG quality 85 otherwise) and returns
/// the Base64 string, capped at [maxEncodedChars].
BrandingLogoResult processBrandingLogo(
  Uint8List bytes, {
  int maxEncodedChars = kBrandingLogoMaxEncodedChars,
}) {
  img.Image? decoded;
  try {
    decoded = img.decodeImage(bytes);
  } catch (_) {
    decoded = null;
  }
  if (decoded == null) return const BrandingLogoUnreadable();

  var image = img.bakeOrientation(decoded);
  if (image.width > kBrandingLogoMaxDimension ||
      image.height > kBrandingLogoMaxDimension) {
    final scale = math.min(
      kBrandingLogoMaxDimension / image.width,
      kBrandingLogoMaxDimension / image.height,
    );
    image = img.copyResize(
      image,
      width: math.max(1, (image.width * scale).round()),
      height: math.max(1, (image.height * scale).round()),
      interpolation: img.Interpolation.average,
    );
  }

  final encodedBytes = _hasTransparency(image)
      ? img.encodePng(image)
      : img.encodeJpg(image, quality: 85);
  final base64 = Base64ImageCodec.encode(encodedBytes);
  if (base64.length > maxEncodedChars) return const BrandingLogoTooLarge();
  return BrandingLogoEncoded(base64);
}

bool _hasTransparency(img.Image image) {
  if (!image.hasAlpha) return false;
  for (final pixel in image) {
    if (pixel.aNormalized < 1.0) return true;
  }
  return false;
}
