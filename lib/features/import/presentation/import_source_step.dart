import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/company_selector_field.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';
import 'package:ac_techs/features/jobs/presentation/job_type_selector.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Wizard step 1: pick the company the file belongs to and the Excel file
/// (plus the worksheet when the workbook has several).
class ImportSourceStep extends StatelessWidget {
  const ImportSourceStep({
    super.key,
    required this.company,
    required this.onCompanyChanged,
    required this.fileName,
    required this.sheets,
    required this.scanResult,
    required this.sheet,
    required this.selectedSheetNames,
    required this.loadingFile,
    required this.onPickFile,
    required this.onSheetChanged,
    required this.onSelectedSheetNamesChanged,
    required this.jobType,
    required this.onJobTypeChanged,
    this.ingestionDate,
  });

  final CompanyModel? company;
  final ValueChanged<CompanyModel?> onCompanyChanged;
  final String? fileName;
  final List<ScannedSheet> sheets;
  final WorkbookScanResult? scanResult;
  final ScannedSheet? sheet;
  final Set<String> selectedSheetNames;
  final bool loadingFile;
  final VoidCallback onPickFile;
  final ValueChanged<ScannedSheet?> onSheetChanged;
  final ValueChanged<Set<String>> onSelectedSheetNamesChanged;
  final JobType jobType;
  final ValueChanged<JobType> onJobTypeChanged;
  final DateTime? ingestionDate;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return ListView(
      padding: const EdgeInsetsDirectional.all(ArcticSpacing.lg),
      children: [
        Text(
          l.importSourceHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: ArcticSpacing.lg),
        CompanySelectorField(
          selectedCompanyId: company?.id,
          onChanged: onCompanyChanged,
          labelText: l.selectCompany,
        ),
        const SizedBox(height: ArcticSpacing.lg),
        JobTypeSelector(value: jobType, onChanged: onJobTypeChanged),
        const SizedBox(height: ArcticSpacing.md),
        Text(l.importAllocationHint),
        const SizedBox(height: ArcticSpacing.md),
        Text(l.importPaymentSeparate),
        if (ingestionDate != null) ...[
          const SizedBox(height: ArcticSpacing.md),
          Text(l.importTodayDateHint),
        ],
        const SizedBox(height: ArcticSpacing.lg),
        ArcticCard(child: _fileSection(context, l, theme)),
      ],
    );
  }

  Widget _fileSection(
    BuildContext context,
    AppLocalizations l,
    ThemeData theme,
  ) {
    if (loadingFile) {
      return const Padding(
        padding: EdgeInsetsDirectional.all(ArcticSpacing.lg),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (fileName == null) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(
            Icons.upload_file_rounded,
            size: ArcticSpacing.xxl,
            color: theme.colorScheme.primary,
          ),
          const SizedBox(height: ArcticSpacing.md),
          FilledButton.icon(
            onPressed: onPickFile,
            icon: const Icon(Icons.table_chart_outlined),
            label: Text(l.uploadExcel),
          ),
        ],
      );
    }
    final selected = sheet;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Icon(Icons.table_chart_rounded, color: theme.colorScheme.primary),
            const SizedBox(width: ArcticSpacing.md),
            Expanded(
              child: Text(
                fileName!,
                style: theme.textTheme.titleSmall,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        if (sheets.length > 1) ...[
          const SizedBox(height: ArcticSpacing.lg),
          Text(l.importSheetLabel, style: theme.textTheme.titleSmall),
          for (final s in sheets)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: selectedSheetNames.contains(s.sheetName),
              onChanged: (selected) {
                final next = <String>{...selectedSheetNames};
                if (selected ?? false) {
                  next.add(s.sheetName);
                } else {
                  next.remove(s.sheetName);
                }
                onSelectedSheetNamesChanged(next);
              },
              title: Text(s.sheetName, overflow: TextOverflow.ellipsis),
            ),
          DropdownButtonFormField<String>(
            key: ValueKey('import-sheet-${selected?.sheetName ?? ''}'),
            initialValue: selected?.sheetName,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.importSheetLabel),
            items: [
              for (final s in sheets)
                DropdownMenuItem<String>(
                  value: s.sheetName,
                  child: Text(s.sheetName, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (name) {
              for (final s in sheets) {
                if (s.sheetName == name) {
                  onSheetChanged(s);
                  return;
                }
              }
            },
          ),
        ],
        if (selected != null) ...[
          const SizedBox(height: ArcticSpacing.md),
          Text(
            l.importSheetRowCount(selected.totalRows),
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (selected.formulaCells.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importScanFormulaCells(selected.formulaCells.length),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          if (selected.repeatedHeaderRows.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importScanRepeatedHeaders(selected.repeatedHeaderRows.length),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
          if (selected.rowsWithExtraValues.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importScanExtraValues(selected.rowsWithExtraValues.length),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
        if (scanResult != null) ...[
          const SizedBox(height: ArcticSpacing.md),
          Text(
            l.importScanVisibilityUnavailable,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.tertiary,
            ),
          ),
          if (scanResult!.emptySheetNames.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importScanEmptySheets(scanResult!.emptySheetNames.length),
              style: theme.textTheme.bodySmall,
            ),
            Text(
              l.importScanEmptySheetNames(
                scanResult!.emptySheetNames
                    .map(NumeralNormalizer.normalizeForDisplay)
                    .join(', '),
              ),
              style: theme.textTheme.bodySmall,
            ),
          ],
          if (scanResult!.sheetsWithoutHeaders.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(
              l.importScanNoHeaderSheets(
                scanResult!.sheetsWithoutHeaders.length,
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
            Text(
              l.importScanNoHeaderSheetNames(
                scanResult!.sheetsWithoutHeaders
                    .map(NumeralNormalizer.normalizeForDisplay)
                    .join(', '),
              ),
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.error,
              ),
            ),
          ],
        ],
        const SizedBox(height: ArcticSpacing.md),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            onPressed: onPickFile,
            icon: const Icon(Icons.refresh_rounded),
            label: Text(l.importReplaceFile),
          ),
        ),
      ],
    );
  }
}
