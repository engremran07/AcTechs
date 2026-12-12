import 'dart:async';

import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/services/xlsx_reader.dart';
import 'package:ac_techs/core/theme/design_tokens.dart';
import 'package:ac_techs/core/widgets/shell_insets.dart';
import 'package:ac_techs/core/widgets/snackbars.dart';
import 'package:ac_techs/features/import/mapping/column_matcher.dart';
import 'package:ac_techs/features/import/mapping/header_scanner.dart';
import 'package:ac_techs/features/import/mapping/layout_fingerprint.dart';
import 'package:ac_techs/features/import/mapping/mapping_validator.dart';
import 'package:ac_techs/features/import/mapping/row_parser.dart';
import 'package:ac_techs/features/import/presentation/import_commit_step.dart';
import 'package:ac_techs/features/import/presentation/import_file_providers.dart';
import 'package:ac_techs/features/import/presentation/import_mapping_step.dart';
import 'package:ac_techs/features/import/presentation/import_preview_step.dart';
import 'package:ac_techs/features/import/presentation/import_source_step.dart';
import 'package:ac_techs/features/import/providers/import_mapping_providers.dart';
import 'package:ac_techs/features/import/providers/import_staging_providers.dart';
import 'package:ac_techs/features/import/staging/duplicate_detector.dart';
import 'package:ac_techs/features/import/staging/import_commit_service.dart';
import 'package:ac_techs/features/import/staging/import_staging_service.dart';
import 'package:ac_techs/features/import/staging/technician_matcher.dart';
import 'package:ac_techs/features/import/staging/write_budget.dart';
import 'package:ac_techs/features/settings/providers/settings_providers.dart';
import 'package:ac_techs/features/technicians/providers/technician_providers.dart';
import 'package:ac_techs/l10n/l10n.dart';

enum ImportWizardStep { source, mapping, preview, commit }

/// Per-company Excel import wizard (`/import`): pick company and file, map
/// columns (with saved presets), review the staged rows, then commit with a
/// rollbackable batch.
class HistoricalImportScreen extends ConsumerStatefulWidget {
  const HistoricalImportScreen({
    super.key,
    this.todayOnly = false,
    this.initialJobType = JobType.installation,
  });

  final bool todayOnly;
  final JobType initialJobType;

  @override
  ConsumerState<HistoricalImportScreen> createState() =>
      _HistoricalImportScreenState();
}

class _HistoricalImportScreenState
    extends ConsumerState<HistoricalImportScreen> {
  ImportWizardStep _step = ImportWizardStep.source;

  CompanyModel? _company;
  late JobType _jobType;
  late final DateTime? _ingestionDate;

  @override
  void initState() {
    super.initState();
    _jobType = widget.initialJobType;
    final now = DateTime.now();
    _ingestionDate = widget.todayOnly
        ? DateTime(now.year, now.month, now.day)
        : null;
  }

  String? _fileName;
  String _fileSha = '';
  List<ScannedSheet> _sheets = const [];
  ScannedSheet? _sheet;
  Set<String> _selectedSheetNames = <String>{};
  WorkbookScanResult? _scanResult;
  bool _loadingFile = false;

  Map<int, ImportField?> _mapping = const {};
  ImportPreset? _appliedPreset;
  String _presetId = '';
  bool _savePreset = true;
  final TextEditingController _presetName = TextEditingController();
  MappingValidation _validation = const MappingValidation([]);

  bool _staging = false;
  StagedImport? _staged;
  DuplicateScan? _scan;
  List<TechnicianResolution> _resolutions = const [];

  bool _committing = false;
  ImportProgress? _progress;
  ImportCommitResult? _commitResult;
  ImportCancelToken? _cancelToken;
  String _rollbackBusyId = '';
  final Set<String> _rolledBackIds = {};

  @override
  void dispose() {
    _cancelToken?.cancel();
    _presetName.dispose();
    super.dispose();
  }

  ImportWriteEstimate? get _estimate {
    final staged = _staged;
    if (staged == null) return null;
    return ImportWriteBudget.estimate(
      staged,
      newTechnicians: _resolutions.where((r) => r.willCreate).length,
      recordIntake: widget.todayOnly,
    );
  }

  String get _languageCode => Localizations.localeOf(context).languageCode;

  void _showError(Object error, AppException fallback) {
    if (!mounted) return;
    final String message;
    if (error is AppException) {
      message = error.message(_languageCode);
    } else if (error is XlsxReadException &&
        (error.failure == XlsxReadFailure.tooManyRows ||
            error.failure == XlsxReadFailure.tooManyColumns)) {
      message = context.l10n.importFileTooLarge;
    } else {
      message = fallback.message(_languageCode);
    }
    AppFeedback.error(context, message: message);
  }

  Future<void> _pickFile() async {
    final picker = ref.read(excelFilePickerProvider);
    final scanner = ref.read(workbookScannerProvider);
    setState(() => _loadingFile = true);
    try {
      final file = await picker();
      if (file == null) return;
      final result = await scanner(file.bytes);
      if (!mounted) return;
      setState(() {
        _fileName = file.name;
        _fileSha = file.sha256;
        _scanResult = result;
        _sheets = result.sheets;
        _sheet = result.sheets.isEmpty ? null : result.sheets.first;
        _selectedSheetNames = result.sheets
            .where((sheet) => sheet.totalRows > 0)
            .map((sheet) => sheet.sheetName)
            .toSet();
      });
      if (result.sheets.isEmpty) {
        _showError(
          ImportException.noHeaderRow(),
          ImportException.noHeaderRow(),
        );
        return;
      }
    } catch (error) {
      _showError(error, ImportException.unreadableFile());
    } finally {
      if (mounted) setState(() => _loadingFile = false);
    }
  }

  // --- Step 2 entry: header scan results + best-preset pre-application. ---
  void _goToMapping() {
    final sheet = _sheet;
    final company = _company;
    if (sheet == null || company == null) return;
    final presets =
        ref.read(importPresetsForCompanyProvider(company.id)).value ??
        const <ImportPreset>[];
    final preset = LayoutFingerprint.bestPreset(presets, sheet.headers);
    final suggestions = const ColumnMatcher().suggest(
      sheet.headers,
      preset: preset,
      sampleRows: sheet.sampleRows,
    );
    final mapping = ColumnMatcher.toMapping(suggestions);
    if (preset != null && preset.id.isNotEmpty) {
      // One write that only affects most-recently-used ordering on failure.
      unawaited(
        ref
            .read(importPresetRepositoryProvider)
            .markUsed(preset.id)
            .catchError((Object _) {}),
      );
    }
    setState(() {
      _appliedPreset = preset;
      _presetId = preset?.id ?? '';
      _mapping = mapping;
      _validation = _validate(mapping, preset);
      _savePreset = true;
      _presetName.text = preset != null && preset.name.isNotEmpty
          ? preset.name
          : '${company.name} · ${sheet.sheetName}';
      _step = ImportWizardStep.mapping;
    });
  }

  MappingValidation _validate(
    Map<int, ImportField?> mapping,
    ImportPreset? preset,
  ) {
    return const MappingValidator().validate(
      mapping,
      defaults: preset?.defaults ?? const <String, String>{},
      requireUnits: _jobType == JobType.installation,
      requireDate: !widget.todayOnly,
    );
  }

  void _setField(int column, ImportField? field) {
    final next = {..._mapping, column: field};
    setState(() {
      _mapping = next;
      _validation = _validate(next, _appliedPreset);
    });
  }

  ImportPreset _buildPreset(CompanyModel company, ScannedSheet sheet) {
    final applied = _appliedPreset;
    final name = _presetName.text.trim();
    return ImportPreset(
      id: applied?.id ?? '',
      companyId: company.id,
      companyName: company.name,
      name: name.isNotEmpty ? name : '${company.name} · ${sheet.sheetName}',
      sheetName: sheet.sheetName,
      headerRow: sheet.headerRowIndex,
      fingerprint: LayoutFingerprint.of(sheet.headers).hash,
      mappings: ColumnMatcher.presetMappings(sheet.headers, _mapping),
      defaults: applied?.defaults ?? const <String, String>{},
      dateFormat: applied?.dateFormat ?? 'auto',
      hasTotalsRow: applied?.hasTotalsRow ?? false,
      createdAt: applied?.createdAt,
    );
  }

  // --- Step 3 entry: parse rows, scan duplicates, stage. ---
  Future<void> _goToPreview() async {
    final sheet = _sheet;
    final company = _company;
    if (sheet == null || company == null || !_validation.canProceed) return;
    setState(() {
      _staging = true;
      _staged = null;
      _scan = null;
      _step = ImportWizardStep.preview;
    });

    if (_savePreset) {
      try {
        final saved = await ref
            .read(importPresetRepositoryProvider)
            .save(_buildPreset(company, sheet));
        _appliedPreset = saved;
        _presetId = saved.id;
      } on AppException catch (error) {
        if (mounted) {
          AppFeedback.error(context, message: error.message(_languageCode));
        }
      }
    }
    if (!mounted) return;

    try {
      final defaultCountry = await ref.read(defaultPhoneCountryProvider.future);
      final parser = RowParser(
        mapping: _mapping,
        preset: _appliedPreset,
        requireUnits: _jobType == JobType.installation,
        ingestionDate: _ingestionDate,
        defaultCountry: defaultCountry,
      );
      final selectedSheets = _sheets
          .where(
            (candidate) => _selectedSheetNames.contains(candidate.sheetName),
          )
          .toList(growable: false);
      final sheetsToParse = selectedSheets.isEmpty
          ? <ScannedSheet>[sheet]
          : selectedSheets;
      final rows = <ParsedImportRow>[
        for (final candidate in sheetsToParse) ...parser.parseSheet(candidate),
      ];
      final scan = await ref
          .read(duplicateDetectorProvider)
          .scan(
            companyId: company.id,
            invoiceNumbers: rows.map((r) => r.invoiceNumber),
          );
      if (!mounted) return;
      final roster =
          ref.read(techniciansProvider).value ?? const <TechnicianProfile>[];
      final staged = ref
          .read(importStagingServiceProvider)
          .stage(
            companyId: company.id,
            companyName: company.name,
            rows: rows,
            roster: roster,
            existingInvoiceKeys: scan.keys,
            fileName: _fileName ?? '',
            fileSha: _fileSha,
            sheetName: sheetsToParse.map((item) => item.sheetName).join(', '),
            jobType: _jobType,
            defaultCountry: defaultCountry,
          );
      setState(() {
        _staged = staged;
        _scan = scan;
        _resolutions = staged.resolutions;
        _staging = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _staging = false;
        _step = ImportWizardStep.mapping;
      });
      _showError(error, ImportException.unreadableFile());
    }
  }

  void _setResolution(int index, TechnicianResolution updated) {
    final next = [..._resolutions];
    next[index] = updated;
    setState(() => _resolutions = next);
  }

  // --- Step 4: commit with the write-budget guard. ---
  Future<void> _startCommit({bool resume = false}) async {
    final staged = _staged;
    final estimate = _estimate;
    if (staged == null || estimate == null || _committing) return;
    final l = context.l10n;
    if (!resume && _fileSha.isNotEmpty) {
      final batches = await ref.read(recentImportBatchesProvider.future);
      final existing = batches.cast<ImportBatch?>().firstWhere(
        (batch) =>
            batch != null && !batch.rolledBack && batch.fileSha == _fileSha,
        orElse: () => null,
      );
      if (existing != null) {
        if (!mounted) return;
        AppFeedback.error(
          context,
          message: l.importSameFileAlreadyCommitted(existing.id),
        );
        return;
      }
    }
    if (!mounted) return;
    if (!resume && estimate.exceedsHistoricalWaveCap) {
      AppFeedback.error(
        context,
        message: l.importBudgetLarge(ImportWriteBudget.historicalWaveWriteCap),
      );
      return;
    }
    if (!resume && estimate.exceedsGuideline) {
      final proceed =
          await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: Text(l.importBudgetLargeTitle),
              content: Text(l.importBudgetLarge(estimate.total)),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: Text(l.cancel),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: Text(l.confirm),
                ),
              ],
            ),
          ) ??
          false;
      if (!proceed || !mounted) return;
    }
    final token = ImportCancelToken();
    setState(() {
      _committing = true;
      _cancelToken = token;
      _progress = null;
      _step = ImportWizardStep.commit;
    });
    try {
      final result = await ref
          .read(importCommitServiceProvider)
          .commitDetailed(
            staged: staged,
            resolutions: _resolutions,
            fileName: staged.fileName,
            presetId: _presetId,
            fileSha: _fileSha,
            recordIntake: widget.todayOnly,
            onProgress: (progress) {
              if (mounted) setState(() => _progress = progress);
            },
            cancelToken: token,
            resumeFrom: resume ? _commitResult : null,
          );
      if (!mounted) return;
      setState(() {
        _commitResult = result;
        _committing = false;
      });
    } on ImportCommitInterrupted catch (error) {
      if (!mounted) return;
      setState(() {
        _commitResult = error.partial;
        _committing = false;
      });
      AppFeedback.error(context, message: error.message(_languageCode));
    } on AppException catch (error) {
      if (!mounted) return;
      setState(() => _committing = false);
      AppFeedback.error(context, message: error.message(_languageCode));
    }
  }

  Future<void> _rollback(ImportBatch batch) async {
    final l = context.l10n;
    final confirmed =
        await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(l.importRollbackAction),
            content: Text(l.importRollbackConfirm(batch.jobIds.length)),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(l.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(l.delete),
              ),
            ],
          ),
        ) ??
        false;
    if (!confirmed || !mounted) return;
    setState(() => _rollbackBusyId = batch.id);
    try {
      await ref.read(importRollbackServiceProvider).rollback(batch);
      if (!mounted) return;
      _rolledBackIds.add(batch.id);
      AppFeedback.success(context, message: l.importRollbackDone);
      ref.invalidate(recentImportBatchesProvider);
    } on AppException catch (error) {
      if (mounted) {
        AppFeedback.error(context, message: error.message(_languageCode));
      }
    } finally {
      if (mounted) setState(() => _rollbackBusyId = '');
    }
  }

  void _reset() {
    setState(() {
      _step = ImportWizardStep.source;
      _fileName = null;
      _fileSha = '';
      _sheets = const [];
      _sheet = null;
      _selectedSheetNames = <String>{};
      _scanResult = null;
      _mapping = const {};
      _appliedPreset = null;
      _presetId = '';
      _validation = const MappingValidation([]);
      _staged = null;
      _scan = null;
      _resolutions = const [];
      _progress = null;
      _commitResult = null;
      _cancelToken = null;
    });
  }

  void _back() {
    setState(() {
      _step = switch (_step) {
        ImportWizardStep.mapping => ImportWizardStep.source,
        ImportWizardStep.preview => ImportWizardStep.mapping,
        _ => _step,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    // Keep these streams alive so step transitions read resolved values.
    ref.watch(techniciansProvider);
    final company = _company;
    if (company != null) {
      ref.watch(importPresetsForCompanyProvider(company.id));
    }

    final Widget body = switch (_step) {
      ImportWizardStep.source => ImportSourceStep(
        company: _company,
        onCompanyChanged: (value) => setState(() => _company = value),
        fileName: _fileName,
        sheets: _sheets,
        scanResult: _scanResult,
        sheet: _sheet,
        selectedSheetNames: _selectedSheetNames,
        loadingFile: _loadingFile,
        onPickFile: _pickFile,
        onSheetChanged: (value) => setState(() => _sheet = value),
        onSelectedSheetNamesChanged: (value) =>
            setState(() => _selectedSheetNames = value),
        jobType: _jobType,
        onJobTypeChanged: (value) => setState(() => _jobType = value),
        ingestionDate: _ingestionDate,
      ),
      ImportWizardStep.mapping => ImportMappingStep(
        sheet: _sheet!,
        mapping: _mapping,
        validation: _validation,
        appliedPreset: _appliedPreset,
        savePreset: _savePreset,
        presetNameController: _presetName,
        onFieldChanged: _setField,
        onSavePresetChanged: (value) => setState(() => _savePreset = value),
      ),
      ImportWizardStep.preview => ImportPreviewStep(
        staging: _staging,
        staged: _staged,
        scan: _scan,
        estimate: _estimate,
        resolutions: _resolutions,
        onResolutionChanged: _setResolution,
      ),
      ImportWizardStep.commit => ImportCommitStep(
        committing: _committing,
        progress: _progress,
        result: _commitResult,
        rolledBackIds: _rolledBackIds,
        rollbackBusyId: _rollbackBusyId,
        onCancelCommit: () => _cancelToken?.cancel(),
        onResume: () => _startCommit(resume: true),
        onRollback: _rollback,
        onStartNew: _reset,
      ),
    };

    Widget stepBody = KeyedSubtree(key: ValueKey(_step), child: body);
    if (!MediaQuery.of(context).disableAnimations) {
      stepBody = stepBody.animate().fadeIn(duration: 200.ms);
    }

    return Scaffold(
      appBar: AppBar(title: Text(l.importData)),
      body: SafeArea(
        top: false,
        child: Stack(
          fit: StackFit.expand,
          children: [
            Column(
              children: [
                _StepIndicator(step: _step),
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      bottom: _step == ImportWizardStep.commit
                          ? 0
                          : _bottomActionClearance(context),
                    ),
                    child: SizedBox.expand(child: stepBody),
                  ),
                ),
              ],
            ),
            if (_step != ImportWizardStep.commit)
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: _bottomBar(context),
              ),
          ],
        ),
      ),
    );
  }

  double _bottomActionClearance(BuildContext context) {
    final shellInset = ShellInsets.of(context).bottomInset;
    final deviceInset = MediaQuery.viewPaddingOf(context).bottom;
    return 56 +
        ArcticSpacing.sm * 2 +
        (shellInset > 0 ? shellInset : deviceInset);
  }

  Widget _bottomBar(BuildContext context) {
    final l = context.l10n;
    final shellInset = ShellInsets.of(context).bottomInset;
    final theme = Theme.of(context);
    final importable = _staged?.counts.importable ?? 0;
    final (String label, VoidCallback? onNext) = switch (_step) {
      ImportWizardStep.source => (
        l.importNext,
        _company != null &&
                _sheet != null &&
                _selectedSheetNames.isNotEmpty &&
                !_loadingFile
            ? _goToMapping
            : null,
      ),
      ImportWizardStep.mapping => (
        l.importMappingContinue,
        _validation.canProceed ? _goToPreview : null,
      ),
      _ => (
        l.importStartCommit(importable),
        !_staging && importable > 0 ? _startCommit : null,
      ),
    };
    return SafeArea(
      top: false,
      minimum: EdgeInsets.only(
        left: ArcticSpacing.lg,
        right: ArcticSpacing.lg,
        top: ArcticSpacing.sm,
        bottom: shellInset > 0 ? shellInset : ArcticSpacing.sm,
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.scaffoldBackgroundColor,
          border: Border(
            top: BorderSide(color: theme.dividerColor, width: 0.5),
          ),
        ),
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: ArcticSpacing.lg,
            vertical: ArcticSpacing.sm,
          ),
          child: Row(
            children: [
              if (_step != ImportWizardStep.source) ...[
                OutlinedButton(onPressed: _back, child: Text(l.importBack)),
                const SizedBox(width: ArcticSpacing.md),
              ],
              Expanded(
                child: FilledButton(
                  key: ValueKey('import-continue-${_step.name}'),
                  onPressed: onNext,
                  child: Text(label),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepIndicator extends StatelessWidget {
  const _StepIndicator({required this.step});

  final ImportWizardStep step;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final labels = [
      l.importStepSource,
      l.importStepMapping,
      l.importStepPreview,
      l.importStepCommit,
    ];
    final current = step.index;
    return Padding(
      padding: const EdgeInsetsDirectional.fromSTEB(
        ArcticSpacing.lg,
        ArcticSpacing.md,
        ArcticSpacing.lg,
        ArcticSpacing.sm,
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Column(
                children: [
                  Container(
                    width: ArcticSpacing.xl,
                    height: ArcticSpacing.xl,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: i <= current
                          ? theme.colorScheme.primary
                          : theme.colorScheme.surfaceContainerHighest,
                    ),
                    child: Text(
                      '${i + 1}',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: i <= current
                            ? theme.colorScheme.onPrimary
                            : theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                  const SizedBox(height: ArcticSpacing.xs),
                  Text(
                    labels[i],
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: i == current
                          ? theme.colorScheme.primary
                          : theme.colorScheme.onSurfaceVariant,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
