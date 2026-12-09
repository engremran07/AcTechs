import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:ac_techs/core/data/owner_paths.dart';
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:ac_techs/core/models/invoice_profile.dart';
import 'package:ac_techs/core/utils/numeral_normalizer.dart';
import 'package:ac_techs/features/auth/providers/auth_providers.dart';

final invoiceProfileRepositoryProvider = Provider<InvoiceProfileRepository>((
  ref,
) {
  return InvoiceProfileRepository(ref.watch(ownerPathsProvider));
});

/// Seller identity and invoice defaults (`settings/invoice_profile`).
class InvoiceProfileRepository {
  const InvoiceProfileRepository(this.paths);

  final OwnerPaths paths;

  /// The stored profile, or an all-defaults profile when none exists yet.
  Future<InvoiceProfile> load() async {
    try {
      final doc = await paths.invoiceProfileDoc.get();
      if (!doc.exists) return const InvoiceProfile();
      return InvoiceProfile.fromFirestore(doc);
    } on FirebaseException {
      throw InvoiceException.loadFailed();
    }
  }

  /// Validates and stores [profile]. A VAT-registered seller must carry a
  /// valid VAT number ([InvoiceException.invalidVatNumber] otherwise).
  Future<InvoiceProfile> save(InvoiceProfile profile) async {
    if (!profile.defaultVatRate.isFinite ||
        profile.defaultVatRate < 0 ||
        profile.defaultVatRate > 100) {
      throw InvoiceException.saveFailed();
    }
    final vat = NumeralNormalizer.toWesternDigits(profile.vatNumber).trim();
    if (profile.vatRegistered && !isValidSaudiVatNumber(vat)) {
      throw InvoiceException.invalidVatNumber();
    }
    final saved = profile.copyWith(
      vatNumber: vat,
      buildingNumber: NumeralNormalizer.toWesternDigits(
        profile.buildingNumber,
      ).trim(),
      postalCode: NumeralNormalizer.toWesternDigits(profile.postalCode).trim(),
      sellerNameEn: profile.sellerNameEn.trim(),
      sellerNameAr: profile.sellerNameAr.trim(),
      bankName: profile.bankName.trim(),
      iban: NumeralNormalizer.toWesternDigits(profile.iban).trim(),
      termsEn: profile.termsEn.trim(),
      termsAr: profile.termsAr.trim(),
      footerEn: profile.footerEn.trim(),
      footerAr: profile.footerAr.trim(),
      country: profile.country.trim().toUpperCase(),
      updatedAt: DateTime.now(),
    );
    try {
      await paths.invoiceProfileDoc.set({
        ...saved.toFirestore(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
      return saved;
    } on FirebaseException {
      throw InvoiceException.saveFailed();
    }
  }
}
