import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:flutter/services.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Remainders stay unallocated until the owner chooses who takes them.
Map<String, int> wholeUnitsPerTechnician(
  Map<String, int> totals,
  int technicians,
) {
  if (technicians < 2) throw ArgumentError.value(technicians, 'technicians');
  return {
    for (final entry in totals.entries) entry.key: entry.value ~/ technicians,
  };
}

class ShareUnitAllocation extends StatefulWidget {
  const ShareUnitAllocation({
    super.key,
    required this.id,
    required this.totals,
    required this.allocated,
    required this.units,
    required this.enabled,
    required this.onChanged,
  });

  final String id;
  final Map<String, int> totals;
  final Map<String, int> allocated;
  final Map<String, int> units;
  final bool enabled;
  final void Function(String type, int quantity) onChanged;

  @override
  State<ShareUnitAllocation> createState() => _ShareUnitAllocationState();
}

class _ShareUnitAllocationState extends State<ShareUnitAllocation> {
  String? _selected;
  final _quantity = TextEditingController();

  @override
  void dispose() {
    _quantity.dispose();
    super.dispose();
  }

  String get _type {
    final types = {...widget.totals.keys, ...widget.units.keys};
    if (_selected != null && types.contains(_selected)) {
      return _selected!;
    }
    return types.first;
  }

  void _syncQuantity(int value) {
    final text = '$value';
    if (_quantity.text == text) return;
    _quantity.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (widget.totals.isEmpty && widget.units.isEmpty) {
      return const SizedBox.shrink();
    }
    final l = context.l10n;
    final type = _type;
    final value = widget.units[type] ?? 0;
    final remaining =
        (widget.totals[type] ?? 0) - (widget.allocated[type] ?? 0) + value;
    final maximum = remaining < 0 ? 0 : remaining;
    _syncQuantity(value);
    final types = {
      ...AppConstants.acUnitTypes,
      ...widget.totals.keys,
      ...widget.units.keys,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          key: ValueKey('${widget.id}-type-$type'),
          initialValue: type,
          isExpanded: true,
          decoration: InputDecoration(labelText: l.unitType),
          items: [
            for (final item in types)
              DropdownMenuItem(
                value: item,
                enabled:
                    (widget.totals[item] ?? 0) > 0 ||
                    (widget.units[item] ?? 0) > 0,
                child: Text(
                  translateCategory(item, l),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
          ],
          onChanged: widget.enabled
              ? (selected) => setState(() => _selected = selected)
              : null,
        ),
        Row(
          children: [
            IconButton(
              key: ValueKey('${widget.id}-dec-$type'),
              tooltip: l.delete,
              onPressed: widget.enabled && value > 0
                  ? () => widget.onChanged(type, value - 1)
                  : null,
              icon: const Icon(Icons.remove_circle_outline_rounded),
            ),
            Expanded(
              child: TextField(
                key: ValueKey('${widget.id}-quantity-$type'),
                controller: _quantity,
                enabled: widget.enabled,
                keyboardType: TextInputType.number,
                textAlign: TextAlign.center,
                inputFormatters: [
                  const WesternDigitsInputFormatter(),
                  TextInputFormatter.withFunction((oldValue, newValue) {
                    if (!RegExp(r'^\d{0,3}$').hasMatch(newValue.text)) {
                      return oldValue;
                    }
                    final entered = int.tryParse(newValue.text);
                    return entered != null && entered > maximum
                        ? oldValue
                        : newValue;
                  }),
                ],
                decoration: InputDecoration(labelText: l.quantity),
                onChanged: (text) =>
                    widget.onChanged(type, int.tryParse(text) ?? 0),
              ),
            ),
            IconButton(
              key: ValueKey('${widget.id}-inc-$type'),
              tooltip: l.addUnit,
              onPressed: widget.enabled && value < maximum
                  ? () => widget.onChanged(type, value + 1)
                  : null,
              icon: const Icon(Icons.add_circle_outline_rounded),
            ),
          ],
        ),
        const SizedBox(height: ArcticSpacing.xs),
        Wrap(
          spacing: ArcticSpacing.sm,
          children: [
            for (final entry in widget.units.entries)
              if (entry.value > 0)
                Text('${translateCategory(entry.key, l)}: ${entry.value}'),
          ],
        ),
      ],
    );
  }
}
