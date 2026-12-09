import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/list_controls.dart';
import 'package:ac_techs/core/widgets/shell_insets.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Client companies whose invoices become jobs: list, add/edit form and
/// activate/deactivate.
class CompaniesScreen extends ConsumerStatefulWidget {
  const CompaniesScreen({super.key});

  @override
  ConsumerState<CompaniesScreen> createState() => _CompaniesScreenState();
}

class _CompaniesScreenState extends ConsumerState<CompaniesScreen> {
  String _search = '';

  Future<void> _toggleActive(CompanyModel company) async {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    try {
      await ref
          .read(companyRepositoryProvider)
          .setActive(company.id, !company.isActive);
      if (!mounted) return;
      AppFeedback.success(
        context,
        message: company.isActive ? l.companyDeactivated : l.companyActivated,
      );
    } on AppException catch (e) {
      if (!mounted) return;
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  List<CompanyModel> _filter(List<CompanyModel> all) {
    final query = _search.trim().toLowerCase();
    if (query.isEmpty) return all;
    return [
      for (final company in all)
        if (company.name.toLowerCase().contains(query)) company,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final companiesAsync = ref.watch(companiesProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.companies)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCompanyFormSheet(context),
        icon: const Icon(Icons.add_business_rounded),
        label: Text(l.addCompany),
      ),
      floatingActionButtonLocation: ShellFabLocation(
        ShellInsets.of(context).bottomInset,
      ),
      body: companiesAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(ArcticSpacing.lg),
          child: ArcticShimmer(count: 4),
        ),
        error: (error, _) => _buildError(context, error),
        data: (companies) => _buildList(context, companies),
      ),
    );
  }

  Widget _buildError(BuildContext context, Object error) {
    return AppScaffoldBody(
      child: Center(
        child: SingleChildScrollView(
          child: ErrorCard(
            exception: error is AppException
                ? error
                : NetworkException.syncFailed(),
            locale: Localizations.localeOf(context).languageCode,
            onRetry: () => ref.invalidate(companiesProvider),
          ),
        ),
      ),
    );
  }

  Widget _buildList(BuildContext context, List<CompanyModel> companies) {
    final l = context.l10n;
    final filtered = _filter(companies);
    final animate = !MediaQuery.disableAnimationsOf(context);
    return ListView(
      padding: AppScaffoldBody.listPadding(
        context,
        // The extra bottom space keeps the last card clear of the FAB.
        padding: const EdgeInsets.fromLTRB(
          ArcticSpacing.lg,
          ArcticSpacing.sm,
          ArcticSpacing.lg,
          88,
        ),
      ),
      children: [
        if (companies.isNotEmpty) ...[
          ArcticSearchBar(
            onChanged: (value) => setState(() => _search = value),
          ),
          const SizedBox(height: ArcticSpacing.md),
        ],
        if (companies.isEmpty)
          _CompaniesEmpty(title: l.companiesEmpty, hint: l.companiesEmptyHint)
        else if (filtered.isEmpty)
          _CompaniesEmpty(title: l.companiesNoMatch)
        else
          for (final company in filtered)
            _animated(
              animate,
              _CompanyCard(
                key: ValueKey(company.id),
                company: company,
                onEdit: () => showCompanyFormSheet(context, company: company),
                onToggleActive: () => _toggleActive(company),
              ),
            ),
      ],
    );
  }

  Widget _animated(bool animate, Widget child) {
    if (!animate) return child;
    return child.animate().fadeIn(duration: 200.ms);
  }
}

class _CompaniesEmpty extends StatelessWidget {
  const _CompaniesEmpty({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: ArcticSpacing.xxl),
      child: Column(
        children: [
          Icon(
            Icons.business_outlined,
            size: 48,
            color: theme.colorScheme.outline,
          ),
          const SizedBox(height: ArcticSpacing.md),
          Text(
            title,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleMedium,
          ),
          if (hint != null) ...[
            const SizedBox(height: ArcticSpacing.xs),
            Text(
              hint!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Actions offered by the company card overflow menu.
enum _CompanyCardAction { edit, toggleActive }

class _CompanyCard extends StatelessWidget {
  const _CompanyCard({
    super.key,
    required this.company,
    required this.onEdit,
    required this.onToggleActive,
  });

  final CompanyModel company;
  final VoidCallback onEdit;
  final VoidCallback onToggleActive;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final palette = StatusPalette.of(context);
    final subtle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ArcticCard(
      onTap: onEdit,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary.withValues(alpha: 0.12),
              borderRadius: ArcticRadius.mdAll,
            ),
            child: Icon(
              Icons.business_rounded,
              color: theme.colorScheme.primary,
            ),
          ),
          const SizedBox(width: ArcticSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        company.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.titleMedium,
                      ),
                    ),
                    if (!company.isActive) ...[
                      const SizedBox(width: ArcticSpacing.sm),
                      StatusPill(
                        icon: Icons.pause_circle_outline_rounded,
                        label: l.inactive,
                        color: palette.warning,
                      ),
                    ],
                  ],
                ),
                if (company.hasCustomInvoicePeriod)
                  Padding(
                    padding: const EdgeInsetsDirectional.only(
                      top: ArcticSpacing.xs,
                    ),
                    child: Text(
                      '${l.invoicePeriod}: '
                      '${company.invoicePeriodStartDay} – '
                      '${company.invoicePeriodEndDay}',
                      style: subtle,
                    ),
                  ),
              ],
            ),
          ),
          PopupMenuButton<_CompanyCardAction>(
            onSelected: (action) {
              if (action == _CompanyCardAction.edit) {
                onEdit();
              } else {
                onToggleActive();
              }
            },
            itemBuilder: (_) => [
              PopupMenuItem(
                value: _CompanyCardAction.edit,
                child: Text(l.editCompany),
              ),
              PopupMenuItem(
                value: _CompanyCardAction.toggleActive,
                child: Text(company.isActive ? l.deactivate : l.activate),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Opens the add/edit company sheet and shows the saved snackbar on success.
Future<void> showCompanyFormSheet(
  BuildContext context, {
  CompanyModel? company,
}) async {
  final isEdit = company != null;
  final saved = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    // Above the floating shell bar so the whole form stays visible.
    useRootNavigator: true,
    builder: (_) => CompanyFormSheet(company: company),
  );
  if (saved == true && context.mounted) {
    AppFeedback.success(
      context,
      message: isEdit
          ? context.l10n.companyUpdated
          : context.l10n.companyCreated,
    );
  }
}

/// Add/edit form: name, optional billing window days and active toggle.
/// There is no Save/Done button: the keyboard "done" action or dismissing
/// the sheet saves valid input and pops `true`. A blank new form is discarded.
class CompanyFormSheet extends ConsumerStatefulWidget {
  const CompanyFormSheet({super.key, this.company});

  final CompanyModel? company;

  @override
  ConsumerState<CompanyFormSheet> createState() => _CompanyFormSheetState();
}

class _CompanyFormSheetState extends ConsumerState<CompanyFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final _nameCtrl = TextEditingController(
    text: widget.company?.name ?? '',
  );
  // Blank for new companies: the period is optional and defaults to 1–31.
  late final _startDayCtrl = TextEditingController(
    text: widget.company == null
        ? ''
        : '${widget.company!.invoicePeriodStartDay}',
  );
  late final _endDayCtrl = TextEditingController(
    text: widget.company == null
        ? ''
        : '${widget.company!.invoicePeriodEndDay}',
  );
  late bool _active = widget.company?.isActive ?? true;
  bool _saving = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _startDayCtrl.dispose();
    _endDayCtrl.dispose();
    super.dispose();
  }

  /// Period days are optional; blank falls back to the model defaults (1/31).
  String? _validateDay(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final day = int.tryParse(text);
    if (day == null || day < 1 || day > 31) {
      return context.l10n.companiesDayInvalid;
    }
    return null;
  }

  bool get _isUnchanged {
    final c = widget.company;
    final name = _nameCtrl.text.trim();
    final start = _startDayCtrl.text.trim();
    final end = _endDayCtrl.text.trim();
    if (c == null) {
      return name.isEmpty && start.isEmpty && end.isEmpty && _active;
    }
    return name == c.name &&
        start == '${c.invoicePeriodStartDay}' &&
        end == '${c.invoicePeriodEndDay}' &&
        _active == c.isActive;
  }

  /// Dismissal path: discard untouched forms, otherwise validate and save.
  Future<void> _close() async {
    if (_saving) return;
    if (_isUnchanged) {
      Navigator.of(context).pop(false);
      return;
    }
    await _save();
  }

  Future<void> _save() async {
    if (_saving || !(_formKey.currentState?.validate() ?? false)) return;
    final locale = Localizations.localeOf(context).languageCode;
    setState(() => _saving = true);
    final base = widget.company ?? const CompanyModel(name: '');
    final model = base.copyWith(
      name: _nameCtrl.text.trim(),
      invoicePeriodStartDay: int.tryParse(_startDayCtrl.text.trim()) ?? 1,
      invoicePeriodEndDay: int.tryParse(_endDayCtrl.text.trim()) ?? 31,
      isActive: _active,
    );
    try {
      await ref.read(companyRepositoryProvider).save(model);
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on AppException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      AppFeedback.error(context, message: e.message(locale));
    }
  }

  InputDecoration _dayDecoration(String label) {
    return InputDecoration(labelText: label);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final dayFormatters = [
      const WesternDigitsInputFormatter(),
      LengthLimitingTextInputFormatter(2),
    ];
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _close();
      },
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.viewInsetsOf(context).bottom,
        ),
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(ArcticSpacing.lg),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.company == null ? l.addCompany : l.editCompany,
                          style: theme.textTheme.titleLarge,
                        ),
                        const SizedBox(height: ArcticSpacing.lg),
                        TextFormField(
                          controller: _nameCtrl,
                          autofocus: widget.company == null,
                          textInputAction: TextInputAction.done,
                          onFieldSubmitted: (_) => _save(),
                          decoration: InputDecoration(labelText: l.companyName),
                          validator: (value) => (value ?? '').trim().isEmpty
                              ? l.companiesNameRequired
                              : null,
                        ),
                        const SizedBox(height: ArcticSpacing.md),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _startDayCtrl,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _save(),
                                inputFormatters: [
                                  ...dayFormatters,
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: _dayDecoration(
                                  l.invoicePeriodStartDay,
                                ),
                                validator: _validateDay,
                              ),
                            ),
                            const SizedBox(width: ArcticSpacing.md),
                            Expanded(
                              child: TextFormField(
                                controller: _endDayCtrl,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _save(),
                                inputFormatters: [
                                  ...dayFormatters,
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: _dayDecoration(
                                  l.invoicePeriodEndDay,
                                ),
                                validator: _validateDay,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: ArcticSpacing.xs),
                        Text(
                          l.invoicePeriodHelp,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: ArcticSpacing.sm),
                        SwitchListTile(
                          value: _active,
                          onChanged: (value) => setState(() => _active = value),
                          title: Text(l.active),
                          contentPadding: EdgeInsets.zero,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (_saving) const LinearProgressIndicator(),
            ],
          ),
        ),
      ),
    );
  }
}
