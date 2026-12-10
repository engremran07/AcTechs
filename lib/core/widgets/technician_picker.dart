import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/widgets/phone_input_field.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

const double _rowHeight = 56;

/// Outcome of the picker sheet; distinguishes "No technician" from dismissal.
class _Pick {
  const _Pick(this.technician);

  final TechnicianProfile? technician;
}

/// Form field that shows the selected technician (name + primary phone) and
/// opens [showTechnicianPickerSheet] on tap. `null`/empty [selectedId] means
/// unassigned.
class TechnicianPicker extends ConsumerWidget {
  const TechnicianPicker({
    super.key,
    required this.selectedId,
    required this.onChanged,
    this.allowNone = true,
    this.allowArchived = false,
    this.enabled = true,
    this.labelText,
    this.validator,
  });

  final String? selectedId;
  final ValueChanged<TechnicianProfile?> onChanged;
  final bool allowNone;
  final bool allowArchived;
  final bool enabled;
  final String? labelText;

  /// Receives the current [selectedId] (null when unassigned).
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final id = selectedId ?? '';
    final selected = id.isEmpty ? null : ref.watch(technicianByIdProvider(id));
    final phone = selected?.primaryPhone ?? '';
    final title = selected?.displayName ?? l.unassigned;
    final hasSelection = selected != null;

    return FormField<String>(
      initialValue: selectedId,
      validator: (_) => validator?.call(id.isEmpty ? null : id),
      builder: (field) {
        void open() {
          showTechnicianPickerSheet(
            context,
            selectedId: selectedId,
            allowNone: allowNone,
            allowArchived: allowArchived,
            onChanged: (tech) {
              field.didChange(tech?.id);
              onChanged(tech);
            },
          );
        }

        return Semantics(
          button: true,
          enabled: enabled,
          onTap: enabled ? open : null,
          label:
              '${labelText ?? l.techPickerFieldLabel}: $title'
              '${phone.isEmpty ? '' : ', ${PhoneNormalizer.format(TechnicianPhone(e164: phone))}'}',
          child: ExcludeSemantics(
            child: InkWell(
              borderRadius: ArcticRadius.mdAll,
              onTap: enabled ? open : null,
              child: InputDecorator(
                isEmpty: false,
                decoration: InputDecoration(
                  labelText: labelText ?? l.techPickerFieldLabel,
                  prefixIcon: const Icon(Icons.engineering_outlined),
                  suffixIcon: const Icon(Icons.arrow_drop_down_rounded),
                  errorText: field.errorText,
                  enabled: enabled,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 40),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: hasSelection
                              ? null
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                      if (phone.isNotEmpty) _PhoneText(e164: phone),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Opens the technician picker as a draggable bottom sheet. [onChanged] is
/// called with the chosen technician, or `null` for "No technician"; it is not
/// called when the sheet is dismissed.
Future<void> showTechnicianPickerSheet(
  BuildContext context, {
  required String? selectedId,
  required ValueChanged<TechnicianProfile?> onChanged,
  bool allowNone = true,
  bool allowArchived = false,
}) async {
  final pick = await showModalBottomSheet<_Pick>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => _TechnicianPickerSheet(
      selectedId: selectedId,
      allowNone: allowNone,
      allowArchived: allowArchived,
    ),
  );
  if (pick != null) onChanged(pick.technician);
}

class _PhoneText extends StatelessWidget {
  const _PhoneText({required this.e164});

  final String e164;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: Text(
        PhoneNormalizer.format(TechnicianPhone(e164: e164)),
        textDirection: TextDirection.ltr,
        style: theme.textTheme.bodySmall?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

class _TechnicianPickerSheet extends ConsumerStatefulWidget {
  const _TechnicianPickerSheet({
    required this.selectedId,
    required this.allowNone,
    required this.allowArchived,
  });

  final String? selectedId;
  final bool allowNone;
  final bool allowArchived;

  @override
  ConsumerState<_TechnicianPickerSheet> createState() =>
      _TechnicianPickerSheetState();
}

class _TechnicianPickerSheetState
    extends ConsumerState<_TechnicianPickerSheet> {
  final _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool _matches(TechnicianProfile tech, String query) {
    if (query.isEmpty) return true;
    final q = NumeralNormalizer.toWesternDigits(query).toLowerCase().trim();
    if (tech.name.toLowerCase().contains(q)) return true;
    final digits = q
        .replaceAll(RegExp(r'\D'), '')
        .replaceFirst(RegExp(r'^0+'), '');
    if (digits.isEmpty) return false;
    return tech.phones.any(
      (phone) => PhoneNormalizer.digitsOf(phone.e164).contains(digits),
    );
  }

  Future<void> _addTechnician() async {
    late final String defaultCountry;
    try {
      defaultCountry = await ref.read(defaultPhoneCountryProvider.future);
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(
          context,
          message: error.message(Localizations.localeOf(context).languageCode),
        );
      }
      return;
    }
    if (!mounted) return;
    final created = await showDialog<TechnicianProfile>(
      context: context,
      builder: (_) => _AddTechnicianDialog(defaultCountry: defaultCountry),
    );
    if (created != null && mounted) Navigator.of(context).pop(_Pick(created));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final techniciansAsync = ref.watch(activeTechniciansProvider);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.95,
      builder: (context, scrollController) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(
                ArcticSpacing.lg,
                0,
                ArcticSpacing.lg,
                ArcticSpacing.sm,
              ),
              child: Align(
                alignment: AlignmentDirectional.centerStart,
                child: Text(
                  l.techPickerTitle,
                  style: theme.textTheme.titleMedium,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: ArcticSpacing.lg),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: l.techPickerSearchHint,
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _query.isEmpty
                      ? null
                      : IconButton(
                          tooltip: l.cancel,
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _query = '');
                          },
                        ),
                ),
                onChanged: (value) => setState(() => _query = value),
              ),
            ),
            const SizedBox(height: ArcticSpacing.sm),
            Expanded(
              child: techniciansAsync.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, _) => _ErrorState(
                  message: error is AppException
                      ? error.message(
                          Localizations.localeOf(context).languageCode,
                        )
                      : l.techPickerLoadError,
                  onRetry: () => ref.invalidate(techniciansProvider),
                ),
                data: (_) => _buildList(context, scrollController),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildList(BuildContext context, ScrollController controller) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final all = widget.allowArchived
        ? (ref.watch(techniciansProvider).value ?? const <TechnicianProfile>[])
        : (ref.watch(activeTechniciansProvider).value ??
              const <TechnicianProfile>[]);
    final visible = all.where((t) => _matches(t, _query)).toList();
    final selectedId = widget.selectedId ?? '';
    final showNone = widget.allowNone && _query.trim().isEmpty;

    return ListView(
      controller: controller,
      children: [
        if (showNone)
          _PickerRow(
            icon: Icons.person_off_outlined,
            title: l.techPickerNone,
            selected: selectedId.isEmpty,
            onTap: () => Navigator.of(context).pop(const _Pick(null)),
          ),
        _PickerRow(
          icon: Icons.person_add_alt_1_rounded,
          title: l.addTechnician,
          accent: true,
          onTap: _addTechnician,
        ),
        for (final tech in visible)
          _PickerRow(
            icon: Icons.engineering_outlined,
            title: tech.displayName,
            phoneE164: tech.name.trim().isEmpty ? '' : tech.primaryPhone,
            archived: tech.archived,
            selected: tech.id == selectedId,
            onTap: () => Navigator.of(context).pop(_Pick(tech)),
          ),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.all(ArcticSpacing.xl),
            child: Text(
              all.isEmpty ? l.techPickerEmpty : l.techPickerNoMatches,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.phoneE164 = '',
    this.selected = false,
    this.accent = false,
    this.archived = false,
  });

  final IconData icon;
  final String title;
  final String phoneE164;
  final bool selected;
  final bool accent;
  final bool archived;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final color = (selected || accent) ? scheme.primary : scheme.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      onTap: onTap,
      label: phoneE164.isEmpty
          ? title
          : '$title, ${PhoneNormalizer.format(TechnicianPhone(e164: phoneE164))}',
      child: ExcludeSemantics(
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _rowHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: ArcticSpacing.lg,
                vertical: ArcticSpacing.xs,
              ),
              child: Row(
                children: [
                  Icon(icon, color: color),
                  const SizedBox(width: ArcticSpacing.md),
                  Expanded(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: archived ? scheme.outline : color,
                            fontWeight: selected ? FontWeight.w600 : null,
                          ),
                        ),
                        if (phoneE164.isNotEmpty) _PhoneText(e164: phoneE164),
                      ],
                    ),
                  ),
                  if (selected)
                    Icon(Icons.check_rounded, color: scheme.primary),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ErrorState extends StatelessWidget {
  const _ErrorState({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ArcticSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, color: theme.colorScheme.error),
            const SizedBox(height: ArcticSpacing.sm),
            Text(message, textAlign: TextAlign.center),
            const SizedBox(height: ArcticSpacing.md),
            OutlinedButton.icon(
              onPressed: onRetry,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l.tryAgain),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddTechnicianDialog extends ConsumerStatefulWidget {
  const _AddTechnicianDialog({required this.defaultCountry});

  final String defaultCountry;

  @override
  ConsumerState<_AddTechnicianDialog> createState() =>
      _AddTechnicianDialogState();
}

class _AddTechnicianDialogState extends ConsumerState<_AddTechnicianDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  TechnicianPhone? _phone;
  bool _saving = false;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    final locale = Localizations.localeOf(context).languageCode;
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      final saved = await ref
          .read(technicianRepositoryProvider)
          .save(
            TechnicianProfile(
              name: _nameController.text.trim(),
              phones: [if (_phone != null) _phone!.copyWith(isPrimary: true)],
            ),
          );
      if (mounted) Navigator.of(context).pop(saved);
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = error.message(locale);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);

    return AlertDialog(
      title: Text(l.addTechnician),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextFormField(
              controller: _nameController,
              autofocus: true,
              enabled: !_saving,
              textInputAction: TextInputAction.next,
              inputFormatters: [LengthLimitingTextInputFormatter(80)],
              decoration: InputDecoration(
                labelText: l.name,
                prefixIcon: const Icon(Icons.person_outline_rounded),
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l.techPickerNameRequired
                  : null,
            ),
            const SizedBox(height: ArcticSpacing.md),
            IgnorePointer(
              ignoring: _saving,
              child: PhoneInputField(
                defaultCountry: widget.defaultCountry,
                onChanged: (phone) => _phone = phone,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: ArcticSpacing.md),
              Text(
                _error!,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.error,
                ),
              ),
            ],
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving ? null : () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: _saving ? null : _save,
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : Text(l.save),
        ),
      ],
    );
  }
}
