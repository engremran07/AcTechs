import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ac_techs/core/widgets/shell_menu_button.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/company_badge.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/gesture_widgets.dart';
import 'package:ac_techs/core/widgets/list_controls.dart';
import 'package:ac_techs/core/widgets/payment_status_badge.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/core/widgets/technician_contact_row.dart';
import 'package:ac_techs/core/widgets/technician_picker.dart';
import 'package:ac_techs/features/companies/providers/company_providers.dart';
import 'package:ac_techs/features/jobs/providers/job_providers.dart';
import 'package:ac_techs/features/jobs/presentation/job_details_widgets.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Bounded, cursor-paginated history across all dates.
class JobsScreen extends ConsumerStatefulWidget {
  const JobsScreen({
    super.key,
    this.initialTechnicianId,
    this.initialCompanyId,
    this.initialPayment,
  });

  final String? initialTechnicianId;
  final String? initialCompanyId;

  /// 'paid' or 'unpaid'; anything else means no payment filter.
  final String? initialPayment;

  @override
  ConsumerState<JobsScreen> createState() => _JobsScreenState();
}

class _JobsScreenState extends ConsumerState<JobsScreen> {
  final _searchController = TextEditingController();
  String _search = '';
  String _technicianId = '';
  String _companyId = '';
  JobPaymentStatus? _payment;
  JobStatus? _status;
  List<JobModel> _jobs = [];
  Object? _cursor;
  Object? _error;
  bool _hasMore = false;
  bool _loading = true;
  bool _loadingMore = false;
  int _generation = 0;
  Timer? _searchTimer;
  bool _syncedWithRoute = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_syncedWithRoute) {
      _syncedWithRoute = true;
      _readInitialFilters();
      _load(reset: true);
    }
  }

  @override
  void didUpdateWidget(covariant JobsScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialTechnicianId != widget.initialTechnicianId ||
        oldWidget.initialCompanyId != widget.initialCompanyId ||
        oldWidget.initialPayment != widget.initialPayment) {
      setState(_readInitialFilters);
      _load(reset: true);
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchTimer?.cancel();
    _generation++;
    super.dispose();
  }

  /// Constructor values win; the route's query params are the fallback so a
  /// `context.go('/jobs?tech=…')` deep link still lands filtered.
  void _readInitialFilters() {
    _technicianId = (widget.initialTechnicianId ?? _routeParam('tech') ?? '')
        .trim();
    _companyId = (widget.initialCompanyId ?? _routeParam('company') ?? '')
        .trim();
    _payment = _parsePayment(widget.initialPayment ?? _routeParam('payment'));
  }

  String? _routeParam(String name) {
    if (GoRouter.maybeOf(context) == null) return null;
    try {
      return GoRouterState.of(context).uri.queryParameters[name];
    } catch (_) {
      return null;
    }
  }

  static JobPaymentStatus? _parsePayment(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'paid' => JobPaymentStatus.paid,
      'unpaid' => JobPaymentStatus.unpaid,
      _ => null,
    };
  }

  bool get _hasFilters =>
      _search.trim().isNotEmpty ||
      _technicianId.isNotEmpty ||
      _companyId.isNotEmpty ||
      _payment != null ||
      _status != null;

  JobQuery get _query => JobQuery(
    technicianId: _technicianId,
    companyId: _companyId,
    payment: _payment,
    status: _status,
    search: _search,
  );

  Future<void> _load({required bool reset}) async {
    if (!reset && (_loading || _loadingMore || !_hasMore)) return;
    if (reset) _searchTimer?.cancel();
    final generation = reset ? ++_generation : _generation;
    final query = _query;
    final cursor = reset ? null : _cursor;
    setState(() {
      _error = null;
      if (reset) {
        _jobs = [];
        _cursor = null;
        _hasMore = false;
        _loading = true;
        _loadingMore = false;
      } else {
        _loadingMore = true;
      }
    });
    try {
      final page = await ref
          .read(jobQueryRepositoryProvider)
          .fetchPage(query, cursor: cursor, pageSize: 30);
      if (!mounted || generation != _generation) return;
      setState(() {
        final byId = {for (final job in _jobs) job.id: job};
        for (final job in page.jobs.where(query.matches)) {
          byId[job.id] = job;
        }
        _jobs = byId.values.toList(growable: false);
        _cursor = page.cursor;
        _hasMore = page.hasMore;
        _loading = false;
        _loadingMore = false;
      });
    } catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _error = error;
        _loading = false;
        _loadingMore = false;
      });
    }
  }

  void _changeFilters(VoidCallback change, {bool debounce = false}) {
    _searchTimer?.cancel();
    setState(change);
    if (debounce) {
      // Immediately invalidate any in-flight page before waiting for typing.
      _generation++;
      setState(() {
        _jobs = [];
        _error = null;
        _hasMore = false;
        _loading = true;
        _loadingMore = false;
      });
      _searchTimer = Timer(
        const Duration(milliseconds: 300),
        () => _load(reset: true),
      );
    } else {
      _load(reset: true);
    }
  }

  void _clearFilters() {
    _changeFilters(() {
      _search = '';
      _searchController.clear();
      _technicianId = '';
      _companyId = '';
      _payment = null;
      _status = null;
    });
  }

  Future<void> _pickTechnician() => showTechnicianPickerSheet(
    context,
    selectedId: _technicianId.isEmpty ? null : _technicianId,
    allowArchived: true,
    onChanged: (tech) => _changeFilters(() => _technicianId = tech?.id ?? ''),
  );

  Future<void> _pickCompany() async {
    final picked = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _CompanyFilterSheet(selectedId: _companyId),
    );
    if (picked != null && mounted) {
      _changeFilters(() => _companyId = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    ref.listen(jobQueryRepositoryProvider, (_, _) {
      _searchTimer?.cancel();
      _load(reset: true);
    });

    return Scaffold(
      appBar: AppBar(leading: const ShellMenuButton(), title: Text(l.allJobs)),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: ArcticSpacing.lg),
            child: Column(
              children: [
                ArcticSearchBar(
                  controller: _searchController,
                  onChanged: (value) =>
                      _changeFilters(() => _search = value, debounce: true),
                ),
                const SizedBox(height: ArcticSpacing.sm),
                _buildFilterChips(context),
                Row(
                  children: [
                    Text(l.jobStatus),
                    const SizedBox(width: ArcticSpacing.md),
                    Expanded(
                      child: DropdownButton<JobStatus>(
                        isExpanded: true,
                        value: _status,
                        hint: Text(l.all),
                        items: [
                          DropdownMenuItem(value: null, child: Text(l.all)),
                          for (final status in JobStatus.values)
                            DropdownMenuItem(
                              value: status,
                              child: Text(jobStatusView(l, status).$2),
                            ),
                        ],
                        onChanged: (status) =>
                            _changeFilters(() => _status = status),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: ArcticSpacing.sm),
          Expanded(
            child: _loading
                ? const Padding(
                    padding: EdgeInsets.all(ArcticSpacing.lg),
                    child: ArcticShimmer(count: 4, height: 148),
                  )
                : _error != null && _jobs.isEmpty && !_hasMore
                ? Center(
                    child: SingleChildScrollView(
                      padding: AppScaffoldBody.listPadding(context),
                      child: ErrorCard(
                        exception: _error is AppException
                            ? _error! as AppException
                            : JobException.loadFailed(),
                        locale: Localizations.localeOf(context).languageCode,
                        onRetry: () => _load(reset: true),
                      ),
                    ),
                  )
                : _buildList(context, _jobs),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(BuildContext context) {
    final l = context.l10n;
    final tech = _technicianId.isEmpty
        ? null
        : ref.watch(technicianByIdProvider(_technicianId));
    final company = _companyId.isEmpty
        ? null
        : ref.watch(companyByIdProvider(_companyId));

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          FilterChip(
            avatar: const Icon(Icons.engineering_outlined, size: 18),
            showCheckmark: false,
            selected: _technicianId.isNotEmpty,
            label: Text(
              tech?.displayName ??
                  (_technicianId.isEmpty ? l.allTechs : l.technician),
            ),
            onSelected: (_) => _pickTechnician(),
            onDeleted: _technicianId.isEmpty
                ? null
                : () => _changeFilters(() => _technicianId = ''),
          ),
          const SizedBox(width: ArcticSpacing.sm),
          FilterChip(
            avatar: const Icon(Icons.business_rounded, size: 18),
            showCheckmark: false,
            selected: _companyId.isNotEmpty,
            label: Text(company?.name ?? l.company),
            onSelected: (_) => _pickCompany(),
            onDeleted: _companyId.isEmpty
                ? null
                : () => _changeFilters(() => _companyId = ''),
          ),
          const SizedBox(width: ArcticSpacing.sm),
          ChoiceChip(
            label: Text(l.all),
            selected: _payment == null,
            onSelected: (_) => _changeFilters(() => _payment = null),
          ),
          const SizedBox(width: ArcticSpacing.sm),
          ChoiceChip(
            label: Text(l.unpaid),
            selected: _payment == JobPaymentStatus.unpaid,
            onSelected: (_) =>
                _changeFilters(() => _payment = JobPaymentStatus.unpaid),
          ),
          const SizedBox(width: ArcticSpacing.sm),
          ChoiceChip(
            label: Text(l.paymentStatusPaid),
            selected: _payment == JobPaymentStatus.paid,
            onSelected: (_) =>
                _changeFilters(() => _payment = JobPaymentStatus.paid),
          ),
        ],
      ),
    );
  }

  Widget _buildList(BuildContext context, List<JobModel> jobs) {
    final filtered = jobs;
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    return ArcticRefreshIndicator(
      onRefresh: () => _load(reset: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.symmetric(horizontal: ArcticSpacing.lg),
        ),
        itemCount: filtered.length + 1,
        itemBuilder: (context, index) {
          if (index == filtered.length) {
            return Column(
              children: [
                if (filtered.isEmpty)
                  _EmptyState(
                    showClearFilters: _hasFilters,
                    onClearFilters: _clearFilters,
                  ),
                if (_error != null)
                  ErrorCard(
                    exception: _error is AppException
                        ? _error! as AppException
                        : JobException.loadFailed(),
                    locale: Localizations.localeOf(context).languageCode,
                    onRetry: () => _load(reset: false),
                  ),
                if (_loadingMore)
                  const Padding(
                    padding: EdgeInsets.all(ArcticSpacing.md),
                    child: CircularProgressIndicator(),
                  )
                else if (_hasMore && _error == null)
                  OutlinedButton(
                    onPressed: () => _load(reset: false),
                    child: Text(context.l10n.jobsLoadMore),
                  ),
              ],
            );
          }
          final job = filtered[index];
          final card = _JobCard(
            key: ValueKey(job.id),
            job: job,
            onTap: () async {
              await context.push('/jobs/${job.id}');
              if (mounted) await _load(reset: true);
            },
          );
          if (disableAnimations) return card;
          return card
              .animate(delay: (index.clamp(0, 8) * 30).ms)
              .fadeIn(duration: ArcticMotion.fast)
              .slideY(
                begin: 0.04,
                duration: ArcticMotion.fast,
                curve: ArcticMotion.emphasized,
              );
        },
      ),
    );
  }
}

/// One historical job: invoice + status + payment badges, client and units,
/// company and charges, and the technician's name with call/WhatsApp buttons.
class _JobCard extends StatelessWidget {
  const _JobCard({super.key, required this.job, required this.onTap});

  final JobModel job;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final muted = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );

    return ArcticCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  AppFormatters.safeText(job.invoiceNumber),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium,
                ),
              ),
              const SizedBox(width: ArcticSpacing.sm),
              JobStatusBadge(status: job.status),
              const SizedBox(width: ArcticSpacing.xs),
              PaymentStatusBadge(status: job.paymentStatus, paidAt: job.paidAt),
            ],
          ),
          const SizedBox(height: ArcticSpacing.sm),
          Row(
            children: [
              Icon(
                Icons.person_outline_rounded,
                size: 16,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: ArcticSpacing.xs),
              Expanded(
                child: Text(
                  AppFormatters.safeText(job.clientName),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
              if (job.jobType == JobType.installation)
                Text(AppFormatters.units(job.totalUnits), style: muted),
            ],
          ),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            '${job.jobType == JobType.maintenance ? l.jobTypeMaintenance : l.jobTypeInstallation} · ${AppFormatters.date(job.date)}',
            style: muted,
          ),
          if (job.companyName.isNotEmpty || job.totalCharges > 0) ...[
            const SizedBox(height: ArcticSpacing.xs),
            Row(
              children: [
                if (job.companyName.isNotEmpty)
                  CompanyBadge(
                    companyId: job.companyId,
                    companyName: job.companyName,
                  ),
                if (job.companyName.isNotEmpty)
                  const SizedBox(width: ArcticSpacing.xs),
                Expanded(
                  child: Text(
                    AppFormatters.safeText(job.companyName),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: muted,
                  ),
                ),
                if (job.totalCharges > 0)
                  Text(
                    AppFormatters.currency(job.totalCharges),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: ArcticSpacing.xs),
          if (job.hasTechnician)
            TechnicianContactRow(
              name: job.technicianName,
              phoneE164: job.technicianPhone,
            )
          else
            Row(
              children: [
                Icon(
                  Icons.person_off_outlined,
                  size: 16,
                  color: theme.colorScheme.outline,
                ),
                const SizedBox(width: ArcticSpacing.xs),
                Text(l.unassigned, style: muted),
              ],
            ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState({
    required this.showClearFilters,
    required this.onClearFilters,
  });

  final bool showClearFilters;
  final VoidCallback onClearFilters;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: AppScaffoldBody.listPadding(
          context,
          padding: const EdgeInsets.all(ArcticSpacing.xl),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 48,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: ArcticSpacing.md),
            Text(
              l.noJobsFound,
              textAlign: TextAlign.center,
              style: theme.textTheme.titleMedium,
            ),
            if (showClearFilters) ...[
              const SizedBox(height: ArcticSpacing.md),
              OutlinedButton.icon(
                onPressed: onClearFilters,
                icon: const Icon(Icons.filter_alt_off_rounded),
                label: Text(l.clearFilters),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Bottom sheet listing active companies plus an "All" row; pops the chosen
/// company id ('' for all, null when dismissed).
class _CompanyFilterSheet extends ConsumerWidget {
  const _CompanyFilterSheet({required this.selectedId});

  final String selectedId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final companiesAsync = ref.watch(activeCompaniesProvider);

    return SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              ArcticSpacing.lg,
              0,
              ArcticSpacing.lg,
              ArcticSpacing.sm,
            ),
            child: Text(l.selectCompany, style: theme.textTheme.titleMedium),
          ),
          Flexible(
            child: companiesAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(ArcticSpacing.xl),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (error, _) => ErrorCard(
                exception: error is AppException
                    ? error
                    : JobException.loadFailed(),
                locale: Localizations.localeOf(context).languageCode,
              ),
              data: (companies) => ListView(
                shrinkWrap: true,
                children: [
                  ListTile(
                    leading: const Icon(Icons.apps_rounded),
                    title: Text(l.all),
                    selected: selectedId.isEmpty,
                    trailing: selectedId.isEmpty
                        ? Icon(
                            Icons.check_rounded,
                            color: theme.colorScheme.primary,
                          )
                        : null,
                    onTap: () => Navigator.of(context).pop(''),
                  ),
                  for (final company in companies)
                    ListTile(
                      leading: const Icon(Icons.business_rounded),
                      title: Text(
                        company.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      selected: company.id == selectedId,
                      trailing: company.id == selectedId
                          ? Icon(
                              Icons.check_rounded,
                              color: theme.colorScheme.primary,
                            )
                          : null,
                      onTap: () => Navigator.of(context).pop(company.id),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
