import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/country_dial_code.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/phone_input_field.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/settings/presentation/settings_section.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

class DefaultPhoneCountrySection extends ConsumerStatefulWidget {
  const DefaultPhoneCountrySection({super.key});

  @override
  ConsumerState<DefaultPhoneCountrySection> createState() =>
      _DefaultPhoneCountrySectionState();
}

class _DefaultPhoneCountrySectionState
    extends ConsumerState<DefaultPhoneCountrySection> {
  bool _saving = false;

  Future<void> _selectCountry(String currentCountry) async {
    if (_saving) return;
    final selected = await showCountryDialCodePicker(
      context,
      selectedIso: currentCountry,
    );
    if (selected == null || !mounted) return;

    setState(() => _saving = true);
    final l = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    try {
      await ref.read(saveDefaultPhoneCountryProvider)(selected.isoCode);
      if (mounted) {
        AppFeedback.success(context, message: l.settingsPhoneCountrySaved);
      }
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(context, message: error.message(languageCode));
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final languageCode = Localizations.localeOf(context).languageCode;
    final preference = ref.watch(defaultPhoneCountryProvider);

    return SettingsSection(
      title: l.settingsPhoneCountrySection,
      children: [
        preference.when(
          loading: () => ListTile(
            title: Text(l.settingsDefaultPhoneCountry),
            subtitle: Text(l.settingsDefaultPhoneCountryDescription),
            trailing: const SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
          ),
          error: (error, stackTrace) => ErrorCard(
            exception: error is AppException
                ? error
                : NetworkException.syncFailed(),
            locale: languageCode,
            onRetry: () => ref.invalidate(defaultPhoneCountryProvider),
          ),
          data: (isoCode) {
            final country = CountryDialCode.byIso(isoCode);
            return ListTile(
              key: const ValueKey('settingsDefaultPhoneCountry'),
              title: Text(l.settingsDefaultPhoneCountry),
              subtitle: Text(l.settingsDefaultPhoneCountryDescription),
              trailing: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${country.flag} ${country.prefixLabel}',
                          textDirection: TextDirection.ltr,
                        ),
                        const SettingsChevron(),
                      ],
                    ),
              onTap: _saving ? null : () => _selectCountry(isoCode),
            );
          },
        ),
      ],
    );
  }
}
