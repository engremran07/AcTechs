import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/utils/phone_normalizer.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Stores the signed-in owner's default country for new phone input.
class PhoneCountryPreferenceRepository {
  const PhoneCountryPreferenceRepository(this.paths);

  final OwnerPaths paths;

  Future<String> load() async {
    try {
      final snapshot = await paths.phoneCountryPreferenceDoc.get();
      if (!snapshot.exists) return PhoneNormalizer.pakistan;
      final country = snapshot.data()?['defaultPhoneCountry'];
      if (country == null) return PhoneNormalizer.pakistan;
      if (country is! String ||
          !PhoneNormalizer.dialCodes.containsKey(country)) {
        throw NetworkException.syncFailed();
      }
      return country;
    } on FirebaseException catch (error) {
      debugPrint('load phone country preference error: ${error.code}');
      throw NetworkException.syncFailed();
    }
  }

  Future<void> save(String country) async {
    if (!PhoneNormalizer.dialCodes.containsKey(country)) {
      throw SettingsException.invalidPhoneCountry();
    }
    try {
      await paths.phoneCountryPreferenceDoc.set({
        'defaultPhoneCountry': country,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      debugPrint('save phone country preference error: ${error.code}');
      throw NetworkException.syncFailed();
    }
  }
}
