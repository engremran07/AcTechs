import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/models.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';

/// Reads and writes the owner's report branding (`settings/branding`).
class BrandingRepository {
  const BrandingRepository(this.paths);

  /// Firestore caps a document at 1 MiB; this keeps the base64 logo well
  /// inside the rules' string cap.
  static const int maxLogoBase64Length = 300000;

  final OwnerPaths paths;

  Future<AppBrandingConfig> load() async {
    try {
      final snapshot = await paths.brandingDoc.get();
      if (!snapshot.exists) return AppBrandingConfig.defaults();
      return AppBrandingConfig.fromMap(snapshot.data());
    } on FirebaseException catch (error) {
      debugPrint('load branding error: ${error.code}');
      throw NetworkException.syncFailed();
    }
  }

  Future<void> save(AppBrandingConfig config) async {
    if (config.logoBase64.length > maxLogoBase64Length) {
      throw logoTooLarge();
    }
    try {
      await paths.brandingDoc.set({
        ...config.toMap(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
    } on FirebaseException catch (error) {
      debugPrint('save branding error: ${error.code}');
      throw NetworkException.syncFailed();
    }
  }

  /// [AppException] is sealed, so this reuses a public constructor until a
  /// dedicated settings exception exists.
  static AppException logoTooLarge() => const JobException(
    'branding_logo_too_large',
    'That logo is too large. Choose a smaller image.',
    'یہ لوگو بہت بڑا ہے۔ چھوٹی تصویر منتخب کریں۔',
    'الشعار كبير جداً. اختر صورة أصغر.',
  );
}
