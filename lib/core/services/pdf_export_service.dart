import 'dart:typed_data';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/pdf_generator.dart';
import 'package:ac_techs/core/services/report_branding.dart';

export 'package:ac_techs/core/services/pdf_generator.dart' show ReportLanguage;

/// Generates a PDF report and hands it to the system share sheet. Callers ask
/// the user for the second language (Urdu or Arabic, or none for English only)
/// and pass it as [language].
class PdfExportService {
  PdfExportService._();

  static Future<void> shareJobsReport({
    required List<JobModel> jobs,
    required String fileName,
    ReportLanguage? language,
    DateTime? fromDate,
    DateTime? toDate,
    ReportBrandingContext? reportBranding,
  }) async {
    final bytes = await PdfGenerator.generateJobsReport(
      jobs: jobs,
      language: language,
      fromDate: fromDate,
      toDate: toDate,
      reportBranding: reportBranding,
    );
    await PdfGenerator.sharePdfBytes(bytes, fileName);
  }

  static Future<void> shareTechnicianStatement({
    required TechnicianProfile technician,
    required DateTime month,
    required List<JobModel> jobs,
    required String fileName,
    ReportLanguage? language,
    ReportBrandingContext? reportBranding,
  }) async {
    final bytes = await PdfGenerator.generateTechnicianStatement(
      technician: technician,
      month: month,
      jobs: jobs,
      language: language,
      reportBranding: reportBranding,
    );
    await PdfGenerator.sharePdfBytes(bytes, fileName);
  }

  static Future<void> shareCompanyStatement({
    required CompanyModel company,
    required DateTime month,
    required List<JobModel> jobs,
    required String fileName,
    ReportLanguage? language,
    ReportBrandingContext? reportBranding,
    String? periodLabel,
  }) async {
    final bytes = await PdfGenerator.generateCompanyStatement(
      company: company,
      month: month,
      jobs: jobs,
      language: language,
      reportBranding: reportBranding,
      periodLabel: periodLabel,
    );
    await PdfGenerator.sharePdfBytes(bytes, fileName);
  }

  static Future<void> shareInOutReport({
    required List<EarningModel> earnings,
    required List<ExpenseModel> expenses,
    required DateTime date,
    required String fileName,
    List<AcInstallModel> installs = const [],
    bool monthly = false,
    ReportLanguage? language,
    ReportBrandingContext? reportBranding,
  }) async {
    final bytes = await PdfGenerator.generateInOutReport(
      earnings: earnings,
      expenses: expenses,
      installs: installs,
      date: date,
      monthly: monthly,
      language: language,
      reportBranding: reportBranding,
    );
    await PdfGenerator.sharePdfBytes(bytes, fileName);
  }

  static Future<void> previewPdfBytes(Uint8List bytes) {
    return PdfGenerator.previewPdfBytes(bytes);
  }

  static Future<void> sharePdfBytes(Uint8List bytes, String fileName) {
    return PdfGenerator.sharePdfBytes(bytes, fileName);
  }
}
