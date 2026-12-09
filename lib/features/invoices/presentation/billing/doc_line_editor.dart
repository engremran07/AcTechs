import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/invoice_line.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/western_digits_input_formatter.dart';
import 'package:ac_techs/core/widgets/arctic_card.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// Text controllers backing one editable invoice line. The editor owns the
/// instances; parsing is tolerant of Eastern digits via [NumeralNormalizer].
class DocLineControllers {
  DocLineControllers({
    String description = '',
    String descriptionAr = '',
    String quantity = '1',
    String unitPrice = '',
    String discount = '',
    String vatRate = '15',
    String unit = 'unit',
    this.vatCategory = 'S',
    this.exemptionReason = '',
  }) : description = TextEditingController(text: description),
       descriptionAr = TextEditingController(text: descriptionAr),
       quantity = TextEditingController(text: quantity),
       unitPrice = TextEditingController(text: unitPrice),
       discount = TextEditingController(text: discount),
       unit = TextEditingController(text: unit),
       vatRate = TextEditingController(text: vatRate);

  factory DocLineControllers.fromLine(InvoiceLine line) => DocLineControllers(
    description: line.description,
    descriptionAr: line.descriptionAr,
    quantity: plainNumber(line.quantity),
    unitPrice: plainNumber(line.unitPrice),
    discount: line.discount == 0 ? '' : plainNumber(line.discount),
    vatRate: plainNumber(line.vatRate),
    unit: line.unit,
    vatCategory: line.vatCategory,
    exemptionReason: line.exemptionReason,
  );

  final TextEditingController description;
  final TextEditingController descriptionAr;
  final TextEditingController quantity;
  final TextEditingController unitPrice;
  final TextEditingController discount;
  final TextEditingController vatRate;
  final TextEditingController unit;
  final String vatCategory;
  final String exemptionReason;

  /// True when the user has not typed anything meaningful yet.
  bool get isEmpty =>
      description.text.trim().isEmpty &&
      descriptionAr.text.trim().isEmpty &&
      unitPrice.text.trim().isEmpty;

  /// The line as typed, or null for an untouched row. Unparseable numbers
  /// become NaN so `InvoiceMath.compute` rejects them (all validation lives
  /// in the domain, not here).
  InvoiceLine? toLine({required bool vat, required double defaultVatRate}) {
    if (isEmpty) return null;
    final qtyText = quantity.text.trim();
    final priceText = unitPrice.text.trim();
    final discountText = discount.text.trim();
    final rateText = vatRate.text.trim();
    return InvoiceLine(
      description: description.text.trim(),
      descriptionAr: descriptionAr.text.trim(),
      unit: unit.text.trim(),
      vatCategory: vatCategory,
      exemptionReason: exemptionReason,
      quantity: qtyText.isEmpty
          ? 1
          : NumeralNormalizer.tryParseDouble(qtyText) ?? double.nan,
      unitPrice: priceText.isEmpty
          ? 0
          : NumeralNormalizer.tryParseDouble(priceText) ?? double.nan,
      discount: discountText.isEmpty
          ? 0
          : NumeralNormalizer.tryParseDouble(discountText) ?? double.nan,
      vatRate: !vat
          ? 0
          : rateText.isEmpty
          ? defaultVatRate
          : NumeralNormalizer.tryParseDouble(rateText) ?? double.nan,
    );
  }

  void dispose() {
    description.dispose();
    descriptionAr.dispose();
    quantity.dispose();
    unitPrice.dispose();
    discount.dispose();
    vatRate.dispose();
    unit.dispose();
  }

  /// Trailing-zero-trimmed text for a double (at most 4 decimals).
  static String plainNumber(double value) {
    var text = value.toStringAsFixed(4);
    text = text.replaceFirst(RegExp(r'0+$'), '');
    return text.replaceFirst(RegExp(r'\.$'), '');
  }
}

/// One editable line item card.
class DocLineEditor extends StatelessWidget {
  const DocLineEditor({
    super.key,
    required this.index,
    required this.controllers,
    required this.showVat,
    required this.onChanged,
    this.onRemove,
  });

  final int index;
  final DocLineControllers controllers;
  final bool showVat;
  final VoidCallback onChanged;
  final VoidCallback? onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final theme = Theme.of(context);
    return ArcticCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n.billingItemsSection} ${index + 1}',
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              if (onRemove != null)
                IconButton(
                  tooltip: l10n.billingRemoveItem,
                  icon: const Icon(Icons.delete_outline_rounded),
                  onPressed: onRemove,
                ),
            ],
          ),
          TextField(
            controller: controllers.description,
            onChanged: (_) => onChanged(),
            textInputAction: TextInputAction.next,
            decoration: InputDecoration(labelText: l10n.billingItemDescription),
          ),
          const SizedBox(height: ArcticSpacing.md),
          TextField(
            controller: controllers.unit,
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(labelText: l10n.customerInvoiceUnit),
          ),
          const SizedBox(height: ArcticSpacing.md),
          TextField(
            controller: controllers.descriptionAr,
            textDirection: TextDirection.rtl,
            onChanged: (_) => onChanged(),
            decoration: InputDecoration(
              labelText: l10n.customerInvoiceDescriptionArabic,
            ),
          ),
          const SizedBox(height: ArcticSpacing.md),
          Row(
            children: [
              Expanded(
                child: _numberField(
                  controller: controllers.quantity,
                  label: l10n.billingItemQuantity,
                ),
              ),
              const SizedBox(width: ArcticSpacing.md),
              Expanded(
                child: _numberField(
                  controller: controllers.unitPrice,
                  label: l10n.billingItemUnitPrice,
                ),
              ),
            ],
          ),
          const SizedBox(height: ArcticSpacing.md),
          Row(
            children: [
              Expanded(
                child: _numberField(
                  controller: controllers.discount,
                  label: l10n.billingItemDiscount,
                ),
              ),
              const SizedBox(width: ArcticSpacing.md),
              Expanded(
                child: showVat
                    ? _numberField(
                        controller: controllers.vatRate,
                        label: l10n.billingItemVatRate,
                      )
                    : const SizedBox.shrink(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
  }) {
    return TextField(
      controller: controller,
      onChanged: (_) => onChanged(),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      inputFormatters: const [WesternDigitsInputFormatter()],
      decoration: InputDecoration(labelText: label),
    );
  }
}
