// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_line.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InvoiceLine {

 String get description; String get descriptionAr;/// Must be greater than zero.
 double get quantity; String get unit; double get unitPrice; double get discount; double get vatRate;/// ZATCA category: 'S' standard, 'Z' zero-rated, 'E' exempt, 'O' outside.
 String get vatCategory; String get exemptionReason;
/// Create a copy of InvoiceLine
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceLineCopyWith<InvoiceLine> get copyWith => _$InvoiceLineCopyWithImpl<InvoiceLine>(this as InvoiceLine, _$identity);

  /// Serializes this InvoiceLine to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InvoiceLine;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceLine&&(identical(other.description, _this.description) || other.description == _this.description)&&(identical(other.descriptionAr, _this.descriptionAr) || other.descriptionAr == _this.descriptionAr)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity)&&(identical(other.unit, _this.unit) || other.unit == _this.unit)&&(identical(other.unitPrice, _this.unitPrice) || other.unitPrice == _this.unitPrice)&&(identical(other.discount, _this.discount) || other.discount == _this.discount)&&(identical(other.vatRate, _this.vatRate) || other.vatRate == _this.vatRate)&&(identical(other.vatCategory, _this.vatCategory) || other.vatCategory == _this.vatCategory)&&(identical(other.exemptionReason, _this.exemptionReason) || other.exemptionReason == _this.exemptionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvoiceLine;
  return Object.hash(runtimeType,_this.description,_this.descriptionAr,_this.quantity,_this.unit,_this.unitPrice,_this.discount,_this.vatRate,_this.vatCategory,_this.exemptionReason);
}

@override
String toString() {
  final _this = this as InvoiceLine;
  return 'InvoiceLine(description: ${_this.description}, descriptionAr: ${_this.descriptionAr}, quantity: ${_this.quantity}, unit: ${_this.unit}, unitPrice: ${_this.unitPrice}, discount: ${_this.discount}, vatRate: ${_this.vatRate}, vatCategory: ${_this.vatCategory}, exemptionReason: ${_this.exemptionReason})';
}


}

/// @nodoc
abstract mixin class $InvoiceLineCopyWith<$Res>  {
  factory $InvoiceLineCopyWith(InvoiceLine value, $Res Function(InvoiceLine) _then) = _$InvoiceLineCopyWithImpl;
@useResult
$Res call({
 String description, String descriptionAr, double quantity, String unit, double unitPrice, double discount, double vatRate, String vatCategory, String exemptionReason
});




}
/// @nodoc
class _$InvoiceLineCopyWithImpl<$Res>
    implements $InvoiceLineCopyWith<$Res> {
  _$InvoiceLineCopyWithImpl(this._self, this._then);

  final InvoiceLine _self;
  final $Res Function(InvoiceLine) _then;

/// Create a copy of InvoiceLine
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? description = null,Object? descriptionAr = null,Object? quantity = null,Object? unit = null,Object? unitPrice = null,Object? discount = null,Object? vatRate = null,Object? vatCategory = null,Object? exemptionReason = null,}) {
  return _then(InvoiceLine(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,descriptionAr: null == descriptionAr ? _self.descriptionAr : descriptionAr // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,vatRate: null == vatRate ? _self.vatRate : vatRate // ignore: cast_nullable_to_non_nullable
as double,vatCategory: null == vatCategory ? _self.vatCategory : vatCategory // ignore: cast_nullable_to_non_nullable
as String,exemptionReason: null == exemptionReason ? _self.exemptionReason : exemptionReason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoiceLine].
extension InvoiceLinePatterns on InvoiceLine {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvoiceLine value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvoiceLine() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvoiceLine value)  $default,){
final _that = this;
switch (_that) {
case _InvoiceLine():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvoiceLine value)?  $default,){
final _that = this;
switch (_that) {
case _InvoiceLine() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String description,  String descriptionAr,  double quantity,  String unit,  double unitPrice,  double discount,  double vatRate,  String vatCategory,  String exemptionReason)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvoiceLine() when $default != null:
return $default(_that.description,_that.descriptionAr,_that.quantity,_that.unit,_that.unitPrice,_that.discount,_that.vatRate,_that.vatCategory,_that.exemptionReason);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String description,  String descriptionAr,  double quantity,  String unit,  double unitPrice,  double discount,  double vatRate,  String vatCategory,  String exemptionReason)  $default,) {final _that = this;
switch (_that) {
case _InvoiceLine():
return $default(_that.description,_that.descriptionAr,_that.quantity,_that.unit,_that.unitPrice,_that.discount,_that.vatRate,_that.vatCategory,_that.exemptionReason);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String description,  String descriptionAr,  double quantity,  String unit,  double unitPrice,  double discount,  double vatRate,  String vatCategory,  String exemptionReason)?  $default,) {final _that = this;
switch (_that) {
case _InvoiceLine() when $default != null:
return $default(_that.description,_that.descriptionAr,_that.quantity,_that.unit,_that.unitPrice,_that.discount,_that.vatRate,_that.vatCategory,_that.exemptionReason);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InvoiceLine implements InvoiceLine {
  const _InvoiceLine({this.description = '', this.descriptionAr = '', this.quantity = 1.0, this.unit = 'unit', this.unitPrice = 0.0, this.discount = 0.0, this.vatRate = 15.0, this.vatCategory = 'S', this.exemptionReason = ''});
  factory _InvoiceLine.fromJson(Map<String, dynamic> json) => _$InvoiceLineFromJson(json);

@override@JsonKey() final  String description;
@override@JsonKey() final  String descriptionAr;
/// Must be greater than zero.
@override@JsonKey() final  double quantity;
@override@JsonKey() final  String unit;
@override@JsonKey() final  double unitPrice;
@override@JsonKey() final  double discount;
@override@JsonKey() final  double vatRate;
/// ZATCA category: 'S' standard, 'Z' zero-rated, 'E' exempt, 'O' outside.
@override@JsonKey() final  String vatCategory;
@override@JsonKey() final  String exemptionReason;

/// Create a copy of InvoiceLine
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoiceLineCopyWith<_InvoiceLine> get copyWith => __$InvoiceLineCopyWithImpl<_InvoiceLine>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvoiceLineToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvoiceLine&&(identical(other.description, description) || other.description == description)&&(identical(other.descriptionAr, descriptionAr) || other.descriptionAr == descriptionAr)&&(identical(other.quantity, quantity) || other.quantity == quantity)&&(identical(other.unit, unit) || other.unit == unit)&&(identical(other.unitPrice, unitPrice) || other.unitPrice == unitPrice)&&(identical(other.discount, discount) || other.discount == discount)&&(identical(other.vatRate, vatRate) || other.vatRate == vatRate)&&(identical(other.vatCategory, vatCategory) || other.vatCategory == vatCategory)&&(identical(other.exemptionReason, exemptionReason) || other.exemptionReason == exemptionReason));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,description,descriptionAr,quantity,unit,unitPrice,discount,vatRate,vatCategory,exemptionReason);
}

@override
String toString() {
    return 'InvoiceLine(description: $description, descriptionAr: $descriptionAr, quantity: $quantity, unit: $unit, unitPrice: $unitPrice, discount: $discount, vatRate: $vatRate, vatCategory: $vatCategory, exemptionReason: $exemptionReason)';
}


}

/// @nodoc
abstract mixin class _$InvoiceLineCopyWith<$Res> implements $InvoiceLineCopyWith<$Res> {
  factory _$InvoiceLineCopyWith(_InvoiceLine value, $Res Function(_InvoiceLine) _then) = __$InvoiceLineCopyWithImpl;
@override @useResult
$Res call({
 String description, String descriptionAr, double quantity, String unit, double unitPrice, double discount, double vatRate, String vatCategory, String exemptionReason
});




}
/// @nodoc
class __$InvoiceLineCopyWithImpl<$Res>
    implements _$InvoiceLineCopyWith<$Res> {
  __$InvoiceLineCopyWithImpl(this._self, this._then);

  final _InvoiceLine _self;
  final $Res Function(_InvoiceLine) _then;

/// Create a copy of InvoiceLine
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? description = null,Object? descriptionAr = null,Object? quantity = null,Object? unit = null,Object? unitPrice = null,Object? discount = null,Object? vatRate = null,Object? vatCategory = null,Object? exemptionReason = null,}) {
  return _then(_InvoiceLine(
description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,descriptionAr: null == descriptionAr ? _self.descriptionAr : descriptionAr // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as double,unit: null == unit ? _self.unit : unit // ignore: cast_nullable_to_non_nullable
as String,unitPrice: null == unitPrice ? _self.unitPrice : unitPrice // ignore: cast_nullable_to_non_nullable
as double,discount: null == discount ? _self.discount : discount // ignore: cast_nullable_to_non_nullable
as double,vatRate: null == vatRate ? _self.vatRate : vatRate // ignore: cast_nullable_to_non_nullable
as double,vatCategory: null == vatCategory ? _self.vatCategory : vatCategory // ignore: cast_nullable_to_non_nullable
as String,exemptionReason: null == exemptionReason ? _self.exemptionReason : exemptionReason // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}

// dart format on
