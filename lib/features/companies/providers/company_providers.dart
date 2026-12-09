import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';
import 'package:ac_techs/features/companies/data/company_repository.dart';

export 'package:ac_techs/features/companies/data/company_repository.dart'
    show companyRepositoryProvider;

/// All companies (including inactive) of the signed-in owner, by name.
final companiesProvider = StreamProvider<List<CompanyModel>>((ref) {
  final uid = ref.watch(ownerUidProvider);
  if (uid == null) return Stream.value(const <CompanyModel>[]);
  return ref.watch(companyRepositoryProvider).watchAll();
});

/// Active companies only, sorted by name (case-insensitive).
final activeCompaniesProvider = Provider<AsyncValue<List<CompanyModel>>>((ref) {
  return ref.watch(companiesProvider).whenData((companies) {
    final active = companies.where((c) => c.isActive).toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
    return active;
  });
});

final companyByIdProvider = Provider.family<CompanyModel?, String>((ref, id) {
  final companies = ref.watch(companiesProvider).value;
  if (companies == null) return null;
  for (final company in companies) {
    if (company.id == id) return company;
  }
  return null;
});
