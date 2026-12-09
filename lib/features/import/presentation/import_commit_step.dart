import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/import/providers/import_mapping_providers.dart';
import 'package:ac_techs/features/import/staging/import_commit_service.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Wizard step 4: commit progress, the batch summary, and rollback of this
/// or any recent import batch.
class ImportCommitStep extends ConsumerWidget {
  const ImportCommitStep({
    super.key,
    required this.committing,
    required this.progress,
    required this.result,
    required this.rolledBackIds,
    required this.rollbackBusyId,
    required this.onCancelCommit,
    required this.onResume,
    required this.onRollback,
    required this.onStartNew,
  });

  final bool committing;
  final ImportProgress? progress;
  final ImportCommitResult? result;
  final Set<String> rolledBackIds;
  final String rollbackBusyId;
  final VoidCallback onCancelCommit;
  final VoidCallback onResume;
  final ValueChanged<ImportBatch> onRollback;
  final VoidCallback onStartNew;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: AppScaffoldBody.listPadding(
        context,
        padding: const EdgeInsets.all(ArcticSpacing.lg),
      ),
      children: [
        if (committing)
          _progressCard(context)
        else if (result != null) ...[
          _summaryCard(context),
          const SizedBox(height: ArcticSpacing.sm),
          FilledButton.icon(
            onPressed: onStartNew,
            icon: const Icon(Icons.restart_alt_rounded),
            label: Text(l.importStartNew),
          ),
          const SizedBox(height: ArcticSpacing.xl),
        ],
        Text(l.importRecentTitle, style: theme.textTheme.titleSmall),
        const SizedBox(height: ArcticSpacing.md),
        ..._recentBatches(context, ref),
      ],
    );
  }

  Widget _progressCard(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final p = progress;
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          LinearProgressIndicator(value: p?.fraction),
          const SizedBox(height: ArcticSpacing.md),
          Text(
            l.importCommitProgress('${p?.processed ?? 0}', p?.total ?? 0),
            style: theme.textTheme.bodyMedium,
          ),
          const SizedBox(height: ArcticSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: OutlinedButton.icon(
              onPressed: onCancelCommit,
              icon: const Icon(Icons.stop_circle_outlined),
              label: Text(l.importCommitCancel),
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryCard(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final outcome = result!;
    final batch = outcome.batch;
    final rolledBack = batch.rolledBack || rolledBackIds.contains(batch.id);
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.check_circle_rounded,
                color: ArcticTheme.arcticSuccess,
              ),
              const SizedBox(width: ArcticSpacing.md),
              Expanded(
                child: Text(
                  l.importCommitDone(batch.importedCount),
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ],
          ),
          if (batch.id.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importBatchLabel(batch.id),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          if (outcome.skippedRowNumbers.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importCommitSkippedDuplicates(outcome.skippedRowNumbers.length),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (outcome.cancelled) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importCommitCancelled(batch.importedCount),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (outcome.capReached) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importCommitCapReached(outcome.remainingRows),
              style: theme.textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: ArcticSpacing.md),
          Wrap(
            spacing: ArcticSpacing.sm,
            runSpacing: ArcticSpacing.sm,
            children: [
              if (!outcome.isComplete && !outcome.capReached && !rolledBack)
                FilledButton.tonal(
                  onPressed: onResume,
                  child: Text(l.importCommitResume),
                ),
              if (batch.canRollback && !rolledBack)
                OutlinedButton(
                  onPressed: rollbackBusyId.isEmpty
                      ? () => onRollback(batch)
                      : null,
                  child: Text(l.importRollbackAction),
                ),
              if (rolledBack) Chip(label: Text(l.importBatchRolledBack)),
            ],
          ),
        ],
      ),
    );
  }

  List<Widget> _recentBatches(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final locale = Localizations.localeOf(context).languageCode;
    final recent = ref.watch(recentImportBatchesProvider);
    return recent.when(
      loading: () => const [ArcticShimmer(height: 72, count: 2)],
      error: (error, _) => [
        ErrorCard(
          exception: error is AppException
              ? error
              : NetworkException.syncFailed(),
          locale: locale,
          onRetry: () => ref.invalidate(recentImportBatchesProvider),
        ),
      ],
      data: (batches) {
        if (batches.isEmpty) {
          return [
            Text(
              l.importRecentEmpty,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ];
        }
        return [for (final batch in batches) _batchCard(context, batch)];
      },
    );
  }

  Widget _batchCard(BuildContext context, ImportBatch batch) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final rolledBack = batch.rolledBack || rolledBackIds.contains(batch.id);
    final busy = rollbackBusyId == batch.id;
    return ArcticCard(
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  batch.fileName.isNotEmpty ? batch.fileName : batch.id,
                  style: theme.textTheme.titleSmall,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: ArcticSpacing.xs),
                Text(
                  '${batch.companyName} · '
                  '${l.importCommitDone(batch.importedCount)} · '
                  '${AppFormatters.date(batch.createdAt)}',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: ArcticSpacing.md),
          if (busy)
            const SizedBox(
              width: ArcticSpacing.xl,
              height: ArcticSpacing.xl,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (rolledBack)
            Chip(label: Text(l.importBatchRolledBack))
          else if (batch.canRollback)
            TextButton(
              onPressed: rollbackBusyId.isEmpty
                  ? () => onRollback(batch)
                  : null,
              child: Text(l.importRollbackAction),
            ),
        ],
      ),
    );
  }
}
