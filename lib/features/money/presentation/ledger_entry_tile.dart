import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// One earning (In) or expense (Out) row in the daily ledger. Tap or the edit
/// button opens the edit sheet; swipe end-to-start or the delete button
/// archives the entry.
class LedgerEntryTile extends StatelessWidget {
  const LedgerEntryTile({
    super.key,
    required this.id,
    required this.isEarning,
    required this.category,
    required this.amount,
    required this.note,
    this.isHome = false,
    this.technicianName = '',
    required this.onEdit,
    required this.onArchive,
  });

  final String id;
  final bool isEarning;
  final String category;
  final double amount;
  final String note;
  final bool isHome;
  final String technicianName;
  final VoidCallback onEdit;
  final VoidCallback onArchive;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final color = isEarning
        ? ArcticTheme.arcticSuccess
        : ArcticTheme.arcticError;
    return Dismissible(
      key: ValueKey(id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onArchive(),
      background: Container(
        margin: const EdgeInsets.only(bottom: ArcticSpacing.sm),
        decoration: BoxDecoration(
          color: ArcticTheme.arcticError,
          borderRadius: ArcticRadius.lgAll,
        ),
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsetsDirectional.only(end: ArcticSpacing.lg),
        child: Icon(Icons.delete_rounded, color: theme.colorScheme.onError),
      ),
      child: ArcticCard(
        onTap: onEdit,
        margin: const EdgeInsets.only(bottom: ArcticSpacing.sm),
        padding: const EdgeInsets.all(ArcticSpacing.md),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                borderRadius: ArcticRadius.smAll,
              ),
              child: Icon(
                isEarning
                    ? Icons.arrow_downward_rounded
                    : Icons.arrow_upward_rounded,
                color: color,
                size: 20,
              ),
            ),
            const SizedBox(width: ArcticSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    translateCategory(category, l),
                    style: theme.textTheme.titleSmall,
                  ),
                  if (note.isNotEmpty)
                    Text(
                      note,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: ArcticTheme.arcticTextSecondary,
                      ),
                    ),
                  if (technicianName.isNotEmpty)
                    Text(
                      technicianName,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: ArcticTheme.arcticTextSecondary,
                      ),
                    ),
                  if (isHome)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(
                        top: ArcticSpacing.xs,
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: ArcticSpacing.sm,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: ArcticTheme.arcticBlue.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          l.homeExpenses,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: ArcticTheme.arcticBlue,
                          ),
                        ),
                      ),
                    ),
                ],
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
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                alignment: AlignmentDirectional.centerEnd,
                child: Text(
                  '${isEarning ? '+' : '-'} ${AppFormatters.currency(amount)}',
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
