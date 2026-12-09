import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/utils/whatsapp_launcher.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Opens the dialer and WhatsApp for a normalized number. Overridable in
/// tests through [contactLauncherProvider].
abstract class ContactLauncher {
  const ContactLauncher();

  Future<void> call(String e164);

  Future<void> openWhatsApp(String e164);
}

class DeviceContactLauncher extends ContactLauncher {
  const DeviceContactLauncher();

  @override
  Future<void> call(String e164) => WhatsAppLauncher.call(e164);

  @override
  Future<void> openWhatsApp(String e164) => WhatsAppLauncher.open(e164);
}

final contactLauncherProvider = Provider<ContactLauncher>(
  (ref) => const DeviceContactLauncher(),
);

/// A technician's name and phone with call and WhatsApp buttons.
///
/// The phone is always shown left-to-right with Western digits, also in RTL
/// locales. Long-pressing the text copies the number. [compact] drops the
/// name (for places that already show it) and tightens the layout; the
/// buttons keep a 48dp touch target.
class TechnicianContactRow extends ConsumerWidget {
  const TechnicianContactRow({
    super.key,
    required this.name,
    required this.phoneE164,
    this.compact = false,
  });

  final String name;
  final String phoneE164;
  final bool compact;

  static const double _targetSize = 48;

  Future<void> _run(
    BuildContext context,
    Future<void> Function() action,
  ) async {
    final locale = Localizations.localeOf(context).languageCode;
    try {
      await action();
    } on AppException catch (error) {
      if (!context.mounted) return;
      AppFeedback.error(context, message: error.message(locale));
    }
  }

  Future<void> _copy(
    BuildContext context,
    String number,
    String message,
  ) async {
    await Clipboard.setData(ClipboardData(text: number));
    if (!context.mounted) return;
    AppFeedback.info(context, message: message);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final launcher = ref.watch(contactLauncherProvider);
    final trimmedName = name.trim();
    final number = NumeralNormalizer.toWesternDigits(phoneE164).trim();
    final hasPhone = number.isNotEmpty;
    final display = hasPhone
        ? PhoneNormalizer.format(TechnicianPhone(e164: number))
        : l.techContactNoPhone;

    final phoneText = Text(
      display,
      textDirection: hasPhone ? TextDirection.ltr : null,
      style: theme.textTheme.bodyMedium?.copyWith(
        color: hasPhone
            ? theme.colorScheme.onSurfaceVariant
            : theme.colorScheme.outline,
      ),
    );

    final textColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (!compact && trimmedName.isNotEmpty)
          Text(
            trimmedName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.titleSmall,
          ),
        Align(alignment: AlignmentDirectional.centerStart, child: phoneText),
      ],
    );

    final info = Semantics(
      label: [if (trimmedName.isNotEmpty) trimmedName, display].join(', '),
      container: true,
      onLongPress: hasPhone
          ? () => _copy(context, number, l.techContactCopied)
          : null,
      child: ExcludeSemantics(
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onLongPress: hasPhone
              ? () => _copy(context, number, l.techContactCopied)
              : null,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _targetSize),
            child: Align(
              alignment: AlignmentDirectional.centerStart,
              child: textColumn,
            ),
          ),
        ),
      ),
    );

    final spacing = compact ? 0.0 : ArcticSpacing.xs;
    final suffix = trimmedName.isEmpty ? '' : ' $trimmedName';
    return Row(
      children: [
        Expanded(child: info),
        if (hasPhone) ...[
          IconButton(
            tooltip: '${l.call}$suffix',
            constraints: const BoxConstraints(
              minWidth: _targetSize,
              minHeight: _targetSize,
            ),
            icon: const Icon(Icons.call_rounded),
            color: theme.colorScheme.primary,
            onPressed: () => _run(context, () => launcher.call(number)),
          ),
          SizedBox(width: spacing),
          IconButton(
            tooltip: '${l.whatsApp}$suffix',
            constraints: const BoxConstraints(
              minWidth: _targetSize,
              minHeight: _targetSize,
            ),
            icon: const FaIcon(FontAwesomeIcons.whatsapp),
            color: theme.colorScheme.primary,
            onPressed: () => _run(context, () => launcher.openWhatsApp(number)),
          ),
        ],
      ],
    );
  }
}
