import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pdf/widgets.dart' as pw;

import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// ZATCA Phase 1 QR code of a VAT document. The payload is the stored
/// Base64 TLV built by `ZatcaTlv` when the document was issued; this widget
/// only renders it, on a light tile so scanners read it in the dark theme.
class DocQrSection extends StatelessWidget {
  const DocQrSection({super.key, required this.qrBase64});

  final String qrBase64;

  static const double _size = 180;

  @override
  Widget build(BuildContext context) {
    final svg = _svg();
    if (svg == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.billingQrTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: ArcticSpacing.md),
          Center(
            child: Container(
              padding: const EdgeInsets.all(ArcticSpacing.md),
              decoration: BoxDecoration(
                color: ArcticTheme.lightSurface,
                borderRadius: ArcticRadius.mdAll,
              ),
              child: SvgPicture.string(svg, width: _size, height: _size),
            ),
          ),
        ],
      ),
    );
  }

  String? _svg() {
    if (qrBase64.trim().isEmpty) return null;
    try {
      return pw.Barcode.qrCode().toSvg(qrBase64, width: _size, height: _size);
    } on Object {
      return null;
    }
  }
}
