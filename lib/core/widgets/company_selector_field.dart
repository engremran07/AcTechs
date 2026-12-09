import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/company_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Dropdown of the owner's active companies. A selected company that has
/// since been deactivated stays selectable so old jobs can still be edited.
class CompanySelectorField extends ConsumerWidget {
  const CompanySelectorField({
    super.key,
    required this.selectedCompanyId,
    required this.onChanged,
    this.enabled = true,
    this.includeNoCompanyOption = false,
    this.labelText,
    this.hintText,
    this.prefixIcon,
    this.validator,
  });

  final String? selectedCompanyId;
  final ValueChanged<CompanyModel?> onChanged;
  final bool enabled;
  final bool includeNoCompanyOption;
  final String? labelText;
  final String? hintText;
  final Widget? prefixIcon;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final companiesAsync = ref.watch(activeCompaniesProvider);
    final icon =
        prefixIcon ??
        Icon(
          Icons.apartment_rounded,
          color: theme.colorScheme.onSurfaceVariant,
        );

    final companies = companiesAsync.value;
    if (companies == null) {
      if (companiesAsync.hasError) {
        final error = companiesAsync.error;
        final message = error is AppException
            ? error.message(Localizations.localeOf(context).languageCode)
            : l.companyFieldLoadError;
        return InputDecorator(
          decoration: InputDecoration(
            labelText: labelText,
            prefixIcon: icon,
            errorText: message,
            suffixIcon: IconButton(
              tooltip: l.tryAgain,
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () => ref.invalidate(companiesProvider),
            ),
          ),
          child: const SizedBox(height: ArcticSpacing.lg),
        );
      }
      return InputDecorator(
        decoration: InputDecoration(labelText: labelText, prefixIcon: icon),
        child: const LinearProgressIndicator(),
      );
    }

    final selectedId = selectedCompanyId ?? '';
    final items = [...companies];
    if (selectedId.isNotEmpty && !items.any((c) => c.id == selectedId)) {
      final inactive = ref.watch(companyByIdProvider(selectedId));
      if (inactive != null) items.add(inactive);
    }
    final selected = items.where((c) => c.id == selectedId).firstOrNull;

    return DropdownButtonFormField<String>(
      key: ValueKey('company-field-${selected?.id ?? ''}'),
      initialValue: selected?.id,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: labelText,
        hintText: hintText ?? l.selectCompany,
        prefixIcon: icon,
      ),
      validator: validator,
      items: [
        if (includeNoCompanyOption)
          DropdownMenuItem<String>(
            value: '',
            child: Text(
              l.noCompany,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
        for (final company in items)
          DropdownMenuItem<String>(
            value: company.id,
            child: Text(company.name, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: !enabled
          ? null
          : (value) {
              if (value == null || value.isEmpty) {
                onChanged(null);
                return;
              }
              onChanged(items.where((c) => c.id == value).firstOrNull);
            },
    );
  }
}
