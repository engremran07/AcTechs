import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';
import 'package:ac_techs/features/import/mapping/mapping_validator.dart';
import 'package:ac_techs/features/import/presentation/import_strings.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Wizard step 2: map every detected spreadsheet column to an [ImportField]
/// and optionally remember the layout as a per-company preset.
class ImportMappingStep extends StatelessWidget {
  const ImportMappingStep({
    super.key,
    required this.sheet,
    required this.mapping,
    required this.validation,
    required this.appliedPreset,
    required this.savePreset,
    required this.presetNameController,
    required this.onFieldChanged,
    required this.onSavePresetChanged,
  });

  final ScannedSheet sheet;
  final Map<int, ImportField?> mapping;
  final MappingValidation validation;
  final ImportPreset? appliedPreset;
  final bool savePreset;
  final TextEditingController presetNameController;
  final void Function(int column, ImportField? field) onFieldChanged;
  final ValueChanged<bool> onSavePresetChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final preset = appliedPreset;
    return ListView(
      key: const ValueKey('import-mapping-scroll'),
      padding: const EdgeInsetsDirectional.all(ArcticSpacing.lg),
      children: [
        Text(
          l.importMappingHint,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: ArcticSpacing.lg),
        if (preset != null && preset.name.isNotEmpty)
          ArcticCard(
            child: Row(
              children: [
                Icon(Icons.bookmark_rounded, color: theme.colorScheme.primary),
                const SizedBox(width: ArcticSpacing.md),
                Expanded(child: Text(l.importPresetApplied(preset.name))),
              ],
            ),
          ),
        if (validation.issues.isNotEmpty)
          ArcticCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final issue in validation.issues)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: ArcticSpacing.xs,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          issue.isError
                              ? Icons.error_outline_rounded
                              : Icons.warning_amber_rounded,
                          size: ArcticSpacing.lg,
                          color: issue.isError
                              ? theme.colorScheme.error
                              : ArcticTheme.arcticWarning,
                        ),
                        const SizedBox(width: ArcticSpacing.sm),
                        Expanded(child: Text(mappingIssueLabel(l, issue))),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        for (var column = 0; column < sheet.headers.length; column++)
          _columnCard(context, column),
        const SizedBox(height: ArcticSpacing.sm),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.importSavePreset),
          value: savePreset,
          onChanged: onSavePresetChanged,
        ),
        if (savePreset)
          TextField(
            controller: presetNameController,
            decoration: InputDecoration(labelText: l.importPresetNameLabel),
          ),
      ],
    );
  }

  Widget _columnCard(BuildContext context, int column) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final samples = <String>[
      for (final row in sheet.sampleRows.take(5))
        if (column < row.length && row[column].trim().isNotEmpty)
          NumeralNormalizer.normalizeForDisplay(row[column].trim()),
    ];
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(sheet.headers[column], style: theme.textTheme.titleSmall),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            l.importColumnExamples,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
          if (samples.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.xs),
            for (final sample in samples)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  bottom: ArcticSpacing.xs,
                ),
                child: Text(
                  sample,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
          ] else
            Text(
              l.importColumnNoExamples,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          const SizedBox(height: ArcticSpacing.md),
          DropdownButtonFormField<ImportField?>(
            key: ValueKey('import-column-$column-${mapping[column]?.key}'),
            initialValue: mapping[column],
            isExpanded: true,
            hint: Text(l.importIgnoreColumn),
            items: [
              DropdownMenuItem<ImportField?>(child: Text(l.importIgnoreColumn)),
              for (final field in ImportField.values)
                DropdownMenuItem<ImportField?>(
                  value: field,
                  child: Text(importFieldLabel(l, field)),
                ),
            ],
            onChanged: (field) => onFieldChanged(column, field),
          ),
        ],
      ),
    );
  }
}
