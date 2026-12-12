import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';

/// Order of the two leading parts of a `a/b/yyyy` date.
enum DateOrder { dayFirst, monthFirst }

enum RowIssueSeverity { error, warning }

/// Machine code for a per-row problem; the UI maps it to
/// `importRowIssue<Name>` strings.
enum RowIssueType {
  missingInvoice(RowIssueSeverity.error),
  missingDate(RowIssueSeverity.error),
  invalidDate(RowIssueSeverity.error),
  formulaRequiresReview(RowIssueSeverity.error),
  repeatedHeader(RowIssueSeverity.error),
  unmappedExtraValues(RowIssueSeverity.error),
  hijriDate(RowIssueSeverity.error),
  missingUnits(RowIssueSeverity.error),
  ambiguousDate(RowIssueSeverity.warning),
  invalidNumber(RowIssueSeverity.warning),
  invalidPhone(RowIssueSeverity.warning),
  unknownStatus(RowIssueSeverity.warning),
  unknownPaymentStatus(RowIssueSeverity.warning);

  const RowIssueType(this.severity);

  final RowIssueSeverity severity;
}

class RowIssue {
  const RowIssue(this.type, {this.field, this.raw = ''});

  final RowIssueType type;
  final ImportField? field;

  /// The offending source text, for display.
  final String raw;

  RowIssueSeverity get severity => type.severity;
  bool get isError => severity == RowIssueSeverity.error;

  @override
  String toString() => 'RowIssue(${type.name}, ${field?.key}, "$raw")';
}

/// One spreadsheet row after applying the confirmed mapping and defaults.
///
/// [values] holds only non-null parsed values: `DateTime` (date, paidAt),
/// `String` (invoiceNumber, names, address, note, phones as E.164 when valid),
/// `int` (unit counts, bracketCount), `double` (deliveryAmount, expenses),
/// [JobStatus] (status) and [JobPaymentStatus] (paymentStatus).
class ParsedImportRow {
  const ParsedImportRow({
    required this.rowNumber,
    required this.values,
    required this.issues,
    this.units = const <AcUnit>[],
    this.sourceSheetName = '',
  });

  /// 1-based row number in the source sheet.
  final int rowNumber;
  final Map<ImportField, Object?> values;
  final List<RowIssue> issues;

  /// Units per AC type (a lone total lands in the parser's default type).
  final List<AcUnit> units;
  final String sourceSheetName;

  ParsedImportRow copyWith({String? sourceSheetName}) => ParsedImportRow(
    rowNumber: rowNumber,
    values: values,
    issues: issues,
    units: units,
    sourceSheetName: sourceSheetName ?? this.sourceSheetName,
  );

  bool get hasErrors => issues.any((i) => i.isError);
  bool get isValid => !hasErrors;
  int get totalUnitCount => units.fold(0, (sum, u) => sum + u.quantity);

  String get invoiceNumber =>
      values[ImportField.invoiceNumber] as String? ?? '';
  DateTime? get date => values[ImportField.date] as DateTime?;
  String get clientName => values[ImportField.clientName] as String? ?? '';
  JobStatus get status =>
      values[ImportField.status] as JobStatus? ?? JobStatus.open;
  JobPaymentStatus get paymentStatus =>
      values[ImportField.paymentStatus] as JobPaymentStatus? ??
      JobPaymentStatus.unpaid;
}

class DateParseResult {
  const DateParseResult(this.value, [this.issue]);

  const DateParseResult.blank() : value = null, issue = null;

  final DateTime? value;

  /// Null for a valid date or a blank cell.
  final RowIssueType? issue;

  bool get isBlank => value == null && issue == null;
}

class NumberParseResult<T extends num> {
  const NumberParseResult(this.value, {this.invalid = false});

  final T? value;
  final bool invalid;
}

/// Pure cell parsers shared by the row parser and the column matcher.
class ImportValueParsers {
  ImportValueParsers._();

  static final RegExp _serial = RegExp(r'^(\d{5})(?:\.\d+)?$');
  static final RegExp _iso = RegExp(
    r'^(\d{4})[-/.](\d{1,2})[-/.](\d{1,2})(?:[ T,].*)?$',
  );
  static final RegExp _numericDate = RegExp(
    r'^(\d{1,2})[-/.](\d{1,2})[-/.](\d{2}|\d{4})(?:[ T,].*)?$',
  );
  static final RegExp _dayMonthName = RegExp(
    r'^(\d{1,2})[ \-/.]([a-z]{3,9})\.?[ \-/.,]*(\d{2}|\d{4})$',
  );
  static final RegExp _monthNameDay = RegExp(
    r'^([a-z]{3,9})\.? (\d{1,2})(?:st|nd|rd|th)?,? (\d{4})$',
  );

  static const Map<String, int> _months = {
    'jan': 1,
    'january': 1,
    'feb': 2,
    'february': 2,
    'mar': 3,
    'march': 3,
    'apr': 4,
    'april': 4,
    'may': 5,
    'jun': 6,
    'june': 6,
    'jul': 7,
    'july': 7,
    'aug': 8,
    'august': 8,
    'sep': 9,
    'sept': 9,
    'september': 9,
    'oct': 10,
    'october': 10,
    'nov': 11,
    'november': 11,
    'dec': 12,
    'december': 12,
  };

  static const Set<String> _blankTokens = {
    '',
    '-',
    '--',
    '---',
    '—',
    '–',
    '/',
    'nil',
    'null',
    'none',
    'n/a',
    'na',
  };

  static String _prepare(String? raw) =>
      NumeralNormalizer.normalizeForDisplay(cleanCell(raw)).trim();

  static bool isBlankCell(String? raw) =>
      _blankTokens.contains(_prepare(raw).toLowerCase());

  /// Parses a date cell. [order] decides `a/b/yyyy`; when [strictOrder] is
  /// false an impossible month falls back to the other order. A year that
  /// looks Hijri (1300-1500) is rejected, never silently converted.
  static DateParseResult parseDate(
    String? raw, {
    DateOrder order = DateOrder.dayFirst,
    bool strictOrder = false,
    bool allowSerial = true,
  }) {
    final text = _prepare(raw).toLowerCase();
    if (_blankTokens.contains(text)) return const DateParseResult.blank();

    final serial = _serial.firstMatch(text);
    if (serial != null) {
      if (!allowSerial) {
        return const DateParseResult(null, RowIssueType.invalidDate);
      }
      final days = int.parse(serial.group(1)!);
      if (days < 10000 || days > 73415) {
        return const DateParseResult(null, RowIssueType.invalidDate);
      }
      final date = DateTime(1899, 12, 30 + days);
      if (date.year > DateTime.now().year) {
        return const DateParseResult(null, RowIssueType.invalidDate);
      }
      return DateParseResult(date);
    }

    final iso = _iso.firstMatch(text);
    if (iso != null) {
      return _build(
        int.parse(iso.group(1)!),
        int.parse(iso.group(2)!),
        int.parse(iso.group(3)!),
      );
    }

    final numeric = _numericDate.firstMatch(text);
    if (numeric != null) {
      final a = int.parse(numeric.group(1)!);
      final b = int.parse(numeric.group(2)!);
      final year = _fullYear(numeric.group(3)!);
      final dayFirst = order == DateOrder.dayFirst;
      final primary = _build(year, dayFirst ? b : a, dayFirst ? a : b);
      if (primary.value != null || strictOrder) {
        if (primary.value != null && a <= 12 && b <= 12 && a != b) {
          return DateParseResult(primary.value, RowIssueType.ambiguousDate);
        }
        return primary;
      }
      final swapped = _build(year, dayFirst ? a : b, dayFirst ? b : a);
      return swapped.value != null ? swapped : primary;
    }

    final named = _dayMonthName.firstMatch(text);
    if (named != null && _months.containsKey(named.group(2))) {
      return _build(
        _fullYear(named.group(3)!),
        _months[named.group(2)]!,
        int.parse(named.group(1)!),
      );
    }
    final namedFirst = _monthNameDay.firstMatch(text);
    if (namedFirst != null && _months.containsKey(namedFirst.group(1))) {
      return _build(
        int.parse(namedFirst.group(3)!),
        _months[namedFirst.group(1)]!,
        int.parse(namedFirst.group(2)!),
      );
    }
    return const DateParseResult(null, RowIssueType.invalidDate);
  }

  static int _fullYear(String digits) {
    final year = int.parse(digits);
    return digits.length == 2 ? 2000 + year : year;
  }

  static DateParseResult _build(int year, int month, int day) {
    if (year >= 1300 && year <= 1500) {
      return const DateParseResult(null, RowIssueType.hijriDate);
    }
    if (year < 1900 ||
        year > DateTime.now().year ||
        month < 1 ||
        month > 12 ||
        day < 1) {
      return const DateParseResult(null, RowIssueType.invalidDate);
    }
    if (day > DateTime(year, month + 1, 0).day) {
      return const DateParseResult(null, RowIssueType.invalidDate);
    }
    return DateParseResult(DateTime(year, month, day));
  }

  /// Whole-column detection: a first part above 12 proves day-first, a second
  /// part above 12 proves month-first; otherwise day-first (PK/SA convention).
  static DateOrder detectDateOrder(Iterable<String?> values) {
    var dayFirst = 0;
    var monthFirst = 0;
    for (final value in values) {
      final match = _numericDate.firstMatch(_prepare(value));
      if (match == null) continue;
      if (int.parse(match.group(1)!) > 12) dayFirst++;
      if (int.parse(match.group(2)!) > 12) monthFirst++;
    }
    return monthFirst > dayFirst ? DateOrder.monthFirst : DateOrder.dayFirst;
  }

  static final RegExp _number = RegExp(
    r'^([-+]?(?:\d{1,3}(?:,\d{3})+|\d+)(?:\.\d+)?)\s*[^\d\s]{0,12}$',
    unicode: true,
  );

  static double? _numberOrNull(String? raw) {
    final text = _prepare(raw);
    final match = _number.firstMatch(text);
    if (match == null) return null;
    return double.tryParse(match.group(1)!.replaceAll(',', ''));
  }

  /// Non-negative whole number; blank → null (not invalid).
  static NumberParseResult<int> parseCount(String? raw) {
    if (isBlankCell(raw)) return const NumberParseResult<int>(null);
    final value = _numberOrNull(raw);
    if (value == null || value < 0 || value != value.truncateToDouble()) {
      return const NumberParseResult<int>(null, invalid: true);
    }
    return NumberParseResult<int>(value.toInt());
  }

  /// Non-negative amount; blank → null (not invalid).
  static NumberParseResult<double> parseAmount(String? raw) {
    if (isBlankCell(raw)) return const NumberParseResult<double>(null);
    final value = _numberOrNull(raw);
    if (value == null || value < 0) {
      return const NumberParseResult<double>(null, invalid: true);
    }
    return NumberParseResult<double>(value);
  }

  static final RegExp _phoneSplit = RegExp(r'[/,;\n|]+');

  /// First valid PK/SA mobile number found in [raw] (cells holding several
  /// numbers are split), or null.
  static TechnicianPhone? parsePhone(
    String? raw, {
    String defaultCountry = 'PK',
  }) {
    final text = cleanCell(raw);
    if (text.isEmpty) return null;
    final whole = PhoneNormalizer.normalize(
      text,
      defaultCountry: defaultCountry,
    );
    if (whole != null) return whole;
    for (final part in text.split(_phoneSplit)) {
      final phone = PhoneNormalizer.normalize(
        part,
        defaultCountry: defaultCountry,
      );
      if (phone != null) return phone;
    }
    return null;
  }

  static final List<MapEntry<String, JobStatus>> _statusWords = _buildVocab({
    JobStatus.completed: [
      'completed',
      'complete',
      'done',
      'finished',
      'installed',
      'closed',
      'مكتمل',
      'مكتملة',
      'منجز',
      'منجزة',
      'تم التركيب',
      'تم الانجاز',
      'تم الإنجاز',
      'منتهي',
      'مغلق',
      'مکمل',
      'مکمل شدہ',
      'مکمل ہو گیا',
      'ہو گیا',
      'ہوگیا',
      'کام مکمل',
      'انسٹال ہو گیا',
    ],
    JobStatus.open: [
      'open',
      'pending',
      'new',
      'in progress',
      'active',
      'ongoing',
      'remaining',
      'not completed',
      'not done',
      'مفتوح',
      'قيد التنفيذ',
      'جاري',
      'معلق',
      'غير مكتمل',
      'کھلا',
      'باقی',
      'جاری',
      'مکمل نہیں',
      'زیر تکمیل',
    ],
    JobStatus.partial: [
      'partial',
      'partially',
      'partially done',
      'partially completed',
      'partly',
      'incomplete',
      'half',
      'جزئي',
      'جزئية',
      'ناقص',
      'غير كامل',
      'جزوی',
      'ادھورا',
      'نامکمل',
    ],
    JobStatus.postponed: [
      'postponed',
      'postpone',
      'delayed',
      'delay',
      'rescheduled',
      'on hold',
      'hold',
      'deferred',
      'مؤجل',
      'موجل',
      'تأجيل',
      'مؤخر',
      'ملتوی',
      'ملتوي',
      'موخر',
      'تاخیر',
    ],
    JobStatus.cancelled: [
      'cancelled',
      'canceled',
      'cancel',
      'void',
      'rejected',
      'refused',
      'ملغي',
      'ملغى',
      'ملغية',
      'ملغاة',
      'منسوخ',
      'منسوخ شدہ',
      'کینسل',
    ],
  });

  static final List<MapEntry<String, JobPaymentStatus>> _paymentWords =
      _buildVocab({
        JobPaymentStatus.unpaid: [
          'unpaid',
          'not paid',
          'unsettled',
          'outstanding',
          'pending',
          'due',
          'balance',
          'no',
          'n',
          'غير مدفوع',
          'غير مدفوعة',
          'غير مسدد',
          'لم يدفع',
          'لم يسدد',
          'لم يتم الدفع',
          'آجل',
          'لا',
          'ادا نہیں',
          'ادا نہیں ہوا',
          'غیر ادا شدہ',
          'نہیں',
          'بقایا',
          'باقی',
        ],
        JobPaymentStatus.paid: [
          'paid',
          'yes',
          'y',
          'received',
          'collected',
          'settled',
          'مدفوع',
          'مدفوعة',
          'تم الدفع',
          'تم السداد',
          'مسدد',
          'تم الاستلام',
          'نعم',
          'ادا',
          'ادا شدہ',
          'ادائیگی ہو گئی',
          'وصول',
          'وصول شدہ',
          'جی',
          'ہاں',
        ],
      });

  static List<MapEntry<String, T>> _buildVocab<T>(Map<T, List<String>> raw) {
    final entries = <MapEntry<String, T>>[];
    raw.forEach((value, words) {
      for (final word in words) {
        final key = normalizeHeaderText(word);
        if (key.isNotEmpty) entries.add(MapEntry(key, value));
      }
    });
    // Longest phrase first so "not paid" beats "paid".
    entries.sort((a, b) => b.key.length.compareTo(a.key.length));
    return entries;
  }

  static T? _lookup<T>(List<MapEntry<String, T>> vocab, String? raw) {
    final text = normalizeHeaderText(raw);
    if (text.isEmpty) return null;
    final padded = ' $text ';
    for (final entry in vocab) {
      if (padded.contains(' ${entry.key} ')) return entry.value;
    }
    return null;
  }

  /// English/Arabic/Urdu job-status word → [JobStatus], or null.
  static JobStatus? parseStatus(String? raw) => _lookup(_statusWords, raw);

  /// English/Arabic/Urdu payment word → [JobPaymentStatus], or null.
  static JobPaymentStatus? parsePayment(String? raw) =>
      _lookup(_paymentWords, raw);
}

/// Applies a confirmed column mapping (and preset defaults) to sheet rows.
class RowParser {
  RowParser({
    required Map<int, ImportField?> mapping,
    this.preset,
    this.defaultUnitType = AppConstants.unitTypeSplitAc,
    this.defaultCountry = PhoneNormalizer.pakistan,
    this.requireUnits = true,
    this.ingestionDate,
    DateOrder? dateOrder,
  }) : _columns = _invert(mapping) {
    final explicit = dateOrder ?? _orderFromPreset(preset?.dateFormat);
    _order = explicit ?? DateOrder.dayFirst;
    _orderFixed = explicit != null;
  }

  final ImportPreset? preset;

  /// AC type that receives a lone total-units value.
  final String defaultUnitType;
  final String defaultCountry;
  final bool requireUnits;
  final DateTime? ingestionDate;

  final Map<ImportField, int> _columns;
  late DateOrder _order;
  late bool _orderFixed;

  static const Map<ImportField, String> _unitTypes = {
    ImportField.splitUnits: AppConstants.unitTypeSplitAc,
    ImportField.windowUnits: AppConstants.unitTypeWindowAc,
    ImportField.freestandingUnits: AppConstants.unitTypeFreestandingAc,
    ImportField.cassetteUnits: AppConstants.unitTypeCassetteAc,
    ImportField.ductUnits: AppConstants.unitTypeDuctAc,
    ImportField.uninstallUnits: AppConstants.unitTypeUninstallOld,
  };

  static final Set<String> _totalWords = {
    for (final w in [
      'total',
      'totals',
      'grand total',
      'sub total',
      'المجموع',
      'الاجمالي',
      'اجمالي',
      'الإجمالي',
      'ٹوٹل',
      'کل',
      'میزان',
    ])
      normalizeHeaderText(w),
  };

  DateOrder get dateOrder => _order;

  static Map<ImportField, int> _invert(Map<int, ImportField?> mapping) {
    final columns = <ImportField, int>{};
    final indexes = mapping.keys.toList()..sort();
    for (final index in indexes) {
      final field = mapping[index];
      if (field != null) columns.putIfAbsent(field, () => index);
    }
    return columns;
  }

  static DateOrder? _orderFromPreset(String? format) {
    final text = (format ?? 'auto').toLowerCase().trim();
    if (text.isEmpty || text == 'auto') return null;
    if (text.startsWith('mm')) return DateOrder.monthFirst;
    return DateOrder.dayFirst;
  }

  /// Parses every non-blank data row of [sheet]; row numbers are the sheet's.
  List<ParsedImportRow> parseSheet(ScannedSheet sheet) =>
      parseAll(
            sheet.dataRows,
            firstRowNumber: sheet.firstDataRowNumber,
            formulaCells: sheet.formulaCells,
            repeatedHeaderRows: sheet.repeatedHeaderRows,
            rowsWithExtraValues: sheet.rowsWithExtraValues,
          )
          .map((row) => row.copyWith(sourceSheetName: sheet.sheetName))
          .toList(growable: false);

  /// Parses [dataRows]; blank rows (and totals rows when the preset says the
  /// sheet has one) are skipped. Without a fixed date format the day/month
  /// order is detected from the whole date column first.
  List<ParsedImportRow> parseAll(
    List<List<String>> dataRows, {
    int firstRowNumber = 1,
    List<SourceCellPosition> formulaCells = const <SourceCellPosition>[],
    List<int> repeatedHeaderRows = const <int>[],
    List<int> rowsWithExtraValues = const <int>[],
  }) {
    final formulaColumnsByRow = <int, Set<int>>{};
    for (final cell in formulaCells) {
      formulaColumnsByRow
          .putIfAbsent(cell.rowIndex, () => <int>{})
          .add(cell.columnIndex);
    }
    if (!_orderFixed) {
      final dateColumns = [
        ImportField.date,
        ImportField.paidAt,
      ].map((f) => _columns[f]).whereType<int>();
      _order = ImportValueParsers.detectDateOrder([
        for (var i = 0; i < dataRows.length; i++)
          for (final c in dateColumns)
            if (c < dataRows[i].length &&
                !(formulaColumnsByRow[firstRowNumber - 1 + i]?.contains(c) ??
                    false))
              dataRows[i][c],
      ]);
    }
    final rows = <ParsedImportRow>[];
    for (var i = 0; i < dataRows.length; i++) {
      final cells = dataRows[i];
      if (cells.every((c) => cleanCell(c).isEmpty)) continue;
      if ((preset?.hasTotalsRow ?? false) && _isTotalsRow(cells)) continue;
      final rowNumber = firstRowNumber + i;
      final formulaColumns =
          formulaColumnsByRow[rowNumber - 1] ?? const <int>{};
      final valuesToParse = List<String>.of(cells);
      for (final column in formulaColumns) {
        if (column < valuesToParse.length) valuesToParse[column] = '';
      }
      final parsed = parseRow(valuesToParse, rowNumber);
      final issues = List<RowIssue>.of(parsed.issues);
      for (final entry in _columns.entries) {
        if (formulaColumns.contains(entry.value)) {
          final raw = entry.value < cells.length ? cells[entry.value] : '';
          issues.add(
            RowIssue(
              RowIssueType.formulaRequiresReview,
              field: entry.key,
              raw: raw,
            ),
          );
        }
      }
      if (repeatedHeaderRows.contains(rowNumber)) {
        issues.add(const RowIssue(RowIssueType.repeatedHeader));
      }
      if (rowsWithExtraValues.contains(rowNumber)) {
        issues.add(const RowIssue(RowIssueType.unmappedExtraValues));
      }
      rows.add(
        issues.length == parsed.issues.length
            ? parsed
            : ParsedImportRow(
                rowNumber: parsed.rowNumber,
                values: parsed.values,
                issues: issues,
                units: parsed.units,
              ),
      );
    }
    return rows;
  }

  bool _isTotalsRow(List<String> cells) {
    final invoiceColumn = _columns[ImportField.invoiceNumber];
    final invoiceBlank =
        invoiceColumn == null ||
        invoiceColumn >= cells.length ||
        cleanCell(cells[invoiceColumn]).isEmpty;
    return invoiceBlank &&
        cells.any((c) => _totalWords.contains(normalizeHeaderText(c)));
  }

  String _cell(List<String> cells, ImportField field) {
    final index = _columns[field];
    final raw = index != null && index < cells.length
        ? cleanCell(cells[index])
        : '';
    if (raw.isNotEmpty && !ImportValueParsers.isBlankCell(raw)) return raw;
    return cleanCell(preset?.defaults[field.key]);
  }

  ParsedImportRow parseRow(List<String> cells, int rowNumber) {
    final values = <ImportField, Object?>{};
    final issues = <RowIssue>[];

    void putText(ImportField field) {
      final text = NumeralNormalizer.normalizeForDisplay(_cell(cells, field));
      if (text.isNotEmpty && !ImportValueParsers.isBlankCell(text)) {
        values[field] = text;
      }
    }

    var invoice = NumeralNormalizer.toWesternDigits(
      _cell(cells, ImportField.invoiceNumber),
    );
    invoice = invoice.replaceFirstMapped(RegExp(r'^(\d+)\.0+$'), (m) => m[1]!);
    if (invoice.isEmpty) {
      issues.add(const RowIssue(RowIssueType.missingInvoice));
    } else {
      values[ImportField.invoiceNumber] = invoice;
    }

    final dateRaw = _cell(cells, ImportField.date);
    final date = ingestionDate == null
        ? _parseDate(dateRaw)
        : DateParseResult(ingestionDate);
    if (date.value != null) {
      values[ImportField.date] = date.value;
    } else {
      issues.add(
        RowIssue(
          date.issue ?? RowIssueType.missingDate,
          field: ImportField.date,
          raw: dateRaw,
        ),
      );
    }

    for (final field in const [
      ImportField.clientName,
      ImportField.address,
      ImportField.customerCity,
      ImportField.customerArea,
      ImportField.technicianName,
      ImportField.companyName,
      ImportField.note,
    ]) {
      putText(field);
    }

    _putPhone(cells, ImportField.clientContact, values, issues, keepRaw: true);
    _putPhone(cells, ImportField.technicianPhone, values, issues);

    final units = _parseUnits(cells, values, issues);

    final bracket = _count(cells, ImportField.bracketCount, issues);
    if (bracket != null) values[ImportField.bracketCount] = bracket;
    for (final field in const [
      ImportField.deliveryAmount,
      ImportField.expenses,
    ]) {
      final raw = _cell(cells, field);
      final amount = ImportValueParsers.parseAmount(raw);
      if (amount.invalid) {
        issues.add(
          RowIssue(RowIssueType.invalidNumber, field: field, raw: raw),
        );
      } else if (amount.value != null) {
        values[field] = amount.value;
      }
    }

    final statusRaw = _cell(cells, ImportField.status);
    if (statusRaw.isNotEmpty) {
      final status = ImportValueParsers.parseStatus(statusRaw);
      if (status == null) {
        issues.add(
          RowIssue(
            RowIssueType.unknownStatus,
            field: ImportField.status,
            raw: statusRaw,
          ),
        );
      } else {
        values[ImportField.status] = status;
      }
    }

    final paidAtRaw = _cell(cells, ImportField.paidAt);
    final paidAt = _parseDate(paidAtRaw);
    if (paidAt.value != null) {
      values[ImportField.paidAt] = paidAt.value;
    } else if (paidAtRaw.isNotEmpty &&
        !ImportValueParsers.isBlankCell(paidAtRaw)) {
      issues.add(
        RowIssue(
          RowIssueType.invalidDate,
          field: ImportField.paidAt,
          raw: paidAtRaw,
        ),
      );
    }

    final paymentRaw = _cell(cells, ImportField.paymentStatus);
    if (paymentRaw.isNotEmpty) {
      final payment = ImportValueParsers.parsePayment(paymentRaw);
      if (payment == null) {
        issues.add(
          RowIssue(
            RowIssueType.unknownPaymentStatus,
            field: ImportField.paymentStatus,
            raw: paymentRaw,
          ),
        );
      } else {
        values[ImportField.paymentStatus] = payment;
      }
    }
    if (!values.containsKey(ImportField.paymentStatus) &&
        values[ImportField.paidAt] != null) {
      values[ImportField.paymentStatus] = JobPaymentStatus.paid;
    }

    return ParsedImportRow(
      rowNumber: rowNumber,
      values: values,
      issues: issues,
      units: units,
    );
  }

  DateParseResult _parseDate(String raw) => ImportValueParsers.parseDate(
    raw,
    order: _order,
    strictOrder: _orderFixed,
  );

  int? _count(List<String> cells, ImportField field, List<RowIssue> issues) {
    final raw = _cell(cells, field);
    final result = ImportValueParsers.parseCount(raw);
    if (result.invalid) {
      issues.add(RowIssue(RowIssueType.invalidNumber, field: field, raw: raw));
    }
    return result.value;
  }

  void _putPhone(
    List<String> cells,
    ImportField field,
    Map<ImportField, Object?> values,
    List<RowIssue> issues, {
    bool keepRaw = false,
  }) {
    final raw = _cell(cells, field);
    if (raw.isEmpty || ImportValueParsers.isBlankCell(raw)) return;
    final phone = ImportValueParsers.parsePhone(
      raw,
      defaultCountry: defaultCountry,
    );
    if (phone != null) {
      values[field] = phone.e164;
      return;
    }
    issues.add(RowIssue(RowIssueType.invalidPhone, field: field, raw: raw));
    if (keepRaw) values[field] = NumeralNormalizer.normalizeForDisplay(raw);
  }

  List<AcUnit> _parseUnits(
    List<String> cells,
    Map<ImportField, Object?> values,
    List<RowIssue> issues,
  ) {
    final units = <AcUnit>[];
    _unitTypes.forEach((field, type) {
      final count = _count(cells, field, issues);
      if (count == null) return;
      values[field] = count;
      if (count > 0) units.add(AcUnit(type: type, quantity: count));
    });
    final total = _count(cells, ImportField.totalUnits, issues);
    if (total != null) values[ImportField.totalUnits] = total;
    if (units.isEmpty && total != null && total > 0) {
      units.add(AcUnit(type: defaultUnitType, quantity: total));
    }
    if (units.isEmpty && requireUnits) {
      issues.add(const RowIssue(RowIssueType.missingUnits));
    }
    return units;
  }
}
