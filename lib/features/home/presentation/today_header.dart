import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/l10n/l10n.dart';
import 'package:ac_techs/core/widgets/shell_menu_button.dart';

/// Title block of the Today dashboard: the localized "Today" heading with
/// the current date underneath (Western digits).
class TodayHeader extends StatelessWidget {
  const TodayHeader({super.key, required this.date});

  final DateTime date;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const ShellMenuButton(),
            const SizedBox(width: ArcticSpacing.sm),
            Text(context.l10n.today, style: theme.textTheme.headlineMedium),
          ],
        ),
        const SizedBox(height: ArcticSpacing.xs),
        Text(
          AppFormatters.date(date),
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
