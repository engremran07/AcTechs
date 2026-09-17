import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/admin/data/daily_invoice_assignment_repository.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';

final dailyInvoiceAssignmentsForDayProvider = FutureProvider.autoDispose
    .family<
      List<DailyInvoiceAssignmentModel>,
      ({String companyId, DateTime day})
    >((ref, query) {
      return ref
          .watch(dailyInvoiceAssignmentRepositoryProvider)
          .fetchForCompanyDay(companyId: query.companyId, day: query.day);
    });

final assignedDailyInvoiceAssignmentsProvider = StreamProvider.autoDispose
    .family<List<DailyInvoiceAssignmentModel>, String>((ref, technicianId) {
      final user = ref.watch(currentUserProvider).value;
      if (user == null || user.uid != technicianId) return const Stream.empty();
      return ref
          .watch(dailyInvoiceAssignmentRepositoryProvider)
          .watchAssignedToTechnician(technicianId);
    });
