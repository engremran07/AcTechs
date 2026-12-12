import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Compact company label that includes both text and a stable tint.
class CompanyBadge extends StatelessWidget {
  const CompanyBadge({
    super.key,
    required this.companyId,
    required this.companyName,
  });

  final String companyId;
  final String companyName;

  String get _code {
    final words = companyName
        .trim()
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .toList(growable: false);
    if (words.isEmpty) return 'CO';
    final letters = words.take(3).map((word) => word[0]).join();
    return NumeralNormalizer.normalizeForDisplay(letters.toUpperCase());
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final hash = '$companyId\u0000$companyName'.codeUnits.fold<int>(
      0,
      (value, unit) => ((value << 5) - value + unit) & 0xffff,
    );
    final palette = <({Color background, Color foreground})>[
      (
        background: theme.colorScheme.primaryContainer,
        foreground: theme.colorScheme.onPrimaryContainer,
      ),
      (
        background: theme.colorScheme.secondaryContainer,
        foreground: theme.colorScheme.onSecondaryContainer,
      ),
      (
        background: theme.colorScheme.tertiaryContainer,
        foreground: theme.colorScheme.onTertiaryContainer,
      ),
    ];
    final colors = palette[hash % palette.length];
    return Container(
      constraints: const BoxConstraints(minWidth: 36, minHeight: 28),
      padding: const EdgeInsetsDirectional.symmetric(
        horizontal: ArcticSpacing.sm,
        vertical: ArcticSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.background,
        borderRadius: BorderRadius.circular(ArcticSpacing.sm),
      ),
      alignment: Alignment.center,
      child: Text(
        _code,
        style: theme.textTheme.labelSmall?.copyWith(
          color: colors.foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}
