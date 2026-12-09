import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';

// NOTE: intended location is presentation/legal/legal_widgets.dart; this
// session could not create the subfolder. Move when a shell is available.

/// Support mailbox shown on the legal pages; locale-invariant address.
const String kLegalSupportEmail = 'support@a3onislabs.com';

/// One policy/compliance section: tinted icon badge, title, body text and an
/// optional footer (e.g. the support email row or an action button).
class LegalSectionCard extends StatelessWidget {
  const LegalSectionCard({
    super.key,
    required this.icon,
    required this.title,
    required this.body,
    this.footer,
    this.color,
  });

  final IconData icon;
  final String title;
  final String body;
  final Widget? footer;

  /// Accent for the icon badge; defaults to the primary color (the account
  /// deletion page passes the error color for destructive sections).
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final accent = color ?? theme.colorScheme.primary;
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(ArcticSpacing.sm),
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: ArcticRadius.smAll,
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              const SizedBox(width: ArcticSpacing.md),
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.md),
          Text(body, style: theme.textTheme.bodyMedium),
          if (footer != null) ...[
            const SizedBox(height: ArcticSpacing.md),
            footer!,
          ],
        ],
      ),
    );
  }
}

/// The support email address, selectable so users can copy it.
class LegalEmailRow extends StatelessWidget {
  const LegalEmailRow({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          Icons.mail_outline_rounded,
          size: 18,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: ArcticSpacing.sm),
        Expanded(
          child: SelectableText(
            kLegalSupportEmail,
            // Email addresses read left-to-right in every locale.
            textDirection: TextDirection.ltr,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
