import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_kind.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// One sales document row on the billing list.
class DocListTile extends StatelessWidget {
  const DocListTile({
    super.key,
    required this.invoice,
    this.onTap,
    this.onActions,
  });

  final InvoiceModel invoice;
  final VoidCallback? onTap;
  final VoidCallback? onActions;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final kindLabel = docKindLabel(l10n, invoice.kind);
    final title = invoice.number.isNotEmpty ? invoice.number : kindLabel;
    final customer = invoice.customerName.isNotEmpty
        ? invoice.customerName
        : invoice.customerNameAr.isNotEmpty
        ? invoice.customerNameAr
        : l10n.billingWalkInCustomer;
    final date = AppFormatters.date(invoice.issueDate ?? invoice.createdAt);
    final subtle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ArcticCard(
      onTap: onTap,
      onLongPress: onActions,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: ArcticRadius.mdAll,
            ),
            child: Icon(
              docKindIcon(invoice.kind),
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: ArcticSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleSmall,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: ArcticSpacing.xs),
                if (invoice.number.isNotEmpty)
                  Text(
                    kindLabel,
                    style: subtle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                Text(
                  date.isEmpty ? customer : '$customer • $date',
                  style: subtle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: ArcticSpacing.md),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(docMoney(invoice.total), style: theme.textTheme.titleSmall),
              const SizedBox(height: ArcticSpacing.xs),
              DocStatusPill(status: invoice.status),
            ],
          ),
          if (onActions != null)
            IconButton(
              tooltip: l10n.customerInvoiceActions,
              onPressed: onActions,
              icon: const Icon(Icons.more_vert_rounded),
            ),
        ],
      ),
    );
  }
}
