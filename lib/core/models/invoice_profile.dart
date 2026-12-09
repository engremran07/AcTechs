// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'invoice_profile.freezed.dart';
part 'invoice_profile.g.dart';

/// Seller identity and invoice defaults (`settings/invoice_profile`).
/// The logo reuses `settings/branding`.
@freezed
abstract class InvoiceProfile with _$InvoiceProfile {
  const factory InvoiceProfile({
    @Default('') String sellerNameEn,
    @Default('') String sellerNameAr,

    /// '' or 15 digits starting and ending with 3.
    @Default('') String vatNumber,
    @Default(false) bool vatRegistered,
    @Default('') String crNumber,
    @Default('') String streetEn,
    @Default('') String streetAr,

    /// 4 digits.
    @Default('') String buildingNumber,
    @Default('') String districtEn,
    @Default('') String districtAr,
    @Default('') String cityEn,
    @Default('') String cityAr,

    /// 5 digits.
    @Default('') String postalCode,
    @Default('SA') String country,
    @Default('') String phone,
    @Default('') String email,
    @Default('') String bankName,
    @Default('') String iban,
    @Default('') String termsEn,
    @Default('') String termsAr,
    @Default('') String footerEn,
    @Default('') String footerAr,
    @Default(15.0) double defaultVatRate,
    @Default('INV') String invoicePrefix,
    @Default('RCT') String receiptPrefix,
    @Default('CN') String creditPrefix,
    @Default('DN') String debitPrefix,

    /// 'ar' | 'ur'.
    @Default('ar') String defaultLanguage,

    /// Reserved for ZATCA phase 2 integration.
    @Default(false) bool zatcaPhase2Enabled,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
  }) = _InvoiceProfile;

  factory InvoiceProfile.fromJson(Map<String, dynamic> json) =>
      _$InvoiceProfileFromJson(json);

  factory InvoiceProfile.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return InvoiceProfile.fromJson(data);
  }
}

extension InvoiceProfileX on InvoiceProfile {
  Map<String, dynamic> toFirestore() => toJson();

  /// True when a VAT number is present and has the ZATCA shape.
  bool get hasValidVatNumber => isValidSaudiVatNumber(vatNumber);
}

/// 15 digits, starting and ending with 3.
bool isValidSaudiVatNumber(String value) =>
    RegExp(r'^3\d{13}3$').hasMatch(value);
