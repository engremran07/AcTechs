import 'dart:typed_data';

import 'package:excel/excel.dart' as excel_pkg;
import 'package:share_plus/share_plus.dart';
import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/report_branding.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';

/// Helper service for generating Excel exports of jobs, earnings, and expenses.
class ExcelExport {
  ExcelExport._();

  static String _formatDate(DateTime? date) {
    if (date == null) return '';
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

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

  static void _centerRow(excel_pkg.Sheet sheet, int rowIndex) {
    if (rowIndex >= sheet.maxRows) return;
    for (final cell in sheet.rows[rowIndex]) {
      if (cell != null) {
        cell.cellStyle = excel_pkg.CellStyle(
          horizontalAlign: excel_pkg.HorizontalAlign.Center,
        );
      }
    }
  }

  static void _appendReportBrandingHeader({
    required excel_pkg.Sheet sheet,
    required String reportTitle,
    required DateTime generatedAt,
    ReportBrandingContext? reportBranding,
  }) {
    final serviceCompany = reportBranding?.serviceCompany;
    final clientCompany = reportBranding?.clientCompany;
    final serviceName = serviceCompany?.name.trim().isNotEmpty ?? false
        ? serviceCompany!.name.trim()
        : AppConstants.appName;

    sheet.appendRow([excel_pkg.TextCellValue(reportTitle)]);
    sheet.appendRow([
      excel_pkg.TextCellValue('Service Company'),
      excel_pkg.TextCellValue(serviceName),
    ]);
    if (serviceCompany?.phoneNumber.trim().isNotEmpty ?? false) {
      sheet.appendRow([
        excel_pkg.TextCellValue('Service Phone'),
        excel_pkg.TextCellValue(serviceCompany!.phoneNumber.trim()),
      ]);
    }
    if (clientCompany?.name.trim().isNotEmpty ?? false) {
      sheet.appendRow([
        excel_pkg.TextCellValue('Client Company'),
        excel_pkg.TextCellValue(clientCompany!.name.trim()),
      ]);
    }
    sheet.appendRow([
      excel_pkg.TextCellValue('Generated At'),
      excel_pkg.TextCellValue(AppFormatters.dateTime(generatedAt)),
    ]);
    sheet.appendRow([excel_pkg.TextCellValue('')]);
  }

  static excel_pkg.Excel buildJobsWorkbook({
    required List<JobModel> jobs,
    Map<String, List<String>> sharedInstallerNamesByGroup =
        const <String, List<String>>{},
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final excelFile = excel_pkg.Excel.createExcel();
    final sheet = excelFile['Jobs'];
    excelFile.delete('Sheet1');
    final reportTime = generatedAt ?? DateTime.now();

    _appendReportBrandingHeader(
      sheet: sheet,
      reportTitle: 'Jobs Report',
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );

    // 28 columns: A=Date B=Company C=Invoice D=Status E=Shared F=Team
    // G=Inv.Split H=Tech.Split I=Inv.Window J=Tech.Window K=Inv.Stand L=Tech.Stand
    // M=Inv.Bracket N=Tech.Bracket O=Inv.U.Split P=Tech.U.Split Q=Inv.U.Window R=Tech.U.Window
    // S=Inv.U.Stand T=Tech.U.Stand U=U.Old V=Delivery W=ClientName X=ClientPhone
    // Y=Location Z=Description AA=Tech AB=Note
    sheet.appendRow([
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Company'),
      excel_pkg.TextCellValue('Invoice'),
      excel_pkg.TextCellValue('Status'),
      excel_pkg.TextCellValue('Shared'),
      excel_pkg.TextCellValue('Team'),
      excel_pkg.TextCellValue('Inv.Split'),
      excel_pkg.TextCellValue('Tech.Split'),
      excel_pkg.TextCellValue('Inv.Window'),
      excel_pkg.TextCellValue('Tech.Window'),
      excel_pkg.TextCellValue('Inv.Stand'),
      excel_pkg.TextCellValue('Tech.Stand'),
      excel_pkg.TextCellValue('Inv.Bracket'),
      excel_pkg.TextCellValue('Tech.Bracket'),
      excel_pkg.TextCellValue('Inv.U.Split'),
      excel_pkg.TextCellValue('Tech.U.Split'),
      excel_pkg.TextCellValue('Inv.U.Window'),
      excel_pkg.TextCellValue('Tech.U.Window'),
      excel_pkg.TextCellValue('Inv.U.Stand'),
      excel_pkg.TextCellValue('Tech.U.Stand'),
      excel_pkg.TextCellValue('U.Old'),
      excel_pkg.TextCellValue('Delivery'),
      excel_pkg.TextCellValue('Client Name'),
      excel_pkg.TextCellValue('Client Phone'),
      excel_pkg.TextCellValue('Location'),
      excel_pkg.TextCellValue('Description'),
      excel_pkg.TextCellValue('Tech'),
      excel_pkg.TextCellValue('Note'),
    ]);
    _centerRow(sheet, sheet.maxRows - 1);

    var totalTechSplit = 0;
    var totalTechWindow = 0;
    var totalTechStand = 0;
    var totalTechBracket = 0;
    var totalTechUninstallSplit = 0;
    var totalTechUninstallWindow = 0;
    var totalTechUninstallStand = 0;
    var totalUninstallOld = 0;

    for (final job in jobs) {
      final isShared = job.isSharedInstall;
      final teamNames = AppFormatters.safeText(
        (sharedInstallerNamesByGroup[job.sharedInstallGroupKey] ??
                const <String>[])
            .join(', '),
      );
      final statusLabel = switch (job.status) {
        JobStatus.approved => 'Approved',
        JobStatus.rejected => 'Rejected',
        JobStatus.pending => 'Pending',
      };

      // Solo AC counts derived from acUnits (used only when isShared == false)
      final soloSplitQty = job.acUnits
          .where((u) => u.type == 'Split AC')
          .fold<int>(0, (s, u) => s + u.quantity);
      final soloWindowQty = job.acUnits
          .where((u) => u.type == 'Window AC')
          .fold<int>(0, (s, u) => s + u.quantity);
      final soloStandQty = job.acUnits
          .where((u) => u.type == 'Freestanding AC')
          .fold<int>(0, (s, u) => s + u.quantity);
      final soloUninstallSplitQty = job.acUnits
          .where((u) => u.type == AppConstants.unitTypeUninstallSplit)
          .fold<int>(0, (s, u) => s + u.quantity);
      final soloUninstallWindowQty = job.acUnits
          .where((u) => u.type == AppConstants.unitTypeUninstallWindow)
          .fold<int>(0, (s, u) => s + u.quantity);
      final soloUninstallStandQty = job.acUnits
          .where((u) => u.type == AppConstants.unitTypeUninstallFreestanding)
          .fold<int>(0, (s, u) => s + u.quantity);
      final uninstallOldQty = job.acUnits
          .where((u) => u.type == AppConstants.unitTypeUninstallOld)
          .fold<int>(0, (s, u) => s + u.quantity);

      // Tech quantities — shared jobs use tech*Share fields; solo jobs use acUnits counts
      final techSplit = isShared ? job.techSplitShare : soloSplitQty;
      final techWindow = isShared ? job.techWindowShare : soloWindowQty;
      final techStand = isShared ? job.techFreestandingShare : soloStandQty;
      final techBracket = isShared
          ? job.techBracketShare
          : (job.charges?.bracketCount ?? 0);
      final techUninstallSplit = isShared
          ? job.techUninstallSplitShare
          : soloUninstallSplitQty;
      final techUninstallWindow = isShared
          ? job.techUninstallWindowShare
          : soloUninstallWindowQty;
      final techUninstallStand = isShared
          ? job.techUninstallFreestandingShare
          : soloUninstallStandQty;

      totalTechSplit += techSplit;
      totalTechWindow += techWindow;
      totalTechStand += techStand;
      totalTechBracket += techBracket;
      totalTechUninstallSplit += techUninstallSplit;
      totalTechUninstallWindow += techUninstallWindow;
      totalTechUninstallStand += techUninstallStand;
      totalUninstallOld += uninstallOldQty;

      final deliveryAmount =
          job.charges != null &&
              job.charges!.deliveryCharge &&
              !AppFormatters.isCustomerCashPaid(job.charges!.deliveryNote)
          ? job.charges!.deliveryAmount
          : 0.0;

      sheet.appendRow([
        excel_pkg.TextCellValue(_formatDate(job.date)),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.companyName)),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.invoiceNumber)),
        excel_pkg.TextCellValue(statusLabel),
        excel_pkg.TextCellValue(isShared ? 'Yes' : 'No'),
        excel_pkg.TextCellValue(teamNames),
        // Inv.* columns — blank for solo jobs, and blank when the value is zero
        _intCell(isShared ? job.sharedInvoiceSplitUnits : null),
        _intCell(techSplit),
        _intCell(isShared ? job.sharedInvoiceWindowUnits : null),
        _intCell(techWindow),
        _intCell(isShared ? job.sharedInvoiceFreestandingUnits : null),
        _intCell(techStand),
        _intCell(isShared ? job.sharedInvoiceBracketCount : null),
        _intCell(techBracket),
        _intCell(isShared ? job.sharedInvoiceUninstallSplitUnits : null),
        _intCell(techUninstallSplit),
        _intCell(isShared ? job.sharedInvoiceUninstallWindowUnits : null),
        _intCell(techUninstallWindow),
        _intCell(isShared ? job.sharedInvoiceUninstallFreestandingUnits : null),
        _intCell(techUninstallStand),
        _intCell(uninstallOldQty),
        _doubleCell(deliveryAmount > 0 ? deliveryAmount : null),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.clientName)),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.clientContact)),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(job.charges?.deliveryNote ?? ''),
        ),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.expenseNote)),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.techName)),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.adminNote)),
      ]);
      _centerRow(sheet, sheet.maxRows - 1);
    }

    // Summary row — totals aligned to Tech columns (H J L N P R T) and U.Old (U)
    sheet.appendRow([excel_pkg.TextCellValue('')]);
    sheet.appendRow([
      excel_pkg.TextCellValue('SUMMARY'), // A
      excel_pkg.TextCellValue(''), // B Company
      excel_pkg.TextCellValue(''), // C Invoice
      excel_pkg.TextCellValue(''), // D Status
      excel_pkg.TextCellValue(''), // E Shared
      excel_pkg.TextCellValue(''), // F Team
      excel_pkg.TextCellValue(''), // G Inv.Split
      _intCell(totalTechSplit), // H Tech.Split
      excel_pkg.TextCellValue(''), // I Inv.Window
      _intCell(totalTechWindow), // J Tech.Window
      excel_pkg.TextCellValue(''), // K Inv.Stand
      _intCell(totalTechStand), // L Tech.Stand
      excel_pkg.TextCellValue(''), // M Inv.Bracket
      _intCell(totalTechBracket), // N Tech.Bracket
      excel_pkg.TextCellValue(''), // O Inv.U.Split
      _intCell(totalTechUninstallSplit), // P Tech.U.Split
      excel_pkg.TextCellValue(''), // Q Inv.U.Window
      _intCell(totalTechUninstallWindow), // R Tech.U.Window
      excel_pkg.TextCellValue(''), // S Inv.U.Stand
      _intCell(totalTechUninstallStand), // T Tech.U.Stand
      _intCell(totalUninstallOld), // U U.Old
      excel_pkg.TextCellValue(''), // V Delivery
      excel_pkg.TextCellValue(''), // W Client Name
      excel_pkg.TextCellValue(''), // X Client Phone
      excel_pkg.TextCellValue(''), // Y Location
      excel_pkg.TextCellValue(''), // Z Description
      excel_pkg.TextCellValue(''), // AA Tech
      excel_pkg.TextCellValue(''), // AB Note
    ]);
    _centerRow(sheet, sheet.maxRows - 1);

    return excelFile;
  }

  static excel_pkg.Excel buildDailyAssignmentsWorkbook({
    required List<DailyInvoiceAssignmentModel> assignments,
    DateTime? generatedAt,
  }) {
    final excelFile = excel_pkg.Excel.createExcel();
    final sheet = excelFile['Daily Dispatch'];
    excelFile.delete('Sheet1');
    _appendReportBrandingHeader(
      sheet: sheet,
      reportTitle: 'Daily Invoice Dispatch',
      generatedAt: generatedAt ?? DateTime.now(),
    );
    sheet.appendRow([
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Company'),
      excel_pkg.TextCellValue('Invoice'),
      excel_pkg.TextCellValue('Request Type'),
      excel_pkg.TextCellValue('Client'),
      excel_pkg.TextCellValue('Client Phone'),
      excel_pkg.TextCellValue('Location'),
      excel_pkg.TextCellValue('Description'),
      excel_pkg.TextCellValue('Technician'),
      excel_pkg.TextCellValue('Technician Phone'),
      excel_pkg.TextCellValue('Assignment'),
      excel_pkg.TextCellValue('Status'),
      excel_pkg.TextCellValue('Failure Reason'),
      excel_pkg.TextCellValue('Status Note'),
      excel_pkg.TextCellValue('Outcome'),
      excel_pkg.TextCellValue('Approval'),
      excel_pkg.TextCellValue('Rescheduled Date'),
      excel_pkg.TextCellValue('Approved By'),
      excel_pkg.TextCellValue('Closed By'),
      excel_pkg.TextCellValue('Split Install'),
      excel_pkg.TextCellValue('Split Uninstall'),
      excel_pkg.TextCellValue('Window Install'),
      excel_pkg.TextCellValue('Window Uninstall'),
      excel_pkg.TextCellValue('Freestanding Install'),
      excel_pkg.TextCellValue('Freestanding Uninstall'),
      excel_pkg.TextCellValue('Linked Jobs'),
    ]);
    _centerRow(sheet, sheet.maxRows - 1);
    for (final assignment in assignments) {
      sheet.appendRow([
        excel_pkg.TextCellValue(_formatDate(assignment.scheduledDate)),
        excel_pkg.TextCellValue(AppFormatters.safeText(assignment.companyName)),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(assignment.invoiceNumber),
        ),
        excel_pkg.TextCellValue(assignment.requestType.firestoreValue),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(assignment.customerName),
        ),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(assignment.customerPhone),
        ),
        excel_pkg.TextCellValue(AppFormatters.safeText(assignment.location)),
        excel_pkg.TextCellValue(AppFormatters.safeText(assignment.description)),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(assignment.assignedTechName),
        ),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(assignment.assignedTechPhone),
        ),
        excel_pkg.TextCellValue(assignment.assignmentMode.firestoreValue),
        excel_pkg.TextCellValue(assignment.status.firestoreValue),
        excel_pkg.TextCellValue(assignment.failureReason?.firestoreValue ?? ''),
        excel_pkg.TextCellValue(AppFormatters.safeText(assignment.statusNote)),
        excel_pkg.TextCellValue(assignment.outcome?.firestoreValue ?? ''),
        excel_pkg.TextCellValue(assignment.approvalStatus.firestoreValue),
        excel_pkg.TextCellValue(_formatDate(assignment.rescheduledDate)),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(assignment.approvedByName),
        ),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(assignment.closedByName),
        ),
        _intCell(assignment.splitInstallUnits),
        _intCell(assignment.splitUninstallUnits),
        _intCell(assignment.windowInstallUnits),
        _intCell(assignment.windowUninstallUnits),
        _intCell(assignment.freestandingInstallUnits),
        _intCell(assignment.freestandingUninstallUnits),
        excel_pkg.TextCellValue(assignment.linkedJobIds.join(', ')),
      ]);
      _centerRow(sheet, sheet.maxRows - 1);
    }
    return excelFile;
  }

  static Future<void> exportDailyAssignmentsToExcel({
    required List<DailyInvoiceAssignmentModel> assignments,
  }) async {
    await _shareExcelFile(
      buildDailyAssignmentsWorkbook(assignments: assignments),
      'daily_dispatch',
    );
  }

  static excel_pkg.Excel buildEarningsWorkbook({
    required List<EarningModel> earnings,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final excelFile = excel_pkg.Excel.createExcel();
    final sheet = excelFile['Earnings'];
    excelFile.delete('Sheet1');
    final reportTime = generatedAt ?? DateTime.now();

    _appendReportBrandingHeader(
      sheet: sheet,
      reportTitle: 'Earnings Report',
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );

    // 5 columns: A=Tech B=Category C=Amount(SAR) D=Date E=Note
    sheet.appendRow([
      excel_pkg.TextCellValue('Tech'),
      excel_pkg.TextCellValue('Category'),
      excel_pkg.TextCellValue('Amount (SAR)'),
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Note'),
    ]);
    _centerRow(sheet, sheet.maxRows - 1);

    for (final earning in earnings) {
      sheet.appendRow([
        excel_pkg.TextCellValue(earning.techName),
        excel_pkg.TextCellValue(earning.category),
        _doubleCell(earning.amount),
        excel_pkg.TextCellValue(_formatDate(earning.date)),
        excel_pkg.TextCellValue(earning.note),
      ]);
      _centerRow(sheet, sheet.maxRows - 1);
    }

    final totalEarnings = earnings.fold<double>(0, (s, e) => s + e.amount);
    sheet.appendRow([
      excel_pkg.TextCellValue('TOTAL'),
      excel_pkg.TextCellValue(''),
      _doubleCell(totalEarnings),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
    ]);
    _centerRow(sheet, sheet.maxRows - 1);

    return excelFile;
  }

  static excel_pkg.Excel buildExpensesWorkbook({
    required List<ExpenseModel> expenses,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final excelFile = excel_pkg.Excel.createExcel();
    final reportTime = generatedAt ?? DateTime.now();

    final workSheet = excelFile['Work Expenses'];
    _appendReportBrandingHeader(
      sheet: workSheet,
      reportTitle: 'Expenses Report',
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    // 5 columns: A=Tech B=Category C=Amount(SAR) D=Date E=Note
    workSheet.appendRow([
      excel_pkg.TextCellValue('Tech'),
      excel_pkg.TextCellValue('Category'),
      excel_pkg.TextCellValue('Amount (SAR)'),
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Note'),
    ]);
    _centerRow(workSheet, workSheet.maxRows - 1);

    final workExpenses = expenses
        .where((e) => e.expenseType == 'work')
        .toList();
    for (final expense in workExpenses) {
      workSheet.appendRow([
        excel_pkg.TextCellValue(expense.techName),
        excel_pkg.TextCellValue(expense.category),
        _doubleCell(expense.amount),
        excel_pkg.TextCellValue(_formatDate(expense.date)),
        excel_pkg.TextCellValue(expense.note),
      ]);
      _centerRow(workSheet, workSheet.maxRows - 1);
    }

    final workTotal = workExpenses.fold<double>(0, (s, e) => s + e.amount);
    workSheet.appendRow([
      excel_pkg.TextCellValue('TOTAL'),
      excel_pkg.TextCellValue(''),
      _doubleCell(workTotal),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
    ]);
    _centerRow(workSheet, workSheet.maxRows - 1);

    final homeSheet = excelFile['Home Expenses'];
    _appendReportBrandingHeader(
      sheet: homeSheet,
      reportTitle: 'Expenses Report',
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    // 5 columns: A=Tech B=Category C=Amount(SAR) D=Date E=Note
    homeSheet.appendRow([
      excel_pkg.TextCellValue('Tech'),
      excel_pkg.TextCellValue('Category'),
      excel_pkg.TextCellValue('Amount (SAR)'),
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Note'),
    ]);
    _centerRow(homeSheet, homeSheet.maxRows - 1);

    final homeExpenses = expenses
        .where((e) => e.expenseType != 'work')
        .toList();
    for (final expense in homeExpenses) {
      homeSheet.appendRow([
        excel_pkg.TextCellValue(expense.techName),
        excel_pkg.TextCellValue(expense.category),
        _doubleCell(expense.amount),
        excel_pkg.TextCellValue(_formatDate(expense.date)),
        excel_pkg.TextCellValue(expense.note),
      ]);
      _centerRow(homeSheet, homeSheet.maxRows - 1);
    }

    final homeTotal = homeExpenses.fold<double>(0, (s, e) => s + e.amount);
    homeSheet.appendRow([
      excel_pkg.TextCellValue('TOTAL'),
      excel_pkg.TextCellValue(''),
      _doubleCell(homeTotal),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
    ]);
    _centerRow(homeSheet, homeSheet.maxRows - 1);

    final summarySheet = excelFile['Summary'];
    excelFile.delete('Sheet1');
    _appendReportBrandingHeader(
      sheet: summarySheet,
      reportTitle: 'Expenses Summary',
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    final todaysWork = workExpenses
        .where(
          (e) =>
              e.date != null &&
              e.date!.year == reportTime.year &&
              e.date!.month == reportTime.month &&
              e.date!.day == reportTime.day,
        )
        .fold<double>(0, (s, e) => s + e.amount);
    final todaysHome = homeExpenses
        .where(
          (e) =>
              e.date != null &&
              e.date!.year == reportTime.year &&
              e.date!.month == reportTime.month &&
              e.date!.day == reportTime.day,
        )
        .fold<double>(0, (s, e) => s + e.amount);

    summarySheet.appendRow([
      excel_pkg.TextCellValue('Category'),
      excel_pkg.TextCellValue('Today (SAR)'),
      excel_pkg.TextCellValue('Month (SAR)'),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);
    summarySheet.appendRow([
      excel_pkg.TextCellValue('Work Expenses'),
      _doubleCell(todaysWork),
      _doubleCell(workTotal),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);
    summarySheet.appendRow([
      excel_pkg.TextCellValue('Home Expenses'),
      _doubleCell(todaysHome),
      _doubleCell(homeTotal),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);
    summarySheet.appendRow([
      excel_pkg.TextCellValue('TOTAL'),
      _doubleCell(todaysWork + todaysHome),
      _doubleCell(workTotal + homeTotal),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);

    return excelFile;
  }

  /// Export jobs to Excel with bracket/delivery details.
  static Future<void> exportJobsToExcel({
    required List<JobModel> jobs,
    Map<String, List<String>> sharedInstallerNamesByGroup =
        const <String, List<String>>{},
    String? technicianName,
    ReportBrandingContext? reportBranding,
  }) async {
    final excelFile = buildJobsWorkbook(
      jobs: jobs,
      sharedInstallerNamesByGroup: sharedInstallerNamesByGroup,
      reportBranding: reportBranding,
    );

    await _shareExcelFile(excelFile, 'jobs_report');
  }

  /// Export earnings to Excel with category breakdown.
  static Future<void> exportEarningsToExcel({
    required List<EarningModel> earnings,
    String? technicianName,
    ReportBrandingContext? reportBranding,
  }) async {
    final excelFile = buildEarningsWorkbook(
      earnings: earnings,
      reportBranding: reportBranding,
    );

    await _shareExcelFile(excelFile, 'earnings_report');
  }

  /// Export expenses to Excel split by work and home.
  static Future<void> exportExpensesToExcel({
    required List<ExpenseModel> expenses,
    String? technicianName,
    ReportBrandingContext? reportBranding,
  }) async {
    final excelFile = buildExpensesWorkbook(
      expenses: expenses,
      reportBranding: reportBranding,
    );

    await _shareExcelFile(excelFile, 'expenses_report');
  }

  /// Build a workbook combining earnings and expenses — used for In/Out reports.
  static excel_pkg.Excel buildInOutWorkbook({
    required List<EarningModel> earnings,
    required List<ExpenseModel> expenses,
    required DateTime reportDate,
    bool dailyMode = false,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final excelFile = excel_pkg.Excel.createExcel();
    final reportTime = generatedAt ?? DateTime.now();
    final title = dailyMode ? 'Daily In/Out Report' : 'Monthly In/Out Report';

    // ── Earnings sheet ──────────────────────────────────────────────────
    final earningsSheet = excelFile['Earnings'];
    excelFile.delete('Sheet1');
    _appendReportBrandingHeader(
      sheet: earningsSheet,
      reportTitle: title,
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    earningsSheet.appendRow([
      excel_pkg.TextCellValue('Category'),
      excel_pkg.TextCellValue('Amount (SAR)'),
      excel_pkg.TextCellValue('Status'),
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Note'),
    ]);
    _centerRow(earningsSheet, earningsSheet.maxRows - 1);
    for (final e in earnings) {
      earningsSheet.appendRow([
        excel_pkg.TextCellValue(e.category),
        _doubleCell(e.amount),
        excel_pkg.TextCellValue(e.status.name),
        excel_pkg.TextCellValue(_formatDate(e.date)),
        excel_pkg.TextCellValue(e.note),
      ]);
      _centerRow(earningsSheet, earningsSheet.maxRows - 1);
    }
    final totalEarnings = earnings.fold<double>(0, (s, e) => s + e.amount);
    earningsSheet.appendRow([
      excel_pkg.TextCellValue('TOTAL'),
      _doubleCell(totalEarnings),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
    ]);
    _centerRow(earningsSheet, earningsSheet.maxRows - 1);

    // ── Work Expenses sheet ─────────────────────────────────────────────
    final workSheet = excelFile['Work Expenses'];
    _appendReportBrandingHeader(
      sheet: workSheet,
      reportTitle: title,
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    workSheet.appendRow([
      excel_pkg.TextCellValue('Category'),
      excel_pkg.TextCellValue('Amount (SAR)'),
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Note'),
    ]);
    _centerRow(workSheet, workSheet.maxRows - 1);
    final workExpenses = expenses
        .where((e) => e.expenseType == 'work')
        .toList();
    for (final e in workExpenses) {
      workSheet.appendRow([
        excel_pkg.TextCellValue(e.category),
        _doubleCell(e.amount),
        excel_pkg.TextCellValue(_formatDate(e.date)),
        excel_pkg.TextCellValue(e.note),
      ]);
      _centerRow(workSheet, workSheet.maxRows - 1);
    }
    final totalWork = workExpenses.fold<double>(0, (s, e) => s + e.amount);
    workSheet.appendRow([
      excel_pkg.TextCellValue('TOTAL'),
      _doubleCell(totalWork),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
    ]);
    _centerRow(workSheet, workSheet.maxRows - 1);

    // ── Home Expenses sheet ─────────────────────────────────────────────
    final homeSheet = excelFile['Home Expenses'];
    _appendReportBrandingHeader(
      sheet: homeSheet,
      reportTitle: title,
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    homeSheet.appendRow([
      excel_pkg.TextCellValue('Item'),
      excel_pkg.TextCellValue('Amount (SAR)'),
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Note'),
    ]);
    _centerRow(homeSheet, homeSheet.maxRows - 1);
    final homeExpenses = expenses
        .where((e) => e.expenseType != 'work')
        .toList();
    for (final e in homeExpenses) {
      homeSheet.appendRow([
        excel_pkg.TextCellValue(e.category),
        _doubleCell(e.amount),
        excel_pkg.TextCellValue(_formatDate(e.date)),
        excel_pkg.TextCellValue(e.note),
      ]);
      _centerRow(homeSheet, homeSheet.maxRows - 1);
    }
    final totalHome = homeExpenses.fold<double>(0, (s, e) => s + e.amount);
    homeSheet.appendRow([
      excel_pkg.TextCellValue('TOTAL'),
      _doubleCell(totalHome),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
    ]);
    _centerRow(homeSheet, homeSheet.maxRows - 1);

    // ── Summary sheet ───────────────────────────────────────────────────
    final summarySheet = excelFile['Summary'];
    _appendReportBrandingHeader(
      sheet: summarySheet,
      reportTitle: title,
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );
    summarySheet.appendRow([
      excel_pkg.TextCellValue('Category'),
      excel_pkg.TextCellValue('Amount (SAR)'),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);
    summarySheet.appendRow([
      excel_pkg.TextCellValue('Total Income'),
      _doubleCell(totalEarnings),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);
    summarySheet.appendRow([
      excel_pkg.TextCellValue('Work Expenses'),
      _doubleCell(totalWork),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);
    summarySheet.appendRow([
      excel_pkg.TextCellValue('Home Expenses'),
      _doubleCell(totalHome),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);
    final totalExpenses = totalWork + totalHome;
    summarySheet.appendRow([
      excel_pkg.TextCellValue('Total Expenses'),
      _doubleCell(totalExpenses),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);
    summarySheet.appendRow([
      excel_pkg.TextCellValue('Net Balance'),
      _doubleCell(totalEarnings - totalExpenses),
    ]);
    _centerRow(summarySheet, summarySheet.maxRows - 1);

    return excelFile;
  }

  /// Export earnings + expenses In/Out report to Excel.
  static Future<void> exportInOutToExcel({
    required List<EarningModel> earnings,
    required List<ExpenseModel> expenses,
    required DateTime reportDate,
    bool dailyMode = false,
    ReportBrandingContext? reportBranding,
  }) async {
    final excelFile = buildInOutWorkbook(
      earnings: earnings,
      expenses: expenses,
      reportDate: reportDate,
      dailyMode: dailyMode,
      reportBranding: reportBranding,
    );
    final prefix = dailyMode ? 'daily_inout' : 'monthly_inout';
    await _shareExcelFile(excelFile, prefix);
  }

  /// Build a workbook for payment settlement report.
  static excel_pkg.Excel buildSettlementWorkbook({
    required List<JobModel> jobs,
    ReportBrandingContext? reportBranding,
    DateTime? generatedAt,
  }) {
    final excelFile = excel_pkg.Excel.createExcel();
    final sheet = excelFile['Settlements'];
    excelFile.delete('Sheet1');
    final reportTime = generatedAt ?? DateTime.now();

    _appendReportBrandingHeader(
      sheet: sheet,
      reportTitle: 'Payment Settlement Report',
      generatedAt: reportTime,
      reportBranding: reportBranding,
    );

    sheet.appendRow([
      excel_pkg.TextCellValue('Date'),
      excel_pkg.TextCellValue('Invoice Number'),
      excel_pkg.TextCellValue('Technician'),
      excel_pkg.TextCellValue('Total Units'),
      excel_pkg.TextCellValue('Settlement Status'),
      excel_pkg.TextCellValue('Amount (SAR)'),
      excel_pkg.TextCellValue('Payment Method'),
    ]);
    _centerRow(sheet, sheet.maxRows - 1);

    var totalSettled = 0.0;
    for (final job in jobs) {
      final totalUnits = job.acUnits.fold<int>(0, (s, u) => s + u.quantity);
      final statusLabel = job.settlementStatus.name
          .replaceAllMapped(RegExp(r'([A-Z])'), (m) => ' ${m.group(0)}')
          .trim();
      totalSettled += job.settlementAmount;
      sheet.appendRow([
        excel_pkg.TextCellValue(_formatDate(job.date)),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.invoiceNumber)),
        excel_pkg.TextCellValue(AppFormatters.safeText(job.techName)),
        _intCell(totalUnits),
        excel_pkg.TextCellValue(statusLabel),
        _doubleCell(job.settlementAmount),
        excel_pkg.TextCellValue(
          AppFormatters.safeText(job.settlementPaymentMethod),
        ),
      ]);
      _centerRow(sheet, sheet.maxRows - 1);
    }

    sheet.appendRow([excel_pkg.TextCellValue('')]);
    sheet.appendRow([
      excel_pkg.TextCellValue('TOTAL SETTLED'),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
      excel_pkg.TextCellValue(''),
      _doubleCell(totalSettled),
      excel_pkg.TextCellValue(''),
    ]);
    _centerRow(sheet, sheet.maxRows - 1);

    return excelFile;
  }

  /// Export payment settlement report to Excel.
  static Future<void> exportSettlementToExcel({
    required List<JobModel> jobs,
    ReportBrandingContext? reportBranding,
  }) async {
    final excelFile = buildSettlementWorkbook(
      jobs: jobs,
      reportBranding: reportBranding,
    );
    await _shareExcelFile(excelFile, 'settlement_report');
  }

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
