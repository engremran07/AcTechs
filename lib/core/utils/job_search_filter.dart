import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Client-side search used by the job lists (server queries cannot do
/// substring matching).
///
/// Every comparison is case-insensitive and Eastern-Arabic / Urdu / full-width
/// digits are folded to Western digits on both the query and the stored text.
/// A job matches when the query is found in:
///   - the invoice number, raw or with the frozen [InvoiceUtils.normalize]
///     applied (so `inv-100` finds `100` and `INV-100`)
///   - the client name
///   - the client contact, by digits only (`+966 55 12` finds `96655123`)
///     when the query looks like a phone number
///   - the technician name
///   - the company name
///   - the note
class JobSearchFilter {
  JobSearchFilter._();

  static final RegExp _phoneLike = RegExp(r'^[\d\s+\-().]+$');
  static final RegExp _nonDigit = RegExp(r'\D');

  /// Filters [jobs] by [query]. A blank query returns [jobs] unchanged.
  static List<JobModel> apply(List<JobModel> jobs, {required String query}) {
    final prepared = prepare(query);
    if (prepared == null) return jobs;
    return jobs
        .where((job) => matchesPrepared(job, prepared))
        .toList(growable: false);
  }

  /// True when [job] matches [query]; a blank query matches everything.
  static bool matches(JobModel job, String query) {
    final prepared = prepare(query);
    return prepared == null || matchesPrepared(job, prepared);
  }

  /// Normalizes [query] once so a list can be filtered without repeating the
  /// work per job. Returns null for a blank query.
  static PreparedJobSearch? prepare(String query) {
    final text = _fold(query);
    if (text.isEmpty) return null;
    final normalizedInvoice = _fold(InvoiceUtils.normalize(text));
    final digits = _phoneLike.hasMatch(text)
        ? text.replaceAll(_nonDigit, '')
        : '';
    return PreparedJobSearch._(text, normalizedInvoice, digits);
  }

  static bool matchesPrepared(JobModel job, PreparedJobSearch search) {
    if (_fold(job.invoiceNumber).contains(search._text)) return true;
    if (search._invoice.isNotEmpty &&
        _fold(
          InvoiceUtils.normalize(job.invoiceNumber),
        ).contains(search._invoice)) {
      return true;
    }
    if (_fold(job.clientName).contains(search._text)) return true;
    if (_fold(job.technicianName).contains(search._text)) return true;
    if (_fold(job.companyName).contains(search._text)) return true;
    if (_fold(job.note).contains(search._text)) return true;
    if (search._digits.isNotEmpty) {
      final stored = NumeralNormalizer.toWesternDigits(
        job.clientContact,
      ).replaceAll(_nonDigit, '');
      if (stored.contains(search._digits)) return true;
    }
    return false;
  }

  static String _fold(String value) =>
      NumeralNormalizer.toWesternDigits(value).trim().toLowerCase();
}

/// A search query folded once by [JobSearchFilter.prepare].
class PreparedJobSearch {
  const PreparedJobSearch._(this._text, this._invoice, this._digits);

  final String _text;
  final String _invoice;
  final String _digits;
}
