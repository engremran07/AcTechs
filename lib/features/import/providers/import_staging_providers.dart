import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/features/import/providers/import_mapping_providers.dart';
import 'package:ac_techs/features/jobs/data/job_query_repository.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:ac_techs/features/import/staging/duplicate_detector.dart';
import 'package:ac_techs/features/import/staging/import_commit_service.dart';
import 'package:ac_techs/features/import/staging/import_rollback_service.dart';
import 'package:ac_techs/features/import/staging/import_staging_service.dart';
import 'package:ac_techs/features/technicians/data/technician_repository.dart';

/// Pure staging (no I/O).
final importStagingServiceProvider = Provider<ImportStagingService>(
  (ref) => ImportStagingService(),
);

/// Bounded existing-invoice lookups through `findByInvoice`.
final duplicateDetectorProvider = Provider<DuplicateDetector>((ref) {
  final queries = ref.watch(jobQueryRepositoryProvider);
  return DuplicateDetector(lookup: queries.findByInvoice);
});

final importCommitServiceProvider = Provider<ImportCommitService>((ref) {
  final jobs = ref.watch(jobRepositoryProvider);
  final technicians = ref.watch(technicianRepositoryProvider);
  final batches = ref.watch(importBatchRepositoryProvider);
  return ImportCommitService(
    createJob: (job, {bool recordIntake = true}) =>
        jobs.createJob(job, recordIntake: recordIntake),
    saveTechnician: (profile) => technicians.save(profile),
    saveBatch: batches.save,
  );
});

final importRollbackServiceProvider = Provider<ImportRollbackService>((ref) {
  final jobs = ref.watch(jobRepositoryProvider);
  final batches = ref.watch(importBatchRepositoryProvider);
  return ImportRollbackService(
    deleteJob: jobs.deleteJobPermanently,
    markRolledBack: batches.markRolledBack,
  );
});
