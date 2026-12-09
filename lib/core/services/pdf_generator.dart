import 'package:flutter/foundation.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/pdf_report_content.dart';
import 'package:ac_techs/core/services/pdf_report_kit.dart';
import 'package:ac_techs/core/services/pdf_report_labels.dart';
import 'package:ac_techs/core/services/report_branding.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';

export 'package:ac_techs/core/services/pdf_report_labels.dart'
    show ReportLabel, ReportLabels, ReportLanguage;

/// Reports with more rows than this are rendered in a background isolate.
const int kPdfIsolateRowThreshold = 20;

abstract class _ReportRequest {
  Future<Uint8List> run();
}

/// Top-level so `compute` can run it in an isolate.
Future<Uint8List> _runRequest(_ReportRequest request) => request.run();

enum _JobsReportKind { jobs, technicianStatement, companyStatement }

class _JobsRequest implements _ReportRequest {
  const _JobsRequest({
    required this.kind,
    required this.jobs,
    required this.language,
    required this.fontBytes,
    required this.branding,
    required this.periodLabel,
    this.technicianId = '',
    this.technicianName = '',
    this.technicianPhone = '',
  });

  final _JobsReportKind kind;
  final List<JobModel> jobs;
  final ReportLanguage? language;
  final Uint8List? fontBytes;
  final ReportBrandingContext? branding;
  final String? periodLabel;
  final String technicianId;
  final String technicianName;
  final String technicianPhone;

  @override
  Future<Uint8List> run() {
    final table = switch (kind) {
      _JobsReportKind.jobs => PdfReportContent.jobsReportTable(jobs, language),
      _JobsReportKind.technicianStatement =>
        PdfReportContent.technicianStatementTable(jobs, technicianId, language),
      _JobsReportKind.companyStatement =>
        PdfReportContent.companyStatementTable(jobs, language),
    };
    final totals = JobTotals.from(
      jobs,
      technicianId: kind == _JobsReportKind.technicianStatement
          ? technicianId
          : '',
    );
    final title = switch (kind) {
      _JobsReportKind.jobs => ReportLabels.jobsReportTitle,
      _JobsReportKind.technicianStatement =>
        ReportLabels.technicianStatementTitle,
      _JobsReportKind.companyStatement => ReportLabels.companyStatementTitle,
    };

    return PdfReportKit.render(
      fontBytes: fontBytes,
      language: language,
      title: title,
      periodLabel: periodLabel,
      branding: branding,
      landscape: true,
      body: (context) => [
        if (kind == _JobsReportKind.technicianStatement)
          pw.Row(
            children: [
              PdfReportKit.label(
                ReportLabels.technician,
                language,
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                ),
              ),
              pw.SizedBox(width: 8),
              PdfReportKit.infoLine(
                [
                  technicianName,
                  technicianPhone,
                ].where((p) => p.trim().isNotEmpty).join('   '),
              ),
            ],
          ),
        PdfReportKit.sectionTitle(ReportLabels.summary, language),
        PdfReportKit.statsBox(PdfReportContent.jobStats(totals), language),
        pw.SizedBox(height: 6),
        PdfReportKit.statsBox(PdfReportContent.paymentStats(totals), language),
        pw.SizedBox(height: 10),
        PdfReportKit.table(table, language, fontSize: 7),
      ],
    );
  }
}

class _InOutRequest implements _ReportRequest {
  const _InOutRequest({
    required this.earnings,
    required this.expenses,
    required this.installs,
    required this.date,
    required this.monthly,
    required this.language,
    required this.fontBytes,
    required this.branding,
  });

  final List<EarningModel> earnings;
  final List<ExpenseModel> expenses;
  final List<AcInstallModel> installs;
  final DateTime date;
  final bool monthly;
  final ReportLanguage? language;
  final Uint8List? fontBytes;
  final ReportBrandingContext? branding;

  @override
  Future<Uint8List> run() {
    final totalIn = earnings.fold<double>(0, (s, e) => s + e.amount);
    final work = expenses
        .where((e) => !e.isHome)
        .fold<double>(0, (s, e) => s + e.amount);
    final home = expenses
        .where((e) => e.isHome)
        .fold<double>(0, (s, e) => s + e.amount);
    final net = totalIn - work - home;
    final stats = [
      ReportStat(
        ReportLabels.moneyIn,
        AppFormatters.currency(totalIn),
        color: kReportGreen,
      ),
      ReportStat(
        ReportLabels.workOut,
        AppFormatters.currency(work),
        color: kReportRed,
      ),
      ReportStat(
        ReportLabels.homeOut,
        AppFormatters.currency(home),
        color: kReportRed,
      ),
      ReportStat(
        ReportLabels.net,
        '${net < 0 ? '-' : ''}${AppFormatters.currency(net.abs())}',
        color: net >= 0 ? kReportGreen : kReportRed,
      ),
    ];

    return PdfReportKit.render(
      fontBytes: fontBytes,
      language: language,
      title: monthly
          ? ReportLabels.inOutMonthlyTitle
          : ReportLabels.inOutDailyTitle,
      periodLabel: monthly
          ? AppFormatters.monthLabelForLocale('en', date)
          : AppFormatters.date(date),
      branding: branding,
      body: (context) => [
        PdfReportKit.statsBox(stats, language),
        if (monthly) ...[
          PdfReportKit.sectionTitle(ReportLabels.summary, language),
          PdfReportKit.table(
            PdfReportContent.inOutMonthTable(earnings, expenses, language),
            language,
            fontSize: 8,
          ),
        ],
        PdfReportKit.sectionTitle(ReportLabels.moneyIn, language),
        PdfReportKit.table(
          PdfReportContent.earningsTable(earnings, language),
          language,
          fontSize: 8,
        ),
        PdfReportKit.sectionTitle(ReportLabels.moneyOut, language),
        PdfReportKit.table(
          PdfReportContent.expensesTable(expenses, language),
          language,
          fontSize: 8,
        ),
        PdfReportKit.sectionTitle(ReportLabels.installs, language),
        PdfReportKit.table(
          PdfReportContent.installsTable(installs, language),
          language,
          fontSize: 8,
        ),
      ],
    );
  }
}

/// PDF report generators. Every report prints English plus, when a
/// [ReportLanguage] is given, a second Urdu or Arabic line per label. All
/// numbers and dates are Western digits.
class PdfGenerator {
  PdfGenerator._();

  static Future<Uint8List> _execute(_ReportRequest request, int rowCount) {
    if (rowCount > kPdfIsolateRowThreshold) {
      return compute(_runRequest, request);
    }
    return request.run();
  }

  static Iterable<String> _jobText(List<JobModel> jobs) => jobs.expand(
    (j) => [j.companyName, j.clientName, j.technicianName, j.invoiceNumber],
  );

  static String _rangeLabel(DateTime? from, DateTime? to) =>
      (from != null && to != null)
      ? '${AppFormatters.date(from)} - ${AppFormatters.date(to)}'
      : '';

  /// Landscape jobs report: date, invoice, company, client, units by type,
  /// charges, technician (name + phone), lifecycle status, and payment status
  /// with paid date.
  static Future<Uint8List> generateJobsReport({
    required List<JobModel> jobs,
    ReportLanguage? language,
    DateTime? fromDate,
    DateTime? toDate,
    ReportBrandingContext? reportBranding,
    Uint8List? rtlFontBytes,
  }) async {
    final rows = PdfReportContent.activeJobs(jobs);
    final fontBytes = await PdfReportKit.fontBytesFor(
      language: language,
      dataText: _jobText(rows),
      override: rtlFontBytes,
    );
    return _execute(
      _JobsRequest(
        kind: _JobsReportKind.jobs,
        jobs: rows,
        language: language,
        fontBytes: fontBytes,
        branding: reportBranding,
        periodLabel: _rangeLabel(fromDate, toDate),
      ),
      rows.length,
    );
  }

  /// Monthly statement for one technician: their jobs, units, and paid versus
  /// unpaid totals. [jobs] should already be the technician's jobs.
  static Future<Uint8List> generateTechnicianStatement({
    required TechnicianProfile technician,
    required DateTime month,
    required List<JobModel> jobs,
    ReportLanguage? language,
    ReportBrandingContext? reportBranding,
    Uint8List? rtlFontBytes,
  }) async {
    final rows = PdfReportContent.activeJobs(jobs);
    final fontBytes = await PdfReportKit.fontBytesFor(
      language: language,
      dataText: [..._jobText(rows), technician.name],
      override: rtlFontBytes,
    );
    return _execute(
      _JobsRequest(
        kind: _JobsReportKind.technicianStatement,
        jobs: rows,
        language: language,
        fontBytes: fontBytes,
        branding: reportBranding,
        periodLabel: AppFormatters.monthLabelForLocale('en', month),
        technicianId: technician.id,
        technicianName: PdfReportKit.clean(technician.name, maxLength: 60),
        technicianPhone: PdfReportKit.clean(
          technician.primaryPhone,
          maxLength: 20,
        ),
      ),
      rows.length,
    );
  }

  /// Statement for one company over [month] (or the company's own invoice
  /// period when [periodLabel] is given). The company appears as the client
  /// brand in the page header.
  static Future<Uint8List> generateCompanyStatement({
    required CompanyModel company,
    required DateTime month,
    required List<JobModel> jobs,
    ReportLanguage? language,
    ReportBrandingContext? reportBranding,
    String? periodLabel,
    Uint8List? rtlFontBytes,
  }) async {
    final rows = PdfReportContent.activeJobs(jobs);
    final fontBytes = await PdfReportKit.fontBytesFor(
      language: language,
      dataText: [..._jobText(rows), company.name],
      override: rtlFontBytes,
    );
    final base = reportBranding;
    final branding = ReportBrandingContext(
      serviceCompany:
          base?.serviceCompany ?? const ReportBrandIdentity(name: ''),
      clientCompany:
          base?.clientCompany ??
          ReportBrandIdentity(
            name: company.name,
            logoBase64: company.logoBase64,
          ),
    );
    return _execute(
      _JobsRequest(
        kind: _JobsReportKind.companyStatement,
        jobs: rows,
        language: language,
        fontBytes: fontBytes,
        branding: branding,
        periodLabel:
            periodLabel ?? AppFormatters.monthLabelForLocale('en', month),
      ),
      rows.length,
    );
  }

  /// Owner In/Out report for one day ([monthly] false) or a whole month
  /// ([monthly] true): earnings, work/home expenses, net, and AC installs.
  static Future<Uint8List> generateInOutReport({
    required List<EarningModel> earnings,
    required List<ExpenseModel> expenses,
    required DateTime date,
    List<AcInstallModel> installs = const [],
    bool monthly = false,
    ReportLanguage? language,
    ReportBrandingContext? reportBranding,
    Uint8List? rtlFontBytes,
  }) async {
    int byDate(DateTime? a, DateTime? b) =>
        (a ?? DateTime(0)).compareTo(b ?? DateTime(0));
    final inEntries = earnings.where((e) => !e.isDeleted).toList()
      ..sort((a, b) => byDate(a.date, b.date));
    final outEntries = expenses.where((e) => !e.isDeleted).toList()
      ..sort((a, b) => byDate(a.date, b.date));
    final installRows = installs.where((e) => !e.isDeleted).toList()
      ..sort((a, b) => byDate(a.date, b.date));
    final fontBytes = await PdfReportKit.fontBytesFor(
      language: language,
      dataText: [
        ...inEntries.expand((e) => [e.category, e.note, e.technicianName]),
        ...outEntries.expand((e) => [e.category, e.note, e.technicianName]),
        ...installRows.map((e) => e.note),
      ],
      override: rtlFontBytes,
    );
    return _execute(
      _InOutRequest(
        earnings: inEntries,
        expenses: outEntries,
        installs: installRows,
        date: date,
        monthly: monthly,
        language: language,
        fontBytes: fontBytes,
        branding: reportBranding,
      ),
      inEntries.length + outEntries.length + installRows.length,
    );
  }

  static Future<void> sharePdfBytes(Uint8List bytes, String fileName) async {
    await Printing.sharePdf(bytes: bytes, filename: fileName);
  }

  static Future<void> previewPdfBytes(Uint8List bytes) async {
    await Printing.layoutPdf(onLayout: (_) => bytes);
  }
}
