import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_assignment_repository.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_reconciler.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/jobs/data/job_repository.dart';

final dailyInvoiceAssignmentsForDayProvider = StreamProvider.autoDispose
    .family<
      List<DailyInvoiceAssignmentModel>,
      ({String companyId, DateTime day})
    >((ref, query) {
      return ref
          .watch(dailyInvoiceAssignmentRepositoryProvider)
          .watchForCompanyDay(companyId: query.companyId, day: query.day);
    });

final assignedDailyInvoiceAssignmentsProvider = StreamProvider.autoDispose
    .family<List<DailyInvoiceAssignmentModel>, String>((ref, technicianId) {
      final user = ref.watch(currentUserProvider).value;
      if (user == null || user.uid != technicianId) return const Stream.empty();
      return ref
          .watch(dailyInvoiceAssignmentRepositoryProvider)
          .watchAssignedToTechnician(technicianId);
    });

final dailyInvoiceReconciliationProvider = StreamProvider.autoDispose
    .family<DailyInvoiceReconciliation, ({String companyId, DateTime day})>((
      ref,
      query,
    ) async* {
      final assignmentsStream = ref
          .watch(dailyInvoiceAssignmentRepositoryProvider)
          .watchForCompanyDay(companyId: query.companyId, day: query.day);
      final jobsStream = ref
          .watch(jobRepositoryProvider)
          .watchJobsForCompanyDay(companyId: query.companyId, day: query.day);
      var assignments = const <DailyInvoiceAssignmentModel>[];
      var jobs = const <JobModel>[];
      final controller = StreamController<DailyInvoiceReconciliation>();

      void emit() {
        controller.add(
          DailyInvoiceReconciler.reconcile(
            assignments: assignments,
            jobs: jobs,
          ),
        );
      }

      final assignmentSubscription = assignmentsStream.listen((value) {
        assignments = value;
        emit();
      }, onError: controller.addError);
      final jobSubscription = jobsStream.listen((value) {
        jobs = value;
        emit();
      }, onError: controller.addError);
      ref.onDispose(() async {
        await assignmentSubscription.cancel();
        await jobSubscription.cancel();
        await controller.close();
      });
      yield* controller.stream;
    });
