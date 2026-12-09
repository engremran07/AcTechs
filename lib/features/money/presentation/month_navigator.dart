import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Previous/next month stepper with a tappable label that opens a date picker.
/// [latestMonth] caps forward navigation (usually the current month).
class MonthNavigator extends StatelessWidget {
  const MonthNavigator({
    super.key,
    required this.month,
    required this.latestMonth,
    required this.onChanged,
  });

  final DateTime month;
  final DateTime latestMonth;
  final ValueChanged<DateTime> onChanged;

  bool get _hasNext => DateTime(
    month.year,
    month.month,
  ).isBefore(DateTime(latestMonth.year, latestMonth.month));

  Future<void> _pick(BuildContext context) async {
    final lastDay = DateTime(latestMonth.year, latestMonth.month + 1, 0);
    final initial = month.isAfter(lastDay) ? lastDay : month;
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2000),
      lastDate: lastDay,
      initialDatePickerMode: DatePickerMode.year,
    );
    if (picked == null) return;
    onChanged(DateTime(picked.year, picked.month));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final isRtl = Directionality.of(context) == TextDirection.rtl;
    return ArcticCard(
      margin: const EdgeInsets.only(bottom: ArcticSpacing.md),
      padding: const EdgeInsets.symmetric(
        horizontal: ArcticSpacing.sm,
        vertical: ArcticSpacing.xs,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: l.previousMonth,
            onPressed: () => onChanged(DateTime(month.year, month.month - 1)),
            icon: Icon(
              isRtl ? Icons.chevron_right_rounded : Icons.chevron_left_rounded,
            ),
          ),
          Expanded(
            child: InkWell(
              borderRadius: ArcticRadius.smAll,
              onTap: () => _pick(context),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: ArcticSpacing.sm),
                child: Text(
                  AppFormatters.monthLabel(l, month),
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ),
          ),
          IconButton(
            tooltip: l.nextMonth,
            onPressed: _hasNext
                ? () => onChanged(DateTime(month.year, month.month + 1))
                : null,
            icon: Icon(
              isRtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded,
            ),
          ),
        ],
      ),
    );
  }
}
