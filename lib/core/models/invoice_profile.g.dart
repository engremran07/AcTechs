// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'invoice_profile.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_InvoiceProfile _$InvoiceProfileFromJson(Map<String, dynamic> json) =>
    _InvoiceProfile(
      sellerNameEn: json['sellerNameEn'] as String? ?? '',
      sellerNameAr: json['sellerNameAr'] as String? ?? '',
      vatNumber: json['vatNumber'] as String? ?? '',
      vatRegistered: json['vatRegistered'] as bool? ?? false,
      crNumber: json['crNumber'] as String? ?? '',
      streetEn: json['streetEn'] as String? ?? '',
      streetAr: json['streetAr'] as String? ?? '',
      buildingNumber: json['buildingNumber'] as String? ?? '',
      districtEn: json['districtEn'] as String? ?? '',
      districtAr: json['districtAr'] as String? ?? '',
      cityEn: json['cityEn'] as String? ?? '',
      cityAr: json['cityAr'] as String? ?? '',
      postalCode: json['postalCode'] as String? ?? '',
      country: json['country'] as String? ?? 'SA',
      phone: json['phone'] as String? ?? '',
      email: json['email'] as String? ?? '',
      bankName: json['bankName'] as String? ?? '',
      iban: json['iban'] as String? ?? '',
      termsEn: json['termsEn'] as String? ?? '',
      termsAr: json['termsAr'] as String? ?? '',
      footerEn: json['footerEn'] as String? ?? '',
      footerAr: json['footerAr'] as String? ?? '',
      defaultVatRate: (json['defaultVatRate'] as num?)?.toDouble() ?? 15.0,
      invoicePrefix: json['invoicePrefix'] as String? ?? 'INV',
      receiptPrefix: json['receiptPrefix'] as String? ?? 'RCT',
      creditPrefix: json['creditPrefix'] as String? ?? 'CN',
      debitPrefix: json['debitPrefix'] as String? ?? 'DN',
      defaultLanguage: json['defaultLanguage'] as String? ?? 'ar',
      zatcaPhase2Enabled: json['zatcaPhase2Enabled'] as bool? ?? false,
      updatedAt: timestampFromJson(json['updatedAt']),
    );

Map<String, dynamic> _$InvoiceProfileToJson(_InvoiceProfile instance) =>
    <String, dynamic>{
      'sellerNameEn': instance.sellerNameEn,
      'sellerNameAr': instance.sellerNameAr,
      'vatNumber': instance.vatNumber,
      'vatRegistered': instance.vatRegistered,
      'crNumber': instance.crNumber,
      'streetEn': instance.streetEn,
      'streetAr': instance.streetAr,
      'buildingNumber': instance.buildingNumber,
      'districtEn': instance.districtEn,
      'districtAr': instance.districtAr,
      'cityEn': instance.cityEn,
      'cityAr': instance.cityAr,
      'postalCode': instance.postalCode,
      'country': instance.country,
      'phone': instance.phone,
      'email': instance.email,
      'bankName': instance.bankName,
      'iban': instance.iban,
      'termsEn': instance.termsEn,
      'termsAr': instance.termsAr,
      'footerEn': instance.footerEn,
      'footerAr': instance.footerAr,
      'defaultVatRate': instance.defaultVatRate,
      'invoicePrefix': instance.invoicePrefix,
      'receiptPrefix': instance.receiptPrefix,
      'creditPrefix': instance.creditPrefix,
      'debitPrefix': instance.debitPrefix,
      'defaultLanguage': instance.defaultLanguage,
      'zatcaPhase2Enabled': instance.zatcaPhase2Enabled,
      'updatedAt': timestampToJson(instance.updatedAt),
    };
