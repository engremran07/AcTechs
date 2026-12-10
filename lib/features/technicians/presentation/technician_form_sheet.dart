import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/widgets/phone_input_field.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Opens the add/edit technician sheet. Resolves with the saved profile, or
/// `null` when the sheet is dismissed.
Future<TechnicianProfile?> showTechnicianFormSheet(
  BuildContext context, {
  TechnicianProfile? initial,
}) {
  return showModalBottomSheet<TechnicianProfile>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => TechnicianFormSheet(initial: initial),
  );
}

/// Roster profile form: name, one PK and/or one SA phone, note and an
/// active toggle. Saves through [technicianRepositoryProvider]; a duplicate
/// phone asks for confirmation before saving anyway.
class TechnicianFormSheet extends ConsumerStatefulWidget {
  const TechnicianFormSheet({super.key, this.initial});

  final TechnicianProfile? initial;

  @override
  ConsumerState<TechnicianFormSheet> createState() =>
      _TechnicianFormSheetState();
}

class _TechnicianFormSheetState extends ConsumerState<TechnicianFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late final TextEditingController _note;
  late final List<TechnicianPhone> _extraPhones;
  TechnicianPhone? _pkInitial;
  TechnicianPhone? _saInitial;
  TechnicianPhone? _pkPhone;
  TechnicianPhone? _saPhone;
  late bool _active;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _name = TextEditingController(text: initial?.name ?? '');
    _note = TextEditingController(text: initial?.note ?? '');
    _active = !(initial?.archived ?? false);
    final extras = <TechnicianPhone>[];
    for (final phone in initial?.phones ?? const <TechnicianPhone>[]) {
      if (phone.country == PhoneNormalizer.pakistan && _pkInitial == null) {
        _pkInitial = phone;
      } else if (phone.country == PhoneNormalizer.saudiArabia &&
          _saInitial == null) {
        _saInitial = phone;
      } else {
        extras.add(phone);
      }
    }
    _pkPhone = _pkInitial;
    _saPhone = _saInitial;
    _extraPhones = extras;
  }

  @override
  void dispose() {
    _name.dispose();
    _note.dispose();
    super.dispose();
  }

  /// Phones from both fields plus the untouched extras; the phone matching
  /// the previous primary keeps the flag (the repository re-normalizes).
  List<TechnicianPhone> _phones() {
    final primaryE164 = widget.initial?.primaryPhone ?? '';
    final list = <TechnicianPhone>[?_pkPhone, ?_saPhone, ..._extraPhones];
    return [
      for (final phone in list)
        phone.copyWith(isPrimary: phone.e164 == primaryE164),
    ];
  }

  Future<bool> _confirmDuplicate() async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(l.techniciansDuplicatePhoneTitle),
        content: Text(l.techniciansDuplicatePhoneBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(l.techniciansSaveAnyway),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<TechnicianProfile?> _trySave(TechnicianProfile profile) async {
    final repository = ref.read(technicianRepositoryProvider);
    try {
      return await repository.save(profile);
    } on TechnicianException catch (error) {
      if (error.code != 'technician_duplicate_phone') rethrow;
      if (!mounted || !await _confirmDuplicate()) return null;
      return repository.save(profile, allowDuplicatePhone: true);
    }
  }

  Future<void> _save() async {
    if (_busy) return;
    final form = _formKey.currentState;
    if (form == null || !form.validate()) return;
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final base = widget.initial ?? const TechnicianProfile();
    final profile = base.copyWith(
      name: _name.text.trim(),
      note: _note.text.trim(),
      phones: _phones(),
      archived: !_active,
    );
    setState(() => _busy = true);
    try {
      final saved = await _trySave(profile);
      if (!mounted || saved == null) return;
      AppFeedback.success(context, message: l.techniciansSaved);
      Navigator.of(context).pop(saved);
    } on AppException catch (error) {
      if (!mounted) return;
      AppFeedback.error(context, message: error.message(locale));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final phoneCountry = ref.watch(defaultPhoneCountryProvider);
    final defaultCountry = phoneCountry.value ?? PhoneNormalizer.pakistan;
    final phoneCountryError = phoneCountry.error;

    return Padding(
      padding: EdgeInsetsDirectional.only(
        start: ArcticSpacing.lg,
        end: ArcticSpacing.lg,
        bottom: bottomInset + ArcticSpacing.xl,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (phoneCountry.hasError)
                ErrorCard(
                  exception: phoneCountryError is AppException
                      ? phoneCountryError
                      : NetworkException.syncFailed(),
                  locale: Localizations.localeOf(context).languageCode,
                  onRetry: () => ref.invalidate(defaultPhoneCountryProvider),
                ),
              Text(
                widget.initial == null ? l.addTechnician : l.editTechnician,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: ArcticSpacing.lg),
              TextFormField(
                controller: _name,
                autofocus: widget.initial == null,
                textInputAction: TextInputAction.next,
                textCapitalization: TextCapitalization.words,
                decoration: InputDecoration(
                  labelText: l.name,
                  prefixIcon: const Icon(Icons.engineering_outlined),
                ),
                validator: (value) => (value ?? '').trim().isEmpty
                    ? l.techPickerNameRequired
                    : null,
              ),
              const SizedBox(height: ArcticSpacing.lg),
              PhoneInputField(
                initialValue: _pkInitial,
                defaultCountry: defaultCountry,
                onChanged: (phone) => _pkPhone = phone,
              ),
              const SizedBox(height: ArcticSpacing.lg),
              PhoneInputField(
                initialValue: _saInitial,
                defaultCountry: defaultCountry,
                onChanged: (phone) => _saPhone = phone,
              ),
              const SizedBox(height: ArcticSpacing.lg),
              TextFormField(
                controller: _note,
                maxLines: 2,
                decoration: InputDecoration(
                  labelText: l.techniciansNoteLabel,
                  prefixIcon: const Icon(Icons.notes_rounded),
                ),
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l.active),
                value: _active,
                onChanged: (value) => setState(() => _active = value),
              ),
              const SizedBox(height: ArcticSpacing.sm),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => Navigator.of(context).pop(),
                      child: Text(l.cancel),
                    ),
                  ),
                  const SizedBox(width: ArcticSpacing.md),
                  Expanded(
                    child: FilledButton(
                      onPressed: _busy ? null : _save,
                      child: _busy
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(l.save),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
