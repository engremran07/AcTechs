import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/core/widgets/technician_contact_row.dart';
import 'package:ac_techs/features/technicians/presentation/technician_card.dart'
    show countryFlag, technicianInitial;
import 'package:ac_techs/features/technicians/presentation/technician_form_sheet.dart';
import 'package:ac_techs/features/technicians/presentation/technician_job_summary.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Roster profile detail: phones with call/WhatsApp actions, note, bounded
/// job history, edit, and soft activate/deactivate (archive).
class TechnicianDetailScreen extends ConsumerWidget {
  const TechnicianDetailScreen({super.key, required this.technicianId});

  final String technicianId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final roster = ref.watch(techniciansProvider);
    final tech = ref.watch(technicianByIdProvider(technicianId));

    return Scaffold(
      appBar: AppBar(
        title: Text(tech?.displayName ?? l.technician),
        actions: [
          if (tech != null)
            IconButton(
              tooltip: l.editTechnician,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => showTechnicianFormSheet(context, initial: tech),
            ),
        ],
      ),
      body: roster.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(ArcticSpacing.lg),
          child: ArcticShimmer(height: 96, count: 3),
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
        data: (_) => tech == null
            ? _NotFound(message: l.techniciansNotFound)
            : _DetailBody(technician: tech),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppScaffoldBody(
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.person_search_outlined,
              size: 48,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: ArcticSpacing.md),
            Text(message, style: theme.textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}

class _DetailBody extends ConsumerWidget {
  const _DetailBody({required this.technician});

  final TechnicianProfile technician;

  Future<void> _setArchived(
    BuildContext context,
    WidgetRef ref,
    bool archived,
  ) async {
    final l = context.l10n;
    final locale = Localizations.localeOf(context).languageCode;
    final name = technician.displayName;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          archived
              ? l.techniciansArchiveTitle(name)
              : l.techniciansRestoreTitle(name),
        ),
        content: Text(
          archived ? l.techniciansArchiveBody : l.techniciansRestoreBody,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(l.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: Text(archived ? l.techniciansArchive : l.techniciansRestore),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    try {
      await ref
          .read(technicianRepositoryProvider)
          .setArchived(technician.id, archived);
      if (!context.mounted) return;
      AppFeedback.success(
        context,
        message: archived
            ? l.techniciansArchivedDone
            : l.techniciansRestoredDone,
      );
    } on AppException catch (error) {
      if (!context.mounted) return;
      AppFeedback.error(context, message: error.message(locale));
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final palette = StatusPalette.of(context);
    final archived = technician.archived;

    Widget body = ListView(
      padding: AppScaffoldBody.listPadding(
        context,
        padding: const EdgeInsets.all(ArcticSpacing.lg),
      ),
      children: [
        ArcticCard(
          child: Row(
            children: [
              CircleAvatar(
                radius: 24,
                child: Text(technicianInitial(technician.displayName)),
              ),
              const SizedBox(width: ArcticSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      technician.displayName,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: ArcticSpacing.xs),
                    StatusPill(
                      icon: archived
                          ? Icons.archive_outlined
                          : Icons.check_circle_outline_rounded,
                      label: archived ? l.techniciansArchivedBadge : l.active,
                      color: archived
                          ? theme.colorScheme.outline
                          : palette.success,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        ArcticCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                l.techniciansPhonesTitle,
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: ArcticSpacing.sm),
              if (technician.phones.isEmpty)
                Text(
                  l.techContactNoPhone,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                )
              else
                for (final phone in technician.phones)
                  _PhoneRow(
                    phone: phone,
                    showPrimary:
                        phone.isPrimary && technician.phones.length > 1,
                  ),
            ],
          ),
        ),
        if (technician.note.trim().isNotEmpty)
          ArcticCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(l.notesLabel, style: theme.textTheme.titleMedium),
                const SizedBox(height: ArcticSpacing.sm),
                Text(technician.note, style: theme.textTheme.bodyMedium),
              ],
            ),
          ),
        TechnicianJobSummary(technicianId: technician.id),
        const SizedBox(height: ArcticSpacing.sm),
        archived
            ? FilledButton.icon(
                onPressed: () => _setArchived(context, ref, false),
                icon: const Icon(Icons.unarchive_outlined),
                label: Text(l.techniciansRestore),
              )
            : OutlinedButton.icon(
                onPressed: () => _setArchived(context, ref, true),
                icon: const Icon(Icons.archive_outlined),
                label: Text(l.techniciansArchive),
                style: OutlinedButton.styleFrom(
                  foregroundColor: theme.colorScheme.error,
                ),
              ),
      ],
    );
    if (!MediaQuery.of(context).disableAnimations) {
      body = body.animate().fadeIn(duration: 200.ms);
    }
    return body;
  }
}

class _PhoneRow extends StatelessWidget {
  const _PhoneRow({required this.phone, required this.showPrimary});

  final TechnicianPhone phone;
  final bool showPrimary;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Row(
      children: [
        Text(countryFlag(phone.country)),
        const SizedBox(width: ArcticSpacing.sm),
        Expanded(
          child: TechnicianContactRow(
            name: '',
            phoneE164: phone.e164,
            compact: true,
          ),
        ),
        if (showPrimary) ...[
          const SizedBox(width: ArcticSpacing.xs),
          Text(
            l.techniciansPrimaryPhone,
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ],
    );
  }
}
