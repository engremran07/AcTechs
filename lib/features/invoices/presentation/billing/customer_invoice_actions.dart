import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/invoices/providers/invoice_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

bool hasCustomerInvoiceActions(InvoiceModel invoice) {
  final customerInvoice = switch (invoice.kind) {
    InvoiceKind.taxInvoice ||
    InvoiceKind.simplifiedInvoice ||
    InvoiceKind.nonVatInvoice => true,
    InvoiceKind.creditNote ||
    InvoiceKind.debitNote ||
    InvoiceKind.cashReceipt => false,
  };
  return customerInvoice && (invoice.isDraft || invoice.isIssued);
}

Future<void> showCustomerInvoiceActions(
  BuildContext context,
  WidgetRef ref,
  InvoiceModel invoice,
) async {
  final l10n = context.l10n;
  final canEditDraft = invoice.isDraft && hasCustomerInvoiceActions(invoice);
  final action = await showModalBottomSheet<String>(
    context: context,
    useSafeArea: true,
    showDragHandle: true,
    builder: (sheetContext) => SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(sheetContext).height * 0.8,
        ),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                title: Text(l10n.customerInvoiceActions),
                subtitle: invoice.isIssued
                    ? Text(l10n.customerInvoicePaymentNoHistory)
                    : null,
              ),
              if (canEditDraft)
                ListTile(
                  leading: const Icon(Icons.edit_outlined),
                  title: Text(l10n.customerInvoiceEditDraft),
                  onTap: () => Navigator.pop(sheetContext, 'edit'),
                ),
              if (canEditDraft)
                ListTile(
                  leading: const Icon(Icons.link_rounded),
                  title: Text(l10n.customerInvoiceLinkJob),
                  onTap: () => Navigator.pop(sheetContext, 'linkJob'),
                ),
              if (invoice.isIssued && hasCustomerInvoiceActions(invoice)) ...[
                ListTile(
                  leading: const Icon(Icons.check_circle_outline_rounded),
                  title: Text(l10n.customerInvoiceMarkPaid),
                  onTap: () => Navigator.pop(sheetContext, 'paid'),
                ),
                ListTile(
                  leading: const Icon(Icons.money_off_csred_outlined),
                  title: Text(l10n.customerInvoiceMarkUnpaid),
                  onTap: () => Navigator.pop(sheetContext, 'unpaid'),
                ),
                ListTile(
                  leading: const Icon(Icons.paid_outlined),
                  title: Text(l10n.customerInvoiceSetPartial),
                  onTap: () => Navigator.pop(sheetContext, 'partial'),
                ),
                ListTile(
                  leading: const Icon(Icons.do_not_disturb_on_outlined),
                  title: Text(l10n.customerInvoiceBadDebt),
                  onTap: () => Navigator.pop(sheetContext, 'badDebt'),
                ),
              ],
            ],
          ),
        ),
      ),
    ),
  );
  if (action == null || !context.mounted) return;
  if (action == 'edit' || action == 'linkJob') {
    context.push(
      Uri(
        path: '/billing/new',
        queryParameters: {
          'draft': invoice.id,
          if (invoice.linkedJobId.isNotEmpty) 'job': invoice.linkedJobId,
          if (action == 'linkJob') 'linkJob': 'true',
        },
      ).toString(),
    );
    return;
  }

  final repository = ref.read(invoiceRepositoryProvider);
  try {
    switch (action) {
      case 'paid':
        await repository.setPaymentAmount(invoice.id, invoice.total);
        break;
      case 'unpaid':
        await repository.setPaymentAmount(invoice.id, 0);
        break;
      case 'partial':
        final amount = await _requestAmount(context, invoice.total);
        if (amount == null || !context.mounted) return;
        await repository.setPaymentAmount(invoice.id, amount);
        break;
      case 'badDebt':
        final request = await _requestWriteOff(context, invoice.total);
        if (request == null || !context.mounted) return;
        await repository.writeOffBadDebt(
          invoice.id,
          amountPaid: request.amountPaid,
          reason: request.reason,
        );
        break;
    }
    if (context.mounted) {
      AppFeedback.success(
        context,
        message: action == 'badDebt'
            ? l10n.customerInvoiceBadDebtSaved
            : l10n.customerInvoicePaymentUpdated,
      );
    }
  } on AppException catch (error) {
    if (context.mounted) {
      AppFeedback.error(
        context,
        message: error.message(Localizations.localeOf(context).languageCode),
      );
    }
  } on Object {
    if (context.mounted) {
      AppFeedback.error(
        context,
        message: InvoiceException.saveFailed().message(
          Localizations.localeOf(context).languageCode,
        ),
      );
    }
  }
}

Future<double?> _requestAmount(BuildContext context, double total) =>
    showDialog<double>(
      context: context,
      builder: (_) => _PaymentAmountDialog(total: total),
    );

Future<_WriteOffRequest?> _requestWriteOff(
  BuildContext context,
  double total,
) => showDialog<_WriteOffRequest>(
  context: context,
  builder: (_) => _BadDebtDialog(total: total),
);

class _PaymentAmountDialog extends StatefulWidget {
  const _PaymentAmountDialog({required this.total});

  final double total;

  @override
  State<_PaymentAmountDialog> createState() => _PaymentAmountDialogState();
}

class _PaymentAmountDialogState extends State<_PaymentAmountDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  double? _parse() {
    final normalized = NumeralNormalizer.toWesternDigits(_amount.text.trim());
    final value = double.tryParse(normalized);
    if (value == null || !value.isFinite) {
      return null;
    }
    final rounded = (value * 100).round() / 100;
    if (rounded <= 0 || rounded >= widget.total) return null;
    return rounded;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.customerInvoiceSetPartial),
      content: Form(
        key: _formKey,
        child: TextFormField(
          controller: _amount,
          autofocus: true,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          inputFormatters: [const WesternDigitsInputFormatter()],
          decoration: InputDecoration(
            labelText: l10n.customerInvoiceAmountReceived,
          ),
          validator: (_) => _parse() == null
              ? l10n.customerInvoiceInvalidPaymentAmount
              : null,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.pop(context, _parse());
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _BadDebtDialog extends StatefulWidget {
  const _BadDebtDialog({required this.total});

  final double total;

  @override
  State<_BadDebtDialog> createState() => _BadDebtDialogState();
}

class _BadDebtDialogState extends State<_BadDebtDialog> {
  final _formKey = GlobalKey<FormState>();
  final _amount = TextEditingController();
  final _reason = TextEditingController();

  @override
  void dispose() {
    _amount.dispose();
    _reason.dispose();
    super.dispose();
  }

  double? _parseAmount() {
    final normalized = NumeralNormalizer.toWesternDigits(_amount.text.trim());
    final value = double.tryParse(normalized);
    if (value == null || !value.isFinite) {
      return null;
    }
    final rounded = (value * 100).round() / 100;
    if (rounded < 0 || rounded >= widget.total) return null;
    return rounded;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AlertDialog(
      title: Text(l10n.customerInvoiceBadDebt),
      content: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              controller: _amount,
              autofocus: true,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              inputFormatters: [const WesternDigitsInputFormatter()],
              decoration: InputDecoration(
                labelText: l10n.customerInvoiceAmountReceived,
              ),
              validator: (_) => _parseAmount() == null
                  ? l10n.customerInvoiceInvalidWriteOffAmount
                  : null,
            ),
            const SizedBox(height: ArcticSpacing.md),
            TextFormField(
              controller: _reason,
              maxLines: 3,
              decoration: InputDecoration(
                labelText: l10n.customerInvoiceBadDebtReason,
              ),
              validator: (value) => (value ?? '').trim().isEmpty
                  ? l10n.customerInvoiceBadDebtReasonRequired
                  : null,
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(l10n.cancel),
        ),
        FilledButton(
          onPressed: () {
            if (_formKey.currentState?.validate() ?? false) {
              Navigator.pop(
                context,
                _WriteOffRequest(_parseAmount()!, _reason.text.trim()),
              );
            }
          },
          child: Text(l10n.save),
        ),
      ],
    );
  }
}

class _WriteOffRequest {
  const _WriteOffRequest(this.amountPaid, this.reason);

  final double amountPaid;
  final String reason;
}
