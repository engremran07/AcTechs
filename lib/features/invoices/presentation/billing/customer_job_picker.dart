import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/list_controls.dart';
import 'package:ac_techs/features/invoices/services/customer_invoice_draft.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

Future<JobModel?> showCustomerJobPicker(BuildContext context) =>
    showModalBottomSheet<JobModel>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => const _CustomerJobSheet(),
    );

class _CustomerJobSheet extends ConsumerStatefulWidget {
  const _CustomerJobSheet();

  @override
  ConsumerState<_CustomerJobSheet> createState() => _CustomerJobSheetState();
}

class _CustomerJobSheetState extends ConsumerState<_CustomerJobSheet> {
  final List<JobModel> _jobs = [];
  Object? _cursor;
  Object? _error;
  bool _loading = false;
  bool _hasMore = true;
  String _search = '';

  @override
  void initState() {
    super.initState();
    Future.microtask(_load);
  }

  Future<void> _load() async {
    if (!mounted || _loading) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      // One explicit bounded page, not another job listener. Search is local
      // across loaded pages; Load more keeps older ingested customers reachable.
      final page = await ref
          .read(jobQueryRepositoryProvider)
          .fetchPage(const JobQuery(), cursor: _cursor, pageSize: 10);
      if (!mounted) return;
      setState(() {
        final seen = _jobs.map((job) => job.id).toSet();
        _jobs.addAll(
          page.jobs.where(
            (job) => CustomerInvoiceDraft.canSelect(job) && seen.add(job.id),
          ),
        );
        _cursor = page.cursor;
        _hasMore = page.hasMore;
      });
    } on Object catch (error) {
      if (mounted) setState(() => _error = error);
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final error = _error;
    final query = _search.trim().toLowerCase();
    final jobs = _jobs.where(
      (job) => [
        job.clientName,
        job.clientContact,
        job.invoiceNumber,
        job.customerArea,
        job.customerCity,
      ].any((value) => value.toLowerCase().contains(query)),
    );
    return Padding(
      padding: EdgeInsetsDirectional.fromSTEB(
        ArcticSpacing.lg,
        ArcticSpacing.lg,
        ArcticSpacing.lg,
        ArcticSpacing.lg + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SizedBox(
        height: MediaQuery.sizeOf(context).height * 0.7,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              l10n.customerInvoiceSelectJob,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: ArcticSpacing.md),
            ArcticSearchBar(
              hint: l10n.billingIntakeSearchHint,
              onChanged: (value) => setState(() => _search = value),
            ),
            Expanded(
              child: ListView(
                children: [
                  for (final job in jobs)
                    ListTile(
                      title: Text(
                        NumeralNormalizer.normalizeForDisplay(job.clientName),
                      ),
                      isThreeLine: true,
                      subtitle: Text(
                        NumeralNormalizer.normalizeForDisplay(
                          [
                            l10n.customerInvoiceJobReference(
                              _shortJobId(job.id),
                            ),
                            l10n.customerInvoiceJobDate(
                              AppFormatters.date(job.date).isEmpty
                                  ? '-'
                                  : AppFormatters.date(job.date),
                            ),
                            l10n.customerInvoiceJobSourceInvoice(
                              job.invoiceNumber.isEmpty
                                  ? '-'
                                  : job.invoiceNumber,
                            ),
                            job.clientContact,
                            l10n.customerInvoiceJobTechnicians(
                              _technicianNames(job, l10n.unassigned),
                            ),
                            [job.customerArea, job.customerCity]
                                .where((part) => part.trim().isNotEmpty)
                                .join(', '),
                          ].where((part) => part.trim().isNotEmpty).join(' • '),
                        ),
                      ),
                      onTap: () => context.pop(job),
                    ),
                  if (_loading) const ArcticShimmer(count: 2),
                  if (!_loading && jobs.isEmpty)
                    Text(l10n.noJobsFound, textAlign: TextAlign.center),
                  if (error != null)
                    ErrorCard(
                      exception: error is AppException
                          ? error
                          : JobException.loadFailed(),
                      locale: Localizations.localeOf(context).languageCode,
                      onRetry: _load,
                    ),
                  if (_hasMore && !_loading && _error == null)
                    TextButton(
                      onPressed: _load,
                      child: Text(l10n.jobsLoadMore),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _shortJobId(String id) =>
      id.substring(0, id.length < 8 ? id.length : 8);

  String _technicianNames(JobModel job, String unassigned) {
    final names = job.technicianShares
        .map((share) => share.technicianName.trim())
        .where((name) => name.isNotEmpty)
        .toSet();
    if (names.isEmpty && job.technicianName.trim().isNotEmpty) {
      names.add(job.technicianName.trim());
    }
    return names.isEmpty ? unassigned : names.join(', ');
  }
}
