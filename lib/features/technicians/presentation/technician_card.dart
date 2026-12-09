import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/technician_contact_row.dart'
    show contactLauncherProvider;
import 'package:ac_techs/l10n/l10n.dart';

/// One roster row: name, phones with flags, call and WhatsApp buttons for the
/// primary phone, and an archived badge where relevant.
class TechnicianCard extends ConsumerWidget {
  const TechnicianCard({super.key, required this.technician, this.onTap});

  final TechnicianProfile technician;
  final VoidCallback? onTap;

  static const int _visiblePhones = 2;

  Future<void> _contact(
    BuildContext context,
    WidgetRef ref, {
    required bool call,
  }) async {
    final locale = Localizations.localeOf(context).languageCode;
    try {
      final launcher = ref.read(contactLauncherProvider);
      if (call) {
        await launcher.call(technician.primaryPhone);
      } else {
        await launcher.openWhatsApp(technician.primaryPhone);
      }
    } on AppException catch (error) {
      if (!context.mounted) return;
      AppFeedback.error(context, message: error.message(locale));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final phones = technician.phones
        .where((phone) => phone.e164.trim().isNotEmpty)
        .toList(growable: false);
    final hiddenPhones = phones.length - _visiblePhones;

    return ArcticCard(
      onTap: onTap,
      child: Row(
        children: [
          CircleAvatar(child: Text(technicianInitial(technician.displayName))),
          const SizedBox(width: ArcticSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        technician.displayName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (technician.archived) ...[
                      const SizedBox(width: ArcticSpacing.sm),
                      _ArchivedBadge(label: l.techniciansArchivedBadge),
                    ],
                  ],
                ),
                const SizedBox(height: ArcticSpacing.xs),
                if (phones.isEmpty)
                  Text(
                    l.techContactNoPhone,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  )
                else
                  for (final phone in phones.take(_visiblePhones))
                    _PhoneLine(phone: phone),
                if (hiddenPhones > 0)
                  Text(
                    l.techniciansMorePhones(hiddenPhones),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          if (technician.hasPhone) ...[
            IconButton(
              tooltip: l.call,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const Icon(Icons.call_rounded),
              color: theme.colorScheme.primary,
              onPressed: () => _contact(context, ref, call: true),
            ),
            IconButton(
              tooltip: l.whatsApp,
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: const FaIcon(FontAwesomeIcons.whatsapp),
              color: theme.colorScheme.primary,
              onPressed: () => _contact(context, ref, call: false),
            ),
          ],
        ],
      ),
    );
  }
}

/// Country flag + formatted number; the number always renders LTR with
/// Western digits, also in RTL locales.
class _PhoneLine extends StatelessWidget {
  const _PhoneLine({required this.phone});

  final TechnicianPhone phone;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(countryFlag(phone.country)),
          const SizedBox(width: ArcticSpacing.xs),
          Flexible(
            child: Text(
              PhoneNormalizer.format(phone),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              textDirection: TextDirection.ltr,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ArchivedBadge extends StatelessWidget {
  const _ArchivedBadge({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: ArcticSpacing.sm,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        borderRadius: ArcticRadius.smAll,
        border: Border.all(color: theme.colorScheme.outline),
      ),
      child: Text(
        label,
        style: theme.textTheme.labelSmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Flag emoji for a [TechnicianPhone.country] value ('PK' or 'SA').
String countryFlag(String country) => country == PhoneNormalizer.pakistan
    ? '\u{1F1F5}\u{1F1F0}'
    : '\u{1F1F8}\u{1F1E6}';

/// Uppercased first character of [name] for avatars ('?' when blank);
/// rune-based so it is safe for Urdu and Arabic names.
String technicianInitial(String name) {
  final trimmed = name.trim();
  if (trimmed.isEmpty) return '?';
  return String.fromCharCode(trimmed.runes.first).toUpperCase();
}
