import 'dart:async';

import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/data/job_query_repository.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

export 'package:ac_techs/features/jobs/data/job_query_repository.dart'
    show JobPage, JobQuery, JobQueryRepository, jobQueryRepositoryProvider;

/// Clock used by [todayProvider]; override in tests.
final jobClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Today's date (local, midnight). Re-emits at local midnight so day-based
/// providers roll over without an app restart.
final todayProvider = Provider<DateTime>((ref) {
  final now = ref.watch(jobClockProvider)();
  final today = DateTime(now.year, now.month, now.day);
  final nextMidnight = DateTime(now.year, now.month, now.day + 1);
  // One extra second guards against the timer firing just before midnight.
  final timer = Timer(
    nextMidnight.difference(now) + const Duration(seconds: 1),
    ref.invalidateSelf,
  );
  ref.onDispose(timer.cancel);
  return today;
});

/// The day shown on the Today/Jobs screens; starts at [todayProvider].
final selectedDayProvider = StateProvider<DateTime>(
  (ref) => ref.read(todayProvider),
);

/// Live jobs of today (rolls over at midnight). Empty when signed out.
final todayJobsProvider = StreamProvider.autoDispose<List<JobModel>>((ref) {
  if (ref.watch(ownerUidProvider) == null) {
    return Stream.value(const <JobModel>[]);
  }
  final today = ref.watch(todayProvider);
  return ref.watch(jobQueryRepositoryProvider).watchDay(today);
});

/// Live jobs of one day; pass a date-only value so listeners are shared.
final dayJobsProvider = StreamProvider.autoDispose
    .family<List<JobModel>, DateTime>((ref, day) {
      if (ref.watch(ownerUidProvider) == null) {
        return Stream.value(const <JobModel>[]);
      }
      return ref.watch(jobQueryRepositoryProvider).watchDay(day);
    });

/// One job, live. Null when signed out or the job no longer exists.
final jobDetailProvider = StreamProvider.autoDispose.family<JobModel?, String>((
  ref,
  jobId,
) {
  if (ref.watch(ownerUidProvider) == null) return Stream.value(null);
  return ref.watch(jobRepositoryProvider).watchJob(jobId);
});

/// One-shot bounded range read (reports, month totals). Empty when signed out.
final jobRangeProvider = FutureProvider.autoDispose
    .family<List<JobModel>, JobQuery>((ref, query) async {
      if (ref.watch(ownerUidProvider) == null) return const <JobModel>[];
      return ref.watch(jobQueryRepositoryProvider).fetchRange(query);
    });
