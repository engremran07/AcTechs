import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';

/// Looks up the active jobs carrying one invoice number (optionally within a
/// company). Wired to `JobQueryRepository.findByInvoice`.
typedef InvoiceLookup =
    Future<List<JobModel>> Function(String invoiceNumber, {String? companyId});

/// What an existing-invoice scan found and how much of the file it covered.
class DuplicateScan {
  const DuplicateScan({
    required this.keys,
    required this.checked,
    required this.unchecked,
    required this.lookups,
  });

  /// Keys (see [DuplicateDetector.keyFor]) of invoices that already exist.
  final Set<String> keys;

  /// Distinct invoice numbers actually looked up.
  final int checked;

  /// Distinct invoice numbers beyond the read cap. Not looked up here; the
  /// claim transaction in `JobRepository.createJob` still rejects them
  /// (reported as skipped) when the import is committed.
  final int unchecked;

  /// Firestore queries issued (each costs at least one read).
  final int lookups;

  bool get capped => unchecked > 0;
}

/// Builds the set of invoice keys that already exist for a company, so
/// staging can flag duplicates without a read per spreadsheet row.
///
/// Read budget: one `findByInvoice` query per *distinct* normalized invoice
/// number, never more than [readCap] queries per scan (default
/// [defaultReadCap], a deliberate one-off allowance for a bulk import; the
/// shared Spark quota is 50,000 reads/day/project). Queries run in chunks of
/// [chunkSize] concurrent lookups so large files do not flood the client.
class DuplicateDetector {
  DuplicateDetector({
    required this.lookup,
    this.readCap = defaultReadCap,
    this.chunkSize = defaultChunkSize,
  }) : assert(readCap > 0),
       assert(chunkSize > 0);

  static const int defaultReadCap = 400;
  static const int defaultChunkSize = 20;

  final InvoiceLookup lookup;
  final int readCap;
  final int chunkSize;

  /// The key staging and this detector share: the company id plus the frozen
  /// [InvoiceUtils] claim-document id of the invoice (the same shape as the
  /// `invoice_claims` document id, `companyId-normalized`).
  static String keyFor(String companyId, String invoiceNumber) {
    final normalized = InvoiceUtils.normalize(invoiceNumber);
    if (normalized.isEmpty) return '';
    return '${companyId.trim()}-${InvoiceUtils.invoiceClaimDocumentId(normalized)}';
  }

  /// Looks up each distinct invoice in [invoiceNumbers] for [companyId].
  /// [isCancelled] is checked between chunks; a cancelled scan returns what
  /// it has so far with the remainder counted as unchecked.
  Future<DuplicateScan> scan({
    required String companyId,
    required Iterable<String> invoiceNumbers,
    bool Function()? isCancelled,
    void Function(int done, int total)? onProgress,
  }) async {
    final distinct = <String, String>{};
    for (final number in invoiceNumbers) {
      final normalized = InvoiceUtils.normalize(number);
      if (normalized.isEmpty) continue;
      distinct.putIfAbsent(normalized.toLowerCase(), () => normalized);
    }
    final all = distinct.values.toList(growable: false);
    final toCheck = all.length > readCap ? all.sublist(0, readCap) : all;

    final found = <String>{};
    var done = 0;
    for (var start = 0; start < toCheck.length; start += chunkSize) {
      if (isCancelled?.call() ?? false) break;
      final end = (start + chunkSize).clamp(0, toCheck.length).toInt();
      final chunk = toCheck.sublist(start, end);
      final results = await Future.wait(
        chunk.map((number) => lookup(number, companyId: companyId)),
      );
      for (final jobs in results) {
        for (final job in jobs) {
          if (job.isDeleted) continue;
          final key = keyFor(job.companyId, job.invoiceNumber);
          if (key.isNotEmpty) found.add(key);
        }
      }
      done += chunk.length;
      onProgress?.call(done, toCheck.length);
    }
    return DuplicateScan(
      keys: found,
      checked: done,
      unchecked: all.length - done,
      lookups: done,
    );
  }
}
