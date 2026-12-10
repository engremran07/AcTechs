import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/country_dial_code.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

Future<CountryDialCode?> showCountryDialCodePicker(
  BuildContext context, {
  required String selectedIso,
}) {
  return showModalBottomSheet<CountryDialCode>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    builder: (_) => _CountryPickerSheet(selectedIso: selectedIso),
  );
}

/// Worldwide phone field (default Pakistan, +92).
///
/// The country selector opens a searchable list of every supported country.
/// [onChanged] receives the normalized [TechnicianPhone] while the text is a
/// valid number, and `null` while it is empty or invalid. Digits are always
/// Western; a pasted `+<dial>…` / `00<dial>…` number switches the selector.
class PhoneInputField extends StatefulWidget {
  const PhoneInputField({
    super.key,
    this.initialValue,
    this.onChanged,
    this.labelText,
    this.optional = true,
    this.autofocus = false,
    this.defaultCountry = PhoneNormalizer.pakistan,
  });

  final TechnicianPhone? initialValue;
  final ValueChanged<TechnicianPhone?>? onChanged;
  final String? labelText;
  final bool optional;
  final bool autofocus;
  final String defaultCountry;

  @override
  State<PhoneInputField> createState() => _PhoneInputFieldState();
}

class _PhoneInputFieldState extends State<PhoneInputField> {
  late String _country;
  late final TextEditingController _controller;
  bool _countryOverridden = false;

  @override
  void initState() {
    super.initState();
    _country = PhoneNormalizer.dialCodes.containsKey(widget.defaultCountry)
        ? widget.defaultCountry
        : PhoneNormalizer.pakistan;
    final initial = widget.initialValue;
    var text = '';
    if (initial != null && initial.e164.trim().isNotEmpty) {
      final parsed = PhoneNormalizer.normalize(initial.e164);
      if (parsed != null) {
        _country = parsed.country;
        text = parsed.e164.substring(
          PhoneNormalizer.dialCodes[_country]!.length + 1,
        );
      } else {
        text = initial.e164;
      }
    }
    _controller = TextEditingController(text: text);
  }

  @override
  void didUpdateWidget(covariant PhoneInputField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!_countryOverridden &&
        widget.initialValue == null &&
        _controller.text.isEmpty &&
        oldWidget.defaultCountry != widget.defaultCountry) {
      _country = PhoneNormalizer.dialCodes.containsKey(widget.defaultCountry)
          ? widget.defaultCountry
          : PhoneNormalizer.pakistan;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  CountryDialCode get _countryData => CountryDialCode.byIso(_country);

  TechnicianPhone? get _parsed {
    final text = _controller.text.trim();
    if (text.isEmpty) return null;
    final phone = PhoneNormalizer.normalizeForCountry(text, _country);
    return phone?.copyWith(isPrimary: widget.initialValue?.isPrimary ?? false);
  }

  void _notify() {
    final phone = _parsed;
    if (phone != null && phone.country != _country) {
      setState(() => _country = phone.country);
    }
    widget.onChanged?.call(phone);
  }

  String? _validate(AppLocalizations l) {
    final text = _controller.text.trim();
    if (text.isEmpty) return widget.optional ? null : l.technicianPhoneRequired;
    if (_parsed != null) return null;
    return switch (_country) {
      PhoneNormalizer.pakistan => l.technicianPhoneInvalidPk,
      PhoneNormalizer.saudiArabia => l.technicianPhoneInvalidSa,
      _ => l.technicianPhoneInvalid,
    };
  }

  String _hint(AppLocalizations l) => switch (_country) {
    PhoneNormalizer.pakistan => l.technicianPhoneHintPk,
    PhoneNormalizer.saudiArabia => l.technicianPhoneHintSa,
    _ => _countryData.localPattern ?? '',
  };

  Future<void> _pickCountry() async {
    final selected = await showCountryDialCodePicker(
      context,
      selectedIso: _country,
    );
    if (selected == null || !mounted) return;
    setState(() {
      _country = selected.isoCode;
      _countryOverridden = true;
    });
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final country = _countryData;
    // The label follows the selected country unless the caller fixes one.
    final label =
        widget.labelText ?? l.technicianPhoneCountryLabel(country.name);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          button: true,
          label: l.selectCountryCode,
          child: InkWell(
            borderRadius: BorderRadius.circular(8),
            onTap: _pickCountry,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 16),
              decoration: BoxDecoration(
                border: Border.all(color: theme.colorScheme.outline),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(country.flag),
                  const SizedBox(width: 4),
                  Text(
                    country.prefixLabel,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Icon(Icons.arrow_drop_down_rounded, size: 18),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: TextFormField(
            controller: _controller,
            autofocus: widget.autofocus,
            keyboardType: TextInputType.phone,
            textDirection: TextDirection.ltr,
            autofillHints: const [AutofillHints.telephoneNumber],
            inputFormatters: const [WesternDigitsInputFormatter()],
            onChanged: (_) => _notify(),
            autovalidateMode: AutovalidateMode.onUserInteraction,
            validator: (_) => _validate(l),
            decoration: InputDecoration(
              labelText: label,
              hintText: _hint(l),
              prefixIcon: const Icon(Icons.phone_outlined),
            ),
          ),
        ),
      ],
    );
  }
}

/// Searchable country list; returns the picked [CountryDialCode].
class _CountryPickerSheet extends StatefulWidget {
  const _CountryPickerSheet({required this.selectedIso});

  final String selectedIso;

  @override
  State<_CountryPickerSheet> createState() => _CountryPickerSheetState();
}

class _CountryPickerSheetState extends State<_CountryPickerSheet> {
  String _query = '';

  List<CountryDialCode> get _filtered {
    final query = _query.trim().toLowerCase();
    if (query.isEmpty) return CountryDialCode.all;
    final digits = query.replaceAll(RegExp(r'[^0-9]'), '');
    return [
      for (final country in CountryDialCode.all)
        if (country.name.toLowerCase().contains(query) ||
            country.isoCode.toLowerCase() == query ||
            (digits.isNotEmpty && country.dialCode.startsWith(digits)))
          country,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final countries = _filtered;
    return SafeArea(
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: TextField(
                autofocus: true,
                onChanged: (value) => setState(() => _query = value),
                decoration: InputDecoration(
                  labelText: l.selectCountryCode,
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: countries.length,
                itemBuilder: (context, index) {
                  final country = countries[index];
                  return ListTile(
                    leading: Text(
                      country.flag,
                      style: const TextStyle(fontSize: 20),
                    ),
                    title: Text(country.name),
                    trailing: Text(country.prefixLabel),
                    selected: country.isoCode == widget.selectedIso,
                    onTap: () => Navigator.of(context).pop(country),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
