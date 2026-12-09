part of 'submit_job_screen.dart';

class _UnitRowData {
  _UnitRowData({this.type = AppConstants.unitTypeSplitAc, int quantity = 1})
    : quantityController = TextEditingController(
        text: quantity > 0 ? '$quantity' : '',
      );

  String type;
  final TextEditingController quantityController;

  int get quantity =>
      int.tryParse(
        NumeralNormalizer.toWesternDigits(quantityController.text).trim(),
      ) ??
      0;

  AcUnit? toUnit() =>
      quantity > 0 ? AcUnit(type: type, quantity: quantity) : null;

  String get signature => '$type:${quantityController.text.trim()}';

  void dispose() => quantityController.dispose();
}

class _UnitRows extends StatelessWidget {
  const _UnitRows({
    required this.rows,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
    required this.onTypeChanged,
  });

  final List<_UnitRowData> rows;
  final bool enabled;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;
  final void Function(int index, String type) onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (var i = 0; i < rows.length; i++)
          Padding(
            key: ObjectKey(rows[i]),
            padding: const EdgeInsetsDirectional.only(bottom: ArcticSpacing.md),
            child: _UnitRow(
              index: i,
              row: rows[i],
              enabled: enabled,
              removable: rows.length > 1,
              onRemove: onRemove,
              onTypeChanged: onTypeChanged,
            ),
          ),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: TextButton.icon(
            key: const Key('submit-job-add-unit'),
            onPressed: enabled ? onAdd : null,
            icon: const Icon(Icons.add_rounded),
            label: Text(l.addUnit),
          ),
        ),
      ],
    );
  }
}

class _UnitRow extends StatelessWidget {
  const _UnitRow({
    required this.index,
    required this.row,
    required this.enabled,
    required this.removable,
    required this.onRemove,
    required this.onTypeChanged,
  });

  final int index;
  final _UnitRowData row;
  final bool enabled;
  final bool removable;
  final ValueChanged<int> onRemove;
  final void Function(int index, String type) onTypeChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: DropdownButtonFormField<String>(
            key: ValueKey('submit-job-unit-type-$index'),
            initialValue: row.type,
            isExpanded: true,
            decoration: InputDecoration(labelText: l.unitType),
            items: [
              for (final type in AppConstants.acUnitTypes)
                DropdownMenuItem<String>(
                  value: type,
                  child: Text(
                    translateCategory(type, l),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
            ],
            onChanged: !enabled
                ? null
                : (value) {
                    if (value != null) onTypeChanged(index, value);
                  },
          ),
        ),
        const SizedBox(width: ArcticSpacing.sm),
        SizedBox(
          width: 104,
          child: TextFormField(
            key: ValueKey('submit-job-unit-qty-$index'),
            controller: row.quantityController,
            enabled: enabled,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            inputFormatters: [
              const WesternDigitsInputFormatter(),
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(3),
            ],
            decoration: InputDecoration(labelText: l.quantity),
            validator: (_) => row.quantity <= 0 ? l.enterValidQuantity : null,
          ),
        ),
        IconButton(
          tooltip: l.delete,
          onPressed: enabled && removable ? () => onRemove(index) : null,
          icon: const Icon(Icons.delete_outline_rounded),
        ),
      ],
    );
  }
}
