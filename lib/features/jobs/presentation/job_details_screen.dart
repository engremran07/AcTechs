import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/job_share.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/payment_status_badge.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_widgets.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Live detail view of one job (`/jobs/:id`).
///
/// Shows every job field, the technician snapshot with call/WhatsApp buttons,
/// the assignment history, and a timeline. Owner actions: change status,
/// toggle payment, reassign the technician (any status), edit the shared
/// allotment, edit, and share.
class JobDetailsScreen extends ConsumerWidget {
  const JobDetailsScreen({super.key, required this.jobId});

  final String jobId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final jobAsync = ref.watch(jobDetailProvider(jobId));
    final job = jobAsync.value;
    final invoice = job?.invoiceNumber.trim() ?? '';

    return Scaffold(
      appBar: AppBar(
        title: Text(
          invoice.isEmpty ? l.jobDetails : AppFormatters.safeText(invoice),
        ),
        actions: [
          if (job != null) ...[
            IconButton(
              tooltip: l.editJob,
              icon: const Icon(Icons.edit_outlined),
              onPressed: () => context.push('/jobs/${job.id}/edit'),
            ),
            IconButton(
              tooltip: l.shareViaWhatsApp,
              icon: const Icon(Icons.share_rounded),
              onPressed: () => JobShare.shareJob(context, job),
            ),
          ],
        ],
      ),
      body: jobAsync.when(
        loading: () => const AppScaffoldBody(
          padding: EdgeInsets.all(ArcticSpacing.lg),
          child: ArcticShimmer(count: 4, height: 120),
        ),
        error: (error, _) => AppScaffoldBody(
          child: Center(
            child: SingleChildScrollView(
              child: ErrorCard(
                exception: error is AppException
                    ? error
                    : JobException.loadFailed(),
                locale: Localizations.localeOf(context).languageCode,
                onRetry: () => ref.invalidate(jobDetailProvider(jobId)),
              ),
            ),
          ),
        ),
        data: (data) => data == null
            ? const AppScaffoldBody(child: _NotFound())
            : ListView(
                padding: AppScaffoldBody.listPadding(
                  context,
                  padding: const EdgeInsets.all(ArcticSpacing.lg),
                ),
                children: [
                  _HeaderCard(job: data),
                  JobDetailsActionsCard(job: data),
                  JobDetailsTechnicianCard(job: data),
                  JobDetailsWorkCard(job: data),
                  JobDetailsTimelineCard(job: data),
                ],
              ),
      ),
    );
  }
}

class _NotFound extends StatelessWidget {
  const _NotFound();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(ArcticSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.search_off_rounded,
              size: 40,
              color: theme.colorScheme.onSurfaceVariant,
            ),
            const SizedBox(height: ArcticSpacing.md),
            Text(l.jobDetailsNotFoundTitle, style: theme.textTheme.titleMedium),
            const SizedBox(height: ArcticSpacing.xs),
            Text(
              l.jobDetailsNotFoundBody,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Client name, lifecycle and payment badges, and the core invoice facts.
class _HeaderCard extends StatelessWidget {
  const _HeaderCard({required this.job});

  final JobModel job;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppFormatters.safeText(job.clientName),
            style: theme.textTheme.titleLarge,
          ),
          const SizedBox(height: ArcticSpacing.sm),
          Wrap(
            spacing: ArcticSpacing.sm,
            runSpacing: ArcticSpacing.xs,
            children: [
              JobStatusBadge(status: job.status),
              PaymentStatusBadge(status: job.paymentStatus, paidAt: job.paidAt),
            ],
          ),
          const SizedBox(height: ArcticSpacing.md),
          JobDetailsInfoRow(
            label: l.invoiceNumber,
            value: AppFormatters.safeText(job.invoiceNumber),
            ltrValue: true,
          ),
          if (job.companyName.trim().isNotEmpty)
            JobDetailsInfoRow(
              label: l.company,
              value: AppFormatters.safeText(job.companyName),
            ),
          if (job.date != null)
            JobDetailsInfoRow(
              label: l.date,
              value: AppFormatters.date(job.date),
              ltrValue: true,
            ),
          if (job.clientContact.trim().isNotEmpty)
            JobDetailsInfoRow(
              label: l.clientContact,
              value: AppFormatters.safeText(job.clientContact),
              ltrValue: true,
            ),
        ],
      ),
    );
  }
}
