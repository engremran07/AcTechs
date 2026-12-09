// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_profile.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InvoiceProfile {

 String get sellerNameEn; String get sellerNameAr;/// '' or 15 digits starting and ending with 3.
 String get vatNumber; bool get vatRegistered; String get crNumber; String get streetEn; String get streetAr;/// 4 digits.
 String get buildingNumber; String get districtEn; String get districtAr; String get cityEn; String get cityAr;/// 5 digits.
 String get postalCode; String get country; String get phone; String get email; String get bankName; String get iban; String get termsEn; String get termsAr; String get footerEn; String get footerAr; double get defaultVatRate; String get invoicePrefix; String get receiptPrefix; String get creditPrefix; String get debitPrefix;/// 'ar' | 'ur'.
 String get defaultLanguage;/// Reserved for ZATCA phase 2 integration.
 bool get zatcaPhase2Enabled;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;
/// Create a copy of InvoiceProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceProfileCopyWith<InvoiceProfile> get copyWith => _$InvoiceProfileCopyWithImpl<InvoiceProfile>(this as InvoiceProfile, _$identity);

  /// Serializes this InvoiceProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InvoiceProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceProfile&&(identical(other.sellerNameEn, _this.sellerNameEn) || other.sellerNameEn == _this.sellerNameEn)&&(identical(other.sellerNameAr, _this.sellerNameAr) || other.sellerNameAr == _this.sellerNameAr)&&(identical(other.vatNumber, _this.vatNumber) || other.vatNumber == _this.vatNumber)&&(identical(other.vatRegistered, _this.vatRegistered) || other.vatRegistered == _this.vatRegistered)&&(identical(other.crNumber, _this.crNumber) || other.crNumber == _this.crNumber)&&(identical(other.streetEn, _this.streetEn) || other.streetEn == _this.streetEn)&&(identical(other.streetAr, _this.streetAr) || other.streetAr == _this.streetAr)&&(identical(other.buildingNumber, _this.buildingNumber) || other.buildingNumber == _this.buildingNumber)&&(identical(other.districtEn, _this.districtEn) || other.districtEn == _this.districtEn)&&(identical(other.districtAr, _this.districtAr) || other.districtAr == _this.districtAr)&&(identical(other.cityEn, _this.cityEn) || other.cityEn == _this.cityEn)&&(identical(other.cityAr, _this.cityAr) || other.cityAr == _this.cityAr)&&(identical(other.postalCode, _this.postalCode) || other.postalCode == _this.postalCode)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.phone, _this.phone) || other.phone == _this.phone)&&(identical(other.email, _this.email) || other.email == _this.email)&&(identical(other.bankName, _this.bankName) || other.bankName == _this.bankName)&&(identical(other.iban, _this.iban) || other.iban == _this.iban)&&(identical(other.termsEn, _this.termsEn) || other.termsEn == _this.termsEn)&&(identical(other.termsAr, _this.termsAr) || other.termsAr == _this.termsAr)&&(identical(other.footerEn, _this.footerEn) || other.footerEn == _this.footerEn)&&(identical(other.footerAr, _this.footerAr) || other.footerAr == _this.footerAr)&&(identical(other.defaultVatRate, _this.defaultVatRate) || other.defaultVatRate == _this.defaultVatRate)&&(identical(other.invoicePrefix, _this.invoicePrefix) || other.invoicePrefix == _this.invoicePrefix)&&(identical(other.receiptPrefix, _this.receiptPrefix) || other.receiptPrefix == _this.receiptPrefix)&&(identical(other.creditPrefix, _this.creditPrefix) || other.creditPrefix == _this.creditPrefix)&&(identical(other.debitPrefix, _this.debitPrefix) || other.debitPrefix == _this.debitPrefix)&&(identical(other.defaultLanguage, _this.defaultLanguage) || other.defaultLanguage == _this.defaultLanguage)&&(identical(other.zatcaPhase2Enabled, _this.zatcaPhase2Enabled) || other.zatcaPhase2Enabled == _this.zatcaPhase2Enabled)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvoiceProfile;
  return Object.hashAll([runtimeType,_this.sellerNameEn,_this.sellerNameAr,_this.vatNumber,_this.vatRegistered,_this.crNumber,_this.streetEn,_this.streetAr,_this.buildingNumber,_this.districtEn,_this.districtAr,_this.cityEn,_this.cityAr,_this.postalCode,_this.country,_this.phone,_this.email,_this.bankName,_this.iban,_this.termsEn,_this.termsAr,_this.footerEn,_this.footerAr,_this.defaultVatRate,_this.invoicePrefix,_this.receiptPrefix,_this.creditPrefix,_this.debitPrefix,_this.defaultLanguage,_this.zatcaPhase2Enabled,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as InvoiceProfile;
  return 'InvoiceProfile(sellerNameEn: ${_this.sellerNameEn}, sellerNameAr: ${_this.sellerNameAr}, vatNumber: ${_this.vatNumber}, vatRegistered: ${_this.vatRegistered}, crNumber: ${_this.crNumber}, streetEn: ${_this.streetEn}, streetAr: ${_this.streetAr}, buildingNumber: ${_this.buildingNumber}, districtEn: ${_this.districtEn}, districtAr: ${_this.districtAr}, cityEn: ${_this.cityEn}, cityAr: ${_this.cityAr}, postalCode: ${_this.postalCode}, country: ${_this.country}, phone: ${_this.phone}, email: ${_this.email}, bankName: ${_this.bankName}, iban: ${_this.iban}, termsEn: ${_this.termsEn}, termsAr: ${_this.termsAr}, footerEn: ${_this.footerEn}, footerAr: ${_this.footerAr}, defaultVatRate: ${_this.defaultVatRate}, invoicePrefix: ${_this.invoicePrefix}, receiptPrefix: ${_this.receiptPrefix}, creditPrefix: ${_this.creditPrefix}, debitPrefix: ${_this.debitPrefix}, defaultLanguage: ${_this.defaultLanguage}, zatcaPhase2Enabled: ${_this.zatcaPhase2Enabled}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $InvoiceProfileCopyWith<$Res>  {
  factory $InvoiceProfileCopyWith(InvoiceProfile value, $Res Function(InvoiceProfile) _then) = _$InvoiceProfileCopyWithImpl;
@useResult
$Res call({
 String sellerNameEn, String sellerNameAr, String vatNumber, bool vatRegistered, String crNumber, String streetEn, String streetAr, String buildingNumber, String districtEn, String districtAr, String cityEn, String cityAr, String postalCode, String country, String phone, String email, String bankName, String iban, String termsEn, String termsAr, String footerEn, String footerAr, double defaultVatRate, String invoicePrefix, String receiptPrefix, String creditPrefix, String debitPrefix, String defaultLanguage, bool zatcaPhase2Enabled,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class _$InvoiceProfileCopyWithImpl<$Res>
    implements $InvoiceProfileCopyWith<$Res> {
  _$InvoiceProfileCopyWithImpl(this._self, this._then);

  final InvoiceProfile _self;
  final $Res Function(InvoiceProfile) _then;

/// Create a copy of InvoiceProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? sellerNameEn = null,Object? sellerNameAr = null,Object? vatNumber = null,Object? vatRegistered = null,Object? crNumber = null,Object? streetEn = null,Object? streetAr = null,Object? buildingNumber = null,Object? districtEn = null,Object? districtAr = null,Object? cityEn = null,Object? cityAr = null,Object? postalCode = null,Object? country = null,Object? phone = null,Object? email = null,Object? bankName = null,Object? iban = null,Object? termsEn = null,Object? termsAr = null,Object? footerEn = null,Object? footerAr = null,Object? defaultVatRate = null,Object? invoicePrefix = null,Object? receiptPrefix = null,Object? creditPrefix = null,Object? debitPrefix = null,Object? defaultLanguage = null,Object? zatcaPhase2Enabled = null,Object? updatedAt = freezed,}) {
  return _then(InvoiceProfile(
sellerNameEn: null == sellerNameEn ? _self.sellerNameEn : sellerNameEn // ignore: cast_nullable_to_non_nullable
as String,sellerNameAr: null == sellerNameAr ? _self.sellerNameAr : sellerNameAr // ignore: cast_nullable_to_non_nullable
as String,vatNumber: null == vatNumber ? _self.vatNumber : vatNumber // ignore: cast_nullable_to_non_nullable
as String,vatRegistered: null == vatRegistered ? _self.vatRegistered : vatRegistered // ignore: cast_nullable_to_non_nullable
as bool,crNumber: null == crNumber ? _self.crNumber : crNumber // ignore: cast_nullable_to_non_nullable
as String,streetEn: null == streetEn ? _self.streetEn : streetEn // ignore: cast_nullable_to_non_nullable
as String,streetAr: null == streetAr ? _self.streetAr : streetAr // ignore: cast_nullable_to_non_nullable
as String,buildingNumber: null == buildingNumber ? _self.buildingNumber : buildingNumber // ignore: cast_nullable_to_non_nullable
as String,districtEn: null == districtEn ? _self.districtEn : districtEn // ignore: cast_nullable_to_non_nullable
as String,districtAr: null == districtAr ? _self.districtAr : districtAr // ignore: cast_nullable_to_non_nullable
as String,cityEn: null == cityEn ? _self.cityEn : cityEn // ignore: cast_nullable_to_non_nullable
as String,cityAr: null == cityAr ? _self.cityAr : cityAr // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,iban: null == iban ? _self.iban : iban // ignore: cast_nullable_to_non_nullable
as String,termsEn: null == termsEn ? _self.termsEn : termsEn // ignore: cast_nullable_to_non_nullable
as String,termsAr: null == termsAr ? _self.termsAr : termsAr // ignore: cast_nullable_to_non_nullable
as String,footerEn: null == footerEn ? _self.footerEn : footerEn // ignore: cast_nullable_to_non_nullable
as String,footerAr: null == footerAr ? _self.footerAr : footerAr // ignore: cast_nullable_to_non_nullable
as String,defaultVatRate: null == defaultVatRate ? _self.defaultVatRate : defaultVatRate // ignore: cast_nullable_to_non_nullable
as double,invoicePrefix: null == invoicePrefix ? _self.invoicePrefix : invoicePrefix // ignore: cast_nullable_to_non_nullable
as String,receiptPrefix: null == receiptPrefix ? _self.receiptPrefix : receiptPrefix // ignore: cast_nullable_to_non_nullable
as String,creditPrefix: null == creditPrefix ? _self.creditPrefix : creditPrefix // ignore: cast_nullable_to_non_nullable
as String,debitPrefix: null == debitPrefix ? _self.debitPrefix : debitPrefix // ignore: cast_nullable_to_non_nullable
as String,defaultLanguage: null == defaultLanguage ? _self.defaultLanguage : defaultLanguage // ignore: cast_nullable_to_non_nullable
as String,zatcaPhase2Enabled: null == zatcaPhase2Enabled ? _self.zatcaPhase2Enabled : zatcaPhase2Enabled // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoiceProfile].
extension InvoiceProfilePatterns on InvoiceProfile {
/// A variant of `map` that fallback to returning `orElse`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvoiceProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvoiceProfile() when $default != null:
return $default(_that);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// Callbacks receives the raw object, upcasted.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case final Subclass2 value:
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvoiceProfile value)  $default,){
final _that = this;
switch (_that) {
case _InvoiceProfile():
return $default(_that);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `map` that fallback to returning `null`.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case final Subclass value:
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvoiceProfile value)?  $default,){
final _that = this;
switch (_that) {
case _InvoiceProfile() when $default != null:
return $default(_that);case _:
  return null;

}
}
/// A variant of `when` that fallback to an `orElse` callback.
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return orElse();
/// }
/// ```

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String sellerNameEn,  String sellerNameAr,  String vatNumber,  bool vatRegistered,  String crNumber,  String streetEn,  String streetAr,  String buildingNumber,  String districtEn,  String districtAr,  String cityEn,  String cityAr,  String postalCode,  String country,  String phone,  String email,  String bankName,  String iban,  String termsEn,  String termsAr,  String footerEn,  String footerAr,  double defaultVatRate,  String invoicePrefix,  String receiptPrefix,  String creditPrefix,  String debitPrefix,  String defaultLanguage,  bool zatcaPhase2Enabled, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvoiceProfile() when $default != null:
return $default(_that.sellerNameEn,_that.sellerNameAr,_that.vatNumber,_that.vatRegistered,_that.crNumber,_that.streetEn,_that.streetAr,_that.buildingNumber,_that.districtEn,_that.districtAr,_that.cityEn,_that.cityAr,_that.postalCode,_that.country,_that.phone,_that.email,_that.bankName,_that.iban,_that.termsEn,_that.termsAr,_that.footerEn,_that.footerAr,_that.defaultVatRate,_that.invoicePrefix,_that.receiptPrefix,_that.creditPrefix,_that.debitPrefix,_that.defaultLanguage,_that.zatcaPhase2Enabled,_that.updatedAt);case _:
  return orElse();

}
}
/// A `switch`-like method, using callbacks.
///
/// As opposed to `map`, this offers destructuring.
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case Subclass2(:final field2):
///     return ...;
/// }
/// ```

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String sellerNameEn,  String sellerNameAr,  String vatNumber,  bool vatRegistered,  String crNumber,  String streetEn,  String streetAr,  String buildingNumber,  String districtEn,  String districtAr,  String cityEn,  String cityAr,  String postalCode,  String country,  String phone,  String email,  String bankName,  String iban,  String termsEn,  String termsAr,  String footerEn,  String footerAr,  double defaultVatRate,  String invoicePrefix,  String receiptPrefix,  String creditPrefix,  String debitPrefix,  String defaultLanguage,  bool zatcaPhase2Enabled, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _InvoiceProfile():
return $default(_that.sellerNameEn,_that.sellerNameAr,_that.vatNumber,_that.vatRegistered,_that.crNumber,_that.streetEn,_that.streetAr,_that.buildingNumber,_that.districtEn,_that.districtAr,_that.cityEn,_that.cityAr,_that.postalCode,_that.country,_that.phone,_that.email,_that.bankName,_that.iban,_that.termsEn,_that.termsAr,_that.footerEn,_that.footerAr,_that.defaultVatRate,_that.invoicePrefix,_that.receiptPrefix,_that.creditPrefix,_that.debitPrefix,_that.defaultLanguage,_that.zatcaPhase2Enabled,_that.updatedAt);case _:
  throw StateError('Unexpected subclass');

}
}
/// A variant of `when` that fallback to returning `null`
///
/// It is equivalent to doing:
/// ```dart
/// switch (sealedClass) {
///   case Subclass(:final field):
///     return ...;
///   case _:
///     return null;
/// }
/// ```

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String sellerNameEn,  String sellerNameAr,  String vatNumber,  bool vatRegistered,  String crNumber,  String streetEn,  String streetAr,  String buildingNumber,  String districtEn,  String districtAr,  String cityEn,  String cityAr,  String postalCode,  String country,  String phone,  String email,  String bankName,  String iban,  String termsEn,  String termsAr,  String footerEn,  String footerAr,  double defaultVatRate,  String invoicePrefix,  String receiptPrefix,  String creditPrefix,  String debitPrefix,  String defaultLanguage,  bool zatcaPhase2Enabled, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _InvoiceProfile() when $default != null:
return $default(_that.sellerNameEn,_that.sellerNameAr,_that.vatNumber,_that.vatRegistered,_that.crNumber,_that.streetEn,_that.streetAr,_that.buildingNumber,_that.districtEn,_that.districtAr,_that.cityEn,_that.cityAr,_that.postalCode,_that.country,_that.phone,_that.email,_that.bankName,_that.iban,_that.termsEn,_that.termsAr,_that.footerEn,_that.footerAr,_that.defaultVatRate,_that.invoicePrefix,_that.receiptPrefix,_that.creditPrefix,_that.debitPrefix,_that.defaultLanguage,_that.zatcaPhase2Enabled,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InvoiceProfile implements InvoiceProfile {
  const _InvoiceProfile({this.sellerNameEn = '', this.sellerNameAr = '', this.vatNumber = '', this.vatRegistered = false, this.crNumber = '', this.streetEn = '', this.streetAr = '', this.buildingNumber = '', this.districtEn = '', this.districtAr = '', this.cityEn = '', this.cityAr = '', this.postalCode = '', this.country = 'SA', this.phone = '', this.email = '', this.bankName = '', this.iban = '', this.termsEn = '', this.termsAr = '', this.footerEn = '', this.footerAr = '', this.defaultVatRate = 15.0, this.invoicePrefix = 'INV', this.receiptPrefix = 'RCT', this.creditPrefix = 'CN', this.debitPrefix = 'DN', this.defaultLanguage = 'ar', this.zatcaPhase2Enabled = false, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt});
  factory _InvoiceProfile.fromJson(Map<String, dynamic> json) => _$InvoiceProfileFromJson(json);

@override@JsonKey() final  String sellerNameEn;
@override@JsonKey() final  String sellerNameAr;
/// '' or 15 digits starting and ending with 3.
@override@JsonKey() final  String vatNumber;
@override@JsonKey() final  bool vatRegistered;
@override@JsonKey() final  String crNumber;
@override@JsonKey() final  String streetEn;
@override@JsonKey() final  String streetAr;
/// 4 digits.
@override@JsonKey() final  String buildingNumber;
@override@JsonKey() final  String districtEn;
@override@JsonKey() final  String districtAr;
@override@JsonKey() final  String cityEn;
@override@JsonKey() final  String cityAr;
/// 5 digits.
@override@JsonKey() final  String postalCode;
@override@JsonKey() final  String country;
@override@JsonKey() final  String phone;
@override@JsonKey() final  String email;
@override@JsonKey() final  String bankName;
@override@JsonKey() final  String iban;
@override@JsonKey() final  String termsEn;
@override@JsonKey() final  String termsAr;
@override@JsonKey() final  String footerEn;
@override@JsonKey() final  String footerAr;
@override@JsonKey() final  double defaultVatRate;
@override@JsonKey() final  String invoicePrefix;
@override@JsonKey() final  String receiptPrefix;
@override@JsonKey() final  String creditPrefix;
@override@JsonKey() final  String debitPrefix;
/// 'ar' | 'ur'.
@override@JsonKey() final  String defaultLanguage;
/// Reserved for ZATCA phase 2 integration.
@override@JsonKey() final  bool zatcaPhase2Enabled;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;

/// Create a copy of InvoiceProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoiceProfileCopyWith<_InvoiceProfile> get copyWith => __$InvoiceProfileCopyWithImpl<_InvoiceProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvoiceProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvoiceProfile&&(identical(other.sellerNameEn, sellerNameEn) || other.sellerNameEn == sellerNameEn)&&(identical(other.sellerNameAr, sellerNameAr) || other.sellerNameAr == sellerNameAr)&&(identical(other.vatNumber, vatNumber) || other.vatNumber == vatNumber)&&(identical(other.vatRegistered, vatRegistered) || other.vatRegistered == vatRegistered)&&(identical(other.crNumber, crNumber) || other.crNumber == crNumber)&&(identical(other.streetEn, streetEn) || other.streetEn == streetEn)&&(identical(other.streetAr, streetAr) || other.streetAr == streetAr)&&(identical(other.buildingNumber, buildingNumber) || other.buildingNumber == buildingNumber)&&(identical(other.districtEn, districtEn) || other.districtEn == districtEn)&&(identical(other.districtAr, districtAr) || other.districtAr == districtAr)&&(identical(other.cityEn, cityEn) || other.cityEn == cityEn)&&(identical(other.cityAr, cityAr) || other.cityAr == cityAr)&&(identical(other.postalCode, postalCode) || other.postalCode == postalCode)&&(identical(other.country, country) || other.country == country)&&(identical(other.phone, phone) || other.phone == phone)&&(identical(other.email, email) || other.email == email)&&(identical(other.bankName, bankName) || other.bankName == bankName)&&(identical(other.iban, iban) || other.iban == iban)&&(identical(other.termsEn, termsEn) || other.termsEn == termsEn)&&(identical(other.termsAr, termsAr) || other.termsAr == termsAr)&&(identical(other.footerEn, footerEn) || other.footerEn == footerEn)&&(identical(other.footerAr, footerAr) || other.footerAr == footerAr)&&(identical(other.defaultVatRate, defaultVatRate) || other.defaultVatRate == defaultVatRate)&&(identical(other.invoicePrefix, invoicePrefix) || other.invoicePrefix == invoicePrefix)&&(identical(other.receiptPrefix, receiptPrefix) || other.receiptPrefix == receiptPrefix)&&(identical(other.creditPrefix, creditPrefix) || other.creditPrefix == creditPrefix)&&(identical(other.debitPrefix, debitPrefix) || other.debitPrefix == debitPrefix)&&(identical(other.defaultLanguage, defaultLanguage) || other.defaultLanguage == defaultLanguage)&&(identical(other.zatcaPhase2Enabled, zatcaPhase2Enabled) || other.zatcaPhase2Enabled == zatcaPhase2Enabled)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,sellerNameEn,sellerNameAr,vatNumber,vatRegistered,crNumber,streetEn,streetAr,buildingNumber,districtEn,districtAr,cityEn,cityAr,postalCode,country,phone,email,bankName,iban,termsEn,termsAr,footerEn,footerAr,defaultVatRate,invoicePrefix,receiptPrefix,creditPrefix,debitPrefix,defaultLanguage,zatcaPhase2Enabled,updatedAt]);
}

@override
String toString() {
    return 'InvoiceProfile(sellerNameEn: $sellerNameEn, sellerNameAr: $sellerNameAr, vatNumber: $vatNumber, vatRegistered: $vatRegistered, crNumber: $crNumber, streetEn: $streetEn, streetAr: $streetAr, buildingNumber: $buildingNumber, districtEn: $districtEn, districtAr: $districtAr, cityEn: $cityEn, cityAr: $cityAr, postalCode: $postalCode, country: $country, phone: $phone, email: $email, bankName: $bankName, iban: $iban, termsEn: $termsEn, termsAr: $termsAr, footerEn: $footerEn, footerAr: $footerAr, defaultVatRate: $defaultVatRate, invoicePrefix: $invoicePrefix, receiptPrefix: $receiptPrefix, creditPrefix: $creditPrefix, debitPrefix: $debitPrefix, defaultLanguage: $defaultLanguage, zatcaPhase2Enabled: $zatcaPhase2Enabled, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$InvoiceProfileCopyWith<$Res> implements $InvoiceProfileCopyWith<$Res> {
  factory _$InvoiceProfileCopyWith(_InvoiceProfile value, $Res Function(_InvoiceProfile) _then) = __$InvoiceProfileCopyWithImpl;
@override @useResult
$Res call({
 String sellerNameEn, String sellerNameAr, String vatNumber, bool vatRegistered, String crNumber, String streetEn, String streetAr, String buildingNumber, String districtEn, String districtAr, String cityEn, String cityAr, String postalCode, String country, String phone, String email, String bankName, String iban, String termsEn, String termsAr, String footerEn, String footerAr, double defaultVatRate, String invoicePrefix, String receiptPrefix, String creditPrefix, String debitPrefix, String defaultLanguage, bool zatcaPhase2Enabled,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class __$InvoiceProfileCopyWithImpl<$Res>
    implements _$InvoiceProfileCopyWith<$Res> {
  __$InvoiceProfileCopyWithImpl(this._self, this._then);

  final _InvoiceProfile _self;
  final $Res Function(_InvoiceProfile) _then;

/// Create a copy of InvoiceProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? sellerNameEn = null,Object? sellerNameAr = null,Object? vatNumber = null,Object? vatRegistered = null,Object? crNumber = null,Object? streetEn = null,Object? streetAr = null,Object? buildingNumber = null,Object? districtEn = null,Object? districtAr = null,Object? cityEn = null,Object? cityAr = null,Object? postalCode = null,Object? country = null,Object? phone = null,Object? email = null,Object? bankName = null,Object? iban = null,Object? termsEn = null,Object? termsAr = null,Object? footerEn = null,Object? footerAr = null,Object? defaultVatRate = null,Object? invoicePrefix = null,Object? receiptPrefix = null,Object? creditPrefix = null,Object? debitPrefix = null,Object? defaultLanguage = null,Object? zatcaPhase2Enabled = null,Object? updatedAt = freezed,}) {
  return _then(_InvoiceProfile(
sellerNameEn: null == sellerNameEn ? _self.sellerNameEn : sellerNameEn // ignore: cast_nullable_to_non_nullable
as String,sellerNameAr: null == sellerNameAr ? _self.sellerNameAr : sellerNameAr // ignore: cast_nullable_to_non_nullable
as String,vatNumber: null == vatNumber ? _self.vatNumber : vatNumber // ignore: cast_nullable_to_non_nullable
as String,vatRegistered: null == vatRegistered ? _self.vatRegistered : vatRegistered // ignore: cast_nullable_to_non_nullable
as bool,crNumber: null == crNumber ? _self.crNumber : crNumber // ignore: cast_nullable_to_non_nullable
as String,streetEn: null == streetEn ? _self.streetEn : streetEn // ignore: cast_nullable_to_non_nullable
as String,streetAr: null == streetAr ? _self.streetAr : streetAr // ignore: cast_nullable_to_non_nullable
as String,buildingNumber: null == buildingNumber ? _self.buildingNumber : buildingNumber // ignore: cast_nullable_to_non_nullable
as String,districtEn: null == districtEn ? _self.districtEn : districtEn // ignore: cast_nullable_to_non_nullable
as String,districtAr: null == districtAr ? _self.districtAr : districtAr // ignore: cast_nullable_to_non_nullable
as String,cityEn: null == cityEn ? _self.cityEn : cityEn // ignore: cast_nullable_to_non_nullable
as String,cityAr: null == cityAr ? _self.cityAr : cityAr // ignore: cast_nullable_to_non_nullable
as String,postalCode: null == postalCode ? _self.postalCode : postalCode // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,phone: null == phone ? _self.phone : phone // ignore: cast_nullable_to_non_nullable
as String,email: null == email ? _self.email : email // ignore: cast_nullable_to_non_nullable
as String,bankName: null == bankName ? _self.bankName : bankName // ignore: cast_nullable_to_non_nullable
as String,iban: null == iban ? _self.iban : iban // ignore: cast_nullable_to_non_nullable
as String,termsEn: null == termsEn ? _self.termsEn : termsEn // ignore: cast_nullable_to_non_nullable
as String,termsAr: null == termsAr ? _self.termsAr : termsAr // ignore: cast_nullable_to_non_nullable
as String,footerEn: null == footerEn ? _self.footerEn : footerEn // ignore: cast_nullable_to_non_nullable
as String,footerAr: null == footerAr ? _self.footerAr : footerAr // ignore: cast_nullable_to_non_nullable
as String,defaultVatRate: null == defaultVatRate ? _self.defaultVatRate : defaultVatRate // ignore: cast_nullable_to_non_nullable
as double,invoicePrefix: null == invoicePrefix ? _self.invoicePrefix : invoicePrefix // ignore: cast_nullable_to_non_nullable
as String,receiptPrefix: null == receiptPrefix ? _self.receiptPrefix : receiptPrefix // ignore: cast_nullable_to_non_nullable
as String,creditPrefix: null == creditPrefix ? _self.creditPrefix : creditPrefix // ignore: cast_nullable_to_non_nullable
as String,debitPrefix: null == debitPrefix ? _self.debitPrefix : debitPrefix // ignore: cast_nullable_to_non_nullable
as String,defaultLanguage: null == defaultLanguage ? _self.defaultLanguage : defaultLanguage // ignore: cast_nullable_to_non_nullable
as String,zatcaPhase2Enabled: null == zatcaPhase2Enabled ? _self.zatcaPhase2Enabled : zatcaPhase2Enabled // ignore: cast_nullable_to_non_nullable
as bool,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
