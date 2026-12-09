import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/widgets/status_badge.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Localized label for a sales document kind.
String docKindLabel(AppLocalizations l10n, InvoiceKind kind) => switch (kind) {
  InvoiceKind.taxInvoice => l10n.billingKindTaxInvoice,
  InvoiceKind.simplifiedInvoice => l10n.billingKindSimplifiedInvoice,
  InvoiceKind.nonVatInvoice => l10n.billingKindNonVatInvoice,
  InvoiceKind.creditNote => l10n.billingKindCreditNote,
  InvoiceKind.debitNote => l10n.billingKindDebitNote,
  InvoiceKind.cashReceipt => l10n.billingKindCashReceipt,
};

IconData docKindIcon(InvoiceKind kind) => switch (kind) {
  InvoiceKind.taxInvoice => Icons.receipt_long_rounded,
  InvoiceKind.simplifiedInvoice => Icons.receipt_rounded,
  InvoiceKind.nonVatInvoice => Icons.description_rounded,
  InvoiceKind.creditNote => Icons.assignment_return_rounded,
  InvoiceKind.debitNote => Icons.post_add_rounded,
  InvoiceKind.cashReceipt => Icons.payments_rounded,
};

/// Localized label for a document lifecycle status.
String docStatusLabel(AppLocalizations l10n, InvoiceStatus status) =>
    switch (status) {
      InvoiceStatus.draft => l10n.billingStatusDraft,
      InvoiceStatus.issued => l10n.billingStatusIssued,
      InvoiceStatus.cancelled => l10n.cancelled,
    };

/// SAR amount with two decimals and Western digits. Display only: every
/// figure shown through this helper was already rounded by `InvoiceMath`.
String docMoney(double value) =>
    'SAR ${NumeralNormalizer.normalizeForDisplay(value.toStringAsFixed(2))}';

/// Draft / issued / cancelled pill. ZATCA clearance states are never shown
/// (Phase 1 output only).
class DocStatusPill extends StatelessWidget {
  const DocStatusPill({super.key, required this.status, this.fontSize = 12});

  final InvoiceStatus status;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final palette = StatusPalette.of(context);
    final (icon, color) = switch (status) {
      InvoiceStatus.draft => (Icons.edit_note_rounded, palette.pending),
      InvoiceStatus.issued => (Icons.check_circle_rounded, palette.success),
      InvoiceStatus.cancelled => (Icons.cancel_rounded, palette.error),
    };
    return StatusPill(
      icon: icon,
      label: docStatusLabel(AppLocalizations.of(context)!, status),
      color: color,
      fontSize: fontSize,
    );
  }
}
