import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Roster, company and daily ingestion shortcuts. Money remains a shell tab.
class TodayQuickActions extends StatelessWidget {
  const TodayQuickActions({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Column(
      children: [
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _ActionCard(
                  icon: Icons.engineering_outlined,
                  label: l.technicians,
                  onTap: () => context.push('/technicians'),
                ),
              ),
              const SizedBox(width: ArcticSpacing.md),
              Expanded(
                child: _ActionCard(
                  icon: Icons.business_rounded,
                  label: l.companies,
                  onTap: () => context.push('/companies'),
                ),
              ),
            ],
          ),
        ),
        _ActionCard(
          icon: Icons.upload_file_rounded,
          label: l.ingestTodayJobs,
          onTap: () => context.go('/invoices'),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  const _ActionCard({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ArcticCard(
      onTap: onTap,
      padding: const EdgeInsets.all(ArcticSpacing.md),
      child: Row(
        children: [
          Icon(icon, size: ArcticSpacing.xl, color: theme.colorScheme.primary),
          const SizedBox(width: ArcticSpacing.md),
          Expanded(
            child: Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelLarge,
            ),
          ),
        ],
      ),
    );
  }
}
