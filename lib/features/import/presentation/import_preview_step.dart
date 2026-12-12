import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/features/import/presentation/import_strings.dart';
import 'package:ac_techs/features/import/staging/duplicate_detector.dart';
import 'package:ac_techs/features/import/staging/import_staging_service.dart';
import 'package:ac_techs/features/import/staging/technician_matcher.dart';
import 'package:ac_techs/features/import/staging/write_budget.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart';

const int _maxIssueRows = 30;

/// Wizard step 3: staged counts, write-budget note, technician matching
/// decisions and per-row problems, reviewed before anything is written.
class ImportPreviewStep extends StatelessWidget {
  const ImportPreviewStep({
    super.key,
    required this.staging,
    required this.staged,
    required this.scan,
    required this.estimate,
    required this.resolutions,
    required this.onResolutionChanged,
  });

  final bool staging;
  final StagedImport? staged;
  final DuplicateScan? scan;
  final ImportWriteEstimate? estimate;
  final List<TechnicianResolution> resolutions;
  final void Function(int index, TechnicianResolution updated)
  onResolutionChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final data = staged;
    if (staging || data == null) {
      return ListView(
        padding: const EdgeInsetsDirectional.all(ArcticSpacing.lg),
        children: [
          Text(
            l.importScanningFile,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: ArcticSpacing.lg),
          const ArcticShimmer(height: 72, count: 4),
        ],
      );
    }
    final counts = data.counts;
    final issueRows = [
      for (final row in data.rows)
        if (row.status != StagedStatus.ready) row,
    ];
    return ListView(
      padding: const EdgeInsetsDirectional.all(ArcticSpacing.lg),
      children: [
        Text(
          counts.importable > 0
              ? l.importRowsWillImport(counts.importable)
              : l.importNothingToImport,
          style: theme.textTheme.titleMedium,
        ),
        const SizedBox(height: ArcticSpacing.md),
        Wrap(
          spacing: ArcticSpacing.sm,
          runSpacing: ArcticSpacing.sm,
          children: [
            _countChip(l, StagedStatus.ready, counts.ready),
            _countChip(l, StagedStatus.warning, counts.warning),
            _countChip(l, StagedStatus.duplicate, counts.duplicate),
            _countChip(l, StagedStatus.invalid, counts.invalid),
            _countChip(l, StagedStatus.skipped, counts.skipped),
          ],
        ),
        const SizedBox(height: ArcticSpacing.lg),
        _controlTotalsCard(context, data),
        if (estimate != null) _budgetCard(context),
        if (resolutions.isNotEmpty) ...[
          Text(l.importTechniciansTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: ArcticSpacing.md),
          for (var i = 0; i < resolutions.length; i++)
            _resolutionCard(context, i),
          const SizedBox(height: ArcticSpacing.sm),
        ],
        if (issueRows.isNotEmpty) ...[
          Text(l.importIssuesTitle, style: theme.textTheme.titleSmall),
          const SizedBox(height: ArcticSpacing.md),
          for (final row in issueRows.take(_maxIssueRows))
            _issueCard(context, row),
          if (issueRows.length > _maxIssueRows)
            Text(
              l.importMoreIssues(issueRows.length - _maxIssueRows),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
        ],
      ],
    );
  }

  Widget _countChip(AppLocalizations l, StagedStatus status, int count) {
    if (count == 0) return const SizedBox.shrink();
    final color = stagedStatusColor(status);
    return Chip(
      avatar: Icon(Icons.circle, size: ArcticSpacing.md, color: color),
      label: Text('${stagedStatusLabel(l, status)} · $count'),
    );
  }

  Widget _controlTotalsCard(BuildContext context, StagedImport data) {
    final l = context.l10n;
    final jobs = [
      for (final row in data.rows)
        if (row.job != null) row.job!,
    ];
    int units(String type) => jobs
        .expand((job) => job.acUnits)
        .where((unit) => unit.type == type)
        .fold<int>(0, (sum, unit) => sum + unit.quantity);
    final bracket = jobs.fold<int>(
      0,
      (sum, job) => sum + (job.charges?.bracketCount ?? 0),
    );
    final delivery = jobs.fold<double>(
      0,
      (sum, job) => sum + (job.charges?.deliveryAmount ?? 0),
    );
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.importControlTotalsTitle,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          const SizedBox(height: ArcticSpacing.sm),
          Wrap(
            spacing: ArcticSpacing.lg,
            runSpacing: ArcticSpacing.sm,
            children: [
              Text('Rows · ${jobs.length}'),
              Text(
                '${l.importFieldSplitUnits} · ${units(AppConstants.unitTypeSplitAc)}',
              ),
              Text(
                '${l.importFieldWindowUnits} · ${units(AppConstants.unitTypeWindowAc)}',
              ),
              Text(
                '${l.importFieldFreestandingUnits} · ${units(AppConstants.unitTypeFreestandingAc)}',
              ),
              Text(
                '${l.importFieldUninstallUnits} · ${units(AppConstants.unitTypeUninstallOld)}',
              ),
              Text('${l.importFieldBracketCount} · $bracket'),
              Text(
                '${l.importFieldDeliveryAmount} · ${delivery.toStringAsFixed(2)}',
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _budgetCard(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final budget = estimate!;
    final duplicates = scan;
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            budget.exceedsGuideline
                ? l.importBudgetLarge(budget.total)
                : l.importBudgetOk(budget.total),
            style: theme.textTheme.bodyMedium,
          ),
          if (duplicates != null) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importBudgetChecked('${duplicates.checked}'),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            if (duplicates.capped)
              Text(
                l.importBudgetUnchecked(duplicates.unchecked),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ],
      ),
    );
  }

  Widget _resolutionCard(BuildContext context, int index) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final resolution = resolutions[index];
    final title = resolution.sourceName.isNotEmpty
        ? resolution.sourceName
        : resolution.sourcePhone;
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: theme.textTheme.titleSmall),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            l.importResolutionRows(resolution.rowCount),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (resolution.phone.trim().isEmpty) ...[
            const SizedBox(height: ArcticSpacing.xs),
            Text(
              l.importResolutionContactLaterHint,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
          const SizedBox(height: ArcticSpacing.md),
          DropdownButtonFormField<String>(
            key: ValueKey('import-resolution-${resolution.key}'),
            initialValue: _choiceOf(resolution),
            isExpanded: true,
            hint: Text(l.importResolutionUnassigned),
            items: [
              if (!resolution.isAmbiguous)
                DropdownMenuItem<String>(
                  value: 'create',
                  child: Text(l.importResolutionConfirmCreate),
                ),
              for (final candidate in resolution.candidates)
                DropdownMenuItem<String>(
                  value: 'existing:${candidate.id}',
                  child: Text(
                    '${l.importResolutionUseExisting} · ${candidate.name}',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              DropdownMenuItem<String>(
                value: 'unassigned',
                child: Text(l.importResolutionUnassigned),
              ),
            ],
            onChanged: (choice) => _applyChoice(index, resolution, choice),
          ),
        ],
      ),
    );
  }

  String? _choiceOf(TechnicianResolution resolution) {
    switch (resolution.action) {
      case TechnicianResolutionAction.createNew:
        return resolution.confirmed ? 'create' : null;
      case TechnicianResolutionAction.useExisting:
        final existing = resolution.existing;
        return existing == null ? null : 'existing:${existing.id}';
      case TechnicianResolutionAction.unassigned:
        return 'unassigned';
    }
  }

  void _applyChoice(
    int index,
    TechnicianResolution resolution,
    String? choice,
  ) {
    if (choice == null) return;
    if (choice == 'create') {
      onResolutionChanged(
        index,
        resolution.copyWith(
          action: TechnicianResolutionAction.createNew,
          confirmed: true,
        ),
      );
      return;
    }
    if (choice.startsWith('existing:')) {
      final id = choice.substring('existing:'.length);
      for (final candidate in resolution.candidates) {
        if (candidate.id == id) {
          onResolutionChanged(
            index,
            resolution.copyWith(
              action: TechnicianResolutionAction.useExisting,
              existing: candidate,
              confirmed: true,
            ),
          );
          return;
        }
      }
      return;
    }
    onResolutionChanged(
      index,
      resolution.copyWith(action: TechnicianResolutionAction.unassigned),
    );
  }

  Widget _issueCard(BuildContext context, StagedRow row) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final color = stagedStatusColor(row.status);
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l.importRowNumber(row.rowNumber),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              Text(
                stagedStatusLabel(l, row.status),
                style: theme.textTheme.labelMedium?.copyWith(color: color),
              ),
            ],
          ),
          for (final message in row.messages)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.xs),
              child: Text(
                stagedMessageLabel(l, message),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
