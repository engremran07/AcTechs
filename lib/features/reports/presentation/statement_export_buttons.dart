import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/excel_export.dart';
import 'package:ac_techs/core/services/pdf_export_service.dart';
import 'package:ac_techs/core/services/report_branding.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/utils/app_formatters.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

/// "Export to PDF" and "Export to Excel" actions for the monthly statement.
///
/// PDF picks the matching report: technician statement when the statement is
/// scoped to one technician, company statement when scoped to one company,
/// otherwise the jobs report for the month. Excel reuses the jobs workbook
/// with its per-technician and per-company statement sheets.
class StatementExportButtons extends ConsumerStatefulWidget {
  const StatementExportButtons({
    super.key,
    required this.jobs,
    required this.month,
    this.technician,
    this.company,
  });

  final List<JobModel> jobs;
  final DateTime month;
  final TechnicianProfile? technician;
  final CompanyModel? company;

  @override
  ConsumerState<StatementExportButtons> createState() =>
      _StatementExportButtonsState();
}

class _StatementExportButtonsState
    extends ConsumerState<StatementExportButtons> {
  bool _busy = false;

  String get _fileBase {
    final scope = widget.technician?.name ?? widget.company?.name ?? '';
    final slug = AppFormatters.slugify(scope);
    final token = AppFormatters.monthToken(widget.month);
    return slug.isEmpty
        ? 'monthly_statement_$token'
        : 'monthly_statement_${slug}_$token';
  }

  Future<void> _export(
    Future<void> Function(String code, ReportBrandingContext branding) run,
  ) async {
    if (_busy || widget.jobs.isEmpty) return;
    final l = context.l10n;
    final code = Localizations.localeOf(context).languageCode;
    setState(() => _busy = true);
    try {
      final appBranding = await ref.read(appBrandingProvider.future);
      final branding = ReportBrandingContext.fromAppBranding(
        appBranding: appBranding,
        fallbackServiceName: l.appName,
        clientCompany: widget.company,
      );
      await run(code, branding);
    } on AppException catch (error) {
      if (mounted) AppFeedback.error(context, message: error.message(code));
    } catch (_) {
      if (mounted) AppFeedback.error(context, message: l.exportFailed);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _exportPdf() {
    return _export((code, branding) async {
      final language = ReportLanguage.fromCode(code);
      final technician = widget.technician;
      final company = widget.company;
      final fileName = '$_fileBase.pdf';
      if (technician != null) {
        await PdfExportService.shareTechnicianStatement(
          technician: technician,
          month: widget.month,
          jobs: widget.jobs,
          fileName: fileName,
          language: language,
          reportBranding: branding,
        );
      } else if (company != null) {
        await PdfExportService.shareCompanyStatement(
          company: company,
          month: widget.month,
          jobs: widget.jobs,
          fileName: fileName,
          language: language,
          reportBranding: branding,
        );
      } else {
        await PdfExportService.shareJobsReport(
          jobs: widget.jobs,
          fileName: fileName,
          language: language,
          fromDate: widget.month,
          toDate: DateTime(widget.month.year, widget.month.month + 1, 0),
          reportBranding: branding,
        );
      }
    });
  }

  Future<void> _exportExcel() {
    return _export((code, branding) async {
      await ExcelExport.exportJobsToExcel(
        jobs: widget.jobs,
        language: ExcelLanguage.fromCode(code),
        reportBranding: branding,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final enabled = !_busy && widget.jobs.isNotEmpty;
    final busyIndicator = SizedBox(
      width: ArcticSpacing.lg,
      height: ArcticSpacing.lg,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: Theme.of(context).colorScheme.primary,
      ),
    );
    return Row(
      children: [
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: enabled ? _exportPdf : null,
            icon: _busy
                ? busyIndicator
                : const Icon(Icons.picture_as_pdf_rounded),
            label: Text(l.exportToPdf),
          ),
        ),
        const SizedBox(width: ArcticSpacing.md),
        Expanded(
          child: OutlinedButton.icon(
            onPressed: enabled ? _exportExcel : null,
            icon: _busy ? busyIndicator : const Icon(Icons.grid_on_rounded),
            label: Text(l.exportToExcel),
          ),
        ),
      ],
    );
  }
}
