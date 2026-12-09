import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';

final companyRepositoryProvider = Provider<CompanyRepository>((ref) {
  return CompanyRepository(ref.watch(ownerPathsProvider));
});

/// Owner-scoped client companies (`users/{uid}/companies`).
class CompanyRepository {
  const CompanyRepository(this.paths);

  static const int listLimit = 200;

  final OwnerPaths paths;

  CollectionReference<Map<String, dynamic>> get _ref => paths.companies;

  Stream<List<CompanyModel>> watchAll() {
    return _ref
        .orderBy('name')
        .limit(listLimit)
        .snapshots()
        .map((snap) => snap.docs.map(CompanyModel.fromFirestore).toList())
        .transform(
          StreamTransformer.fromHandlers(
            handleError: (error, stack, sink) {
              debugPrint('watchCompanies error: $error');
              sink.addError(NetworkException.syncFailed(), stack);
            },
          ),
        );
  }

  /// Creates the company when [company] has no id, otherwise updates it.
  /// Returns the stored model (with its id and `createdAt`).
  Future<CompanyModel> save(CompanyModel company) async {
    final name = company.name.trim();
    if (name.isEmpty ||
        !_validDay(company.invoicePeriodStartDay) ||
        !_validDay(company.invoicePeriodEndDay)) {
      throw NetworkException.syncFailed();
    }

    final isCreate = company.id.isEmpty;
    try {
      if (isCreate) {
        final doc = _ref.doc();
        final created = company.copyWith(
          id: doc.id,
          name: name,
          createdAt: DateTime.now(),
        );
        await doc.set(created.toFirestore());
        return created;
      }

      final updated = company.copyWith(name: name);
      final data = updated.toFirestore()
        ..remove('createdAt')
        // Remove the retired key when editing a company from an older client.
        ..['invoicePrefix'] = FieldValue.delete();
      await _ref.doc(company.id).update(data);
      return updated;
    } on FirebaseException catch (e) {
      debugPrint('saveCompany error: ${e.code} — ${e.message}');
      throw NetworkException.syncFailed();
    }
  }

  Future<void> setActive(String id, bool active) async {
    try {
      await _ref.doc(id).update({
        'isActive': active,
        'invoicePrefix': FieldValue.delete(),
      });
    } on FirebaseException catch (e) {
      debugPrint('setCompanyActive error: ${e.code} — ${e.message}');
      throw NetworkException.syncFailed();
    }
  }

  static bool _validDay(int day) => day >= 1 && day <= 31;
}
