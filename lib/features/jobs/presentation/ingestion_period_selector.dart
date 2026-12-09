import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/l10n/l10n.dart';

class IngestionPeriodSelector extends StatelessWidget {
  const IngestionPeriodSelector({
    super.key,
    required this.historical,
    required this.enabled,
    required this.onChanged,
  });

  final bool historical;
  final bool enabled;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: ArcticSpacing.md),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<bool>(
          key: const Key('ingestion-period'),
          segments: [
            ButtonSegment(
              value: false,
              icon: const Icon(Icons.today_outlined),
              label: Text(context.l10n.ingestTodayMode),
            ),
            ButtonSegment(
              value: true,
              icon: const Icon(Icons.history_rounded),
              label: Text(context.l10n.ingestHistoricalMode),
            ),
          ],
          selected: {historical},
          onSelectionChanged: enabled
              ? (value) => onChanged(value.single)
              : null,
        ),
        const SizedBox(height: ArcticSpacing.sm),
        Text(
          historical
              ? context.l10n.ingestHistoricalHint
              : context.l10n.ingestTodayHint,
        ),
      ],
    ),
  );
}
