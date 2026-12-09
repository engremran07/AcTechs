import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/base64_image_codec.dart';

/// Renders a Base64 business logo (raster or SVG) inside a rounded tile,
/// falling back to a storefront icon when the value is empty or unreadable.
class BrandingLogoPreview extends StatelessWidget {
  const BrandingLogoPreview({
    super.key,
    required this.logoBase64,
    this.size = 48,
  });

  final String logoBase64;
  final double size;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bytes = Base64ImageCodec.tryDecodeBytes(logoBase64);

    Widget child;
    if (bytes == null) {
      child = Icon(Icons.storefront_rounded, color: scheme.primary);
    } else if (Base64ImageCodec.tryDecodeSvgBytes(bytes) != null) {
      child = SvgPicture.memory(bytes, fit: BoxFit.contain);
    } else {
      child = Image.memory(
        bytes,
        fit: BoxFit.contain,
        gaplessPlayback: true,
        errorBuilder: (_, _, _) =>
            Icon(Icons.broken_image_outlined, color: scheme.onSurfaceVariant),
      );
    }

    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(ArcticSpacing.xs),
      decoration: BoxDecoration(
        color: scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(ArcticRadius.md),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}
