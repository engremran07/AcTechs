import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/pdf_report_kit.dart';
import 'package:ac_techs/core/services/pdf_report_labels.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';

/// Aggregates for a list of jobs. Paid/unpaid exclude cancelled jobs.
class JobTotals {
  JobTotals._({
    required this.jobCount,
    required this.units,
    required this.split,
    required this.window,
    required this.freestanding,
    required this.cassette,
    required this.uninstall,
    required this.charges,
    required this.paidCount,
    required this.unpaidCount,
    required this.paidUnits,
    required this.unpaidUnits,
    required this.paidCharges,
    required this.unpaidCharges,
  });

  final int jobCount;
  final int units;
  final int split;
  final int window;
  final int freestanding;
  final int cassette;
  final int uninstall;
  final double charges;
  final int paidCount;
  final int unpaidCount;
  final int paidUnits;
  final int unpaidUnits;
  final double paidCharges;
  final double unpaidCharges;

  factory JobTotals.from(Iterable<JobModel> jobs, {String technicianId = ''}) {
    var jobCount = 0;
    var units = 0;
    var split = 0;
    var window = 0;
    var freestanding = 0;
    var cassette = 0;
    var uninstall = 0;
    var charges = 0.0;
    var paidCount = 0;
    var unpaidCount = 0;
    var paidUnits = 0;
    var unpaidUnits = 0;
    var paidCharges = 0.0;
    var unpaidCharges = 0.0;
    for (final job in jobs) {
      final byType = PdfReportContent.unitsFor(job, technicianId);
      final jobUnits = byType.values.fold(0, (a, b) => a + b);
      final jobCharges = PdfReportContent.reportCharges(job);
      jobCount++;
      units += jobUnits;
      split += PdfReportContent.bucket(byType, PdfReportContent._splitTypes);
      window += PdfReportContent.bucket(byType, PdfReportContent._windowTypes);
      freestanding += PdfReportContent.bucket(
        byType,
        PdfReportContent._freestandingTypes,
      );
      cassette += PdfReportContent.bucket(
        byType,
        PdfReportContent._cassetteTypes,
      );
      uninstall += PdfReportContent.bucket(
        byType,
        PdfReportContent._uninstallTypes,
      );
      charges += jobCharges;
      if (job.isCancelled) continue;
      if (job.isPaid) {
        paidCount++;
        paidUnits += jobUnits;
        paidCharges += jobCharges;
      } else {
        unpaidCount++;
        unpaidUnits += jobUnits;
        unpaidCharges += jobCharges;
      }
    }
    return JobTotals._(
      jobCount: jobCount,
      units: units,
      split: split,
      window: window,
      freestanding: freestanding,
      cassette: cassette,
      uninstall: uninstall,
      charges: charges,
      paidCount: paidCount,
      unpaidCount: unpaidCount,
      paidUnits: paidUnits,
      unpaidUnits: unpaidUnits,
      paidCharges: paidCharges,
      unpaidCharges: unpaidCharges,
    );
  }
}

class _JobColumn {
  const _JobColumn(this.column, this.value, this.total);

  final ReportColumn column;
  final ReportCell Function(JobModel job, String technicianId) value;
  final ReportCell Function(JobTotals totals) total;
}

/// Pure, string-level report content shared by the PDF generators. Kept free
/// of widgets so it can be tested and sent to an isolate cheaply.
class PdfReportContent {
  PdfReportContent._();

  static const _splitTypes = [AppConstants.unitTypeSplitAc];
  static const _windowTypes = [AppConstants.unitTypeWindowAc];
  static const _freestandingTypes = [AppConstants.unitTypeFreestandingAc];
  static const _cassetteTypes = [AppConstants.unitTypeCassetteAc];
  static const _uninstallTypes = [
    AppConstants.unitTypeUninstallOld,
    AppConstants.unitTypeUninstallSplit,
    AppConstants.unitTypeUninstallWindow,
    AppConstants.unitTypeUninstallFreestanding,
  ];

  static int bucket(Map<String, int> byType, List<String> types) =>
      types.fold(0, (sum, type) => sum + (byType[type] ?? 0));

  /// Jobs that belong in a report: not archived, oldest first.
  static List<JobModel> activeJobs(Iterable<JobModel> jobs) {
    final list = jobs.where((job) => !job.isDeleted).toList();
    list.sort((a, b) {
      final byDate = (a.date ?? DateTime.fromMillisecondsSinceEpoch(0))
          .compareTo(b.date ?? DateTime.fromMillisecondsSinceEpoch(0));
      return byDate != 0 ? byDate : a.invoiceNumber.compareTo(b.invoiceNumber);
    });
    return list;
  }

  /// Units on [job] attributed to [technicianId] (their share when the job is
  /// split between technicians, otherwise all units).
  static Map<String, int> unitsFor(JobModel job, String technicianId) {
    if (technicianId.isNotEmpty) {
      final shares = job.technicianShares.where(
        (share) => share.technicianId == technicianId,
      );
      if (shares.isNotEmpty) {
        final totals = <String, int>{};
        for (final unit in shares.expand((share) => share.units)) {
          totals[unit.type] = (totals[unit.type] ?? 0) + unit.quantity;
        }
        return totals;
      }
    }
    return job.unitsByType;
  }

  /// Charges shown on reports. A delivery fee the customer paid in cash is not
  /// owed to the owner and is left out.
  static double reportCharges(JobModel job) {
    final c = job.charges;
    if (c == null) return 0;
    final bracket = c.acBracket ? c.bracketAmount : 0.0;
    final delivery =
        c.deliveryCharge && !AppFormatters.isCustomerCashPaid(c.deliveryNote)
        ? c.deliveryAmount
        : 0.0;
    return bracket + delivery;
  }

  static ReportLabel statusLabel(JobStatus status) => switch (status) {
    JobStatus.open => ReportLabels.statusOpen,
    JobStatus.completed => ReportLabels.statusCompleted,
    JobStatus.partial => ReportLabels.statusPartial,
    JobStatus.postponed => ReportLabels.statusPostponed,
    JobStatus.cancelled => ReportLabels.statusCancelled,
  };

  static ReportCell _count(int value) => ReportCell(value > 0 ? '$value' : '');

  static ReportCell _money(double value) =>
      ReportCell(value > 0 ? AppFormatters.amount(value) : '');

  static ReportCell _blank() => const ReportCell('');

  static ReportCell _label(ReportLabel label, ReportLanguage? language) =>
      ReportCell(label.en, local: label.local(language));

  static ReportCell _text(String? value, int maxLength) =>
      ReportCell(PdfReportKit.clean(value, maxLength: maxLength));

  static ReportCell statusCell(JobModel job, ReportLanguage? language) =>
      _label(statusLabel(job.status), language);

  static ReportCell paymentCell(JobModel job, ReportLanguage? language) {
    if (!job.isPaid) return _label(ReportLabels.unpaid, language);
    final paidAt = job.paidAt;
    return ReportCell(
      paidAt == null
          ? ReportLabels.paid.en
          : '${ReportLabels.paid.en} ${AppFormatters.date(paidAt)}',
      local: ReportLabels.paid.local(language),
    );
  }

  static ReportCell technicianCell(JobModel job) {
    final name = PdfReportKit.clean(job.technicianName, maxLength: 35);
    final phone = PdfReportKit.clean(job.technicianPhone, maxLength: 20);
    if (name.isEmpty && phone.isEmpty) return _blank();
    return ReportCell(name, local: phone.isEmpty ? null : phone);
  }

  static _JobColumn _unitColumn(
    ReportLabel label,
    List<String> types,
    int Function(JobTotals) total, {
    double flex = 0.7,
  }) => _JobColumn(
    ReportColumn(label, flex: flex),
    (job, techId) => _count(bucket(unitsFor(job, techId), types)),
    (t) => _count(total(t)),
  );

  static ReportTable _jobsTable(
    List<JobModel> jobs,
    ReportLanguage? language, {
    required bool showCompany,
    required bool showTechnician,
    String technicianId = '',
  }) {
    final columns = <_JobColumn>[
      _JobColumn(
        const ReportColumn(ReportLabels.date, flex: 0.95),
        (job, _) => ReportCell(AppFormatters.date(job.date)),
        (_) => _label(ReportLabels.total, language),
      ),
      _JobColumn(
        const ReportColumn(ReportLabels.invoice, flex: 1.1),
        (job, _) => _text(job.invoiceNumber, 40),
        (t) => ReportCell('${t.jobCount}'),
      ),
      if (showCompany)
        _JobColumn(
          const ReportColumn(ReportLabels.company, flex: 1.3, center: false),
          (job, _) => _text(job.companyName, 40),
          (_) => _blank(),
        ),
      _JobColumn(
        const ReportColumn(ReportLabels.client, flex: 1.5, center: false),
        (job, _) => _text(job.clientName, 40),
        (_) => _blank(),
      ),
      _unitColumn(ReportLabels.split, _splitTypes, (t) => t.split),
      _unitColumn(ReportLabels.window, _windowTypes, (t) => t.window),
      _unitColumn(
        ReportLabels.freestanding,
        _freestandingTypes,
        (t) => t.freestanding,
        flex: 0.85,
      ),
      _unitColumn(ReportLabels.cassette, _cassetteTypes, (t) => t.cassette),
      _unitColumn(ReportLabels.uninstall, _uninstallTypes, (t) => t.uninstall),
      _JobColumn(
        const ReportColumn(ReportLabels.units, flex: 0.6),
        (job, techId) =>
            _count(unitsFor(job, techId).values.fold(0, (a, b) => a + b)),
        (t) => _count(t.units),
      ),
      _JobColumn(
        const ReportColumn(ReportLabels.charges, flex: 0.8),
        (job, _) => _money(reportCharges(job)),
        (t) => _money(t.charges),
      ),
      if (showTechnician)
        _JobColumn(
          const ReportColumn(ReportLabels.technician, flex: 1.5, center: false),
          (job, _) => technicianCell(job),
          (_) => _blank(),
        ),
      _JobColumn(
        const ReportColumn(ReportLabels.status, flex: 1),
        (job, _) => statusCell(job, language),
        (_) => _blank(),
      ),
      _JobColumn(
        const ReportColumn(ReportLabels.payment, flex: 1.25),
        (job, _) => paymentCell(job, language),
        (_) => _blank(),
      ),
    ];
    final totals = JobTotals.from(jobs, technicianId: technicianId);
    return ReportTable(
      columns: [for (final c in columns) c.column],
      rows: jobs.isEmpty
          ? [_emptyRow(columns.length, language)]
          : [
              for (final job in jobs)
                [for (final c in columns) c.value(job, technicianId)],
            ],
      totals: jobs.isEmpty ? null : [for (final c in columns) c.total(totals)],
    );
  }

  static List<ReportCell> _emptyRow(int length, ReportLanguage? language) => [
    _label(ReportLabels.noRows, language),
    for (var i = 1; i < length; i++) _blank(),
  ];

  static ReportTable jobsReportTable(
    List<JobModel> jobs,
    ReportLanguage? language,
  ) => _jobsTable(jobs, language, showCompany: true, showTechnician: true);

  static ReportTable technicianStatementTable(
    List<JobModel> jobs,
    String technicianId,
    ReportLanguage? language,
  ) => _jobsTable(
    jobs,
    language,
    showCompany: true,
    showTechnician: false,
    technicianId: technicianId,
  );

  static ReportTable companyStatementTable(
    List<JobModel> jobs,
    ReportLanguage? language,
  ) => _jobsTable(jobs, language, showCompany: false, showTechnician: true);

  /// Summary stats for a job list: jobs, units, charges, paid vs unpaid.
  static List<ReportStat> jobStats(JobTotals t) => [
    ReportStat(ReportLabels.totalJobs, '${t.jobCount}'),
    ReportStat(ReportLabels.totalUnits, '${t.units}'),
    ReportStat(ReportLabels.totalCharges, AppFormatters.currency(t.charges)),
  ];

  static List<ReportStat> paymentStats(JobTotals t) => [
    ReportStat(
      ReportLabels.paidTotal,
      '${t.paidCount} / ${t.paidUnits} / ${AppFormatters.currency(t.paidCharges)}',
      color: kReportGreen,
    ),
    ReportStat(
      ReportLabels.unpaidTotal,
      '${t.unpaidCount} / ${t.unpaidUnits} / ${AppFormatters.currency(t.unpaidCharges)}',
      color: kReportAmber,
    ),
  ];

  // In / Out

  static ReportCell _category(String category, ReportLanguage? language) {
    final key = PdfReportKit.clean(category, maxLength: 60);
    return ReportCell(key, local: ReportLabels.categoryLocal(key, language));
  }

  static String _noteWithTechnician(String note, String technicianName) {
    final parts = [
      PdfReportKit.clean(note, maxLength: 80),
      PdfReportKit.clean(technicianName, maxLength: 35),
    ].where((p) => p.isNotEmpty);
    return parts.join(' - ');
  }

  static ReportTable earningsTable(
    List<EarningModel> earnings,
    ReportLanguage? language,
  ) {
    const columns = [
      ReportColumn(ReportLabels.date, flex: 0.9),
      ReportColumn(ReportLabels.category, flex: 1.6, center: false),
      ReportColumn(ReportLabels.note, flex: 2.4, center: false),
      ReportColumn(ReportLabels.amount, flex: 1),
    ];
    final total = earnings.fold<double>(0, (s, e) => s + e.amount);
    return ReportTable(
      columns: columns,
      rows: earnings.isEmpty
          ? [_emptyRow(columns.length, language)]
          : [
              for (final e in earnings)
                [
                  ReportCell(AppFormatters.date(e.date)),
                  _category(e.category, language),
                  _text(_noteWithTechnician(e.note, e.technicianName), 120),
                  ReportCell(AppFormatters.amount(e.amount)),
                ],
            ],
      totals: earnings.isEmpty
          ? null
          : [
              _label(ReportLabels.total, language),
              _blank(),
              _blank(),
              ReportCell(AppFormatters.amount(total)),
            ],
    );
  }

  static ReportTable expensesTable(
    List<ExpenseModel> expenses,
    ReportLanguage? language,
  ) {
    const columns = [
      ReportColumn(ReportLabels.date, flex: 0.9),
      ReportColumn(ReportLabels.category, flex: 1.6, center: false),
      ReportColumn(ReportLabels.type, flex: 0.8),
      ReportColumn(ReportLabels.note, flex: 2.4, center: false),
      ReportColumn(ReportLabels.amount, flex: 1),
    ];
    final total = expenses.fold<double>(0, (s, e) => s + e.amount);
    return ReportTable(
      columns: columns,
      rows: expenses.isEmpty
          ? [_emptyRow(columns.length, language)]
          : [
              for (final e in expenses)
                [
                  ReportCell(AppFormatters.date(e.date)),
                  _category(e.category, language),
                  _label(
                    e.isHome ? ReportLabels.home : ReportLabels.work,
                    language,
                  ),
                  _text(_noteWithTechnician(e.note, e.technicianName), 120),
                  ReportCell(AppFormatters.amount(e.amount)),
                ],
            ],
      totals: expenses.isEmpty
          ? null
          : [
              _label(ReportLabels.total, language),
              _blank(),
              _blank(),
              _blank(),
              ReportCell(AppFormatters.amount(total)),
            ],
    );
  }

  /// One row per calendar day with In, Out (work/home), and Net.
  static ReportTable inOutMonthTable(
    List<EarningModel> earnings,
    List<ExpenseModel> expenses,
    ReportLanguage? language,
  ) {
    const columns = [
      ReportColumn(ReportLabels.date, flex: 0.9),
      ReportColumn(ReportLabels.moneyIn, flex: 1),
      ReportColumn(ReportLabels.workOut, flex: 1),
      ReportColumn(ReportLabels.homeOut, flex: 1),
      ReportColumn(ReportLabels.totalOut, flex: 1),
      ReportColumn(ReportLabels.net, flex: 1),
    ];
    DateTime dayOf(DateTime? d) =>
        d == null ? DateTime(0) : DateTime(d.year, d.month, d.day);
    final days = <DateTime, List<double>>{};
    List<double> slot(DateTime? d) =>
        days.putIfAbsent(dayOf(d), () => [0.0, 0.0, 0.0]);
    for (final e in earnings) {
      slot(e.date)[0] += e.amount;
    }
    for (final e in expenses) {
      slot(e.date)[e.isHome ? 2 : 1] += e.amount;
    }
    final sorted = days.keys.toList()..sort();
    ReportCell signed(double v) =>
        ReportCell('${v < 0 ? '-' : ''}${AppFormatters.amount(v.abs())}');
    List<ReportCell> rowOf(String first, List<double> v) => [
      ReportCell(first),
      ReportCell(AppFormatters.amount(v[0])),
      ReportCell(AppFormatters.amount(v[1])),
      ReportCell(AppFormatters.amount(v[2])),
      ReportCell(AppFormatters.amount(v[1] + v[2])),
      signed(v[0] - v[1] - v[2]),
    ];
    final sum = [0.0, 0.0, 0.0];
    for (final v in days.values) {
      for (var i = 0; i < 3; i++) {
        sum[i] += v[i];
      }
    }
    return ReportTable(
      columns: columns,
      rows: sorted.isEmpty
          ? [_emptyRow(columns.length, language)]
          : [for (final d in sorted) rowOf(AppFormatters.date(d), days[d]!)],
      totals: sorted.isEmpty
          ? null
          : (rowOf('', sum)..[0] = _label(ReportLabels.total, language)),
    );
  }

  static ReportTable installsTable(
    List<AcInstallModel> installs,
    ReportLanguage? language,
  ) {
    const columns = [
      ReportColumn(ReportLabels.date, flex: 0.9),
      ReportColumn(ReportLabels.split, flex: 1),
      ReportColumn(ReportLabels.window, flex: 1),
      ReportColumn(ReportLabels.freestanding, flex: 1),
      ReportColumn(ReportLabels.myShare, flex: 1),
      ReportColumn(ReportLabels.invoiceTotal, flex: 1),
    ];
    String pair(int share, int total) =>
        share == 0 && total == 0 ? '' : '$share / $total';
    final myShare = installs.fold(0, (s, i) => s + i.totalPersonalUnits);
    final invoiceTotal = installs.fold(0, (s, i) => s + i.totalInvoiceUnits);
    return ReportTable(
      columns: columns,
      rows: installs.isEmpty
          ? [_emptyRow(columns.length, language)]
          : [
              for (final i in installs)
                [
                  ReportCell(AppFormatters.date(i.date)),
                  ReportCell(pair(i.splitShare, i.splitTotal)),
                  ReportCell(pair(i.windowShare, i.windowTotal)),
                  ReportCell(pair(i.freestandingShare, i.freestandingTotal)),
                  _count(i.totalPersonalUnits),
                  _count(i.totalInvoiceUnits),
                ],
            ],
      totals: installs.isEmpty
          ? null
          : [
              _label(ReportLabels.total, language),
              _blank(),
              _blank(),
              _blank(),
              _count(myShare),
              _count(invoiceTotal),
            ],
    );
  }
}
