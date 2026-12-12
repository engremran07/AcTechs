import 'dart:math' as math;

import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/features/import/staging/import_staging_service.dart';

/// Write cost of committing one [StagedImport].
class ImportWriteEstimate {
  const ImportWriteEstimate({
    required this.jobWrites,
    required this.claimWrites,
    this.intakeWrites = 0,
    required this.batchWrites,
    required this.technicianWrites,
    required this.exceedsGuideline,
    required this.exceedsHistoricalWaveCap,
    required this.messageKey,
  });

  /// One job document per importable row.
  final int jobWrites;

  /// One `invoice_claims` document per job (written in the job transaction).
  final int claimWrites;
  final int intakeWrites;

  /// `import_batches` saves: one checkpoint per commit chunk.
  final int batchWrites;

  /// New roster profiles the owner confirmed.
  final int technicianWrites;

  /// True when [total] is over [ImportWriteBudget.guideline]; the UI should
  /// recommend splitting the file across days.
  final bool exceedsGuideline;
  final bool exceedsHistoricalWaveCap;

  /// l10n key for the budget note (`importBudgetOk`, `importBudgetLarge`).
  final String messageKey;

  int get total =>
      jobWrites + claimWrites + intakeWrites + batchWrites + technicianWrites;

  /// Share of the project-wide Spark daily write quota, 0-1+.
  double get dailyQuotaShare => total / ImportWriteBudget.sparkDailyWrites;
}

class ImportWriteBudget {
  ImportWriteBudget._();

  /// Spark allows 20,000 writes per day for the whole Firebase project, shared
  /// by every user of the app.
  static const int sparkDailyWrites = 20000;

  /// Imports above this many writes should be split into several days.
  static const int guideline = 400;

  /// Safety cap for one historical import wave.
  static const int historicalWaveWriteCap = 8000;

  static const String keyOk = 'importBudgetOk';
  static const String keyLarge = 'importBudgetLarge';

  /// [newTechnicians] is the number of roster profiles that will be created
  /// (see `TechnicianResolution.willCreate`).
  static ImportWriteEstimate estimate(
    StagedImport staged, {
    int newTechnicians = 0,
    bool recordIntake = true,
  }) {
    // A single commit stops at the batch job-id cap; the rest needs a second
    // import, so it is not part of this estimate.
    final jobs = math.min(
      staged.counts.importable,
      AppConstants.maxImportBatchJobIds,
    );
    final chunks = jobs == 0
        ? 0
        : math.min(
            (jobs / AppConstants.maxImportCommitChunk).ceil(),
            (AppConstants.maxImportBatchJobIds /
                    AppConstants.maxImportCommitChunk)
                .ceil(),
          );
    final jobWrites = jobs;
    final claimWrites = jobs;
    final intakeWrites = recordIntake ? jobs : 0;
    final total =
        jobWrites + claimWrites + intakeWrites + chunks + newTechnicians;
    final key = total > guideline ? keyLarge : keyOk;
    return ImportWriteEstimate(
      jobWrites: jobs,
      claimWrites: jobs,
      intakeWrites: intakeWrites,
      batchWrites: chunks,
      technicianWrites: newTechnicians,
      exceedsGuideline: total > guideline,
      exceedsHistoricalWaveCap: !recordIntake && total > historicalWaveWriteCap,
      messageKey: key,
    );
  }
}
