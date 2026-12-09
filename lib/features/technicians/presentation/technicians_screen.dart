import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/list_controls.dart';
import 'package:ac_techs/features/technicians/presentation/technician_card.dart';
import 'package:ac_techs/features/technicians/presentation/technician_form_sheet.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Technician roster: searchable active/archived list of profiles (names and
/// phones only — no accounts), with an add-technician FAB.
class TechniciansScreen extends ConsumerStatefulWidget {
  const TechniciansScreen({super.key});

  @override
  ConsumerState<TechniciansScreen> createState() => _TechniciansScreenState();
}

class _TechniciansScreenState extends ConsumerState<TechniciansScreen> {
  String _search = '';
  bool _showArchived = false;

  bool _matches(TechnicianProfile tech, String query, String queryDigits) {
    if (tech.name.toLowerCase().contains(query)) return true;
    if (queryDigits.isEmpty) return false;
    final trimmed = queryDigits.replaceFirst(RegExp('^0+'), '');
    return tech.phones.any((phone) {
      final digits = PhoneNormalizer.digitsOf(phone.e164);
      return digits.contains(queryDigits) ||
          (trimmed.isNotEmpty && digits.contains(trimmed));
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final roster = ref.watch(techniciansProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l.technicians)),
      floatingActionButton: FloatingActionButton(
        tooltip: l.addTechnician,
        onPressed: () => showTechnicianFormSheet(context),
        child: const Icon(Icons.person_add_alt_1_rounded),
      ),
      floatingActionButtonLocation: ShellFabLocation.of(context),
      body: roster.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(ArcticSpacing.lg),
          child: ArcticShimmer(height: 84, count: 6),
        ),
        error: (error, _) => Center(
          child: SingleChildScrollView(
            padding: AppScaffoldBody.listPadding(context),
            child: ErrorCard(
              exception: error is AppException
                  ? error
                  : TechnicianException.loadFailed(),
              locale: Localizations.localeOf(context).languageCode,
              onRetry: () => ref.invalidate(techniciansProvider),
            ),
          ),
        ),
        data: _content,
      ),
    );
  }

  Widget _content(List<TechnicianProfile> all) {
    final l = context.l10n;
    final query = _search.trim().toLowerCase();
    final queryDigits = NumeralNormalizer.toWesternDigits(
      query,
    ).replaceAll(RegExp(r'\D'), '');
    final active = all.where((t) => !t.archived).toList(growable: false);
    final archived = all.where((t) => t.archived).toList(growable: false);
    final pool = _showArchived ? archived : active;
    final filtered = query.isEmpty
        ? pool
        : pool
              .where((t) => _matches(t, query, queryDigits))
              .toList(growable: false);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(
            start: ArcticSpacing.lg,
            end: ArcticSpacing.lg,
            top: ArcticSpacing.md,
          ),
          child: ArcticSearchBar(
            hint: l.techPickerSearchHint,
            onChanged: (value) => setState(() => _search = value),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: ArcticSpacing.lg,
            vertical: ArcticSpacing.sm,
          ),
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Wrap(
              spacing: ArcticSpacing.sm,
              children: [
                ChoiceChip(
                  label: Text(l.techniciansActiveTab(active.length)),
                  selected: !_showArchived,
                  onSelected: (_) => setState(() => _showArchived = false),
                ),
                ChoiceChip(
                  label: Text(l.techniciansArchivedTab(archived.length)),
                  selected: _showArchived,
                  onSelected: (_) => setState(() => _showArchived = true),
                ),
              ],
            ),
          ),
        ),
        Expanded(child: _list(pool, filtered)),
      ],
    );
  }

  Widget _list(List<TechnicianProfile> pool, List<TechnicianProfile> filtered) {
    final l = context.l10n;
    if (pool.isEmpty) {
      return _EmptyState(
        message: _showArchived ? l.techniciansArchivedEmpty : l.techPickerEmpty,
      );
    }
    if (filtered.isEmpty) {
      return _EmptyState(message: l.techPickerNoMatches);
    }
    Widget list = ListView.builder(
      padding: AppScaffoldBody.listPadding(
        context,
        padding: const EdgeInsets.all(ArcticSpacing.lg),
      ),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final tech = filtered[index];
        return TechnicianCard(
          technician: tech,
          onTap: () => context.push('/technicians/${tech.id}'),
        );
      },
    );
    if (!MediaQuery.of(context).disableAnimations) {
      list = list.animate().fadeIn(duration: 200.ms);
    }
    return list;
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppScaffoldBody(
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(ArcticSpacing.xl),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.engineering_outlined,
                size: 48,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: ArcticSpacing.md),
              Text(
                message,
                textAlign: TextAlign.center,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
