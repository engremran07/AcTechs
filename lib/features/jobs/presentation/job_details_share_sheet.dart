import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/technician_picker.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/l10n/l10n.dart';
import 'package:ac_techs/features/jobs/presentation/share_unit_allocation.dart';

/// Opens the editor for the shared-work allotment of [job].
///
/// Technicians are added through the central technician picker (no
/// duplicates); each row gets a stepper per AC type on the invoice, and the
/// allotment can only be saved when every unit is handed out. Removing all
/// rows returns the job to solo work by the assigned technician.
Future<void> showJobShareSheet(BuildContext context, JobModel job) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => JobShareSheet(job: job),
  );
}

/// Bottom-sheet body editing [JobModel.technicianShares].
class JobShareSheet extends ConsumerStatefulWidget {
  const JobShareSheet({super.key, required this.job});

  final JobModel job;

  @override
  ConsumerState<JobShareSheet> createState() => _JobShareSheetState();
}

class _JobShareSheetState extends ConsumerState<JobShareSheet> {
  late final List<String> _types;
  late final Map<String, int> _totals;
  late final int _bracketTotal;
  late final List<_ShareDraft> _rows;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final job = widget.job;
    _types = {
      for (final unit in job.acUnits) unit.type,
    }.toList(growable: false);
    _totals = job.unitsByType;
    _bracketTotal = job.effectiveBracketCount;
    _rows = [
      for (final share in job.technicianShares)
        _ShareDraft.fromShare(share, _types),
    ];
  }

  int _remaining(String type) {
    final allocated = _rows.fold(0, (sum, row) => sum + (row.units[type] ?? 0));
    return (_totals[type] ?? 0) - allocated;
  }

  int get _bracketsRemaining =>
      _bracketTotal - _rows.fold(0, (sum, row) => sum + row.brackets);

  bool get _allAllotted => _types.every((type) => _remaining(type) == 0);

  bool get _canSave => !_saving && (_rows.isEmpty || _allAllotted);

  void _pickTechnician(int? index) {
    showTechnicianPickerSheet(
      context,
      selectedId: index == null ? null : _rows[index].id,
      allowNone: false,
      onChanged: (tech) {
        if (tech == null) return;
        final existing = _rows.indexWhere((row) => row.id == tech.id);
        if (existing != -1 && existing != index) {
          AppFeedback.warning(
            context,
            message: context.l10n.jobDetailsSharesDuplicate,
          );
          return;
        }
        setState(() {
          if (index == null) {
            _rows.add(
              _ShareDraft(
                id: tech.id,
                name: tech.displayName,
                phone: tech.primaryPhone,
              ),
            );
          } else {
            _rows[index]
              ..id = tech.id
              ..name = tech.displayName
              ..phone = tech.primaryPhone;
          }
        });
      },
    );
  }

  Future<void> _save() async {
    final l = context.l10n;
    setState(() => _saving = true);
    try {
      await ref.read(jobRepositoryProvider).updateShares(widget.job.id, [
        for (final row in _rows) row.toShare(),
      ]);
      if (!mounted) return;
      AppFeedback.success(context, message: l.jobDetailsSharesUpdated);
      Navigator.of(context).pop();
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppFeedback.error(
        context,
        message: error.message(Localizations.localeOf(context).languageCode),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final mismatch = _rows.isNotEmpty && !_allAllotted;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        bottom: MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ArcticSpacing.lg,
              0,
              ArcticSpacing.lg,
              ArcticSpacing.sm,
            ),
            child: Text(
              widget.job.technicianShares.isEmpty
                  ? l.jobDetailsShareWork
                  : l.jobDetailsEditShares,
              style: theme.textTheme.titleMedium,
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ArcticSpacing.lg),
            child: _RemainingBar(
              types: _types,
              remainingOf: _remaining,
              bracketTotal: _bracketTotal,
              bracketsRemaining: _bracketsRemaining,
            ),
          ),
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(
                horizontal: ArcticSpacing.lg,
                vertical: ArcticSpacing.sm,
              ),
              children: [
                for (var i = 0; i < _rows.length; i++)
                  _ShareRowCard(
                    index: i,
                    row: _rows[i],
                    totals: _totals,
                    allocated: {
                      for (final type in _types)
                        type: _totals[type]! - _remaining(type),
                    },
                    enabled: !_saving,
                    bracketTotal: _bracketTotal,
                    bracketsRemaining: _bracketsRemaining,
                    onPickTechnician: () => _pickTechnician(i),
                    onRemove: () => setState(() => _rows.removeAt(i)),
                    onChanged: () => setState(() {}),
                  ),
                Text(l.sharedInstallWholeUnitsHint),
                TextButton.icon(
                  key: const Key('share-even'),
                  onPressed: !_saving && _rows.length >= 2
                      ? () => setState(() {
                          final split = wholeUnitsPerTechnician(
                            _totals,
                            _rows.length,
                          );
                          for (final row in _rows) {
                            row.units
                              ..clear()
                              ..addAll(split);
                            row.brackets = _bracketTotal ~/ _rows.length;
                          }
                        })
                      : null,
                  icon: const Icon(Icons.balance_rounded),
                  label: Text(l.sharedInstallSplitEvenly),
                ),
                if (_rows.isEmpty)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: ArcticSpacing.sm,
                    ),
                    child: Text(
                      l.jobDetailsSharesSoloHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                if (_rows.length < JobRepository.maxSharesPerJob)
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: TextButton.icon(
                      icon: const Icon(Icons.person_add_alt_1_rounded),
                      label: Text(l.addTechnician),
                      onPressed: _saving ? null : () => _pickTechnician(null),
                    ),
                  ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ArcticSpacing.lg,
              ArcticSpacing.xs,
              ArcticSpacing.lg,
              ArcticSpacing.lg,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (mismatch)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      bottom: ArcticSpacing.sm,
                    ),
                    child: Text(
                      l.jobDetailsSharesMismatchHint,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.error,
                      ),
                    ),
                  ),
                Row(
                  children: [
                    Expanded(
                      child: TextButton(
                        onPressed: _saving
                            ? null
                            : () => Navigator.of(context).pop(),
                        child: Text(l.cancel),
                      ),
                    ),
                    const SizedBox(width: ArcticSpacing.sm),
                    Expanded(
                      child: FilledButton(
                        onPressed: _canSave ? _save : null,
                        child: _saving
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : Text(l.save),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Mutable draft of one [TechnicianShare] while the sheet is open.
class _ShareDraft {
  _ShareDraft({
    required this.id,
    required this.name,
    required this.phone,
    Map<String, int>? units,
    this.brackets = 0,
  }) : units = Map.of(units ?? const <String, int>{});

  factory _ShareDraft.fromShare(TechnicianShare share, List<String> types) {
    final units = <String, int>{};
    for (final unit in share.units) {
      if (!types.contains(unit.type)) continue;
      units[unit.type] = (units[unit.type] ?? 0) + unit.quantity;
    }
    return _ShareDraft(
      id: share.technicianId,
      name: share.technicianName,
      phone: share.technicianPhone,
      units: units,
      brackets: share.bracketCount,
    );
  }

  String id;
  String name;
  String phone;
  final Map<String, int> units;
  int brackets;

  TechnicianShare toShare() => TechnicianShare(
    technicianId: id,
    technicianName: name.trim(),
    technicianPhone: phone.trim(),
    units: [
      for (final entry in units.entries)
        if (entry.value > 0) AcUnit(type: entry.key, quantity: entry.value),
    ],
    bracketCount: brackets,
  );
}

/// Live remaining-per-type counter; a non-zero count is shown in error color.
class _RemainingBar extends StatelessWidget {
  const _RemainingBar({
    required this.types,
    required this.remainingOf,
    required this.bracketTotal,
    required this.bracketsRemaining,
  });

  final List<String> types;
  final int Function(String type) remainingOf;
  final int bracketTotal;
  final int bracketsRemaining;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);

    Widget counter(String label, int remaining) => Text(
      '$label: $remaining',
      style: theme.textTheme.bodySmall?.copyWith(
        color: remaining == 0
            ? theme.colorScheme.onSurfaceVariant
            : theme.colorScheme.error,
        fontWeight: remaining == 0 ? null : FontWeight.w600,
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l.jobDetailsSharesRemaining, style: theme.textTheme.titleSmall),
        const SizedBox(height: ArcticSpacing.xs),
        Wrap(
          spacing: ArcticSpacing.md,
          runSpacing: ArcticSpacing.xs,
          children: [
            for (final type in types)
              counter(translateCategory(type, l), remainingOf(type)),
            if (bracketTotal > 0) counter(l.bracketLabel, bracketsRemaining),
          ],
        ),
      ],
    );
  }
}

/// One technician's row: picker header, per-type steppers, bracket stepper.
class _ShareRowCard extends StatelessWidget {
  const _ShareRowCard({
    required this.index,
    required this.row,
    required this.totals,
    required this.allocated,
    required this.enabled,
    required this.bracketTotal,
    required this.bracketsRemaining,
    required this.onPickTechnician,
    required this.onRemove,
    required this.onChanged,
  });

  final int index;
  final _ShareDraft row;
  final Map<String, int> totals;
  final Map<String, int> allocated;
  final bool enabled;
  final int bracketTotal;
  final int bracketsRemaining;
  final VoidCallback onPickTechnician;
  final VoidCallback onRemove;
  final VoidCallback onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: InkWell(
                  borderRadius: ArcticRadius.mdAll,
                  onTap: enabled ? onPickTechnician : null,
                  child: Row(
                    children: [
                      Icon(
                        Icons.engineering_outlined,
                        color: theme.colorScheme.primary,
                      ),
                      const SizedBox(width: ArcticSpacing.sm),
                      Expanded(
                        child: Text(
                          row.name.trim().isEmpty
                              ? l.unassigned
                              : AppFormatters.safeText(row.name),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      Icon(
                        Icons.arrow_drop_down_rounded,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                ),
              ),
              IconButton(
                key: ValueKey('shareRemoveRow-$index'),
                tooltip: l.delete,
                icon: const Icon(Icons.delete_outline_rounded),
                onPressed: enabled ? onRemove : null,
              ),
            ],
          ),
          ShareUnitAllocation(
            id: 'share-$index',
            totals: totals,
            allocated: allocated,
            units: row.units,
            enabled: enabled,
            onChanged: (type, value) {
              row.units[type] = value;
              onChanged();
            },
          ),
          if (bracketTotal > 0)
            _UnitStepper(
              label: l.bracketLabel,
              value: row.brackets,
              enabled: enabled,
              canAdd: bracketsRemaining > 0,
              decrementKey: ValueKey('shareDecBracket-$index'),
              incrementKey: ValueKey('shareIncBracket-$index'),
              onChanged: (value) {
                row.brackets = value;
                onChanged();
              },
            ),
        ],
      ),
    );
  }
}

class _UnitStepper extends StatelessWidget {
  const _UnitStepper({
    required this.label,
    required this.value,
    required this.enabled,
    required this.canAdd,
    required this.onChanged,
    required this.decrementKey,
    required this.incrementKey,
  });

  final String label;
  final int value;
  final bool enabled;
  final bool canAdd;
  final ValueChanged<int> onChanged;
  final Key decrementKey;
  final Key incrementKey;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: Text(label, style: theme.textTheme.bodyMedium)),
        IconButton(
          key: decrementKey,
          icon: const Icon(Icons.remove_circle_outline_rounded),
          onPressed: enabled && value > 0 ? () => onChanged(value - 1) : null,
        ),
        SizedBox(
          width: 32,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            textDirection: TextDirection.ltr,
            style: theme.textTheme.titleSmall,
          ),
        ),
        IconButton(
          key: incrementKey,
          icon: const Icon(Icons.add_circle_outline_rounded),
          onPressed: enabled && canAdd ? () => onChanged(value + 1) : null,
        ),
      ],
    );
  }
}
