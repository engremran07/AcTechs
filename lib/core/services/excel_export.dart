import 'dart:typed_data';

import 'package:excel/excel.dart' as excel_pkg;
import 'package:share_plus/share_plus.dart';

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/report_branding.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';

/// Language of the second header row written under the English headers.
enum ExcelLanguage {
  english,
  urdu,
  arabic;

  /// Maps an app language code (`en`, `ur`, `ar`) to a language; anything
  /// else is English.
  static ExcelLanguage fromCode(String? code) => switch (code) {
    'ur' => ExcelLanguage.urdu,
    'ar' => ExcelLanguage.arabic,
    _ => ExcelLanguage.english,
  };

  bool get isRtl => this != ExcelLanguage.english;
}

typedef _HeaderTranslation = ({String ur, String ar});
typedef _LedgerRow = ({
  String category,
  double amount,
  String technician,
  DateTime? date,
  String note,
});

/// Builds and shares the owner's Excel reports: jobs (with per-technician and
/// per-company statements), In/Out (earnings and expenses) and AC installs.
///
/// Every sheet has the English header row, followed by a second header row in
/// the chosen [ExcelLanguage] when it is not English. Text goes through
/// [NumeralNormalizer] and dates are written as `dd/MM/yyyy` text, so no
/// Eastern-Arabic digit reaches a file. Null or zero numeric cells are blank
/// (see [_intCell] / [_doubleCell]).
class ExcelExport {
  ExcelExport._();

  static const String _totalsLabel = 'Totals';

  static const Map<String, _HeaderTranslation> _headerTranslations = {
    'Date': (ur: 'تاریخ', ar: 'التاريخ'),
    'Invoice': (ur: 'انوائس', ar: 'الفاتورة'),
    'Company': (ur: 'کمپنی', ar: 'الشركة'),
    'Client': (ur: 'کلائنٹ', ar: 'العميل'),
    'Contact': (ur: 'رابطہ', ar: 'جهة الاتصال'),
    'Split': (ur: 'اسپلٹ', ar: 'سبليت'),
    'Window': (ur: 'ونڈو', ar: 'شباك'),
    'Freestanding': (ur: 'اسٹینڈنگ', ar: 'دولابي'),
    'Cassette': (ur: 'کیسٹ', ar: 'كاسيت'),
    'Duct': (ur: 'ڈکٹ', ar: 'دكت'),
    'Uninstall Split': (ur: 'اسپلٹ اتارنا', ar: 'فك سبليت'),
    'Uninstall Window': (ur: 'ونڈو اتارنا', ar: 'فك شباك'),
    'Uninstall Freestanding': (ur: 'اسٹینڈنگ اتارنا', ar: 'فك دولابي'),
    'Uninstall Cassette': (ur: 'کیسٹ اتارنا', ar: 'فك كاسيت'),
    'Uninstall Duct': (ur: 'ڈکٹ اتارنا', ar: 'فك دكت'),
    'Uninstall Old AC': (ur: 'پرانا اے سی اتارنا', ar: 'فك مكيف قديم'),
    'Other Units': (ur: 'دیگر یونٹس', ar: 'وحدات أخرى'),
    'Total Units': (ur: 'کل یونٹس', ar: 'إجمالي الوحدات'),
    'Brackets': (ur: 'بریکٹ', ar: 'حوامل'),
    'Bracket Amount': (ur: 'بریکٹ رقم', ar: 'مبلغ الحوامل'),
    'Delivery Amount': (ur: 'ڈیلیوری رقم', ar: 'مبلغ التوصيل'),
    'Technician': (ur: 'ٹیکنیشن', ar: 'الفني'),
    'Technician Phone': (ur: 'ٹیکنیشن فون', ar: 'هاتف الفني'),
    'Status': (ur: 'حالت', ar: 'الحالة'),
    'Payment Status': (ur: 'ادائیگی کی حالت', ar: 'حالة الدفع'),
    'Paid At': (ur: 'ادائیگی کی تاریخ', ar: 'تاريخ الدفع'),
    _totalsLabel: (ur: 'میزان', ar: 'الإجمالي'),
    'Category': (ur: 'زمرہ', ar: 'الفئة'),
    'Amount (SAR)': (ur: 'رقم (ریال)', ar: 'المبلغ (ريال)'),
    'Note': (ur: 'نوٹ', ar: 'ملاحظة'),
    'Today (SAR)': (ur: 'آج (ریال)', ar: 'اليوم (ريال)'),
    'Month (SAR)': (ur: 'ماہ (ریال)', ar: 'الشهر (ريال)'),
    'Total Income': (ur: 'کل آمدنی', ar: 'إجمالي الدخل'),
    'Work Expenses': (ur: 'کام کے اخراجات', ar: 'مصاريف العمل'),
    'Home Expenses': (ur: 'گھریلو اخراجات', ar: 'مصاريف المنزل'),
    'Total Expenses': (ur: 'کل اخراجات', ar: 'إجمالي المصاريف'),
    'Net Balance': (ur: 'خالص بیلنس', ar: 'صافي الرصيد'),
    'Split Total': (ur: 'اسپلٹ کل', ar: 'إجمالي السبليت'),
    'Split Share': (ur: 'اسپلٹ حصہ', ar: 'حصة السبليت'),
    'Window Total': (ur: 'ونڈو کل', ar: 'إجمالي الشباك'),
    'Window Share': (ur: 'ونڈو حصہ', ar: 'حصة الشباك'),
    'Freestanding Total': (ur: 'اسٹینڈنگ کل', ar: 'إجمالي الدولابي'),
    'Freestanding Share': (ur: 'اسٹینڈنگ حصہ', ar: 'حصة الدولابي'),
    'Invoice Units': (ur: 'انوائس یونٹس', ar: 'وحدات الفاتورة'),
    'Share Units': (ur: 'حصے کے یونٹس', ar: 'وحدات الحصة'),
  };

  /// Header text for [english] in [language]; English when [language] is
  /// English or no translation exists.
  static String translateHeader(String english, ExcelLanguage language) {
    final translation = _headerTranslations[english];
    if (translation == null) return english;
    return switch (language) {
      ExcelLanguage.english => english,
      ExcelLanguage.urdu => translation.ur,
      ExcelLanguage.arabic => translation.ar,
    };
  }

  /// English headers that have an Urdu and Arabic translation.
  static Iterable<String> get translatedHeaders => _headerTranslations.keys;

  // ── Cell helpers ──────────────────────────────────────────────────────────

  static String _clean(String? value) => NumeralNormalizer.normalizeForDisplay(
    (value ?? '').replaceAll(RegExp(r'[\r\n]+'), ' ').trim(),
  );

  static excel_pkg.CellValue _text(String? value) =>
      excel_pkg.TextCellValue(_clean(value));

  static String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  static String _formatDateTime(DateTime date) =>
      '${_formatDate(date)}  ${date.hour.toString().padLeft(2, '0')}:'
      '${date.minute.toString().padLeft(2, '0')}';

  static excel_pkg.CellValue _dateCell(DateTime? date) =>
      excel_pkg.TextCellValue(_formatDate(date));

  /// Returns a numeric cell, or a blank text cell when [value] is null or zero
  /// so empty fields render as blank in Excel instead of a literal `0`.
  static excel_pkg.CellValue _intCell(int? value) {
    if (value == null || value == 0) return excel_pkg.TextCellValue('');
    return excel_pkg.IntCellValue(value);
  }

  /// Returns a numeric cell, or a blank text cell when [value] is null or zero
  /// so empty amounts render as blank in Excel instead of a literal `0`.
  static excel_pkg.CellValue _doubleCell(double? value) {
    if (value == null || value == 0) return excel_pkg.TextCellValue('');
    return excel_pkg.DoubleCellValue(value);
  }

  static void _styleRow(
    excel_pkg.Sheet sheet,
    int rowIndex, {
    bool bold = false,
  }) {
    if (rowIndex >= sheet.maxRows) return;
    for (final cell in sheet.rows[rowIndex]) {
      if (cell != null) {
        cell.cellStyle = excel_pkg.CellStyle(
          bold: bold,
          horizontalAlign: excel_pkg.HorizontalAlign.Center,
        );
      }
    }
  }

  static void _appendRow(
    excel_pkg.Sheet sheet,
    List<excel_pkg.CellValue> cells, {
    bool bold = false,
  }) {
    sheet.appendRow(cells);
    _styleRow(sheet, sheet.maxRows - 1, bold: bold);
  }

  // ── Workbook / sheet scaffolding ──────────────────────────────────────────

  static excel_pkg.Excel _newWorkbook() => excel_pkg.Excel.createExcel();

  static final RegExp _invalidSheetChars = RegExp(r'[\[\]:*?/\\]');

  /// Adds a sheet named after [baseName] (sanitized to Excel's rules: at most
  /// 31 characters, none of `[]:*?/\`, unique within the workbook) and removes
  /// the default `Sheet1` once a real sheet exists.
  static excel_pkg.Sheet _addSheet(
    excel_pkg.Excel workbook,
    String baseName, {
    required ExcelLanguage language,
  }) {
    final cleaned = _clean(baseName).replaceAll(_invalidSheetChars, ' ').trim();
    final root = (cleaned.isEmpty ? 'Sheet' : cleaned);
    final taken = {for (final name in workbook.sheets.keys) name.toLowerCase()};
    var candidate = root.length > 31 ? root.substring(0, 31) : root;
    for (var n = 2; taken.contains(candidate.toLowerCase()); n++) {
      final suffix = ' ($n)';
      final head = root.length + suffix.length > 31
          ? root.substring(0, 31 - suffix.length)
          : root;
      candidate = '$head$suffix';
    }
    final sheet = workbook[candidate];
    if (workbook.sheets.containsKey('Sheet1') && candidate != 'Sheet1') {
      workbook.delete('Sheet1');
    }
    sheet.isRTL = language.isRtl;
    return sheet;
  }

  static void _appendBrandingHeader({
    required excel_pkg.Sheet sheet,
    required String reportTitle,
    required DateTime generatedAt,
    ReportBrandingContext? reportBranding,
    List<(String, String)> details = const <(String, String)>[],
  }) {
    final serviceCompany = reportBranding?.serviceCompany;
    final clientCompany = reportBranding?.clientCompany;
    final serviceName = serviceCompany?.name.trim().isNotEmpty ?? false
        ? serviceCompany!.name.trim()
        : AppConstants.appName;

    sheet.appendRow([_text(reportTitle)]);
    sheet.appendRow([_text('Service Company'), _text(serviceName)]);
    if (serviceCompany?.phoneNumber.trim().isNotEmpty ?? false) {
      sheet.appendRow([
        _text('Service Phone'),
        _text(serviceCompany!.phoneNumber),
      ]);
    }
    if (clientCompany?.name.trim().isNotEmpty ?? false) {
      sheet.appendRow([_text('Client Company'), _text(clientCompany!.name)]);
    }
    for (final (label, value) in details) {
      sheet.appendRow([_text(label), _text(value)]);
    }
    sheet.appendRow([
      _text('Generated At'),
      excel_pkg.TextCellValue(_formatDateTime(generatedAt)),
    ]);
    sheet.appendRow([_text('')]);
  }

  /// Writes the English header row and, unless English, the translated one.
  static void _appendHeaders(
    excel_pkg.Sheet sheet,
    List<String> headers,
    ExcelLanguage language,
  ) {
    _appendRow(sheet, [for (final h in headers) _text(h)], bold: true);
    if (language == ExcelLanguage.english) return;
    _appendRow(sheet, [
      for (final h in headers) _text(translateHeader(h, language)),
    ]);
  }

  // ── Jobs ──────────────────────────────────────────────────────────────────

  static const List<(String, String)> _unitColumns = [
    ('Split', AppConstants.unitTypeSplitAc),
    ('Window', AppConstants.unitTypeWindowAc),
    ('Freestanding', AppConstants.unitTypeFreestandingAc),
    ('Cassette', AppConstants.unitTypeCassetteAc),
    ('Duct', AppConstants.unitTypeDuctAc),
    ('Uninstall Split', AppConstants.unitTypeUninstallSplit),
    ('Uninstall Window', AppConstants.unitTypeUninstallWindow),
    ('Uninstall Freestanding', AppConstants.unitTypeUninstallFreestanding),
    ('Uninstall Cassette', AppConstants.unitTypeUninstallCassette),
    ('Uninstall Duct', AppConstants.unitTypeUninstallDuct),
    ('Uninstall Old AC', AppConstants.unitTypeUninstallOld),
  ];

  static int _otherUnits(JobModel job) {
    final known = _unitColumns.fold<int>(
      0,
      (sum, column) => sum + job.unitsForType(column.$2),
    );
    final other = job.totalUnits - known;
    return other < 0 ? 0 : other;
  }

  static double _bracketAmount(JobModel job) {
    final c = job.charges;
    return c != null && c.acBracket ? c.bracketAmount : 0;
  }

  static double _deliveryAmount(JobModel job) {
    final c = job.charges;
    return c != null && c.deliveryCharge ? c.deliveryAmount : 0;
  }

  static String _statusLabel(JobStatus status) => switch (status) {
    JobStatus.open => 'Open',
    JobStatus.completed => 'Completed',
    JobStatus.partial => 'Partial',
    JobStatus.postponed => 'Postponed',
    JobStatus.cancelled => 'Cancelled',
  };

  static String _paymentLabel(JobPaymentStatus status) => switch (status) {
    JobPaymentStatus.paid => 'Paid',
    JobPaymentStatus.unpaid => 'Unpaid',
  };

  /// One job-sheet column: how to render a job and (for numeric columns) how
  /// to total it.
  static final Map<String, _JobColumn> _jobColumns = {
    'Date': _JobColumn((j) => _dateCell(j.date)),
    'Invoice': _JobColumn((j) => _text(j.invoiceNumber)),
    'Company': _JobColumn((j) => _text(j.companyName)),
    'Client': _JobColumn((j) => _text(j.clientName)),
    'Contact': _JobColumn((j) => _text(j.clientContact)),
    for (final (header, type) in _unitColumns)
      header: _JobColumn(
        (j) => _intCell(j.unitsForType(type)),
        sum: (j) => j.unitsForType(type),
      ),
    'Other Units': _JobColumn(
      (j) => _intCell(_otherUnits(j)),
      sum: _otherUnits,
    ),
    'Total Units': _JobColumn(
      (j) => _intCell(j.totalUnits),
      sum: (j) => j.totalUnits,
    ),
    'Brackets': _JobColumn(
      (j) => _intCell(j.effectiveBracketCount),
      sum: (j) => j.effectiveBracketCount,
    ),
    'Bracket Amount': _JobColumn(
      (j) => _doubleCell(_bracketAmount(j)),
      sum: _bracketAmount,
    ),
    'Delivery Amount': _JobColumn(
      (j) => _doubleCell(_deliveryAmount(j)),
      sum: _deliveryAmount,
    ),
    'Technician': _JobColumn((j) => _text(j.technicianName)),
    'Technician Phone': _JobColumn((j) => _text(j.technicianPhone)),
    'Status': _JobColumn((j) => _text(_statusLabel(j.status))),
    'Payment Status': _JobColumn((j) => _text(_paymentLabel(j.paymentStatus))),
    'Paid At': _JobColumn((j) => _dateCell(j.isPaid ? j.paidAt : null)),
  };

  static const List<String> _unitHeaders = [
    'Split',
    'Window',
    'Freestanding',
    'Cassette',
    'Duct',
    'Uninstall Split',
    'Uninstall Window',
    'Uninstall Freestanding',
    'Uninstall Cassette',
    'Uninstall Duct',
    'Uninstall Old AC',
    'Other Units',
    'Total Units',
  ];

  static const List<String> _chargeHeaders = [
    'Brackets',
    'Bracket Amount',
    'Delivery Amount',
  ];

  static const List<String> _jobSheetHeaders = [
    'Date',
    'Invoice',
    'Company',
    'Client',
    'Contact',
    ..._unitHeaders,
    ..._chargeHeaders,
    'Technician',
    'Technician Phone',
    'Status',
    'Payment Status',
    'Paid At',
  ];

  static const List<String> _technicianStatementHeaders = [
    'Date',
    'Invoice',
    'Company',
    'Client',
    ..._unitHeaders,
    ..._chargeHeaders,
    'Status',
    'Payment Status',
    'Paid At',
  ];

  static const List<String> _companyStatementHeaders = [
    'Date',
    'Invoice',
    'Client',
    'Contact',
    ..._unitHeaders,
    ..._chargeHeaders,
    'Technician',
    'Status',
    'Payment Status',
    'Paid At',
  ];

  static void _writeJobTable(
    excel_pkg.Sheet sheet,
    List<JobModel> jobs,
    List<String> headers,
    ExcelLanguage language,
  ) {
    _appendHeaders(sheet, headers, language);
    for (final job in jobs) {
      _appendRow(sheet, [for (final h in headers) _jobColumns[h]!.cell(job)]);
    }
    _appendRow(sheet, [
      for (var i = 0; i < headers.length; i++)
        if (i == 0)
          _text(_totalsLabel)
        else
          _jobColumns[headers[i]]!.total(jobs),
    ], bold: true);
  }

  static List<JobModel> _live(Iterable<JobModel> jobs) =>
      jobs.where((j) => !j.isDeleted).toList();

  /// Builds the jobs workbook: a `Jobs` sheet and, when [includeStatements]
  /// is true, one statement sheet per technician and per company.
  static excel_pkg.Excel buildJobsWorkbook({
    required List<JobModel> jobs,
    ExcelLanguage language = ExcelLanguage.english,
    bool includeStatements = true,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final workbook = _newWorkbook();
    final reportTime = generatedAt ?? DateTime.now();
    final live = _live(jobs);

    final sheet = _addSheet(workbook, 'Jobs', language: language);
    _appendBrandingHeader(
      sheet: sheet,
      reportTitle: 'Jobs Report',
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    _writeJobTable(sheet, live, _jobSheetHeaders, language);

    if (includeStatements) {
      _addTechnicianStatements(
        workbook,
        live,
        language: language,
        reportBranding: reportBranding,
        generatedAt: reportTime,
      );
      _addCompanyStatements(
        workbook,
        live,
        language: language,
        reportBranding: reportBranding,
        generatedAt: reportTime,
      );
    }
    return workbook;
  }

  /// Workbook holding only the per-technician statement sheets.
  static excel_pkg.Excel buildTechnicianStatementsWorkbook({
    required List<JobModel> jobs,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final workbook = _newWorkbook();
    _addTechnicianStatements(
      workbook,
      _live(jobs),
      language: language,
      reportBranding: reportBranding,
      generatedAt: generatedAt ?? DateTime.now(),
    );
    _ensureNonEmpty(workbook, 'Technicians', language);
    return workbook;
  }

  /// Workbook holding only the per-company statement sheets.
  static excel_pkg.Excel buildCompanyStatementsWorkbook({
    required List<JobModel> jobs,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final workbook = _newWorkbook();
    _addCompanyStatements(
      workbook,
      _live(jobs),
      language: language,
      reportBranding: reportBranding,
      generatedAt: generatedAt ?? DateTime.now(),
    );
    _ensureNonEmpty(workbook, 'Companies', language);
    return workbook;
  }

  /// A workbook with no jobs would only hold the default `Sheet1`; give it a
  /// meaningful empty sheet instead.
  static void _ensureNonEmpty(
    excel_pkg.Excel workbook,
    String name,
    ExcelLanguage language,
  ) {
    if (workbook.sheets.keys.any((n) => n != 'Sheet1')) return;
    _addSheet(workbook, name, language: language);
  }

  static void _addTechnicianStatements(
    excel_pkg.Excel workbook,
    List<JobModel> jobs, {
    required ExcelLanguage language,
    required DateTime generatedAt,
    ReportBrandingContext? reportBranding,
  }) {
    final groups = <String, List<JobModel>>{};
    for (final job in jobs) {
      final id = job.technicianId.trim();
      final key = id.isNotEmpty
          ? 'id:$id'
          : 'name:${_clean(job.technicianName).toLowerCase()}';
      (groups[key] ??= <JobModel>[]).add(job);
    }
    final entries = [
      for (final group in groups.values)
        (
          name: _technicianLabel(group),
          phone: group
              .map((j) => j.technicianPhone.trim())
              .firstWhere((p) => p.isNotEmpty, orElse: () => ''),
          jobs: group,
        ),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    for (final entry in entries) {
      final sheet = _addSheet(
        workbook,
        'Tech - ${entry.name}',
        language: language,
      );
      _appendBrandingHeader(
        sheet: sheet,
        reportTitle: 'Technician Statement',
        generatedAt: generatedAt,
        reportBranding: reportBranding,
        details: [
          ('Technician', entry.name),
          if (entry.phone.isNotEmpty) ('Technician Phone', entry.phone),
        ],
      );
      _writeJobTable(sheet, entry.jobs, _technicianStatementHeaders, language);
    }
  }

  static String _technicianLabel(List<JobModel> group) {
    for (final job in group) {
      final name = _clean(job.technicianName);
      if (name.isNotEmpty) return name;
    }
    for (final job in group) {
      final phone = _clean(job.technicianPhone);
      if (phone.isNotEmpty) return phone;
    }
    return 'Unassigned';
  }

  static void _addCompanyStatements(
    excel_pkg.Excel workbook,
    List<JobModel> jobs, {
    required ExcelLanguage language,
    required DateTime generatedAt,
    ReportBrandingContext? reportBranding,
  }) {
    final groups = <String, List<JobModel>>{};
    for (final job in jobs) {
      final id = job.companyId.trim();
      final key = id.isNotEmpty
          ? 'id:$id'
          : 'name:${_clean(job.companyName).toLowerCase()}';
      (groups[key] ??= <JobModel>[]).add(job);
    }
    final entries = [
      for (final group in groups.values)
        (
          name: group
              .map((j) => _clean(j.companyName))
              .firstWhere((n) => n.isNotEmpty, orElse: () => 'No company'),
          jobs: group,
        ),
    ]..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));

    for (final entry in entries) {
      final sheet = _addSheet(
        workbook,
        'Co - ${entry.name}',
        language: language,
      );
      _appendBrandingHeader(
        sheet: sheet,
        reportTitle: 'Company Statement',
        generatedAt: generatedAt,
        reportBranding: reportBranding,
        details: [('Company', entry.name)],
      );
      _writeJobTable(sheet, entry.jobs, _companyStatementHeaders, language);
    }
  }

  // ── Earnings / expenses ───────────────────────────────────────────────────

  static const List<String> _ledgerHeaders = [
    'Category',
    'Amount (SAR)',
    'Technician',
    'Date',
    'Note',
  ];

  static void _writeLedgerRows(
    excel_pkg.Sheet sheet,
    ExcelLanguage language,
    List<_LedgerRow> rows,
  ) {
    _appendHeaders(sheet, _ledgerHeaders, language);
    var total = 0.0;
    for (final row in rows) {
      total += row.amount;
      _appendRow(sheet, [
        _text(row.category),
        _doubleCell(row.amount),
        _text(row.technician),
        _dateCell(row.date),
        _text(row.note),
      ]);
    }
    _appendRow(sheet, [
      _text(_totalsLabel),
      _doubleCell(total),
      _text(''),
      _text(''),
      _text(''),
    ], bold: true);
  }

  static List<_LedgerRow> _earningRows(Iterable<EarningModel> earnings) => [
    for (final e in earnings)
      if (!e.isDeleted)
        (
          category: e.category,
          amount: e.amount,
          technician: e.technicianName,
          date: e.date,
          note: e.note,
        ),
  ];

  static List<_LedgerRow> _expenseRows(Iterable<ExpenseModel> expenses) => [
    for (final e in expenses)
      if (!e.isDeleted)
        (
          category: e.category,
          amount: e.amount,
          technician: e.technicianName,
          date: e.date,
          note: e.note,
        ),
  ];

  static Iterable<ExpenseModel> _workExpenses(List<ExpenseModel> expenses) =>
      expenses.where((e) => !e.isDeleted && !e.isHome);

  static Iterable<ExpenseModel> _homeExpenses(List<ExpenseModel> expenses) =>
      expenses.where((e) => !e.isDeleted && e.isHome);

  static double _sum(Iterable<ExpenseModel> expenses) =>
      expenses.fold<double>(0, (s, e) => s + e.amount);

  static bool _sameDay(DateTime? a, DateTime b) =>
      a != null && a.year == b.year && a.month == b.month && a.day == b.day;

  static excel_pkg.Excel buildEarningsWorkbook({
    required List<EarningModel> earnings,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final workbook = _newWorkbook();
    final sheet = _addSheet(workbook, 'Earnings', language: language);
    _appendBrandingHeader(
      sheet: sheet,
      reportTitle: 'Earnings Report',
      generatedAt: generatedAt ?? DateTime.now(),
      reportBranding: reportBranding,
    );
    _writeLedgerRows(sheet, language, _earningRows(earnings));
    return workbook;
  }

  static excel_pkg.Excel buildExpensesWorkbook({
    required List<ExpenseModel> expenses,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final workbook = _newWorkbook();
    final reportTime = generatedAt ?? DateTime.now();
    final work = _workExpenses(expenses).toList();
    final home = _homeExpenses(expenses).toList();

    for (final (name, list) in [
      ('Work Expenses', work),
      ('Home Expenses', home),
    ]) {
      final sheet = _addSheet(workbook, name, language: language);
      _appendBrandingHeader(
        sheet: sheet,
        reportTitle: 'Expenses Report',
        generatedAt: reportTime,
        reportBranding: reportBranding,
      );
      _writeLedgerRows(sheet, language, _expenseRows(list));
    }

    final summary = _addSheet(workbook, 'Summary', language: language);
    _appendBrandingHeader(
      sheet: summary,
      reportTitle: 'Expenses Summary',
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    final todayWork = _sum(work.where((e) => _sameDay(e.date, reportTime)));
    final todayHome = _sum(home.where((e) => _sameDay(e.date, reportTime)));
    final workTotal = _sum(work);
    final homeTotal = _sum(home);
    _appendHeaders(summary, const [
      'Category',
      'Today (SAR)',
      'Month (SAR)',
    ], language);
    _appendRow(summary, [
      _text('Work Expenses'),
      _doubleCell(todayWork),
      _doubleCell(workTotal),
    ]);
    _appendRow(summary, [
      _text('Home Expenses'),
      _doubleCell(todayHome),
      _doubleCell(homeTotal),
    ]);
    _appendRow(summary, [
      _text(_totalsLabel),
      _doubleCell(todayWork + todayHome),
      _doubleCell(workTotal + homeTotal),
    ], bold: true);
    return workbook;
  }

  // ── In/Out and AC installs ────────────────────────────────────────────────

  /// Earnings, work and home expenses, a summary and — when [acInstalls] is
  /// given — an `AC Installs` sheet, in one workbook.
  static excel_pkg.Excel buildInOutWorkbook({
    required List<EarningModel> earnings,
    required List<ExpenseModel> expenses,
    required DateTime reportDate,
    bool dailyMode = false,
    List<AcInstallModel>? acInstalls,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final workbook = _newWorkbook();
    final reportTime = generatedAt ?? DateTime.now();
    final title = dailyMode ? 'Daily In/Out Report' : 'Monthly In/Out Report';
    final work = _workExpenses(expenses).toList();
    final home = _homeExpenses(expenses).toList();

    excel_pkg.Sheet start(String name) {
      final sheet = _addSheet(workbook, name, language: language);
      _appendBrandingHeader(
        sheet: sheet,
        reportTitle: title,
        generatedAt: reportTime,
        reportBranding: reportBranding,
      );
      return sheet;
    }

    _writeLedgerRows(start('Earnings'), language, _earningRows(earnings));
    _writeLedgerRows(start('Work Expenses'), language, _expenseRows(work));
    _writeLedgerRows(start('Home Expenses'), language, _expenseRows(home));

    final totalIncome = earnings
        .where((e) => !e.isDeleted)
        .fold<double>(0, (s, e) => s + e.amount);
    final totalWork = _sum(work);
    final totalHome = _sum(home);
    final summary = start('Summary');
    _appendHeaders(summary, const ['Category', 'Amount (SAR)'], language);
    _appendRow(summary, [_text('Total Income'), _doubleCell(totalIncome)]);
    _appendRow(summary, [_text('Work Expenses'), _doubleCell(totalWork)]);
    _appendRow(summary, [_text('Home Expenses'), _doubleCell(totalHome)]);
    _appendRow(summary, [
      _text('Total Expenses'),
      _doubleCell(totalWork + totalHome),
    ]);
    _appendRow(summary, [
      _text('Net Balance'),
      _doubleCell(totalIncome - totalWork - totalHome),
    ], bold: true);

    if (acInstalls != null) {
      _writeAcInstalls(start('AC Installs'), acInstalls, language);
    }
    return workbook;
  }

  static const List<String> _acInstallHeaders = [
    'Date',
    'Technician',
    'Split Total',
    'Split Share',
    'Window Total',
    'Window Share',
    'Freestanding Total',
    'Freestanding Share',
    'Invoice Units',
    'Share Units',
    'Note',
  ];

  static void _writeAcInstalls(
    excel_pkg.Sheet sheet,
    List<AcInstallModel> installs,
    ExcelLanguage language,
  ) {
    final live = installs.where((i) => !i.isDeleted).toList();
    _appendHeaders(sheet, _acInstallHeaders, language);
    for (final i in live) {
      _appendRow(sheet, [
        _dateCell(i.date),
        _text(i.technicianName),
        _intCell(i.splitTotal),
        _intCell(i.splitShare),
        _intCell(i.windowTotal),
        _intCell(i.windowShare),
        _intCell(i.freestandingTotal),
        _intCell(i.freestandingShare),
        _intCell(i.totalInvoiceUnits),
        _intCell(i.totalPersonalUnits),
        _text(i.note),
      ]);
    }
    int sum(int Function(AcInstallModel) pick) =>
        live.fold<int>(0, (s, i) => s + pick(i));
    _appendRow(sheet, [
      _text(_totalsLabel),
      _text(''),
      _intCell(sum((i) => i.splitTotal)),
      _intCell(sum((i) => i.splitShare)),
      _intCell(sum((i) => i.windowTotal)),
      _intCell(sum((i) => i.windowShare)),
      _intCell(sum((i) => i.freestandingTotal)),
      _intCell(sum((i) => i.freestandingShare)),
      _intCell(sum((i) => i.totalInvoiceUnits)),
      _intCell(sum((i) => i.totalPersonalUnits)),
      _text(''),
    ], bold: true);
  }

  static excel_pkg.Excel buildAcInstallsWorkbook({
    required List<AcInstallModel> installs,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final workbook = _newWorkbook();
    final sheet = _addSheet(workbook, 'AC Installs', language: language);
    _appendBrandingHeader(
      sheet: sheet,
      reportTitle: 'AC Installs Report',
      generatedAt: generatedAt ?? DateTime.now(),
      reportBranding: reportBranding,
    );
    _writeAcInstalls(sheet, installs, language);
    return workbook;
  }

  // ── Export (share) ────────────────────────────────────────────────────────

  /// Export jobs plus statement sheets to Excel and open the share sheet.
  static Future<void> exportJobsToExcel({
    required List<JobModel> jobs,
    ExcelLanguage language = ExcelLanguage.english,
    bool includeStatements = true,
    ReportBrandingContext? reportBranding,
  }) => _shareExcelFile(
    buildJobsWorkbook(
      jobs: jobs,
      language: language,
      includeStatements: includeStatements,
      reportBranding: reportBranding,
    ),
    'jobs_report',
  );

  static Future<void> exportEarningsToExcel({
    required List<EarningModel> earnings,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
  }) => _shareExcelFile(
    buildEarningsWorkbook(
      earnings: earnings,
      language: language,
      reportBranding: reportBranding,
    ),
    'earnings_report',
  );

  static Future<void> exportExpensesToExcel({
    required List<ExpenseModel> expenses,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
  }) => _shareExcelFile(
    buildExpensesWorkbook(
      expenses: expenses,
      language: language,
      reportBranding: reportBranding,
    ),
    'expenses_report',
  );

  /// Export earnings + expenses (+ optional AC installs) In/Out report.
  static Future<void> exportInOutToExcel({
    required List<EarningModel> earnings,
    required List<ExpenseModel> expenses,
    required DateTime reportDate,
    bool dailyMode = false,
    List<AcInstallModel>? acInstalls,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
  }) => _shareExcelFile(
    buildInOutWorkbook(
      earnings: earnings,
      expenses: expenses,
      reportDate: reportDate,
      dailyMode: dailyMode,
      acInstalls: acInstalls,
      language: language,
      reportBranding: reportBranding,
    ),
    dailyMode ? 'daily_inout' : 'monthly_inout',
  );

  static Future<void> exportAcInstallsToExcel({
    required List<AcInstallModel> installs,
    ExcelLanguage language = ExcelLanguage.english,
    ReportBrandingContext? reportBranding,
  }) => _shareExcelFile(
    buildAcInstallsWorkbook(
      installs: installs,
      language: language,
      reportBranding: reportBranding,
    ),
    'ac_installs_report',
  );

  static Future<void> _shareExcelFile(
    excel_pkg.Excel excelFile,
    String baseFileName,
  ) async {
    final bytes = excelFile.save();
    if (bytes == null) return;

    final now = DateTime.now();
    final fileName =
        '${baseFileName}_${now.year}_${now.month.toString().padLeft(2, "0")}_${now.day.toString().padLeft(2, "0")}.xlsx';
    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            Uint8List.fromList(bytes),
            mimeType:
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
            name: fileName,
          ),
        ],
        fileNameOverrides: [fileName],
      ),
    );
  }
}

class _JobColumn {
  const _JobColumn(this.cell, {this.sum});

  final excel_pkg.CellValue Function(JobModel job) cell;

  /// Numeric accessor used for the Totals row; `null` for text columns.
  final num Function(JobModel job)? sum;

  excel_pkg.CellValue total(List<JobModel> jobs) {
    final pick = sum;
    if (pick == null) return excel_pkg.TextCellValue('');
    final total = jobs.fold<num>(0, (s, j) => s + pick(j));
    return total is int
        ? ExcelExport._intCell(total)
        : ExcelExport._doubleCell(total.toDouble());
  }
}
