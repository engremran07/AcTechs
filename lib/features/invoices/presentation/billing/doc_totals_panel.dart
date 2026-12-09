import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_kind.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Document money summary. Figures are passed in pre-computed (live totals
/// come from `InvoiceMath.compute`, saved documents from their stored fields);
/// this panel never does arithmetic of its own.
class DocTotalsPanel extends StatelessWidget {
  const DocTotalsPanel({
    super.key,
    required this.showVat,
    required this.subtotal,
    required this.discountTotal,
    required this.taxableAmount,
    required this.vatAmount,
    required this.total,
    this.amountPaid,
    this.balanceDue,
    this.errorText,
  });

  final bool showVat;
  final double subtotal;
  final double discountTotal;
  final double taxableAmount;
  final double vatAmount;
  final double total;
  final double? amountPaid;
  final double? balanceDue;

  /// Replaces the figures with a validation hint when the live lines are
  /// not computable yet.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final palette = StatusPalette.of(context);
    if (errorText != null) {
      return ArcticCard(
        child: Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: palette.warning),
            const SizedBox(width: ArcticSpacing.md),
            Expanded(
              child: Text(errorText!, style: theme.textTheme.bodyMedium),
            ),
          ],
        ),
      );
    }
    return ArcticCard(
      child: Column(
        children: [
          _row(theme, l10n.billingSubtotal, docMoney(subtotal)),
          if (discountTotal > 0)
            _row(theme, l10n.billingDiscountTotal, docMoney(discountTotal)),
          if (showVat) ...[
            _row(theme, l10n.billingTaxableAmount, docMoney(taxableAmount)),
            _row(theme, l10n.billingVatAmount, docMoney(vatAmount)),
          ],
          const Divider(height: ArcticSpacing.lg),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: ArcticSpacing.xs),
            child: Row(
              children: [
                Expanded(
                  child: Text(l10n.total, style: theme.textTheme.titleMedium),
                ),
                Text(
                  docMoney(total),
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.primary,
                  ),
                ),
              ],
            ),
          ),
          if (amountPaid != null)
            _row(theme, l10n.billingAmountPaid, docMoney(amountPaid!)),
          if (balanceDue != null)
            _row(theme, l10n.billingBalanceDue, docMoney(balanceDue!)),
        ],
      ),
    );
  }

  Widget _row(ThemeData theme, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ArcticSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Text(value, style: theme.textTheme.bodyMedium),
        ],
      ),
    );
  }
}
