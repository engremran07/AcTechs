import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../core/models/models.dart';

import '../../auth/providers/auth_providers.dart';
import '../data/payment_repository.dart';

export '../data/payment_repository.dart'
    show
        MonthPaymentKey,
        MonthPaymentSummary,
        PaymentJobPage,
        PayoutHistoryPage,
        PaymentRepository,
        paymentRepositoryProvider;

typedef PaymentPageKey = ({
  DateTime month,
  String companyId,
  DocumentSnapshot<Map<String, dynamic>>? after,
});

final companyPaymentCompaniesProvider = FutureProvider.autoDispose
    .family<List<CompanyModel>, String?>((ref, afterId) {
      if (ref.watch(ownerUidProvider) == null) return const [];
      return ref
          .watch(paymentRepositoryProvider)
          .fetchCompanies(afterId: afterId);
    });

final companyPaymentPageProvider = FutureProvider.autoDispose
    .family<PaymentJobPage, PaymentPageKey>((ref, key) {
      return ref
          .watch(paymentRepositoryProvider)
          .fetchPage(key.month, companyId: key.companyId, after: key.after);
    });
