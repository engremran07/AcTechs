import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/technician_picker.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart';
import 'package:ac_techs/features/jobs/presentation/share_unit_allocation.dart';

/// Mutable state for one technician row in the shared-install editor. The
/// screen owns the list; rows hold no controllers, so nothing to dispose.
class SubmitJobShareRowData {
  SubmitJobShareRowData({
    this.technicianId = '',
    this.technicianName = '',
    this.technicianPhone = '',
    Map<String, int>? unitsByType,
    this.bracketCount = 0,
  }) : unitsByType = {...?unitsByType};

  factory SubmitJobShareRowData.fromShare(TechnicianShare share) {
    return SubmitJobShareRowData(
      technicianId: share.technicianId,
      technicianName: share.technicianName,
      technicianPhone: share.technicianPhone,
      unitsByType: unitsByTypeOf(share.units),
      bracketCount: share.bracketCount,
    );
  }

  String technicianId;
  String technicianName;
  String technicianPhone;

  /// Units this technician takes, per AC type.
  final Map<String, int> unitsByType;
  int bracketCount;

  int get totalUnits => unitsByType.values.fold(0, (sum, qty) => sum + qty);

  TechnicianShare toShare() => TechnicianShare(
    technicianId: technicianId,
    technicianName: technicianName,
    technicianPhone: technicianPhone,
    units: [
      for (final entry in unitsByType.entries)
        if (entry.value > 0) AcUnit(type: entry.key, quantity: entry.value),
    ],
    bracketCount: bracketCount,
  );

  /// Change-tracking signature for the screen's unsaved-changes guard.
  String get signature {
    final units = unitsByType.entries
        .map((entry) => '${entry.key}=${entry.value}')
        .join('+');
    return '$technicianId:$units:$bracketCount';
  }
}

/// Units per AC type in [units], skipping non-positive quantities.
Map<String, int> unitsByTypeOf(List<AcUnit> units) {
  final result = <String, int>{};
  for (final unit in units) {
    if (unit.quantity > 0) {
      result[unit.type] = (result[unit.type] ?? 0) + unit.quantity;
    }
  }
  return result;
}

/// Units per AC type allocated across all [rows].
Map<String, int> allocatedUnitsByType(List<SubmitJobShareRowData> rows) =>
    unitsByTypeOf([for (final row in rows) ...row.toShare().units]);

/// The `technicianShares` payload for the job being saved.
List<TechnicianShare> buildTechnicianShares(List<SubmitJobShareRowData> rows) =>
    [for (final row in rows) row.toShare()];

/// First blocking problem with the share split, or null when it is valid.
/// Rows without a technician are reported by the picker's own validator.
String? sharesValidationHint(
  AppLocalizations l, {
  required List<SubmitJobShareRowData> rows,
  required Map<String, int> unitsByType,
}) {
  if (rows.length < 2) return l.sharedInstallMinTwo;
  final ids = rows
      .map((row) => row.technicianId)
      .where((id) => id.isNotEmpty)
      .toList(growable: false);
  if (ids.toSet().length != ids.length) return l.sharedInstallDuplicate;
  if (rows.any((row) => row.totalUnits <= 0)) return l.sharedInstallRowNoUnits;
  final allocated = allocatedUnitsByType(rows);
  final types = {...unitsByType.keys, ...allocated.keys};
  for (final type in types) {
    if ((allocated[type] ?? 0) != (unitsByType[type] ?? 0)) {
      return l.sharedInstallMismatchHint;
    }
  }
  return null;
}

/// "Shared install" switch plus the per-technician share editor shown when it
/// is on: one card per technician with per-type unit steppers and an optional
/// bracket count, followed by live remaining-per-type counters and the first
/// blocking validation hint. The parent owns [rows] and rebuilds on
/// [onChanged].
class SubmitJobSharesEditor extends StatelessWidget {
  const SubmitJobSharesEditor({
    super.key,
    required this.shared,
    required this.rows,
    required this.unitsByType,
    required this.enabled,
    required this.onSharedChanged,
    required this.onChanged,
  });

  final bool shared;
  final List<SubmitJobShareRowData> rows;

  /// Units entered on the invoice, per AC type.
  final Map<String, int> unitsByType;
  final bool enabled;
  final ValueChanged<bool> onSharedChanged;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final allocated = allocatedUnitsByType(rows);
    final hint = shared
        ? sharesValidationHint(l, rows: rows, unitsByType: unitsByType)
        : null;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SwitchListTile(
          key: const Key('submit-job-shared-toggle'),
          contentPadding: EdgeInsets.zero,
          title: Text(l.sharedInstall),
          subtitle: Text(l.sharedInstallHint),
          value: shared,
          onChanged: enabled ? onSharedChanged : null,
        ),
        if (shared) ...[
          const SizedBox(height: ArcticSpacing.sm),
          Text(l.sharedInstallWholeUnitsHint),
          TextButton.icon(
            key: const Key('submit-job-share-even'),
            onPressed: enabled && rows.length >= 2
                ? () {
                    final split = wholeUnitsPerTechnician(
                      unitsByType,
                      rows.length,
                    );
                    for (final row in rows) {
                      row.unitsByType
                        ..clear()
                        ..addAll(split);
                    }
                    onChanged();
                  }
                : null,
            icon: const Icon(Icons.balance_rounded),
            label: Text(l.sharedInstallSplitEvenly),
          ),
          for (var i = 0; i < rows.length; i++)
            _ShareRowCard(
              key: ObjectKey(rows[i]),
              index: i,
              row: rows[i],
              unitsByType: unitsByType,
              allocated: allocated,
              enabled: enabled,
              removable: rows.length > 2,
              onRemove: () {
                rows.removeAt(i);
                onChanged();
              },
              onChanged: onChanged,
            ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
              key: const Key('submit-job-share-add'),
              onPressed: enabled
                  ? () {
                      rows.add(SubmitJobShareRowData());
                      onChanged();
                    }
                  : null,
              icon: const Icon(Icons.person_add_alt_1_rounded),
              label: Text(l.addTechnician),
            ),
          ),
          for (final entry in unitsByType.entries)
            Padding(
              padding: const EdgeInsetsDirectional.only(
                bottom: ArcticSpacing.xs,
              ),
              child: Text(
                l.sharedInstallRemainingForType(
                  translateCategory(entry.key, l),
                  entry.value - (allocated[entry.key] ?? 0),
                ),
                style: theme.textTheme.bodySmall?.copyWith(
                  color: entry.value == (allocated[entry.key] ?? 0)
                      ? theme.colorScheme.onSurfaceVariant
                      : theme.colorScheme.error,
                ),
              ),
            ),
          if (hint != null)
            Padding(
              key: const Key('submit-job-share-hint'),
              padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.xs),
              child: Text(
                hint,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ),
        ],
      ],
    );
  }
}

class _ShareRowCard extends StatelessWidget {
  const _ShareRowCard({
    super.key,
    required this.index,
    required this.row,
    required this.unitsByType,
    required this.allocated,
    required this.enabled,
    required this.removable,
    required this.onRemove,
    required this.onChanged,
  });

  final int index;
  final SubmitJobShareRowData row;

  /// Invoice units per type; stepper upper bounds come from these minus the
  /// units already allocated across all rows.
  final Map<String, int> unitsByType;
  final Map<String, int> allocated;
  final bool enabled;
  final bool removable;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return ArcticCard(
      margin: const EdgeInsetsDirectional.only(bottom: ArcticSpacing.md),
      padding: const EdgeInsets.all(ArcticSpacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: TechnicianPicker(
                  key: ValueKey('submit-job-share-tech-$index'),
                  selectedId: row.technicianId.isEmpty
                      ? null
                      : row.technicianId,
                  enabled: enabled,
                  allowNone: false,
                  onChanged: (technician) {
                    row
                      ..technicianId = technician?.id ?? ''
                      ..technicianName = technician?.displayName ?? ''
                      ..technicianPhone = technician?.primaryPhone ?? '';
                    onChanged();
                  },
                  validator: (id) =>
                      (id == null || id.isEmpty) ? l.required : null,
                ),
              ),
              IconButton(
                key: ValueKey('submit-job-share-remove-$index'),
                tooltip: l.delete,
                onPressed: enabled && removable ? onRemove : null,
                icon: const Icon(Icons.delete_outline_rounded),
              ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.sm),
          ShareUnitAllocation(
            id: 'submit-job-share-$index',
            totals: unitsByType,
            allocated: allocated,
            units: row.unitsByType,
            enabled: enabled,
            onChanged: (type, value) {
              row.unitsByType[type] = value;
              onChanged();
            },
          ),
          _StepperRow(
            label: l.importFieldBracketCount,
            value: row.bracketCount,
            enabled: enabled,
            canIncrement: row.bracketCount < 99,
            decrementKey: ValueKey('submit-job-share-$index-dec-bracket'),
            incrementKey: ValueKey('submit-job-share-$index-inc-bracket'),
            onChanged: (value) {
              row.bracketCount = value;
              onChanged();
            },
          ),
        ],
      ),
    );
  }
}

/// Label + minus/plus stepper showing the count with Western digits.
class _StepperRow extends StatelessWidget {
  const _StepperRow({
    required this.label,
    required this.value,
    required this.enabled,
    required this.canIncrement,
    required this.decrementKey,
    required this.incrementKey,
    required this.onChanged,
  });

  final String label;
  final int value;
  final bool enabled;
  final bool canIncrement;
  final Key decrementKey;
  final Key incrementKey;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        IconButton(
          key: decrementKey,
          onPressed: enabled && value > 0 ? () => onChanged(value - 1) : null,
          icon: const Icon(Icons.remove_circle_outline_rounded),
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleMedium,
          ),
        ),
        IconButton(
          key: incrementKey,
          onPressed: enabled && canIncrement
              ? () => onChanged(value + 1)
              : null,
          icon: const Icon(Icons.add_circle_outline_rounded),
        ),
      ],
    );
  }
}
