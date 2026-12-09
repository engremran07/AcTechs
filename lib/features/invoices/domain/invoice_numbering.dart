import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_sequence.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// A freshly allocated document number and the sequence to persist with it.
/// The caller sets `lastHash` once the document hash is known.
class NumberAllocation {
  const NumberAllocation({
    required this.number,
    required this.sequenceNumber,
    required this.updatedSequence,
  });

  /// `{prefix}-{year}-{6-digit seq}`.
  final String number;

  /// The counter value consumed by [number].
  final int sequenceNumber;
  final InvoiceSequence updatedSequence;
}

/// A parsed `{prefix}-{year}-{seq}` document number.
class ParsedInvoiceNumber {
  const ParsedInvoiceNumber({
    required this.prefix,
    required this.year,
    required this.sequence,
  });

  final String prefix;
  final int year;
  final int sequence;
}

class InvoiceNumbering {
  InvoiceNumbering._();

  static const int defaultDigits = 6;

  /// e.g. `INV-2026-000123`.
  static String format(
    String prefix,
    int year,
    int seq, [
    int digits = defaultDigits,
  ]) => '$prefix-$year-${seq.toString().padLeft(digits, '0')}';

  /// Inverse of [format]; null when [number] does not match. The prefix may
  /// itself contain dashes.
  static ParsedInvoiceNumber? parse(String number) {
    final match = RegExp(
      r'^(.+)-(\d{4})-(\d+)$',
    ).firstMatch(NumeralNormalizer.toWesternDigits(number).trim());
    if (match == null) return null;
    return ParsedInvoiceNumber(
      prefix: match.group(1)!,
      year: int.parse(match.group(2)!),
      sequence: int.parse(match.group(3)!),
    );
  }

  /// True when [kind] joins the ICV / previous-hash chain.
  static bool joinsHashChain(InvoiceKind kind) =>
      kind != InvoiceKind.nonVatInvoice && kind != InvoiceKind.cashReceipt;

  /// Allocates the next number for [kind] and advances the matching counter.
  ///
  /// Counters never reset on a year change; [year] only appears in the text
  /// and is recorded as `sequence.year`. ICV advances only for VAT kinds.
  /// Tax, simplified and non-VAT invoices share `invoiceNext`.
  static NumberAllocation nextSequence(
    InvoiceSequence sequence,
    InvoiceKind kind, {
    required String prefix,
    required int year,
    int digits = defaultDigits,
  }) {
    if (prefix.trim().isEmpty || year < 1) {
      throw InvoiceException.numberAllocationFailed();
    }
    final int consumed;
    InvoiceSequence updated;
    switch (kind) {
      case InvoiceKind.taxInvoice:
      case InvoiceKind.simplifiedInvoice:
      case InvoiceKind.nonVatInvoice:
        consumed = sequence.invoiceNext;
        updated = sequence.copyWith(invoiceNext: consumed + 1);
      case InvoiceKind.cashReceipt:
        consumed = sequence.receiptNext;
        updated = sequence.copyWith(receiptNext: consumed + 1);
      case InvoiceKind.creditNote:
        consumed = sequence.creditNext;
        updated = sequence.copyWith(creditNext: consumed + 1);
      case InvoiceKind.debitNote:
        consumed = sequence.debitNext;
        updated = sequence.copyWith(debitNext: consumed + 1);
    }
    if (consumed < 1) throw InvoiceException.numberAllocationFailed();
    if (joinsHashChain(kind)) {
      updated = updated.copyWith(icv: sequence.icv + 1);
    }
    updated = updated.copyWith(year: year);
    return NumberAllocation(
      number: format(prefix, year, consumed, digits),
      sequenceNumber: consumed,
      updatedSequence: updated,
    );
  }
}
