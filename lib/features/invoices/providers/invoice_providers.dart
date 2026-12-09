import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/invoice_model.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/invoices/data/invoice_profile_repository.dart';
import 'package:ac_techs/features/invoices/data/invoice_repository.dart';

export 'package:ac_techs/features/invoices/data/invoice_profile_repository.dart'
    show invoiceProfileRepositoryProvider;
export 'package:ac_techs/features/invoices/data/invoice_repository.dart'
    show invoiceRepositoryProvider;

/// Seller identity and defaults; all-defaults when nothing is stored yet.
/// Invalidate after saving the profile.
final invoiceProfileProvider = FutureProvider.autoDispose<InvoiceProfile>((
  ref,
) async {
  if (ref.watch(ownerUidProvider) == null) return const InvoiceProfile();
  return ref.watch(invoiceProfileRepositoryProvider).load();
});

final recentInvoicesProvider = StreamProvider.autoDispose<List<InvoiceModel>>((
  ref,
) {
  if (ref.watch(ownerUidProvider) == null) {
    return Stream.value(const <InvoiceModel>[]);
  }
  return ref.watch(invoiceRepositoryProvider).watchRecent();
});

/// Live document; null when missing or signed out.
final invoiceByIdProvider = StreamProvider.autoDispose
    .family<InvoiceModel?, String>((ref, id) {
      if (ref.watch(ownerUidProvider) == null) return Stream.value(null);
      return ref.watch(invoiceRepositoryProvider).watchById(id);
    });

/// Documents issued in the month of the given date; pass the first of the
/// month as the key.
final monthInvoicesProvider = FutureProvider.autoDispose
    .family<List<InvoiceModel>, DateTime>((ref, month) async {
      if (ref.watch(ownerUidProvider) == null) return const <InvoiceModel>[];
      return ref.watch(invoiceRepositoryProvider).fetchMonth(month);
    });
