import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/category_translator.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/core/widgets/technician_contact_row.dart';
import 'package:ac_techs/core/widgets/technician_picker.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_share_sheet.dart';
import 'package:ac_techs/l10n/app_localizations.dart';
import 'package:ac_techs/l10n/l10n.dart';

// Section cards of JobDetailsScreen. They live here (not in a widgets/
// subfolder) only because the authoring environment could not create new
// directories; they are private to the job details screen.

/// Icon and localized label for a [JobStatus]; mirrors `JobStatusBadge`.
(IconData, String) jobStatusView(AppLocalizations l, JobStatus status) {
  return switch (status) {
    JobStatus.open => (Icons.play_circle_outline_rounded, l.jobStatusOpen),
    JobStatus.completed => (Icons.check_circle_rounded, l.completed),
    JobStatus.partial => (Icons.timelapse_rounded, l.jobStatusPartial),
    JobStatus.postponed => (Icons.pause_circle_outline_rounded, l.postponed),
    JobStatus.cancelled => (Icons.cancel_rounded, l.cancelled),
  };
}

/// Label/value row. [ltrValue] keeps numeric values (invoices, phones, dates)
/// left-to-right in RTL locales; digits are always Western.
class JobDetailsInfoRow extends StatelessWidget {
  const JobDetailsInfoRow({
    super.key,
    required this.label,
    required this.value,
    this.ltrValue = false,
  });

  final String label;
  final String value;
  final bool ltrValue;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.xs),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.start,
              textDirection: ltrValue ? TextDirection.ltr : null,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }
}

/// Status change and payment toggle; both write through repositories.
class JobDetailsActionsCard extends ConsumerWidget {
  const JobDetailsActionsCard({super.key, required this.job});

  final JobModel job;

  /// Shared lifecycle flow for job details and today's cards.
  static Future<void> changeStatus(
    BuildContext context,
    WidgetRef ref,
    JobModel job,
  ) async {
    final l = context.l10n;
    final target = await showModalBottomSheet<JobStatus>(
      context: context,
      showDragHandle: true,
      builder: (sheet) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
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
                  l.updateStatus,
                  style: Theme.of(sheet).textTheme.titleMedium,
                ),
              ),
            ),
            for (final status in JobStatus.values)
              if (status != job.status &&
                  (status != JobStatus.partial || job.totalUnits > 0))
                ListTile(
                  leading: Icon(jobStatusView(l, status).$1),
                  title: Text(jobStatusView(l, status).$2),
                  onTap: () => Navigator.of(sheet).pop(status),
                ),
          ],
        ),
      ),
    );
    if (target == null || !context.mounted) return;

    int? unitsPending;
    String? pendingReason;
    if (target == JobStatus.partial) {
      final partial = await showDialog<({int units, String reason})>(
        context: context,
        builder: (_) => _PartialDialog(maxUnits: job.totalUnits),
      );
      if (partial == null || !context.mounted) return;
      unitsPending = partial.units;
      pendingReason = partial.reason.isEmpty ? null : partial.reason;
    } else if (target == JobStatus.cancelled) {
      final confirmed = await _confirmCancel(context);
      if (!confirmed || !context.mounted) return;
    } else if (target == JobStatus.postponed) {
      final reason = await showDialog<String>(
        context: context,
        builder: (_) => _PostponeDialog(reason: job.pendingReason),
      );
      if (reason == null || !context.mounted) return;
      pendingReason = reason;
    }

    try {
      await ref
          .read(jobRepositoryProvider)
          .setStatus(
            job.id,
            target,
            unitsPending: unitsPending,
            pendingReason: pendingReason,
          );
      if (!context.mounted) return;
      AppFeedback.success(context, message: l.jobDetailsStatusUpdated);
    } on AppException catch (error) {
      if (!context.mounted) return;
      AppFeedback.error(
        context,
        message: error.message(Localizations.localeOf(context).languageCode),
      );
    } catch (_) {
      if (!context.mounted) return;
      AppFeedback.error(
        context,
        message: JobException.loadFailed().message(
          Localizations.localeOf(context).languageCode,
        ),
      );
    }
  }

  static Future<bool> _confirmCancel(BuildContext context) async {
    final l = context.l10n;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialog) {
        final scheme = Theme.of(dialog).colorScheme;
        return AlertDialog(
          title: Text(l.jobDetailsCancelTitle),
          content: Text(l.jobDetailsCancelBody),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialog).pop(false),
              child: Text(l.jobDetailsKeepJob),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: scheme.error,
                foregroundColor: scheme.onError,
              ),
              onPressed: () => Navigator.of(dialog).pop(true),
              child: Text(l.jobDetailsCancelConfirm),
            ),
          ],
        );
      },
    );
    return confirmed ?? false;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    return ArcticCard(
      child: Wrap(
        spacing: ArcticSpacing.sm,
        runSpacing: ArcticSpacing.sm,
        children: [
          FilledButton.tonalIcon(
            icon: const Icon(Icons.published_with_changes_rounded),
            label: Text(l.updateStatus),
            onPressed: () => changeStatus(context, ref, job),
          ),
          FilledButton.tonalIcon(
            icon: Icon(
              job.isPaid ? Icons.money_off_rounded : Icons.paid_rounded,
            ),
            label: Text(l.companyPaymentsTitle),
            onPressed: () => context.push('/payments'),
          ),
        ],
      ),
    );
  }
}

class _PostponeDialog extends StatefulWidget {
  const _PostponeDialog({required this.reason});

  final String reason;

  @override
  State<_PostponeDialog> createState() => _PostponeDialogState();
}

class _PostponeDialogState extends State<_PostponeDialog> {
  late final _controller = TextEditingController(text: widget.reason);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.postponed),
      content: TextField(
        controller: _controller,
        autofocus: true,
        inputFormatters: [LengthLimitingTextInputFormatter(200)],
        decoration: InputDecoration(labelText: l.jobDetailsReasonLabel),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(_controller.text.trim()),
          child: Text(l.save),
        ),
      ],
    );
  }
}

/// Units pending (1..max) and an optional reason for a partial job.
class _PartialDialog extends StatefulWidget {
  const _PartialDialog({required this.maxUnits});

  final int maxUnits;

  @override
  State<_PartialDialog> createState() => _PartialDialogState();
}

class _PartialDialogState extends State<_PartialDialog> {
  final _formKey = GlobalKey<FormState>();
  final _unitsController = TextEditingController();
  final _reasonController = TextEditingController();

  int get _max => widget.maxUnits;

  @override
  void dispose() {
    _unitsController.dispose();
    _reasonController.dispose();
    super.dispose();
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    Navigator.of(context).pop((
      units: int.parse(_unitsController.text.trim()),
      reason: _reasonController.text.trim(),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AlertDialog(
      title: Text(l.jobDetailsPartialTitle),
      scrollable: true,
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _unitsController,
              autofocus: true,
              keyboardType: TextInputType.number,
              textInputAction: TextInputAction.next,
              inputFormatters: [
                const WesternDigitsInputFormatter(),
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(4),
              ],
              decoration: InputDecoration(
                labelText: l.jobDetailsUnitsPendingLabel,
                prefixIcon: const Icon(Icons.timelapse_rounded),
              ),
              validator: (value) {
                final parsed = int.tryParse((value ?? '').trim());
                if (parsed == null || parsed < 1 || parsed > _max) {
                  return l.jobDetailsUnitsPendingInvalid(_max);
                }
                return null;
              },
            ),
            const SizedBox(height: ArcticSpacing.md),
            TextFormField(
              controller: _reasonController,
              inputFormatters: [LengthLimitingTextInputFormatter(200)],
              decoration: InputDecoration(
                labelText: l.jobDetailsReasonLabel,
                prefixIcon: const Icon(Icons.notes_rounded),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l.cancel),
        ),
        FilledButton(onPressed: _save, child: Text(l.save)),
      ],
    );
  }
}

/// Technician snapshot with call/WhatsApp buttons, reassignment (allowed in
/// every status), the shared-work allotment, and the append-only assignment
/// history.
class JobDetailsTechnicianCard extends ConsumerWidget {
  const JobDetailsTechnicianCard({super.key, required this.job});

  final JobModel job;

  Future<void> _reassign(
    BuildContext context,
    WidgetRef ref,
    TechnicianProfile? to,
  ) async {
    final l = context.l10n;
    try {
      await ref
          .read(jobRepositoryProvider)
          .reassignTechnician(jobId: job.id, to: to);
      if (!context.mounted) return;
      AppFeedback.success(context, message: l.jobDetailsReassigned);
    } on AppException catch (error) {
      if (!context.mounted) return;
      AppFeedback.error(
        context,
        message: error.message(Localizations.localeOf(context).languageCode),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final log = job.assignmentLog.reversed.toList(growable: false);

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(l.technician, style: theme.textTheme.titleMedium),
              ),
              TextButton.icon(
                icon: const Icon(Icons.swap_horiz_rounded),
                label: Text(
                  job.hasTechnician ? l.jobDetailsReassign : l.jobDetailsAssign,
                ),
                onPressed: () => showTechnicianPickerSheet(
                  context,
                  selectedId: job.technicianId.isEmpty
                      ? null
                      : job.technicianId,
                  onChanged: (tech) => _reassign(context, ref, tech),
                ),
              ),
            ],
          ),
          if (job.hasTechnician)
            TechnicianContactRow(
              name: job.technicianName,
              phoneE164: job.technicianPhone,
            )
          else
            Text(
              l.unassigned,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          if (job.jobType == JobType.installation &&
              job.technicianShares.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.md),
            Text(l.jobDetailsShares, style: theme.textTheme.titleSmall),
            for (final share in job.technicianShares)
              _ShareSummaryRow(share: share),
          ],
          if (job.jobType == JobType.installation)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                icon: const Icon(Icons.call_split_rounded),
                label: Text(
                  job.technicianShares.isEmpty
                      ? l.jobDetailsShareWork
                      : l.jobDetailsEditShares,
                ),
                onPressed: () => showJobShareSheet(context, job),
              ),
            ),
          if (log.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.md),
            Text(
              l.jobDetailsAssignmentHistory,
              style: theme.textTheme.titleSmall,
            ),
            for (final entry in log)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: ArcticSpacing.sm,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.swap_horiz_rounded,
                      size: 18,
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: ArcticSpacing.sm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            entry.toTechnicianName.trim().isEmpty
                                ? l.unassigned
                                : AppFormatters.safeText(
                                    entry.toTechnicianName,
                                  ),
                            style: theme.textTheme.bodyMedium,
                          ),
                          Text(
                            l.jobDetailsAssignmentFrom(
                              entry.fromTechnicianName.trim().isEmpty
                                  ? l.unassigned
                                  : AppFormatters.safeText(
                                      entry.fromTechnicianName,
                                    ),
                            ),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      AppFormatters.dateTime(entry.at),
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ],
      ),
    );
  }
}

/// AC units, pending work, charges, expenses, notes and technician shares.
class JobDetailsWorkCard extends StatelessWidget {
  const JobDetailsWorkCard({super.key, required this.job});

  final JobModel job;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final charges = job.charges;
    final hasBracket =
        charges != null && (charges.acBracket || charges.bracketAmount > 0);
    final hasDelivery =
        charges != null &&
        (charges.deliveryCharge || charges.deliveryAmount > 0);
    final deliveryNote = charges?.deliveryNote.trim() ?? '';
    final hasCharges = hasBracket || hasDelivery || deliveryNote.isNotEmpty;

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          JobDetailsInfoRow(
            label: l.jobType,
            value: job.jobType == JobType.maintenance
                ? l.jobTypeMaintenance
                : l.jobTypeInstallation,
          ),
          if (job.jobType == JobType.installation) ...[
            Text(l.acUnits, style: theme.textTheme.titleMedium),
            for (final unit in job.acUnits)
              Padding(
                padding: const EdgeInsetsDirectional.only(
                  top: ArcticSpacing.xs,
                ),
                child: Row(
                  children: [
                    Expanded(child: Text(translateCategory(unit.type, l))),
                    Text(
                      '× ${unit.quantity}',
                      textDirection: TextDirection.ltr,
                      style: theme.textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            const Divider(height: ArcticSpacing.xl),
            Row(
              children: [
                Expanded(
                  child: Text(l.totalUnits, style: theme.textTheme.titleSmall),
                ),
                Text(
                  l.nUnits(job.totalUnits),
                  style: theme.textTheme.titleSmall,
                ),
              ],
            ),
          ],
          if (job.unitsPending > 0)
            JobDetailsInfoRow(
              label: l.jobDetailsUnitsPendingLabel,
              value: l.nUnits(job.unitsPending),
            ),
          if (job.pendingReason.trim().isNotEmpty)
            JobDetailsInfoRow(
              label: l.jobDetailsPendingReasonLabel,
              value: AppFormatters.safeText(job.pendingReason),
            ),
          if (hasCharges) ...[
            const SizedBox(height: ArcticSpacing.lg),
            Text(l.additionalCharges, style: theme.textTheme.titleMedium),
            if (hasBracket)
              JobDetailsInfoRow(
                label: job.effectiveBracketCount > 1
                    ? '${l.bracketLabel} × ${job.effectiveBracketCount}'
                    : l.bracketLabel,
                value: AppFormatters.currency(charges.bracketAmount),
                ltrValue: true,
              ),
            if (hasDelivery)
              JobDetailsInfoRow(
                label: l.deliveryLabel,
                value: AppFormatters.currency(charges.deliveryAmount),
                ltrValue: true,
              ),
            if (deliveryNote.isNotEmpty)
              JobDetailsInfoRow(
                label: l.location,
                value: AppFormatters.safeText(deliveryNote),
              ),
          ],
          if (job.expenses > 0)
            JobDetailsInfoRow(
              label: l.expenses,
              value: AppFormatters.currency(job.expenses),
              ltrValue: true,
            ),
          if (job.expenseNote.trim().isNotEmpty)
            JobDetailsInfoRow(
              label: l.expenseNote,
              value: AppFormatters.safeText(job.expenseNote),
            ),
          if (job.note.trim().isNotEmpty)
            JobDetailsInfoRow(
              label: l.notesLabel,
              value: AppFormatters.safeText(job.note),
            ),
        ],
      ),
    );
  }
}

/// One technician's allotment: name, per-type units, and bracket count.
class _ShareSummaryRow extends StatelessWidget {
  const _ShareSummaryRow({required this.share});

  final TechnicianShare share;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final parts = [
      for (final unit in share.units)
        '${translateCategory(unit.type, l)} × ${unit.quantity}',
      if (share.bracketCount > 0) '${l.bracketLabel} × ${share.bracketCount}',
    ];

    return Padding(
      padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.sm),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            Icons.engineering_outlined,
            size: 18,
            color: theme.colorScheme.onSurfaceVariant,
          ),
          const SizedBox(width: ArcticSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  share.technicianName.trim().isEmpty
                      ? l.unassigned
                      : AppFormatters.safeText(share.technicianName),
                  style: theme.textTheme.bodyMedium,
                ),
                if (parts.isNotEmpty)
                  Text(
                    parts.join(' · '),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

typedef _TimelineEvent = ({
  DateTime at,
  IconData icon,
  String title,
  String subtitle,
});

/// Chronological status timeline: creation, visits, payment, last update.
class JobDetailsTimelineCard extends StatelessWidget {
  const JobDetailsTimelineCard({super.key, required this.job});

  final JobModel job;

  String _visitLabel(AppLocalizations l, String kind) {
    return switch (kind) {
      'maintenance' => l.jobDetailsVisitMaintenance,
      'followup' => l.jobDetailsVisitFollowup,
      _ => l.jobDetailsVisitInstall,
    };
  }

  IconData _visitIcon(String kind) {
    return switch (kind) {
      'maintenance' => Icons.build_rounded,
      'followup' => Icons.replay_rounded,
      _ => Icons.handyman_rounded,
    };
  }

  List<_TimelineEvent> _events(AppLocalizations l) {
    final events = <_TimelineEvent>[];
    final createdAt = job.createdAt;
    if (createdAt != null) {
      events.add((
        at: createdAt,
        icon: Icons.add_circle_outline_rounded,
        title: l.jobDetailsCreated,
        subtitle: '',
      ));
    }
    for (final visit in job.visits) {
      final at = visit.at;
      if (at == null) continue;
      final parts = [
        if (visit.technicianName.trim().isNotEmpty)
          AppFormatters.safeText(visit.technicianName),
        if (visit.unitsDone > 0) l.nUnits(visit.unitsDone),
        if (visit.note.trim().isNotEmpty) AppFormatters.safeText(visit.note),
      ];
      events.add((
        at: at,
        icon: _visitIcon(visit.kind),
        title: _visitLabel(l, visit.kind),
        subtitle: parts.join(' · '),
      ));
    }
    final paidAt = job.paidAt;
    if (job.isPaid && paidAt != null) {
      events.add((
        at: paidAt,
        icon: Icons.paid_rounded,
        title: l.paymentStatusPaid,
        subtitle: '',
      ));
    }
    final updatedAt = job.updatedAt;
    if (updatedAt != null) {
      events.add((
        at: updatedAt,
        icon: Icons.update_rounded,
        title: l.jobDetailsUpdated,
        subtitle: jobStatusView(l, job.status).$2,
      ));
    }
    events.sort((a, b) => a.at.compareTo(b.at));
    return events;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final events = _events(l);
    if (events.isEmpty) return const SizedBox.shrink();

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l.jobDetailsTimeline, style: theme.textTheme.titleMedium),
          for (final event in events)
            Padding(
              padding: const EdgeInsetsDirectional.only(top: ArcticSpacing.sm),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(event.icon, size: 18, color: theme.colorScheme.primary),
                  const SizedBox(width: ArcticSpacing.sm),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(event.title, style: theme.textTheme.bodyMedium),
                        if (event.subtitle.isNotEmpty)
                          Text(
                            event.subtitle,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                      ],
                    ),
                  ),
                  Text(
                    AppFormatters.dateTime(event.at),
                    textDirection: TextDirection.ltr,
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
