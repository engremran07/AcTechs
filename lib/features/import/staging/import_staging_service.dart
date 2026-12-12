import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/core/utils/invoice_utils.dart';
import 'package:ac_techs/features/import/mapping/row_parser.dart';
import 'package:ac_techs/features/import/staging/duplicate_detector.dart';
import 'package:ac_techs/features/import/staging/technician_matcher.dart';
import 'package:ac_techs/core/models/import_field.dart';

enum StagedStatus { ready, warning, duplicate, invalid, skipped }

/// Stable codes for [StagedRow.messages]; the UI maps each to an l10n string
/// (`importStaged*` keys in `m2b-import-commit.json`). A code may carry one
/// argument after a colon, e.g. `duplicateInFile:12` (the first row).
class StagedMessages {
  StagedMessages._();

  static const String missingInvoice = 'missingInvoice';
  static const String missingClientContact = 'missingClientContact';
  static const String noUnits = 'noUnits';
  static const String duplicateExisting = 'duplicateExisting';
  static const String duplicateInFile = 'duplicateInFile';
  static const String dateMissing = 'dateMissing';
  static const String technicianUnmatched = 'technicianUnmatched';
  static const String paymentSeparate = 'paymentSeparate';
  static const String technicianAmbiguous = 'technicianAmbiguous';

  /// Argument: the parser's `RowIssueType` name (`importRowIssue<Name>`).
  static const String rowIssue = 'rowIssue';

  static String withArg(String code, Object arg) => '$code:$arg';

  static String codeOf(String message) {
    final i = message.indexOf(':');
    return i < 0 ? message : message.substring(0, i);
  }

  static String argOf(String message) {
    final i = message.indexOf(':');
    return i < 0 ? '' : message.substring(i + 1);
  }
}

class StagedRow {
  const StagedRow({
    required this.row,
    required this.status,
    this.job,
    this.technician,
    this.messages = const <String>[],
  });

  final ParsedImportRow row;
  final StagedStatus status;

  /// The job that will be written; null for `invalid` rows.
  final JobModel? job;
  final TechnicianMatch? technician;
  final List<String> messages;

  int get rowNumber => row.rowNumber;

  /// Rows that [ImportCommitService.commit] will try to write.
  bool get importable =>
      job != null &&
      (status == StagedStatus.ready || status == StagedStatus.warning);

  StagedRow copyWith({StagedStatus? status, List<String>? messages}) {
    return StagedRow(
      row: row,
      status: status ?? this.status,
      job: job,
      technician: technician,
      messages: messages ?? this.messages,
    );
  }
}

class StagedCounts {
  const StagedCounts({
    this.ready = 0,
    this.warning = 0,
    this.duplicate = 0,
    this.invalid = 0,
    this.skipped = 0,
  });

  final int ready;
  final int warning;
  final int duplicate;
  final int invalid;
  final int skipped;

  int get total => ready + warning + duplicate + invalid + skipped;
  int get importable => ready + warning;
}

class StagedImport {
  const StagedImport({
    required this.companyId,
    required this.companyName,
    required this.fileName,
    required this.rows,
    this.sheetName = '',
    this.resolutions = const <TechnicianResolution>[],
  });

  final String companyId;
  final String companyName;
  final String fileName;
  final String sheetName;
  final List<StagedRow> rows;

  /// Unmatched / ambiguous technicians for the owner to resolve.
  final List<TechnicianResolution> resolutions;

  StagedCounts get counts {
    var ready = 0, warning = 0, duplicate = 0, invalid = 0, skipped = 0;
    for (final r in rows) {
      switch (r.status) {
        case StagedStatus.ready:
          ready++;
        case StagedStatus.warning:
          warning++;
        case StagedStatus.duplicate:
          duplicate++;
        case StagedStatus.invalid:
          invalid++;
        case StagedStatus.skipped:
          skipped++;
      }
    }
    return StagedCounts(
      ready: ready,
      warning: warning,
      duplicate: duplicate,
      invalid: invalid,
      skipped: skipped,
    );
  }

  List<StagedRow> get importableRows =>
      rows.where((r) => r.importable).toList(growable: false);

  /// Owner excludes (or re-includes) one row before committing. Only rows
  /// that carry a job can be re-included; their status returns to `ready`
  /// or `warning` depending on their messages.
  StagedImport withRowSkipped(int rowNumber, {required bool skipped}) {
    return StagedImport(
      companyId: companyId,
      companyName: companyName,
      fileName: fileName,
      sheetName: sheetName,
      resolutions: resolutions,
      rows: rows
          .map((r) {
            if (r.rowNumber != rowNumber) return r;
            if (skipped) {
              return r.importable
                  ? r.copyWith(status: StagedStatus.skipped)
                  : r;
            }
            if (r.status != StagedStatus.skipped || r.job == null) return r;
            return r.copyWith(
              status: r.messages.isEmpty
                  ? StagedStatus.ready
                  : StagedStatus.warning,
            );
          })
          .toList(growable: false),
    );
  }

  StagedImport withResolutions(List<TechnicianResolution> next) {
    return StagedImport(
      companyId: companyId,
      companyName: companyName,
      fileName: fileName,
      sheetName: sheetName,
      rows: rows,
      resolutions: next,
    );
  }
}

/// Turns parsed spreadsheet rows into a reviewable [StagedImport]: one
/// [JobModel] per row, duplicate detection and technician matching. Pure;
/// performs no I/O.
class ImportStagingService {
  static String _syntheticClientLabel(
    String companyName,
    String normalizedContact,
  ) {
    final company = companyName.trim();
    final digits = normalizedContact.replaceAll(RegExp(r'[^0-9]'), '');
    final suffix = digits.length >= 4
        ? digits.substring(digits.length - 4)
        : '';
    final base = company.isEmpty ? 'Customer' : '$company customer';
    return suffix.isEmpty ? base : '$base $suffix';
  }

  /// [existingInvoiceKeys] holds [DuplicateDetector.keyFor] keys of invoices
  /// already saved. A repeat inside the file is a duplicate too (first wins).
  StagedImport stage({
    required String companyId,
    required String companyName,
    required List<ParsedImportRow> rows,
    required List<TechnicianProfile> roster,
    required Set<String> existingInvoiceKeys,
    required String fileName,
    String fileSha = '',
    String sheetName = '',
    JobType jobType = JobType.installation,
    String defaultCountry = PhoneNormalizer.pakistan,
  }) {
    final matcher = TechnicianMatcher(roster, defaultCountry: defaultCountry);
    final matchCache = <String, TechnicianMatch>{};
    final seenInFile = <String, int>{};
    final staged = <StagedRow>[];

    for (final row in rows) {
      final values = row.values;
      final invoice = InvoiceUtils.normalize(
        _text(values[ImportField.invoiceNumber]),
      );
      final mappedClient = _text(values[ImportField.clientName]);
      final clientContact = _text(values[ImportField.clientContact]);
      final syntheticClient = mappedClient.isEmpty
          ? _syntheticClientLabel(companyName, clientContact)
          : '';
      final client = mappedClient.isEmpty ? syntheticClient : mappedClient;
      final messages = <String>[];
      var blocked = false;
      final date = _date(values[ImportField.date]);

      for (final issue in row.issues) {
        messages.add(
          StagedMessages.withArg(StagedMessages.rowIssue, issue.type.name),
        );
        if (issue.isError) blocked = true;
      }
      if (invoice.isEmpty) {
        messages.add(StagedMessages.missingInvoice);
        blocked = true;
      }
      if (clientContact.isEmpty) {
        messages.add(StagedMessages.missingClientContact);
        blocked = true;
      }
      if (date == null) {
        blocked = true;
        final hasDateIssue = row.issues.any(
          (issue) =>
              issue.field == ImportField.date ||
              issue.type == RowIssueType.missingDate ||
              issue.type == RowIssueType.invalidDate ||
              issue.type == RowIssueType.hijriDate,
        );
        if (!hasDateIssue) messages.add(StagedMessages.dateMissing);
      }

      final units = row.units
          .where((u) => u.quantity > 0)
          .toList(growable: false);
      if (units.isEmpty && jobType == JobType.installation) {
        messages.add(StagedMessages.noUnits);
        blocked = true;
      }

      if (blocked) {
        staged.add(
          StagedRow(
            row: row,
            status: StagedStatus.invalid,
            messages: List.unmodifiable(messages),
          ),
        );
        continue;
      }

      final techName = _text(values[ImportField.technicianName]);
      final techPhone = _text(values[ImportField.technicianPhone]);
      final match = matchCache.putIfAbsent(
        '$techName\u0000$techPhone',
        () => matcher.match(name: techName, phone: techPhone),
      );
      if (match.kind == TechnicianMatchKind.unmatched) {
        messages.add(StagedMessages.technicianUnmatched);
      } else if (match.isAmbiguous) {
        messages.add(StagedMessages.technicianAmbiguous);
      }

      final status = row.status;
      final payment = row.paymentStatus;
      if (payment == JobPaymentStatus.paid ||
          values[ImportField.paidAt] != null) {
        messages.add(StagedMessages.paymentSeparate);
      }

      final bracketCount = _int(values[ImportField.bracketCount]);
      final delivery = _double(values[ImportField.deliveryAmount]);
      final address = _text(values[ImportField.address]);
      final techSnapshot = _snapshot(match);

      final job = JobModel(
        companyId: companyId,
        companyName: companyName,
        invoiceNumber: invoice,
        clientName: client,
        clientContact: _text(values[ImportField.clientContact]),
        customerCity: _text(values[ImportField.customerCity]),
        customerArea: _text(values[ImportField.customerArea]),
        jobType: jobType,
        acUnits: units,
        charges: bracketCount > 0 || delivery > 0
            ? InvoiceCharges(
                acBracket: bracketCount > 0,
                bracketCount: bracketCount,
                deliveryCharge: delivery > 0,
                deliveryAmount: delivery,
              )
            : null,
        date: date!,
        technicianId: techSnapshot.id,
        technicianName: techSnapshot.name,
        technicianPhone: techSnapshot.phone,
        status: status,
        paymentStatus: JobPaymentStatus.unpaid,
        expenses: _double(values[ImportField.expenses]),
        note: _text(values[ImportField.note]),
        importMeta: <String, dynamic>{
          'source': 'import',
          'rowNumber': row.rowNumber,
          'fileName': fileName,
          if (fileSha.isNotEmpty) 'fileSha': fileSha,
          if (row.sourceSheetName.isNotEmpty)
            'sheetName': row.sourceSheetName
          else if (sheetName.isNotEmpty)
            'sheetName': sheetName,
          if (mappedClient.isEmpty) 'syntheticClientLabel': true,
          if (values.containsKey(ImportField.paymentStatus))
            'sourcePaymentStatus': payment.name,
          if (_date(values[ImportField.paidAt]) case final sourcePaidAt?)
            'sourcePaidAt': sourcePaidAt.toIso8601String(),
          if (address.isNotEmpty) 'address': address,
        },
      );

      final key = DuplicateDetector.keyFor(companyId, invoice);
      final firstRow = seenInFile[key];
      if (existingInvoiceKeys.contains(key)) {
        staged.add(
          StagedRow(
            row: row,
            status: StagedStatus.duplicate,
            job: job,
            technician: match,
            messages: List.unmodifiable([
              ...messages,
              StagedMessages.duplicateExisting,
            ]),
          ),
        );
        continue;
      }
      if (firstRow != null) {
        staged.add(
          StagedRow(
            row: row,
            status: StagedStatus.duplicate,
            job: job,
            technician: match,
            messages: List.unmodifiable([
              ...messages,
              StagedMessages.withArg(StagedMessages.duplicateInFile, firstRow),
            ]),
          ),
        );
        continue;
      }
      seenInFile[key] = row.rowNumber;
      staged.add(
        StagedRow(
          row: row,
          status: messages.isEmpty ? StagedStatus.ready : StagedStatus.warning,
          job: job,
          technician: match,
          messages: List.unmodifiable(messages),
        ),
      );
    }

    final resolutions = matcher.propose(
      staged.where((r) => r.importable).map((r) => r.technician!),
    );
    return StagedImport(
      companyId: companyId,
      companyName: companyName,
      fileName: fileName,
      sheetName: sheetName,
      rows: List.unmodifiable(staged),
      resolutions: resolutions,
    );
  }

  ({String id, String name, String phone}) _snapshot(TechnicianMatch match) {
    final profile = match.profile;
    if (profile != null) {
      return (
        id: profile.id,
        name: profile.name.trim(),
        phone: profile.primaryPhone,
      );
    }
    if (match.kind == TechnicianMatchKind.missing) {
      return (id: '', name: '', phone: '');
    }
    return (id: '', name: match.rawName, phone: match.phoneE164);
  }

  static String _text(Object? value) {
    if (value == null) return '';
    if (value is num && value == value.truncate()) {
      return value.truncate().toString();
    }
    return value.toString().trim();
  }

  static int _int(Object? value) {
    if (value == null) return 0;
    if (value is num) return value.isFinite ? value.round() : 0;
    final parsed = num.tryParse(value.toString().trim().replaceAll(',', ''));
    if (parsed == null || !parsed.isFinite) return 0;
    return parsed.round();
  }

  static double _double(Object? value) {
    if (value == null) return 0;
    if (value is num) return value.isFinite ? value.toDouble() : 0;
    final parsed = double.tryParse(value.toString().trim().replaceAll(',', ''));
    return parsed != null && parsed.isFinite ? parsed : 0;
  }

  static DateTime? _date(Object? value) {
    if (value is DateTime) return DateTime(value.year, value.month, value.day);
    if (value == null) return null;
    final parsed = DateTime.tryParse(value.toString().trim());
    if (parsed == null) return null;
    return DateTime(parsed.year, parsed.month, parsed.day);
  }
}
