import '../../../core/models/job_model.dart';
import '../../../core/utils/numeral_normalizer.dart';
import '../../jobs/data/invoice_claim_service.dart';

enum ReceiptMatchStatus {
  ready,
  duplicate,
  ambiguous,
  unmatched,
  unfinished,
  received,
}

class ReceiptMatch {
  const ReceiptMatch(this.invoice, this.status, [this.job]);
  final String invoice;
  final ReceiptMatchStatus status;
  final JobModel? job;
}

/// Pure preview, never mutates jobs. Invoice normalization remains frozen.
class ReceiptMatcher {
  static String key(String companyId, String invoice) =>
      InvoiceClaimService.claimId(
        companyId,
        NumeralNormalizer.normalizeForDisplay(invoice),
      );

  static List<ReceiptMatch> preview(
    String companyId,
    List<String> invoices,
    List<JobModel> jobs,
  ) {
    final grouped = <String, List<JobModel>>{};
    for (final job in jobs) {
      if (job.isDeleted || job.companyId != companyId) continue;
      grouped.putIfAbsent(key(companyId, job.invoiceNumber), () => []).add(job);
    }
    final counts = <String, int>{};
    for (final invoice in invoices) {
      final normalized = key(companyId, invoice);
      counts[normalized] = (counts[normalized] ?? 0) + 1;
    }
    return [
      for (final invoice in invoices)
        _match(companyId, invoice, grouped, counts),
    ];
  }

  static ReceiptMatch _match(
    String companyId,
    String invoice,
    Map<String, List<JobModel>> jobs,
    Map<String, int> counts,
  ) {
    final normalized = key(companyId, invoice);
    if (counts[normalized]! > 1) {
      return ReceiptMatch(invoice, ReceiptMatchStatus.duplicate);
    }
    final candidates = jobs[normalized] ?? [];
    if (candidates.isEmpty) {
      return ReceiptMatch(invoice, ReceiptMatchStatus.unmatched);
    }
    if (candidates.length != 1) {
      return ReceiptMatch(invoice, ReceiptMatchStatus.ambiguous);
    }
    final job = candidates.single;
    if (!job.isCompleted || job.jobType != JobType.installation) {
      return ReceiptMatch(invoice, ReceiptMatchStatus.unfinished, job);
    }
    return ReceiptMatch(
      invoice,
      job.companyReceivedAt == null
          ? ReceiptMatchStatus.ready
          : ReceiptMatchStatus.received,
      job,
    );
  }
}
