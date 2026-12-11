import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/app_scaffold_body.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/core/widgets/arctic_shimmer.dart';
import 'package:ac_techs/core/widgets/error_card.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/invoices/domain/invoice_math.dart';
import 'package:ac_techs/features/invoices/domain/invoice_totals.dart';
import 'package:ac_techs/features/invoices/presentation/billing/customer_invoice_actions.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_disclaimer_card.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_kind.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_qr_section.dart';
import 'package:ac_techs/features/invoices/presentation/billing/doc_totals_panel.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/features/invoices/services/invoice_image_exporter.dart';
import 'package:ac_techs/features/invoices/services/invoice_labels.dart';
import 'package:ac_techs/features/invoices/services/invoice_layout_model.dart';
import 'package:ac_techs/features/invoices/services/invoice_pdf_builder.dart';
import 'package:ac_techs/features/invoices/services/invoice_share_service.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Saved sales document detail: header, parties, lines, totals, the ZATCA
/// Phase 1 QR for VAT documents and the always-visible disclaimer. Clearance
/// or reporting states are never shown.
class InvoiceViewScreen extends ConsumerStatefulWidget {
  const InvoiceViewScreen({super.key, required this.invoiceId});

  final String invoiceId;

  @override
  ConsumerState<InvoiceViewScreen> createState() => _InvoiceViewScreenState();
}

class _InvoiceViewScreenState extends ConsumerState<InvoiceViewScreen> {
  bool _busy = false;

  Future<void> _guarded(Future<void> Function() action) async {
    if (_busy) return;
    final locale = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    try {
      await action();
    } on AppException catch (e) {
      if (mounted) AppFeedback.error(context, message: e.message(locale));
    } on Object {
      if (mounted) {
        AppFeedback.error(
          context,
          message: InvoiceException.exportFailed().message(locale),
        );
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<(Uint8List, InvoiceProfile)> _buildPdf(InvoiceModel invoice) async {
    final seller = await ref.read(invoiceProfileProvider.future);
    final branding = await ref.read(appBrandingProvider.future);
    var referenceNumber = '';
    if (invoice.isCreditOrDebitNote && invoice.referenceInvoiceId.isNotEmpty) {
      final original = await ref
          .read(invoiceRepositoryProvider)
          .getById(invoice.referenceInvoiceId);
      referenceNumber = original?.number ?? '';
    }
    final bytes = await InvoicePdfBuilder.build(
      invoice: invoice,
      seller: seller,
      branding: branding,
      language: InvoiceLanguage.fromCode(invoice.language),
      referenceNumber: referenceNumber,
    );
    return (bytes, seller);
  }

  Future<void> _sharePdf(InvoiceModel invoice) => _guarded(() async {
    final (bytes, seller) = await _buildPdf(invoice);
    await const InvoiceShareService().sharePdf(bytes, invoice, seller);
  });

  Future<void> _shareImage(InvoiceModel invoice) => _guarded(() async {
    final (bytes, seller) = await _buildPdf(invoice);
    final pages = await InvoiceImageExporter.renderPng(bytes);
    await const InvoiceShareService().sharePng(pages, invoice, seller);
  });

  Future<void> _preview(InvoiceModel invoice) => _guarded(() async {
    final (bytes, _) = await _buildPdf(invoice);
    final pages = InvoiceImageExporter.renderPng(bytes, dpi: 150);
    if (!mounted) return;
    await showDialog<void>(
      context: context,
      builder: (_) => InvoiceImagePreviewDialog(pages: pages),
    );
  });

  Future<void> _issue(InvoiceModel invoice) => _guarded(() async {
    await ref.read(invoiceRepositoryProvider).issue(invoice.id);
    if (!mounted) return;
    AppFeedback.success(context, message: context.l10n.billingIssuedMessage);
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final invoiceAsync = ref.watch(invoiceByIdProvider(widget.invoiceId));
    final invoice = invoiceAsync.value;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          invoice == null || invoice.number.isEmpty
              ? l10n.billingTitle
              : invoice.number,
        ),
        actions: [
          if (invoice != null && hasCustomerInvoiceActions(invoice))
            IconButton(
              tooltip: l10n.customerInvoiceActions,
              onPressed: _busy
                  ? null
                  : () => showCustomerInvoiceActions(context, ref, invoice),
              icon: const Icon(Icons.more_vert_rounded),
            ),
        ],
      ),
      body: invoiceAsync.when(
        loading: () => const Padding(
          padding: EdgeInsets.all(ArcticSpacing.lg),
          child: ArcticShimmer(count: 4),
        ),
        error: (error, _) => AppScaffoldBody(
          child: Center(
            child: SingleChildScrollView(
              child: ErrorCard(
                exception: error is AppException
                    ? error
                    : InvoiceException.loadFailed(),
                locale: Localizations.localeOf(context).languageCode,
                onRetry: () =>
                    ref.invalidate(invoiceByIdProvider(widget.invoiceId)),
              ),
            ),
          ),
        ),
        data: (invoice) =>
            invoice == null ? _notFound(context) : _detail(context, invoice),
      ),
    );
  }

  Widget _notFound(BuildContext context) {
    final theme = Theme.of(context);
    return AppScaffoldBody(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(ArcticSpacing.xl),
          child: Column(
            children: [
              Icon(
                Icons.search_off_rounded,
                size: 48,
                color: theme.colorScheme.outline,
              ),
              const SizedBox(height: ArcticSpacing.md),
              Text(
                context.l10n.billingNotFound,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _detail(BuildContext context, InvoiceModel invoice) {
    final profile = ref.watch(invoiceProfileProvider).value;
    return ListView(
      padding: AppScaffoldBody.listPadding(
        context,
        padding: const EdgeInsets.all(ArcticSpacing.lg),
      ),
      children: [
        _headerCard(context, invoice),
        _actions(context, invoice),
        if (profile != null)
          _sellerCard(context, profile, showVat: invoice.isVat),
        if (_hasCustomer(invoice)) _customerCard(context, invoice),
        _linesCard(context, invoice),
        DocTotalsPanel(
          showVat: invoice.isVat,
          subtotal: invoice.subtotal,
          discountTotal: invoice.discountTotal,
          taxableAmount: invoice.taxableAmount,
          vatAmount: invoice.vatAmount,
          total: invoice.total,
          amountPaid: invoice.isIssued ? invoice.amountPaid : null,
          balanceDue: invoice.isIssued ? invoice.balanceDue : null,
        ),
        if (invoice.isVat && invoice.qrBase64.isNotEmpty)
          DocQrSection(qrBase64: invoice.qrBase64),
        const DocDisclaimerCard(),
      ],
    );
  }

  bool _hasCustomer(InvoiceModel invoice) =>
      invoice.customerName.isNotEmpty ||
      invoice.customerNameAr.isNotEmpty ||
      invoice.customerPhone.isNotEmpty;

  Widget _headerCard(BuildContext context, InvoiceModel invoice) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subtle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  docKindLabel(l10n, invoice.kind),
                  style: theme.textTheme.titleSmall,
                ),
              ),
              DocStatusPill(status: invoice.status),
            ],
          ),
          if (invoice.number.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.sm),
            Text(invoice.number, style: theme.textTheme.titleLarge),
          ],
          const SizedBox(height: ArcticSpacing.sm),
          if (invoice.isIssued) ...[
            _paymentState(context, invoice),
            if (invoice.isBadDebt) ...[
              const SizedBox(height: ArcticSpacing.xs),
              Text(
                l10n.customerInvoiceBadDebtAmount(
                  docMoney(invoice.writtenOffAmount),
                ),
                style: subtle,
              ),
              if (invoice.writtenOffAt != null)
                Text(
                  l10n.customerInvoiceBadDebtDate(
                    AppFormatters.date(invoice.writtenOffAt),
                  ),
                  style: subtle,
                ),
              if (invoice.writeOffReason.isNotEmpty)
                Text(invoice.writeOffReason, style: subtle),
            ],
          ],
          if (invoice.issueDate != null)
            Text(
              '${l10n.billingIssueDateLabel}: '
              '${AppFormatters.date(invoice.issueDate)}',
              style: subtle,
            ),
          if (invoice.supplyDate != null &&
              invoice.supplyDate != invoice.issueDate)
            Text(
              '${l10n.billingSupplyDateLabel}: '
              '${AppFormatters.date(invoice.supplyDate)}',
              style: subtle,
            ),
          if (invoice.referenceReason.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.xs),
            Text(
              '${l10n.billingReasonLabel}: ${invoice.referenceReason}',
              style: subtle,
            ),
          ],
          if (invoice.note.isNotEmpty) ...[
            const SizedBox(height: ArcticSpacing.xs),
            Text(invoice.note, style: subtle),
          ],
        ],
      ),
    );
  }

  Widget _actions(BuildContext context, InvoiceModel invoice) {
    final l10n = context.l10n;
    return Padding(
      padding: const EdgeInsets.only(bottom: ArcticSpacing.md),
      child: Wrap(
        spacing: ArcticSpacing.sm,
        runSpacing: ArcticSpacing.sm,
        children: [
          OutlinedButton.icon(
            onPressed: _busy ? null : () => _preview(invoice),
            icon: const Icon(Icons.preview_outlined),
            label: Text(l10n.billingPreviewInvoice),
          ),
          if (invoice.isDraft &&
              !invoice.isCreditOrDebitNote &&
              invoice.kind != InvoiceKind.cashReceipt)
            OutlinedButton.icon(
              onPressed: _busy
                  ? null
                  : () => context.push(
                      Uri(
                        path: '/billing/new',
                        queryParameters: {
                          'draft': invoice.id,
                          if (invoice.linkedJobId.isNotEmpty)
                            'job': invoice.linkedJobId,
                        },
                      ).toString(),
                    ),
              icon: const Icon(Icons.edit_outlined),
              label: Text(l10n.customerInvoiceEditDraft),
            ),
          if (invoice.isDraft)
            FilledButton.icon(
              onPressed: _busy ? null : () => _issue(invoice),
              icon: const Icon(Icons.task_alt_rounded),
              label: Text(l10n.billingIssue),
            ),
          FilledButton.tonalIcon(
            onPressed: _busy ? null : () => _sharePdf(invoice),
            icon: const Icon(Icons.picture_as_pdf_rounded),
            label: Text(l10n.billingSharePdf),
          ),
          FilledButton.tonalIcon(
            onPressed: _busy ? null : () => _shareImage(invoice),
            icon: const Icon(Icons.image_rounded),
            label: Text(l10n.billingShareImage),
          ),
        ],
      ),
    );
  }

  Widget _sellerCard(
    BuildContext context,
    InvoiceProfile profile, {
    required bool showVat,
  }) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subtle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final name = profile.sellerNameEn.isNotEmpty
        ? profile.sellerNameEn
        : profile.sellerNameAr;
    if (name.isEmpty) return const SizedBox.shrink();
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.billingSellerSection, style: theme.textTheme.titleSmall),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            name,
            textDirection: profile.sellerNameEn.isEmpty
                ? TextDirection.rtl
                : TextDirection.ltr,
            style: theme.textTheme.bodyLarge,
          ),
          if (profile.sellerNameAr.isNotEmpty && profile.sellerNameAr != name)
            Text(
              profile.sellerNameAr,
              textDirection: TextDirection.rtl,
              style: subtle,
            ),
          if (showVat && profile.vatNumber.isNotEmpty)
            Text(
              '${l10n.billingVatNumber}: ${profile.vatNumber}',
              style: subtle,
            ),
          if (profile.phone.isNotEmpty) Text(profile.phone, style: subtle),
        ],
      ),
    );
  }

  Widget _customerCard(BuildContext context, InvoiceModel invoice) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subtle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final name = invoice.customerName.isNotEmpty
        ? invoice.customerName
        : invoice.customerNameAr;
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.billingCustomerSection, style: theme.textTheme.titleSmall),
          const SizedBox(height: ArcticSpacing.xs),
          Text(
            name.isEmpty ? l10n.billingWalkInCustomer : name,
            textDirection: invoice.customerName.isNotEmpty
                ? TextDirection.ltr
                : invoice.customerNameAr.isNotEmpty
                ? TextDirection.rtl
                : null,
            style: theme.textTheme.bodyLarge,
          ),
          if (invoice.customerNameAr.isNotEmpty &&
              invoice.customerNameAr != name)
            Text(
              invoice.customerNameAr,
              textDirection: TextDirection.rtl,
              style: subtle,
            ),
          if (invoice.isVat && invoice.customerVat.isNotEmpty)
            Text(
              '${l10n.billingVatNumber}: ${invoice.customerVat}',
              style: subtle,
            ),
          if (invoice.customerPhone.isNotEmpty)
            Text(invoice.customerPhone, style: subtle),
          if (invoice.customerAddress.isNotEmpty)
            Text(invoice.customerAddress, style: subtle),
        ],
      ),
    );
  }

  Widget _linesCard(BuildContext context, InvoiceModel invoice) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    final subtle = theme.textTheme.bodySmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    // Per-line display figures come from the same domain math that produced
    // the stored totals; nothing is recomputed ad hoc here.
    InvoiceTotals? figures;
    if (invoice.lines.isNotEmpty) {
      try {
        figures = InvoiceMath.compute(invoice.lines, vat: invoice.isVat);
      } on AppException {
        figures = null;
      }
    }

    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(l10n.billingItemsSection, style: theme.textTheme.titleSmall),
          const SizedBox(height: ArcticSpacing.sm),
          for (var i = 0; i < invoice.lines.length; i++) ...[
            if (i > 0) const Divider(height: ArcticSpacing.lg),
            _lineRow(theme, subtle, invoice.lines[i], figures, i),
          ],
        ],
      ),
    );
  }

  Widget _lineRow(
    ThemeData theme,
    TextStyle? subtle,
    InvoiceLine line,
    InvoiceTotals? figures,
    int index,
  ) {
    final net = figures == null ? null : figures.lineNet[index];
    final vat = figures == null ? 0.0 : figures.lineVat[index];
    final qty = InvoiceLayoutModel.quantityText(line.quantity);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(line.description, style: theme.textTheme.bodyMedium),
              if (line.descriptionAr.isNotEmpty)
                Text(
                  line.descriptionAr,
                  textDirection: TextDirection.rtl,
                  style: subtle,
                ),
              Text('$qty × ${docMoney(line.unitPrice)}', style: subtle),
            ],
          ),
        ),
        const SizedBox(width: ArcticSpacing.md),
        if (net != null)
          Text(docMoney(net + vat), style: theme.textTheme.bodyMedium),
      ],
    );
  }

  Widget _paymentState(BuildContext context, InvoiceModel invoice) {
    final l10n = context.l10n;
    final palette = StatusPalette.of(context);
    final (label, icon, color) = switch (invoice.paymentState) {
      InvoicePaymentState.paid => (
        l10n.customerInvoicePaymentPaid,
        Icons.check_circle_outline_rounded,
        palette.success,
      ),
      InvoicePaymentState.unpaid => (
        l10n.customerInvoicePaymentUnpaid,
        Icons.money_off_csred_outlined,
        palette.warning,
      ),
      InvoicePaymentState.partiallyPaid => (
        l10n.customerInvoicePaymentPartial,
        Icons.paid_outlined,
        palette.warning,
      ),
      InvoicePaymentState.badDebt => (
        l10n.customerInvoicePaymentBadDebt,
        Icons.do_not_disturb_on_outlined,
        palette.error,
      ),
    };
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: StatusPill(icon: icon, label: label, color: color),
    );
  }
}

class InvoiceImagePreviewDialog extends StatelessWidget {
  const InvoiceImagePreviewDialog({super.key, required this.pages});

  final Future<List<Uint8List>> pages;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return Dialog(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 720,
          maxHeight: MediaQuery.sizeOf(context).height * 0.85,
        ),
        child: Column(
          children: [
            ListTile(
              title: Text(l10n.billingPreviewInvoice),
              trailing: IconButton(
                tooltip: l10n.cancel,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded),
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: FutureBuilder<List<Uint8List>>(
                future: pages,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    final error = snapshot.error;
                    return Padding(
                      padding: const EdgeInsets.all(ArcticSpacing.md),
                      child: ErrorCard(
                        exception: error is AppException
                            ? error
                            : InvoiceException.exportFailed(),
                        locale: Localizations.localeOf(context).languageCode,
                      ),
                    );
                  }
                  final images = snapshot.data;
                  if (images == null) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const CircularProgressIndicator(),
                          const SizedBox(height: ArcticSpacing.md),
                          Text(l10n.billingPreviewLoading),
                        ],
                      ),
                    );
                  }
                  return LayoutBuilder(
                    builder: (context, constraints) => PageView.builder(
                      itemCount: images.length,
                      itemBuilder: (context, index) => InteractiveViewer(
                        minScale: 1,
                        maxScale: 4,
                        child: SizedBox(
                          width: constraints.maxWidth,
                          height: constraints.maxHeight,
                          child: Image.memory(
                            key: ValueKey('invoice-preview-page-$index'),
                            images[index],
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
