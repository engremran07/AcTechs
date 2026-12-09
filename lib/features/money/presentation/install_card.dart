import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// One AC installation record: per-type `share/total` counts, note and date.
/// Tap or the edit button opens the edit sheet; delete archives the record.
class InstallCard extends StatelessWidget {
  const InstallCard({
    super.key,
    required this.install,
    required this.onEdit,
    required this.onArchive,
  });

  final AcInstallModel install;
  final VoidCallback onEdit;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return ArcticCard(
      onTap: onEdit,
      margin: const EdgeInsets.only(bottom: ArcticSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppFormatters.date(install.date),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              IconButton(
                tooltip: l.editEntry,
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  color: ArcticTheme.arcticBlue,
                  size: 20,
                ),
              ),
              IconButton(
                tooltip: l.delete,
                onPressed: onArchive,
                icon: const Icon(
                  Icons.delete_outline_rounded,
                  color: ArcticTheme.arcticError,
                  size: 20,
                ),
              ),
            ],
          ),
          if (install.splitTotal > 0 || install.splitShare > 0)
            _TypeRow(
              label: l.splitAcLabel,
              share: install.splitShare,
              total: install.splitTotal,
            ),
          if (install.windowTotal > 0 || install.windowShare > 0)
            _TypeRow(
              label: l.windowAcLabel,
              share: install.windowShare,
              total: install.windowTotal,
            ),
          if (install.freestandingTotal > 0 || install.freestandingShare > 0)
            _TypeRow(
              label: l.freestandingAcLabel,
              share: install.freestandingShare,
              total: install.freestandingTotal,
            ),
          const SizedBox(height: ArcticSpacing.sm),
          Row(
            children: [
              Expanded(
                child: Text(
                  l.invoiceUnitsLabel(install.totalInvoiceUnits),
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: ArcticTheme.arcticTextSecondary,
                  ),
                ),
              ),
              Text(
                '${l.yourShare}: ${install.totalPersonalUnits}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ArcticTheme.arcticBlue,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (install.note.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.xs),
              child: Text(
                install.note,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ArcticTheme.arcticTextSecondary,
                ),
              ),
            ),
          if (install.technicianName.isNotEmpty)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.xs),
              child: Text(
                install.technicianName,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: ArcticTheme.arcticTextSecondary,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TypeRow extends StatelessWidget {
  const _TypeRow({
    required this.label,
    required this.share,
    required this.total,
  });

  final String label;
  final int share;
  final int total;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: ArcticSpacing.xs),
      child: Row(
        children: [
          Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
          Text(
            '$share/$total',
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
