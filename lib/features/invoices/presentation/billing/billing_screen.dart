import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/shell_insets.dart';
import 'package:ac_techs/core/widgets/shell_menu_button.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_kind.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_list_tile.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Customer invoices and their historical documents. Setup is owned by this
/// domain; legal legacy kinds are filters, never creation choices.
class BillingScreen extends ConsumerStatefulWidget {
  const BillingScreen({super.key});

  @override
  ConsumerState<BillingScreen> createState() => _BillingScreenState();
}

class _BillingScreenState extends ConsumerState<BillingScreen> {
  InvoiceKind? _kindFilter;
  InvoiceStatus? _statusFilter;

  List<InvoiceModel> _filter(List<InvoiceModel> all) {
    return [
      for (final invoice in all)
        if ((_kindFilter == null || invoice.kind == _kindFilter) &&
            (_statusFilter == null || invoice.status == _statusFilter))
          invoice,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final documentsAsync = ref.watch(recentInvoicesProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const ShellMenuButton(),
        title: Text(l10n.customerInvoicesTitle),
        actions: [
          IconButton(
            tooltip: l10n.billingSetupProfileTitle,
            onPressed: () => context.push('/billing/setup'),
            icon: const Icon(Icons.tune_rounded),
          ),
        ],
      ),
      bottomNavigationBar: Padding(
        padding: EdgeInsetsDirectional.fromSTEB(
          ArcticSpacing.lg,
          ArcticSpacing.sm,
          ArcticSpacing.lg,
          ShellInsets.of(context).bottomInset + ArcticSpacing.md,
        ),
        child: FilledButton.icon(
          onPressed: () => context.push('/billing/new'),
          icon: const Icon(Icons.add_rounded),
          label: Text(l10n.customerInvoiceCreate),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: ArcticSpacing.sm),
          _kindChips(context, documentsAsync.value ?? const []),
          const SizedBox(height: ArcticSpacing.sm),
          _statusChips(context),
          Expanded(
            child: documentsAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.all(ArcticSpacing.lg),
                child: ArcticShimmer(count: 4),
              ),
              error: (error, _) => _error(context, error),
              data: (documents) => _list(context, documents),
            ),
          ),
        ],
      ),
    );
  }

  Widget _kindChips(BuildContext context, List<InvoiceModel> documents) {
    final l10n = context.l10n;
    return _chipRow([
      _chip(
        label: l10n.all,
        selected: _kindFilter == null,
        onSelected: () => setState(() => _kindFilter = null),
      ),
      for (final kind in InvoiceKind.values.where(
        (kind) => documents.any((invoice) => invoice.kind == kind),
      ))
        _chip(
          label: docKindLabel(l10n, kind),
          selected: _kindFilter == kind,
          onSelected: () =>
              setState(() => _kindFilter = _kindFilter == kind ? null : kind),
        ),
    ]);
  }

  Widget _statusChips(BuildContext context) {
    final l10n = context.l10n;
    return _chipRow([
      _chip(
        label: l10n.all,
        selected: _statusFilter == null,
        onSelected: () => setState(() => _statusFilter = null),
      ),
      for (final status in InvoiceStatus.values)
        _chip(
          label: docStatusLabel(l10n, status),
          selected: _statusFilter == status,
          onSelected: () => setState(
            () => _statusFilter = _statusFilter == status ? null : status,
          ),
        ),
    ]);
  }

  Widget _chipRow(List<Widget> chips) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: ArcticSpacing.lg),
      child: Row(
        children: [
          for (final chip in chips)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: ArcticSpacing.sm),
              child: chip,
            ),
        ],
      ),
    );
  }

  Widget _chip({
    required String label,
    required bool selected,
    required VoidCallback onSelected,
  }) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onSelected(),
    );
  }

  Widget _error(BuildContext context, Object error) {
    return AppScaffoldBody(
      child: Center(
        child: SingleChildScrollView(
          child: ErrorCard(
            exception: error is AppException
                ? error
                : InvoiceException.loadFailed(),
            locale: Localizations.localeOf(context).languageCode,
            onRetry: () => ref.invalidate(recentInvoicesProvider),
          ),
        ),
      ),
    );
  }

  Widget _list(BuildContext context, List<InvoiceModel> documents) {
    final l10n = context.l10n;
    final filtered = _filter(documents);
    final animate = !MediaQuery.disableAnimationsOf(context);
    if (documents.isEmpty) {
      return _BillingEmpty(
        title: l10n.billingEmptyTitle,
        hint: l10n.customerInvoiceExtraServicesHint,
      );
    }
    if (filtered.isEmpty) {
      return _BillingEmpty(title: l10n.billingNoMatches);
    }
    return ListView.builder(
      padding: AppScaffoldBody.listPadding(
        context,
        padding: const EdgeInsets.all(ArcticSpacing.lg),
      ),
      itemCount: filtered.length,
      itemBuilder: (context, index) {
        final invoice = filtered[index];
        final tile = DocListTile(
          key: ValueKey(invoice.id),
          invoice: invoice,
          onTap: () => context.push('/billing/${invoice.id}'),
        );
        if (!animate) return tile;
        return tile.animate().fadeIn(duration: 200.ms);
      },
    );
  }
}

class _BillingEmpty extends StatelessWidget {
  const _BillingEmpty({required this.title, this.hint});

  final String title;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppScaffoldBody(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ArcticSpacing.xl),
          child: Column(
            children: [
              Icon(
                Icons.receipt_long_outlined,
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
        ),
      ),
    );
  }
}
