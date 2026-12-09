// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'job_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AcUnit {

 String get type; int get quantity;
/// Create a copy of AcUnit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AcUnitCopyWith<AcUnit> get copyWith => _$AcUnitCopyWithImpl<AcUnit>(this as AcUnit, _$identity);

  /// Serializes this AcUnit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AcUnit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AcUnit&&(identical(other.type, _this.type) || other.type == _this.type)&&(identical(other.quantity, _this.quantity) || other.quantity == _this.quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AcUnit;
  return Object.hash(runtimeType,_this.type,_this.quantity);
}

@override
String toString() {
  final _this = this as AcUnit;
  return 'AcUnit(type: ${_this.type}, quantity: ${_this.quantity})';
}


}

/// @nodoc
abstract mixin class $AcUnitCopyWith<$Res>  {
  factory $AcUnitCopyWith(AcUnit value, $Res Function(AcUnit) _then) = _$AcUnitCopyWithImpl;
@useResult
$Res call({
 String type, int quantity
});




}
/// @nodoc
class _$AcUnitCopyWithImpl<$Res>
    implements $AcUnitCopyWith<$Res> {
  _$AcUnitCopyWithImpl(this._self, this._then);

  final AcUnit _self;
  final $Res Function(AcUnit) _then;

/// Create a copy of AcUnit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? type = null,Object? quantity = null,}) {
  return _then(AcUnit(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [AcUnit].
extension AcUnitPatterns on AcUnit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AcUnit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AcUnit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AcUnit value)  $default,){
final _that = this;
switch (_that) {
case _AcUnit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AcUnit value)?  $default,){
final _that = this;
switch (_that) {
case _AcUnit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String type,  int quantity)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AcUnit() when $default != null:
return $default(_that.type,_that.quantity);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String type,  int quantity)  $default,) {final _that = this;
switch (_that) {
case _AcUnit():
return $default(_that.type,_that.quantity);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String type,  int quantity)?  $default,) {final _that = this;
switch (_that) {
case _AcUnit() when $default != null:
return $default(_that.type,_that.quantity);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AcUnit implements AcUnit {
  const _AcUnit({required this.type, this.quantity = 1});
  factory _AcUnit.fromJson(Map<String, dynamic> json) => _$AcUnitFromJson(json);

@override final  String type;
@override@JsonKey() final  int quantity;

/// Create a copy of AcUnit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AcUnitCopyWith<_AcUnit> get copyWith => __$AcUnitCopyWithImpl<_AcUnit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AcUnitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AcUnit&&(identical(other.type, type) || other.type == type)&&(identical(other.quantity, quantity) || other.quantity == quantity));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,type,quantity);
}

@override
String toString() {
    return 'AcUnit(type: $type, quantity: $quantity)';
}


}

/// @nodoc
abstract mixin class _$AcUnitCopyWith<$Res> implements $AcUnitCopyWith<$Res> {
  factory _$AcUnitCopyWith(_AcUnit value, $Res Function(_AcUnit) _then) = __$AcUnitCopyWithImpl;
@override @useResult
$Res call({
 String type, int quantity
});




}
/// @nodoc
class __$AcUnitCopyWithImpl<$Res>
    implements _$AcUnitCopyWith<$Res> {
  __$AcUnitCopyWithImpl(this._self, this._then);

  final _AcUnit _self;
  final $Res Function(_AcUnit) _then;

/// Create a copy of AcUnit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? type = null,Object? quantity = null,}) {
  return _then(_AcUnit(
type: null == type ? _self.type : type // ignore: cast_nullable_to_non_nullable
as String,quantity: null == quantity ? _self.quantity : quantity // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$InvoiceCharges {

 bool get acBracket; int get bracketCount; double get bracketAmount; bool get deliveryCharge; double get deliveryAmount; String get deliveryNote;
/// Create a copy of InvoiceCharges
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceChargesCopyWith<InvoiceCharges> get copyWith => _$InvoiceChargesCopyWithImpl<InvoiceCharges>(this as InvoiceCharges, _$identity);

  /// Serializes this InvoiceCharges to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InvoiceCharges;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceCharges&&(identical(other.acBracket, _this.acBracket) || other.acBracket == _this.acBracket)&&(identical(other.bracketCount, _this.bracketCount) || other.bracketCount == _this.bracketCount)&&(identical(other.bracketAmount, _this.bracketAmount) || other.bracketAmount == _this.bracketAmount)&&(identical(other.deliveryCharge, _this.deliveryCharge) || other.deliveryCharge == _this.deliveryCharge)&&(identical(other.deliveryAmount, _this.deliveryAmount) || other.deliveryAmount == _this.deliveryAmount)&&(identical(other.deliveryNote, _this.deliveryNote) || other.deliveryNote == _this.deliveryNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvoiceCharges;
  return Object.hash(runtimeType,_this.acBracket,_this.bracketCount,_this.bracketAmount,_this.deliveryCharge,_this.deliveryAmount,_this.deliveryNote);
}

@override
String toString() {
  final _this = this as InvoiceCharges;
  return 'InvoiceCharges(acBracket: ${_this.acBracket}, bracketCount: ${_this.bracketCount}, bracketAmount: ${_this.bracketAmount}, deliveryCharge: ${_this.deliveryCharge}, deliveryAmount: ${_this.deliveryAmount}, deliveryNote: ${_this.deliveryNote})';
}


}

/// @nodoc
abstract mixin class $InvoiceChargesCopyWith<$Res>  {
  factory $InvoiceChargesCopyWith(InvoiceCharges value, $Res Function(InvoiceCharges) _then) = _$InvoiceChargesCopyWithImpl;
@useResult
$Res call({
 bool acBracket, int bracketCount, double bracketAmount, bool deliveryCharge, double deliveryAmount, String deliveryNote
});




}
/// @nodoc
class _$InvoiceChargesCopyWithImpl<$Res>
    implements $InvoiceChargesCopyWith<$Res> {
  _$InvoiceChargesCopyWithImpl(this._self, this._then);

  final InvoiceCharges _self;
  final $Res Function(InvoiceCharges) _then;

/// Create a copy of InvoiceCharges
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? acBracket = null,Object? bracketCount = null,Object? bracketAmount = null,Object? deliveryCharge = null,Object? deliveryAmount = null,Object? deliveryNote = null,}) {
  return _then(InvoiceCharges(
acBracket: null == acBracket ? _self.acBracket : acBracket // ignore: cast_nullable_to_non_nullable
as bool,bracketCount: null == bracketCount ? _self.bracketCount : bracketCount // ignore: cast_nullable_to_non_nullable
as int,bracketAmount: null == bracketAmount ? _self.bracketAmount : bracketAmount // ignore: cast_nullable_to_non_nullable
as double,deliveryCharge: null == deliveryCharge ? _self.deliveryCharge : deliveryCharge // ignore: cast_nullable_to_non_nullable
as bool,deliveryAmount: null == deliveryAmount ? _self.deliveryAmount : deliveryAmount // ignore: cast_nullable_to_non_nullable
as double,deliveryNote: null == deliveryNote ? _self.deliveryNote : deliveryNote // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoiceCharges].
extension InvoiceChargesPatterns on InvoiceCharges {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvoiceCharges value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvoiceCharges() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvoiceCharges value)  $default,){
final _that = this;
switch (_that) {
case _InvoiceCharges():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvoiceCharges value)?  $default,){
final _that = this;
switch (_that) {
case _InvoiceCharges() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( bool acBracket,  int bracketCount,  double bracketAmount,  bool deliveryCharge,  double deliveryAmount,  String deliveryNote)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvoiceCharges() when $default != null:
return $default(_that.acBracket,_that.bracketCount,_that.bracketAmount,_that.deliveryCharge,_that.deliveryAmount,_that.deliveryNote);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( bool acBracket,  int bracketCount,  double bracketAmount,  bool deliveryCharge,  double deliveryAmount,  String deliveryNote)  $default,) {final _that = this;
switch (_that) {
case _InvoiceCharges():
return $default(_that.acBracket,_that.bracketCount,_that.bracketAmount,_that.deliveryCharge,_that.deliveryAmount,_that.deliveryNote);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( bool acBracket,  int bracketCount,  double bracketAmount,  bool deliveryCharge,  double deliveryAmount,  String deliveryNote)?  $default,) {final _that = this;
switch (_that) {
case _InvoiceCharges() when $default != null:
return $default(_that.acBracket,_that.bracketCount,_that.bracketAmount,_that.deliveryCharge,_that.deliveryAmount,_that.deliveryNote);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InvoiceCharges implements InvoiceCharges {
  const _InvoiceCharges({this.acBracket = false, this.bracketCount = 0, this.bracketAmount = 0.0, this.deliveryCharge = false, this.deliveryAmount = 0.0, this.deliveryNote = ''});
  factory _InvoiceCharges.fromJson(Map<String, dynamic> json) => _$InvoiceChargesFromJson(json);

@override@JsonKey() final  bool acBracket;
@override@JsonKey() final  int bracketCount;
@override@JsonKey() final  double bracketAmount;
@override@JsonKey() final  bool deliveryCharge;
@override@JsonKey() final  double deliveryAmount;
@override@JsonKey() final  String deliveryNote;

/// Create a copy of InvoiceCharges
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoiceChargesCopyWith<_InvoiceCharges> get copyWith => __$InvoiceChargesCopyWithImpl<_InvoiceCharges>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvoiceChargesToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvoiceCharges&&(identical(other.acBracket, acBracket) || other.acBracket == acBracket)&&(identical(other.bracketCount, bracketCount) || other.bracketCount == bracketCount)&&(identical(other.bracketAmount, bracketAmount) || other.bracketAmount == bracketAmount)&&(identical(other.deliveryCharge, deliveryCharge) || other.deliveryCharge == deliveryCharge)&&(identical(other.deliveryAmount, deliveryAmount) || other.deliveryAmount == deliveryAmount)&&(identical(other.deliveryNote, deliveryNote) || other.deliveryNote == deliveryNote));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,acBracket,bracketCount,bracketAmount,deliveryCharge,deliveryAmount,deliveryNote);
}

@override
String toString() {
    return 'InvoiceCharges(acBracket: $acBracket, bracketCount: $bracketCount, bracketAmount: $bracketAmount, deliveryCharge: $deliveryCharge, deliveryAmount: $deliveryAmount, deliveryNote: $deliveryNote)';
}


}

/// @nodoc
abstract mixin class _$InvoiceChargesCopyWith<$Res> implements $InvoiceChargesCopyWith<$Res> {
  factory _$InvoiceChargesCopyWith(_InvoiceCharges value, $Res Function(_InvoiceCharges) _then) = __$InvoiceChargesCopyWithImpl;
@override @useResult
$Res call({
 bool acBracket, int bracketCount, double bracketAmount, bool deliveryCharge, double deliveryAmount, String deliveryNote
});




}
/// @nodoc
class __$InvoiceChargesCopyWithImpl<$Res>
    implements _$InvoiceChargesCopyWith<$Res> {
  __$InvoiceChargesCopyWithImpl(this._self, this._then);

  final _InvoiceCharges _self;
  final $Res Function(_InvoiceCharges) _then;

/// Create a copy of InvoiceCharges
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? acBracket = null,Object? bracketCount = null,Object? bracketAmount = null,Object? deliveryCharge = null,Object? deliveryAmount = null,Object? deliveryNote = null,}) {
  return _then(_InvoiceCharges(
acBracket: null == acBracket ? _self.acBracket : acBracket // ignore: cast_nullable_to_non_nullable
as bool,bracketCount: null == bracketCount ? _self.bracketCount : bracketCount // ignore: cast_nullable_to_non_nullable
as int,bracketAmount: null == bracketAmount ? _self.bracketAmount : bracketAmount // ignore: cast_nullable_to_non_nullable
as double,deliveryCharge: null == deliveryCharge ? _self.deliveryCharge : deliveryCharge // ignore: cast_nullable_to_non_nullable
as bool,deliveryAmount: null == deliveryAmount ? _self.deliveryAmount : deliveryAmount // ignore: cast_nullable_to_non_nullable
as double,deliveryNote: null == deliveryNote ? _self.deliveryNote : deliveryNote // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$JobVisit {

@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get at; String get technicianId; String get technicianName;/// 'install' | 'maintenance' | 'followup'.
 String get kind; int get unitsDone; String get note;
/// Create a copy of JobVisit
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobVisitCopyWith<JobVisit> get copyWith => _$JobVisitCopyWithImpl<JobVisit>(this as JobVisit, _$identity);

  /// Serializes this JobVisit to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JobVisit;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobVisit&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.technicianId, _this.technicianId) || other.technicianId == _this.technicianId)&&(identical(other.technicianName, _this.technicianName) || other.technicianName == _this.technicianName)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.unitsDone, _this.unitsDone) || other.unitsDone == _this.unitsDone)&&(identical(other.note, _this.note) || other.note == _this.note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JobVisit;
  return Object.hash(runtimeType,_this.at,_this.technicianId,_this.technicianName,_this.kind,_this.unitsDone,_this.note);
}

@override
String toString() {
  final _this = this as JobVisit;
  return 'JobVisit(at: ${_this.at}, technicianId: ${_this.technicianId}, technicianName: ${_this.technicianName}, kind: ${_this.kind}, unitsDone: ${_this.unitsDone}, note: ${_this.note})';
}


}

/// @nodoc
abstract mixin class $JobVisitCopyWith<$Res>  {
  factory $JobVisitCopyWith(JobVisit value, $Res Function(JobVisit) _then) = _$JobVisitCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? at, String technicianId, String technicianName, String kind, int unitsDone, String note
});




}
/// @nodoc
class _$JobVisitCopyWithImpl<$Res>
    implements $JobVisitCopyWith<$Res> {
  _$JobVisitCopyWithImpl(this._self, this._then);

  final JobVisit _self;
  final $Res Function(JobVisit) _then;

/// Create a copy of JobVisit
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? at = freezed,Object? technicianId = null,Object? technicianName = null,Object? kind = null,Object? unitsDone = null,Object? note = null,}) {
  return _then(JobVisit(
at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,unitsDone: null == unitsDone ? _self.unitsDone : unitsDone // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [JobVisit].
extension JobVisitPatterns on JobVisit {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobVisit value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobVisit() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobVisit value)  $default,){
final _that = this;
switch (_that) {
case _JobVisit():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobVisit value)?  $default,){
final _that = this;
switch (_that) {
case _JobVisit() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? at,  String technicianId,  String technicianName,  String kind,  int unitsDone,  String note)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobVisit() when $default != null:
return $default(_that.at,_that.technicianId,_that.technicianName,_that.kind,_that.unitsDone,_that.note);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? at,  String technicianId,  String technicianName,  String kind,  int unitsDone,  String note)  $default,) {final _that = this;
switch (_that) {
case _JobVisit():
return $default(_that.at,_that.technicianId,_that.technicianName,_that.kind,_that.unitsDone,_that.note);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? at,  String technicianId,  String technicianName,  String kind,  int unitsDone,  String note)?  $default,) {final _that = this;
switch (_that) {
case _JobVisit() when $default != null:
return $default(_that.at,_that.technicianId,_that.technicianName,_that.kind,_that.unitsDone,_that.note);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _JobVisit implements JobVisit {
  const _JobVisit({@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.at, this.technicianId = '', this.technicianName = '', this.kind = 'install', this.unitsDone = 0, this.note = ''});
  factory _JobVisit.fromJson(Map<String, dynamic> json) => _$JobVisitFromJson(json);

@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? at;
@override@JsonKey() final  String technicianId;
@override@JsonKey() final  String technicianName;
/// 'install' | 'maintenance' | 'followup'.
@override@JsonKey() final  String kind;
@override@JsonKey() final  int unitsDone;
@override@JsonKey() final  String note;

/// Create a copy of JobVisit
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobVisitCopyWith<_JobVisit> get copyWith => __$JobVisitCopyWithImpl<_JobVisit>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JobVisitToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobVisit&&(identical(other.at, at) || other.at == at)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.technicianName, technicianName) || other.technicianName == technicianName)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.unitsDone, unitsDone) || other.unitsDone == unitsDone)&&(identical(other.note, note) || other.note == note));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,at,technicianId,technicianName,kind,unitsDone,note);
}

@override
String toString() {
    return 'JobVisit(at: $at, technicianId: $technicianId, technicianName: $technicianName, kind: $kind, unitsDone: $unitsDone, note: $note)';
}


}

/// @nodoc
abstract mixin class _$JobVisitCopyWith<$Res> implements $JobVisitCopyWith<$Res> {
  factory _$JobVisitCopyWith(_JobVisit value, $Res Function(_JobVisit) _then) = __$JobVisitCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? at, String technicianId, String technicianName, String kind, int unitsDone, String note
});




}
/// @nodoc
class __$JobVisitCopyWithImpl<$Res>
    implements _$JobVisitCopyWith<$Res> {
  __$JobVisitCopyWithImpl(this._self, this._then);

  final _JobVisit _self;
  final $Res Function(_JobVisit) _then;

/// Create a copy of JobVisit
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = freezed,Object? technicianId = null,Object? technicianName = null,Object? kind = null,Object? unitsDone = null,Object? note = null,}) {
  return _then(_JobVisit(
at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as String,unitsDone: null == unitsDone ? _self.unitsDone : unitsDone // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TechnicianAssignmentEntry {

@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get at; String get fromTechnicianId; String get fromTechnicianName; String get toTechnicianId; String get toTechnicianName;
/// Create a copy of TechnicianAssignmentEntry
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TechnicianAssignmentEntryCopyWith<TechnicianAssignmentEntry> get copyWith => _$TechnicianAssignmentEntryCopyWithImpl<TechnicianAssignmentEntry>(this as TechnicianAssignmentEntry, _$identity);

  /// Serializes this TechnicianAssignmentEntry to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TechnicianAssignmentEntry;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TechnicianAssignmentEntry&&(identical(other.at, _this.at) || other.at == _this.at)&&(identical(other.fromTechnicianId, _this.fromTechnicianId) || other.fromTechnicianId == _this.fromTechnicianId)&&(identical(other.fromTechnicianName, _this.fromTechnicianName) || other.fromTechnicianName == _this.fromTechnicianName)&&(identical(other.toTechnicianId, _this.toTechnicianId) || other.toTechnicianId == _this.toTechnicianId)&&(identical(other.toTechnicianName, _this.toTechnicianName) || other.toTechnicianName == _this.toTechnicianName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TechnicianAssignmentEntry;
  return Object.hash(runtimeType,_this.at,_this.fromTechnicianId,_this.fromTechnicianName,_this.toTechnicianId,_this.toTechnicianName);
}

@override
String toString() {
  final _this = this as TechnicianAssignmentEntry;
  return 'TechnicianAssignmentEntry(at: ${_this.at}, fromTechnicianId: ${_this.fromTechnicianId}, fromTechnicianName: ${_this.fromTechnicianName}, toTechnicianId: ${_this.toTechnicianId}, toTechnicianName: ${_this.toTechnicianName})';
}


}

/// @nodoc
abstract mixin class $TechnicianAssignmentEntryCopyWith<$Res>  {
  factory $TechnicianAssignmentEntryCopyWith(TechnicianAssignmentEntry value, $Res Function(TechnicianAssignmentEntry) _then) = _$TechnicianAssignmentEntryCopyWithImpl;
@useResult
$Res call({
@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? at, String fromTechnicianId, String fromTechnicianName, String toTechnicianId, String toTechnicianName
});




}
/// @nodoc
class _$TechnicianAssignmentEntryCopyWithImpl<$Res>
    implements $TechnicianAssignmentEntryCopyWith<$Res> {
  _$TechnicianAssignmentEntryCopyWithImpl(this._self, this._then);

  final TechnicianAssignmentEntry _self;
  final $Res Function(TechnicianAssignmentEntry) _then;

/// Create a copy of TechnicianAssignmentEntry
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? at = freezed,Object? fromTechnicianId = null,Object? fromTechnicianName = null,Object? toTechnicianId = null,Object? toTechnicianName = null,}) {
  return _then(TechnicianAssignmentEntry(
at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,fromTechnicianId: null == fromTechnicianId ? _self.fromTechnicianId : fromTechnicianId // ignore: cast_nullable_to_non_nullable
as String,fromTechnicianName: null == fromTechnicianName ? _self.fromTechnicianName : fromTechnicianName // ignore: cast_nullable_to_non_nullable
as String,toTechnicianId: null == toTechnicianId ? _self.toTechnicianId : toTechnicianId // ignore: cast_nullable_to_non_nullable
as String,toTechnicianName: null == toTechnicianName ? _self.toTechnicianName : toTechnicianName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}

}


/// Adds pattern-matching-related methods to [TechnicianAssignmentEntry].
extension TechnicianAssignmentEntryPatterns on TechnicianAssignmentEntry {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TechnicianAssignmentEntry value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TechnicianAssignmentEntry() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TechnicianAssignmentEntry value)  $default,){
final _that = this;
switch (_that) {
case _TechnicianAssignmentEntry():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TechnicianAssignmentEntry value)?  $default,){
final _that = this;
switch (_that) {
case _TechnicianAssignmentEntry() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function(@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? at,  String fromTechnicianId,  String fromTechnicianName,  String toTechnicianId,  String toTechnicianName)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TechnicianAssignmentEntry() when $default != null:
return $default(_that.at,_that.fromTechnicianId,_that.fromTechnicianName,_that.toTechnicianId,_that.toTechnicianName);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function(@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? at,  String fromTechnicianId,  String fromTechnicianName,  String toTechnicianId,  String toTechnicianName)  $default,) {final _that = this;
switch (_that) {
case _TechnicianAssignmentEntry():
return $default(_that.at,_that.fromTechnicianId,_that.fromTechnicianName,_that.toTechnicianId,_that.toTechnicianName);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function(@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? at,  String fromTechnicianId,  String fromTechnicianName,  String toTechnicianId,  String toTechnicianName)?  $default,) {final _that = this;
switch (_that) {
case _TechnicianAssignmentEntry() when $default != null:
return $default(_that.at,_that.fromTechnicianId,_that.fromTechnicianName,_that.toTechnicianId,_that.toTechnicianName);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TechnicianAssignmentEntry implements TechnicianAssignmentEntry {
  const _TechnicianAssignmentEntry({@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.at, this.fromTechnicianId = '', this.fromTechnicianName = '', this.toTechnicianId = '', this.toTechnicianName = ''});
  factory _TechnicianAssignmentEntry.fromJson(Map<String, dynamic> json) => _$TechnicianAssignmentEntryFromJson(json);

@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? at;
@override@JsonKey() final  String fromTechnicianId;
@override@JsonKey() final  String fromTechnicianName;
@override@JsonKey() final  String toTechnicianId;
@override@JsonKey() final  String toTechnicianName;

/// Create a copy of TechnicianAssignmentEntry
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TechnicianAssignmentEntryCopyWith<_TechnicianAssignmentEntry> get copyWith => __$TechnicianAssignmentEntryCopyWithImpl<_TechnicianAssignmentEntry>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TechnicianAssignmentEntryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TechnicianAssignmentEntry&&(identical(other.at, at) || other.at == at)&&(identical(other.fromTechnicianId, fromTechnicianId) || other.fromTechnicianId == fromTechnicianId)&&(identical(other.fromTechnicianName, fromTechnicianName) || other.fromTechnicianName == fromTechnicianName)&&(identical(other.toTechnicianId, toTechnicianId) || other.toTechnicianId == toTechnicianId)&&(identical(other.toTechnicianName, toTechnicianName) || other.toTechnicianName == toTechnicianName));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,at,fromTechnicianId,fromTechnicianName,toTechnicianId,toTechnicianName);
}

@override
String toString() {
    return 'TechnicianAssignmentEntry(at: $at, fromTechnicianId: $fromTechnicianId, fromTechnicianName: $fromTechnicianName, toTechnicianId: $toTechnicianId, toTechnicianName: $toTechnicianName)';
}


}

/// @nodoc
abstract mixin class _$TechnicianAssignmentEntryCopyWith<$Res> implements $TechnicianAssignmentEntryCopyWith<$Res> {
  factory _$TechnicianAssignmentEntryCopyWith(_TechnicianAssignmentEntry value, $Res Function(_TechnicianAssignmentEntry) _then) = __$TechnicianAssignmentEntryCopyWithImpl;
@override @useResult
$Res call({
@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? at, String fromTechnicianId, String fromTechnicianName, String toTechnicianId, String toTechnicianName
});




}
/// @nodoc
class __$TechnicianAssignmentEntryCopyWithImpl<$Res>
    implements _$TechnicianAssignmentEntryCopyWith<$Res> {
  __$TechnicianAssignmentEntryCopyWithImpl(this._self, this._then);

  final _TechnicianAssignmentEntry _self;
  final $Res Function(_TechnicianAssignmentEntry) _then;

/// Create a copy of TechnicianAssignmentEntry
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? at = freezed,Object? fromTechnicianId = null,Object? fromTechnicianName = null,Object? toTechnicianId = null,Object? toTechnicianName = null,}) {
  return _then(_TechnicianAssignmentEntry(
at: freezed == at ? _self.at : at // ignore: cast_nullable_to_non_nullable
as DateTime?,fromTechnicianId: null == fromTechnicianId ? _self.fromTechnicianId : fromTechnicianId // ignore: cast_nullable_to_non_nullable
as String,fromTechnicianName: null == fromTechnicianName ? _self.fromTechnicianName : fromTechnicianName // ignore: cast_nullable_to_non_nullable
as String,toTechnicianId: null == toTechnicianId ? _self.toTechnicianId : toTechnicianId // ignore: cast_nullable_to_non_nullable
as String,toTechnicianName: null == toTechnicianName ? _self.toTechnicianName : toTechnicianName // ignore: cast_nullable_to_non_nullable
as String,
  ));
}


}


/// @nodoc
mixin _$TechnicianShare {

 String get technicianId; String get technicianName; String get technicianPhone; List<AcUnit> get units; int get bracketCount;
/// Create a copy of TechnicianShare
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TechnicianShareCopyWith<TechnicianShare> get copyWith => _$TechnicianShareCopyWithImpl<TechnicianShare>(this as TechnicianShare, _$identity);

  /// Serializes this TechnicianShare to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TechnicianShare;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TechnicianShare&&(identical(other.technicianId, _this.technicianId) || other.technicianId == _this.technicianId)&&(identical(other.technicianName, _this.technicianName) || other.technicianName == _this.technicianName)&&(identical(other.technicianPhone, _this.technicianPhone) || other.technicianPhone == _this.technicianPhone)&&const DeepCollectionEquality().equals(other.units, _this.units)&&(identical(other.bracketCount, _this.bracketCount) || other.bracketCount == _this.bracketCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TechnicianShare;
  return Object.hash(runtimeType,_this.technicianId,_this.technicianName,_this.technicianPhone,const DeepCollectionEquality().hash(_this.units),_this.bracketCount);
}

@override
String toString() {
  final _this = this as TechnicianShare;
  return 'TechnicianShare(technicianId: ${_this.technicianId}, technicianName: ${_this.technicianName}, technicianPhone: ${_this.technicianPhone}, units: ${_this.units}, bracketCount: ${_this.bracketCount})';
}


}

/// @nodoc
abstract mixin class $TechnicianShareCopyWith<$Res>  {
  factory $TechnicianShareCopyWith(TechnicianShare value, $Res Function(TechnicianShare) _then) = _$TechnicianShareCopyWithImpl;
@useResult
$Res call({
 String technicianId, String technicianName, String technicianPhone, List<AcUnit> units, int bracketCount
});




}
/// @nodoc
class _$TechnicianShareCopyWithImpl<$Res>
    implements $TechnicianShareCopyWith<$Res> {
  _$TechnicianShareCopyWithImpl(this._self, this._then);

  final TechnicianShare _self;
  final $Res Function(TechnicianShare) _then;

/// Create a copy of TechnicianShare
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? technicianId = null,Object? technicianName = null,Object? technicianPhone = null,Object? units = null,Object? bracketCount = null,}) {
  return _then(TechnicianShare(
technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,technicianPhone: null == technicianPhone ? _self.technicianPhone : technicianPhone // ignore: cast_nullable_to_non_nullable
as String,units: null == units ? _self.units : units // ignore: cast_nullable_to_non_nullable
as List<AcUnit>,bracketCount: null == bracketCount ? _self.bracketCount : bracketCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}

}


/// Adds pattern-matching-related methods to [TechnicianShare].
extension TechnicianSharePatterns on TechnicianShare {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TechnicianShare value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TechnicianShare() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TechnicianShare value)  $default,){
final _that = this;
switch (_that) {
case _TechnicianShare():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TechnicianShare value)?  $default,){
final _that = this;
switch (_that) {
case _TechnicianShare() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String technicianId,  String technicianName,  String technicianPhone,  List<AcUnit> units,  int bracketCount)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TechnicianShare() when $default != null:
return $default(_that.technicianId,_that.technicianName,_that.technicianPhone,_that.units,_that.bracketCount);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String technicianId,  String technicianName,  String technicianPhone,  List<AcUnit> units,  int bracketCount)  $default,) {final _that = this;
switch (_that) {
case _TechnicianShare():
return $default(_that.technicianId,_that.technicianName,_that.technicianPhone,_that.units,_that.bracketCount);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String technicianId,  String technicianName,  String technicianPhone,  List<AcUnit> units,  int bracketCount)?  $default,) {final _that = this;
switch (_that) {
case _TechnicianShare() when $default != null:
return $default(_that.technicianId,_that.technicianName,_that.technicianPhone,_that.units,_that.bracketCount);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _TechnicianShare implements TechnicianShare {
  const _TechnicianShare({this.technicianId = '', this.technicianName = '', this.technicianPhone = '',  List<AcUnit> units = const <AcUnit>[], this.bracketCount = 0}): _units = units;
  factory _TechnicianShare.fromJson(Map<String, dynamic> json) => _$TechnicianShareFromJson(json);

@override@JsonKey() final  String technicianId;
@override@JsonKey() final  String technicianName;
@override@JsonKey() final  String technicianPhone;
 final  List<AcUnit> _units;
@override@JsonKey() List<AcUnit> get units {
  if (_units is EqualUnmodifiableListView) return _units;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_units);
}

@override@JsonKey() final  int bracketCount;

/// Create a copy of TechnicianShare
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TechnicianShareCopyWith<_TechnicianShare> get copyWith => __$TechnicianShareCopyWithImpl<_TechnicianShare>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TechnicianShareToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TechnicianShare&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.technicianName, technicianName) || other.technicianName == technicianName)&&(identical(other.technicianPhone, technicianPhone) || other.technicianPhone == technicianPhone)&&const DeepCollectionEquality().equals(other.units, _units)&&(identical(other.bracketCount, bracketCount) || other.bracketCount == bracketCount));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,technicianId,technicianName,technicianPhone,const DeepCollectionEquality().hash(_units),bracketCount);
}

@override
String toString() {
    return 'TechnicianShare(technicianId: $technicianId, technicianName: $technicianName, technicianPhone: $technicianPhone, units: $units, bracketCount: $bracketCount)';
}


}

/// @nodoc
abstract mixin class _$TechnicianShareCopyWith<$Res> implements $TechnicianShareCopyWith<$Res> {
  factory _$TechnicianShareCopyWith(_TechnicianShare value, $Res Function(_TechnicianShare) _then) = __$TechnicianShareCopyWithImpl;
@override @useResult
$Res call({
 String technicianId, String technicianName, String technicianPhone, List<AcUnit> units, int bracketCount
});




}
/// @nodoc
class __$TechnicianShareCopyWithImpl<$Res>
    implements _$TechnicianShareCopyWith<$Res> {
  __$TechnicianShareCopyWithImpl(this._self, this._then);

  final _TechnicianShare _self;
  final $Res Function(_TechnicianShare) _then;

/// Create a copy of TechnicianShare
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? technicianId = null,Object? technicianName = null,Object? technicianPhone = null,Object? units = null,Object? bracketCount = null,}) {
  return _then(_TechnicianShare(
technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,technicianPhone: null == technicianPhone ? _self.technicianPhone : technicianPhone // ignore: cast_nullable_to_non_nullable
as String,units: null == units ? _self._units : units // ignore: cast_nullable_to_non_nullable
as List<AcUnit>,bracketCount: null == bracketCount ? _self.bracketCount : bracketCount // ignore: cast_nullable_to_non_nullable
as int,
  ));
}


}


/// @nodoc
mixin _$JobModel {

 String get id; String get companyId; String get companyName; String get invoiceNumber; String get clientName; String get clientContact; String get customerCity; String get customerArea;@JsonKey(unknownEnumValue: JobType.installation) JobType get jobType; List<AcUnit> get acUnits; InvoiceCharges? get charges;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get date; String get technicianId; String get technicianName; String get technicianPhone;@JsonKey(unknownEnumValue: JobStatus.open) JobStatus get status;@JsonKey(unknownEnumValue: JobPaymentStatus.unpaid) JobPaymentStatus get paymentStatus;/// Absent on legacy documents: the old aggregate applies to the then
/// assigned technicians. Materialized before any assignment change.
 Map<String, dynamic> get technicianPayouts; Map<String, dynamic> get activeTechnicianPayouts; bool get payoutsVersioned; List<String> get paidTechnicianIds;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get companyReceivedAt; String get companyReceiptReference;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get paidAt; int get unitsPending; String get pendingReason; List<JobVisit> get visits; List<TechnicianAssignmentEntry> get assignmentLog; List<TechnicianShare> get technicianShares; double get expenses; String get expenseNote; String get note; String get sourceDailyInvoiceId; Map<String, dynamic> get importMeta;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;@JsonKey(defaultValue: false) bool get isDeleted;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get deletedAt;
/// Create a copy of JobModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$JobModelCopyWith<JobModel> get copyWith => _$JobModelCopyWithImpl<JobModel>(this as JobModel, _$identity);

  /// Serializes this JobModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as JobModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is JobModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.companyId, _this.companyId) || other.companyId == _this.companyId)&&(identical(other.companyName, _this.companyName) || other.companyName == _this.companyName)&&(identical(other.invoiceNumber, _this.invoiceNumber) || other.invoiceNumber == _this.invoiceNumber)&&(identical(other.clientName, _this.clientName) || other.clientName == _this.clientName)&&(identical(other.clientContact, _this.clientContact) || other.clientContact == _this.clientContact)&&(identical(other.customerCity, _this.customerCity) || other.customerCity == _this.customerCity)&&(identical(other.customerArea, _this.customerArea) || other.customerArea == _this.customerArea)&&(identical(other.jobType, _this.jobType) || other.jobType == _this.jobType)&&const DeepCollectionEquality().equals(other.acUnits, _this.acUnits)&&(identical(other.charges, _this.charges) || other.charges == _this.charges)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.technicianId, _this.technicianId) || other.technicianId == _this.technicianId)&&(identical(other.technicianName, _this.technicianName) || other.technicianName == _this.technicianName)&&(identical(other.technicianPhone, _this.technicianPhone) || other.technicianPhone == _this.technicianPhone)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.paymentStatus, _this.paymentStatus) || other.paymentStatus == _this.paymentStatus)&&const DeepCollectionEquality().equals(other.technicianPayouts, _this.technicianPayouts)&&const DeepCollectionEquality().equals(other.activeTechnicianPayouts, _this.activeTechnicianPayouts)&&(identical(other.payoutsVersioned, _this.payoutsVersioned) || other.payoutsVersioned == _this.payoutsVersioned)&&const DeepCollectionEquality().equals(other.paidTechnicianIds, _this.paidTechnicianIds)&&(identical(other.companyReceivedAt, _this.companyReceivedAt) || other.companyReceivedAt == _this.companyReceivedAt)&&(identical(other.companyReceiptReference, _this.companyReceiptReference) || other.companyReceiptReference == _this.companyReceiptReference)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.unitsPending, _this.unitsPending) || other.unitsPending == _this.unitsPending)&&(identical(other.pendingReason, _this.pendingReason) || other.pendingReason == _this.pendingReason)&&const DeepCollectionEquality().equals(other.visits, _this.visits)&&const DeepCollectionEquality().equals(other.assignmentLog, _this.assignmentLog)&&const DeepCollectionEquality().equals(other.technicianShares, _this.technicianShares)&&(identical(other.expenses, _this.expenses) || other.expenses == _this.expenses)&&(identical(other.expenseNote, _this.expenseNote) || other.expenseNote == _this.expenseNote)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.sourceDailyInvoiceId, _this.sourceDailyInvoiceId) || other.sourceDailyInvoiceId == _this.sourceDailyInvoiceId)&&const DeepCollectionEquality().equals(other.importMeta, _this.importMeta)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as JobModel;
  return Object.hashAll([runtimeType,_this.id,_this.companyId,_this.companyName,_this.invoiceNumber,_this.clientName,_this.clientContact,_this.customerCity,_this.customerArea,_this.jobType,const DeepCollectionEquality().hash(_this.acUnits),_this.charges,_this.date,_this.technicianId,_this.technicianName,_this.technicianPhone,_this.status,_this.paymentStatus,const DeepCollectionEquality().hash(_this.technicianPayouts),const DeepCollectionEquality().hash(_this.activeTechnicianPayouts),_this.payoutsVersioned,const DeepCollectionEquality().hash(_this.paidTechnicianIds),_this.companyReceivedAt,_this.companyReceiptReference,_this.paidAt,_this.unitsPending,_this.pendingReason,const DeepCollectionEquality().hash(_this.visits),const DeepCollectionEquality().hash(_this.assignmentLog),const DeepCollectionEquality().hash(_this.technicianShares),_this.expenses,_this.expenseNote,_this.note,_this.sourceDailyInvoiceId,const DeepCollectionEquality().hash(_this.importMeta),_this.createdAt,_this.updatedAt,_this.isDeleted,_this.deletedAt]);
}

@override
String toString() {
  final _this = this as JobModel;
  return 'JobModel(id: ${_this.id}, companyId: ${_this.companyId}, companyName: ${_this.companyName}, invoiceNumber: ${_this.invoiceNumber}, clientName: ${_this.clientName}, clientContact: ${_this.clientContact}, customerCity: ${_this.customerCity}, customerArea: ${_this.customerArea}, jobType: ${_this.jobType}, acUnits: ${_this.acUnits}, charges: ${_this.charges}, date: ${_this.date}, technicianId: ${_this.technicianId}, technicianName: ${_this.technicianName}, technicianPhone: ${_this.technicianPhone}, status: ${_this.status}, paymentStatus: ${_this.paymentStatus}, technicianPayouts: ${_this.technicianPayouts}, activeTechnicianPayouts: ${_this.activeTechnicianPayouts}, payoutsVersioned: ${_this.payoutsVersioned}, paidTechnicianIds: ${_this.paidTechnicianIds}, companyReceivedAt: ${_this.companyReceivedAt}, companyReceiptReference: ${_this.companyReceiptReference}, paidAt: ${_this.paidAt}, unitsPending: ${_this.unitsPending}, pendingReason: ${_this.pendingReason}, visits: ${_this.visits}, assignmentLog: ${_this.assignmentLog}, technicianShares: ${_this.technicianShares}, expenses: ${_this.expenses}, expenseNote: ${_this.expenseNote}, note: ${_this.note}, sourceDailyInvoiceId: ${_this.sourceDailyInvoiceId}, importMeta: ${_this.importMeta}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, isDeleted: ${_this.isDeleted}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $JobModelCopyWith<$Res>  {
  factory $JobModelCopyWith(JobModel value, $Res Function(JobModel) _then) = _$JobModelCopyWithImpl;
@useResult
$Res call({
 String id, String companyId, String companyName, String invoiceNumber, String clientName, String clientContact, String customerCity, String customerArea,@JsonKey(unknownEnumValue: JobType.installation) JobType jobType, List<AcUnit> acUnits, InvoiceCharges? charges,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? date, String technicianId, String technicianName, String technicianPhone,@JsonKey(unknownEnumValue: JobStatus.open) JobStatus status,@JsonKey(unknownEnumValue: JobPaymentStatus.unpaid) JobPaymentStatus paymentStatus, Map<String, dynamic> technicianPayouts, Map<String, dynamic> activeTechnicianPayouts, bool payoutsVersioned, List<String> paidTechnicianIds,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? companyReceivedAt, String companyReceiptReference,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? paidAt, int unitsPending, String pendingReason, List<JobVisit> visits, List<TechnicianAssignmentEntry> assignmentLog, List<TechnicianShare> technicianShares, double expenses, String expenseNote, String note, String sourceDailyInvoiceId, Map<String, dynamic> importMeta,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? deletedAt
});


$InvoiceChargesCopyWith<$Res>? get charges;

}
/// @nodoc
class _$JobModelCopyWithImpl<$Res>
    implements $JobModelCopyWith<$Res> {
  _$JobModelCopyWithImpl(this._self, this._then);

  final JobModel _self;
  final $Res Function(JobModel) _then;

/// Create a copy of JobModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? invoiceNumber = null,Object? clientName = null,Object? clientContact = null,Object? customerCity = null,Object? customerArea = null,Object? jobType = null,Object? acUnits = null,Object? charges = freezed,Object? date = freezed,Object? technicianId = null,Object? technicianName = null,Object? technicianPhone = null,Object? status = null,Object? paymentStatus = null,Object? technicianPayouts = null,Object? activeTechnicianPayouts = null,Object? payoutsVersioned = null,Object? paidTechnicianIds = null,Object? companyReceivedAt = freezed,Object? companyReceiptReference = null,Object? paidAt = freezed,Object? unitsPending = null,Object? pendingReason = null,Object? visits = null,Object? assignmentLog = null,Object? technicianShares = null,Object? expenses = null,Object? expenseNote = null,Object? note = null,Object? sourceDailyInvoiceId = null,Object? importMeta = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(JobModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,clientName: null == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String,clientContact: null == clientContact ? _self.clientContact : clientContact // ignore: cast_nullable_to_non_nullable
as String,customerCity: null == customerCity ? _self.customerCity : customerCity // ignore: cast_nullable_to_non_nullable
as String,customerArea: null == customerArea ? _self.customerArea : customerArea // ignore: cast_nullable_to_non_nullable
as String,jobType: null == jobType ? _self.jobType : jobType // ignore: cast_nullable_to_non_nullable
as JobType,acUnits: null == acUnits ? _self.acUnits : acUnits // ignore: cast_nullable_to_non_nullable
as List<AcUnit>,charges: freezed == charges ? _self.charges : charges // ignore: cast_nullable_to_non_nullable
as InvoiceCharges?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,technicianPhone: null == technicianPhone ? _self.technicianPhone : technicianPhone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as JobStatus,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as JobPaymentStatus,technicianPayouts: null == technicianPayouts ? _self.technicianPayouts : technicianPayouts // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,activeTechnicianPayouts: null == activeTechnicianPayouts ? _self.activeTechnicianPayouts : activeTechnicianPayouts // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,payoutsVersioned: null == payoutsVersioned ? _self.payoutsVersioned : payoutsVersioned // ignore: cast_nullable_to_non_nullable
as bool,paidTechnicianIds: null == paidTechnicianIds ? _self.paidTechnicianIds : paidTechnicianIds // ignore: cast_nullable_to_non_nullable
as List<String>,companyReceivedAt: freezed == companyReceivedAt ? _self.companyReceivedAt : companyReceivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,companyReceiptReference: null == companyReceiptReference ? _self.companyReceiptReference : companyReceiptReference // ignore: cast_nullable_to_non_nullable
as String,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unitsPending: null == unitsPending ? _self.unitsPending : unitsPending // ignore: cast_nullable_to_non_nullable
as int,pendingReason: null == pendingReason ? _self.pendingReason : pendingReason // ignore: cast_nullable_to_non_nullable
as String,visits: null == visits ? _self.visits : visits // ignore: cast_nullable_to_non_nullable
as List<JobVisit>,assignmentLog: null == assignmentLog ? _self.assignmentLog : assignmentLog // ignore: cast_nullable_to_non_nullable
as List<TechnicianAssignmentEntry>,technicianShares: null == technicianShares ? _self.technicianShares : technicianShares // ignore: cast_nullable_to_non_nullable
as List<TechnicianShare>,expenses: null == expenses ? _self.expenses : expenses // ignore: cast_nullable_to_non_nullable
as double,expenseNote: null == expenseNote ? _self.expenseNote : expenseNote // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,sourceDailyInvoiceId: null == sourceDailyInvoiceId ? _self.sourceDailyInvoiceId : sourceDailyInvoiceId // ignore: cast_nullable_to_non_nullable
as String,importMeta: null == importMeta ? _self.importMeta : importMeta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}
/// Create a copy of JobModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceChargesCopyWith<$Res>? get charges {
    if (_self.charges == null) {
    return null;
  }

  return $InvoiceChargesCopyWith<$Res>(_self.charges!, (value) {
    return _then(_self.copyWith(charges: value));
  });
}
}


/// Adds pattern-matching-related methods to [JobModel].
extension JobModelPatterns on JobModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _JobModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _JobModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _JobModel value)  $default,){
final _that = this;
switch (_that) {
case _JobModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _JobModel value)?  $default,){
final _that = this;
switch (_that) {
case _JobModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String clientName,  String clientContact,  String customerCity,  String customerArea, @JsonKey(unknownEnumValue: JobType.installation)  JobType jobType,  List<AcUnit> acUnits,  InvoiceCharges? charges, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date,  String technicianId,  String technicianName,  String technicianPhone, @JsonKey(unknownEnumValue: JobStatus.open)  JobStatus status, @JsonKey(unknownEnumValue: JobPaymentStatus.unpaid)  JobPaymentStatus paymentStatus,  Map<String, dynamic> technicianPayouts,  Map<String, dynamic> activeTechnicianPayouts,  bool payoutsVersioned,  List<String> paidTechnicianIds, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? companyReceivedAt,  String companyReceiptReference, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? paidAt,  int unitsPending,  String pendingReason,  List<JobVisit> visits,  List<TechnicianAssignmentEntry> assignmentLog,  List<TechnicianShare> technicianShares,  double expenses,  String expenseNote,  String note,  String sourceDailyInvoiceId,  Map<String, dynamic> importMeta, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _JobModel() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.clientName,_that.clientContact,_that.customerCity,_that.customerArea,_that.jobType,_that.acUnits,_that.charges,_that.date,_that.technicianId,_that.technicianName,_that.technicianPhone,_that.status,_that.paymentStatus,_that.technicianPayouts,_that.activeTechnicianPayouts,_that.payoutsVersioned,_that.paidTechnicianIds,_that.companyReceivedAt,_that.companyReceiptReference,_that.paidAt,_that.unitsPending,_that.pendingReason,_that.visits,_that.assignmentLog,_that.technicianShares,_that.expenses,_that.expenseNote,_that.note,_that.sourceDailyInvoiceId,_that.importMeta,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String clientName,  String clientContact,  String customerCity,  String customerArea, @JsonKey(unknownEnumValue: JobType.installation)  JobType jobType,  List<AcUnit> acUnits,  InvoiceCharges? charges, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date,  String technicianId,  String technicianName,  String technicianPhone, @JsonKey(unknownEnumValue: JobStatus.open)  JobStatus status, @JsonKey(unknownEnumValue: JobPaymentStatus.unpaid)  JobPaymentStatus paymentStatus,  Map<String, dynamic> technicianPayouts,  Map<String, dynamic> activeTechnicianPayouts,  bool payoutsVersioned,  List<String> paidTechnicianIds, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? companyReceivedAt,  String companyReceiptReference, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? paidAt,  int unitsPending,  String pendingReason,  List<JobVisit> visits,  List<TechnicianAssignmentEntry> assignmentLog,  List<TechnicianShare> technicianShares,  double expenses,  String expenseNote,  String note,  String sourceDailyInvoiceId,  Map<String, dynamic> importMeta, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _JobModel():
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.clientName,_that.clientContact,_that.customerCity,_that.customerArea,_that.jobType,_that.acUnits,_that.charges,_that.date,_that.technicianId,_that.technicianName,_that.technicianPhone,_that.status,_that.paymentStatus,_that.technicianPayouts,_that.activeTechnicianPayouts,_that.payoutsVersioned,_that.paidTechnicianIds,_that.companyReceivedAt,_that.companyReceiptReference,_that.paidAt,_that.unitsPending,_that.pendingReason,_that.visits,_that.assignmentLog,_that.technicianShares,_that.expenses,_that.expenseNote,_that.note,_that.sourceDailyInvoiceId,_that.importMeta,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String clientName,  String clientContact,  String customerCity,  String customerArea, @JsonKey(unknownEnumValue: JobType.installation)  JobType jobType,  List<AcUnit> acUnits,  InvoiceCharges? charges, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date,  String technicianId,  String technicianName,  String technicianPhone, @JsonKey(unknownEnumValue: JobStatus.open)  JobStatus status, @JsonKey(unknownEnumValue: JobPaymentStatus.unpaid)  JobPaymentStatus paymentStatus,  Map<String, dynamic> technicianPayouts,  Map<String, dynamic> activeTechnicianPayouts,  bool payoutsVersioned,  List<String> paidTechnicianIds, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? companyReceivedAt,  String companyReceiptReference, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? paidAt,  int unitsPending,  String pendingReason,  List<JobVisit> visits,  List<TechnicianAssignmentEntry> assignmentLog,  List<TechnicianShare> technicianShares,  double expenses,  String expenseNote,  String note,  String sourceDailyInvoiceId,  Map<String, dynamic> importMeta, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _JobModel() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.clientName,_that.clientContact,_that.customerCity,_that.customerArea,_that.jobType,_that.acUnits,_that.charges,_that.date,_that.technicianId,_that.technicianName,_that.technicianPhone,_that.status,_that.paymentStatus,_that.technicianPayouts,_that.activeTechnicianPayouts,_that.payoutsVersioned,_that.paidTechnicianIds,_that.companyReceivedAt,_that.companyReceiptReference,_that.paidAt,_that.unitsPending,_that.pendingReason,_that.visits,_that.assignmentLog,_that.technicianShares,_that.expenses,_that.expenseNote,_that.note,_that.sourceDailyInvoiceId,_that.importMeta,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _JobModel implements JobModel {
  const _JobModel({this.id = '', this.companyId = '', this.companyName = '', required this.invoiceNumber, required this.clientName, this.clientContact = '', this.customerCity = '', this.customerArea = '', @JsonKey(unknownEnumValue: JobType.installation) this.jobType = JobType.installation,  List<AcUnit> acUnits = const <AcUnit>[], this.charges, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.date, this.technicianId = '', this.technicianName = '', this.technicianPhone = '', @JsonKey(unknownEnumValue: JobStatus.open) this.status = JobStatus.open, @JsonKey(unknownEnumValue: JobPaymentStatus.unpaid) this.paymentStatus = JobPaymentStatus.unpaid,  Map<String, dynamic> technicianPayouts = const <String, dynamic>{},  Map<String, dynamic> activeTechnicianPayouts = const <String, dynamic>{}, this.payoutsVersioned = false,  List<String> paidTechnicianIds = const <String>[], @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.companyReceivedAt, this.companyReceiptReference = '', @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.paidAt, this.unitsPending = 0, this.pendingReason = '',  List<JobVisit> visits = const <JobVisit>[],  List<TechnicianAssignmentEntry> assignmentLog = const <TechnicianAssignmentEntry>[],  List<TechnicianShare> technicianShares = const <TechnicianShare>[], this.expenses = 0.0, this.expenseNote = '', this.note = '', this.sourceDailyInvoiceId = '',  Map<String, dynamic> importMeta = const <String, dynamic>{}, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt, @JsonKey(defaultValue: false) this.isDeleted = false, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.deletedAt}): _acUnits = acUnits,_technicianPayouts = technicianPayouts,_activeTechnicianPayouts = activeTechnicianPayouts,_paidTechnicianIds = paidTechnicianIds,_visits = visits,_assignmentLog = assignmentLog,_technicianShares = technicianShares,_importMeta = importMeta;
  factory _JobModel.fromJson(Map<String, dynamic> json) => _$JobModelFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String companyId;
@override@JsonKey() final  String companyName;
@override final  String invoiceNumber;
@override final  String clientName;
@override@JsonKey() final  String clientContact;
@override@JsonKey() final  String customerCity;
@override@JsonKey() final  String customerArea;
@override@JsonKey(unknownEnumValue: JobType.installation) final  JobType jobType;
 final  List<AcUnit> _acUnits;
@override@JsonKey() List<AcUnit> get acUnits {
  if (_acUnits is EqualUnmodifiableListView) return _acUnits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_acUnits);
}

@override final  InvoiceCharges? charges;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? date;
@override@JsonKey() final  String technicianId;
@override@JsonKey() final  String technicianName;
@override@JsonKey() final  String technicianPhone;
@override@JsonKey(unknownEnumValue: JobStatus.open) final  JobStatus status;
@override@JsonKey(unknownEnumValue: JobPaymentStatus.unpaid) final  JobPaymentStatus paymentStatus;
/// Absent on legacy documents: the old aggregate applies to the then
/// assigned technicians. Materialized before any assignment change.
 final  Map<String, dynamic> _technicianPayouts;
/// Absent on legacy documents: the old aggregate applies to the then
/// assigned technicians. Materialized before any assignment change.
@override@JsonKey() Map<String, dynamic> get technicianPayouts {
  if (_technicianPayouts is EqualUnmodifiableMapView) return _technicianPayouts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_technicianPayouts);
}

 final  Map<String, dynamic> _activeTechnicianPayouts;
@override@JsonKey() Map<String, dynamic> get activeTechnicianPayouts {
  if (_activeTechnicianPayouts is EqualUnmodifiableMapView) return _activeTechnicianPayouts;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_activeTechnicianPayouts);
}

@override@JsonKey() final  bool payoutsVersioned;
 final  List<String> _paidTechnicianIds;
@override@JsonKey() List<String> get paidTechnicianIds {
  if (_paidTechnicianIds is EqualUnmodifiableListView) return _paidTechnicianIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_paidTechnicianIds);
}

@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? companyReceivedAt;
@override@JsonKey() final  String companyReceiptReference;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? paidAt;
@override@JsonKey() final  int unitsPending;
@override@JsonKey() final  String pendingReason;
 final  List<JobVisit> _visits;
@override@JsonKey() List<JobVisit> get visits {
  if (_visits is EqualUnmodifiableListView) return _visits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_visits);
}

 final  List<TechnicianAssignmentEntry> _assignmentLog;
@override@JsonKey() List<TechnicianAssignmentEntry> get assignmentLog {
  if (_assignmentLog is EqualUnmodifiableListView) return _assignmentLog;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_assignmentLog);
}

 final  List<TechnicianShare> _technicianShares;
@override@JsonKey() List<TechnicianShare> get technicianShares {
  if (_technicianShares is EqualUnmodifiableListView) return _technicianShares;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_technicianShares);
}

@override@JsonKey() final  double expenses;
@override@JsonKey() final  String expenseNote;
@override@JsonKey() final  String note;
@override@JsonKey() final  String sourceDailyInvoiceId;
 final  Map<String, dynamic> _importMeta;
@override@JsonKey() Map<String, dynamic> get importMeta {
  if (_importMeta is EqualUnmodifiableMapView) return _importMeta;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_importMeta);
}

@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;
@override@JsonKey(defaultValue: false) final  bool isDeleted;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? deletedAt;

/// Create a copy of JobModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$JobModelCopyWith<_JobModel> get copyWith => __$JobModelCopyWithImpl<_JobModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$JobModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _JobModel&&(identical(other.id, id) || other.id == id)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.clientContact, clientContact) || other.clientContact == clientContact)&&(identical(other.customerCity, customerCity) || other.customerCity == customerCity)&&(identical(other.customerArea, customerArea) || other.customerArea == customerArea)&&(identical(other.jobType, jobType) || other.jobType == jobType)&&const DeepCollectionEquality().equals(other.acUnits, _acUnits)&&(identical(other.charges, charges) || other.charges == charges)&&(identical(other.date, date) || other.date == date)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.technicianName, technicianName) || other.technicianName == technicianName)&&(identical(other.technicianPhone, technicianPhone) || other.technicianPhone == technicianPhone)&&(identical(other.status, status) || other.status == status)&&(identical(other.paymentStatus, paymentStatus) || other.paymentStatus == paymentStatus)&&const DeepCollectionEquality().equals(other.technicianPayouts, _technicianPayouts)&&const DeepCollectionEquality().equals(other.activeTechnicianPayouts, _activeTechnicianPayouts)&&(identical(other.payoutsVersioned, payoutsVersioned) || other.payoutsVersioned == payoutsVersioned)&&const DeepCollectionEquality().equals(other.paidTechnicianIds, _paidTechnicianIds)&&(identical(other.companyReceivedAt, companyReceivedAt) || other.companyReceivedAt == companyReceivedAt)&&(identical(other.companyReceiptReference, companyReceiptReference) || other.companyReceiptReference == companyReceiptReference)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.unitsPending, unitsPending) || other.unitsPending == unitsPending)&&(identical(other.pendingReason, pendingReason) || other.pendingReason == pendingReason)&&const DeepCollectionEquality().equals(other.visits, _visits)&&const DeepCollectionEquality().equals(other.assignmentLog, _assignmentLog)&&const DeepCollectionEquality().equals(other.technicianShares, _technicianShares)&&(identical(other.expenses, expenses) || other.expenses == expenses)&&(identical(other.expenseNote, expenseNote) || other.expenseNote == expenseNote)&&(identical(other.note, note) || other.note == note)&&(identical(other.sourceDailyInvoiceId, sourceDailyInvoiceId) || other.sourceDailyInvoiceId == sourceDailyInvoiceId)&&const DeepCollectionEquality().equals(other.importMeta, _importMeta)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,companyId,companyName,invoiceNumber,clientName,clientContact,customerCity,customerArea,jobType,const DeepCollectionEquality().hash(_acUnits),charges,date,technicianId,technicianName,technicianPhone,status,paymentStatus,const DeepCollectionEquality().hash(_technicianPayouts),const DeepCollectionEquality().hash(_activeTechnicianPayouts),payoutsVersioned,const DeepCollectionEquality().hash(_paidTechnicianIds),companyReceivedAt,companyReceiptReference,paidAt,unitsPending,pendingReason,const DeepCollectionEquality().hash(_visits),const DeepCollectionEquality().hash(_assignmentLog),const DeepCollectionEquality().hash(_technicianShares),expenses,expenseNote,note,sourceDailyInvoiceId,const DeepCollectionEquality().hash(_importMeta),createdAt,updatedAt,isDeleted,deletedAt]);
}

@override
String toString() {
    return 'JobModel(id: $id, companyId: $companyId, companyName: $companyName, invoiceNumber: $invoiceNumber, clientName: $clientName, clientContact: $clientContact, customerCity: $customerCity, customerArea: $customerArea, jobType: $jobType, acUnits: $acUnits, charges: $charges, date: $date, technicianId: $technicianId, technicianName: $technicianName, technicianPhone: $technicianPhone, status: $status, paymentStatus: $paymentStatus, technicianPayouts: $technicianPayouts, activeTechnicianPayouts: $activeTechnicianPayouts, payoutsVersioned: $payoutsVersioned, paidTechnicianIds: $paidTechnicianIds, companyReceivedAt: $companyReceivedAt, companyReceiptReference: $companyReceiptReference, paidAt: $paidAt, unitsPending: $unitsPending, pendingReason: $pendingReason, visits: $visits, assignmentLog: $assignmentLog, technicianShares: $technicianShares, expenses: $expenses, expenseNote: $expenseNote, note: $note, sourceDailyInvoiceId: $sourceDailyInvoiceId, importMeta: $importMeta, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$JobModelCopyWith<$Res> implements $JobModelCopyWith<$Res> {
  factory _$JobModelCopyWith(_JobModel value, $Res Function(_JobModel) _then) = __$JobModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String companyId, String companyName, String invoiceNumber, String clientName, String clientContact, String customerCity, String customerArea,@JsonKey(unknownEnumValue: JobType.installation) JobType jobType, List<AcUnit> acUnits, InvoiceCharges? charges,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? date, String technicianId, String technicianName, String technicianPhone,@JsonKey(unknownEnumValue: JobStatus.open) JobStatus status,@JsonKey(unknownEnumValue: JobPaymentStatus.unpaid) JobPaymentStatus paymentStatus, Map<String, dynamic> technicianPayouts, Map<String, dynamic> activeTechnicianPayouts, bool payoutsVersioned, List<String> paidTechnicianIds,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? companyReceivedAt, String companyReceiptReference,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? paidAt, int unitsPending, String pendingReason, List<JobVisit> visits, List<TechnicianAssignmentEntry> assignmentLog, List<TechnicianShare> technicianShares, double expenses, String expenseNote, String note, String sourceDailyInvoiceId, Map<String, dynamic> importMeta,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? deletedAt
});


@override $InvoiceChargesCopyWith<$Res>? get charges;

}
/// @nodoc
class __$JobModelCopyWithImpl<$Res>
    implements _$JobModelCopyWith<$Res> {
  __$JobModelCopyWithImpl(this._self, this._then);

  final _JobModel _self;
  final $Res Function(_JobModel) _then;

/// Create a copy of JobModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? invoiceNumber = null,Object? clientName = null,Object? clientContact = null,Object? customerCity = null,Object? customerArea = null,Object? jobType = null,Object? acUnits = null,Object? charges = freezed,Object? date = freezed,Object? technicianId = null,Object? technicianName = null,Object? technicianPhone = null,Object? status = null,Object? paymentStatus = null,Object? technicianPayouts = null,Object? activeTechnicianPayouts = null,Object? payoutsVersioned = null,Object? paidTechnicianIds = null,Object? companyReceivedAt = freezed,Object? companyReceiptReference = null,Object? paidAt = freezed,Object? unitsPending = null,Object? pendingReason = null,Object? visits = null,Object? assignmentLog = null,Object? technicianShares = null,Object? expenses = null,Object? expenseNote = null,Object? note = null,Object? sourceDailyInvoiceId = null,Object? importMeta = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(_JobModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,clientName: null == clientName ? _self.clientName : clientName // ignore: cast_nullable_to_non_nullable
as String,clientContact: null == clientContact ? _self.clientContact : clientContact // ignore: cast_nullable_to_non_nullable
as String,customerCity: null == customerCity ? _self.customerCity : customerCity // ignore: cast_nullable_to_non_nullable
as String,customerArea: null == customerArea ? _self.customerArea : customerArea // ignore: cast_nullable_to_non_nullable
as String,jobType: null == jobType ? _self.jobType : jobType // ignore: cast_nullable_to_non_nullable
as JobType,acUnits: null == acUnits ? _self._acUnits : acUnits // ignore: cast_nullable_to_non_nullable
as List<AcUnit>,charges: freezed == charges ? _self.charges : charges // ignore: cast_nullable_to_non_nullable
as InvoiceCharges?,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,technicianPhone: null == technicianPhone ? _self.technicianPhone : technicianPhone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as JobStatus,paymentStatus: null == paymentStatus ? _self.paymentStatus : paymentStatus // ignore: cast_nullable_to_non_nullable
as JobPaymentStatus,technicianPayouts: null == technicianPayouts ? _self._technicianPayouts : technicianPayouts // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,activeTechnicianPayouts: null == activeTechnicianPayouts ? _self._activeTechnicianPayouts : activeTechnicianPayouts // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,payoutsVersioned: null == payoutsVersioned ? _self.payoutsVersioned : payoutsVersioned // ignore: cast_nullable_to_non_nullable
as bool,paidTechnicianIds: null == paidTechnicianIds ? _self._paidTechnicianIds : paidTechnicianIds // ignore: cast_nullable_to_non_nullable
as List<String>,companyReceivedAt: freezed == companyReceivedAt ? _self.companyReceivedAt : companyReceivedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,companyReceiptReference: null == companyReceiptReference ? _self.companyReceiptReference : companyReceiptReference // ignore: cast_nullable_to_non_nullable
as String,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,unitsPending: null == unitsPending ? _self.unitsPending : unitsPending // ignore: cast_nullable_to_non_nullable
as int,pendingReason: null == pendingReason ? _self.pendingReason : pendingReason // ignore: cast_nullable_to_non_nullable
as String,visits: null == visits ? _self._visits : visits // ignore: cast_nullable_to_non_nullable
as List<JobVisit>,assignmentLog: null == assignmentLog ? _self._assignmentLog : assignmentLog // ignore: cast_nullable_to_non_nullable
as List<TechnicianAssignmentEntry>,technicianShares: null == technicianShares ? _self._technicianShares : technicianShares // ignore: cast_nullable_to_non_nullable
as List<TechnicianShare>,expenses: null == expenses ? _self.expenses : expenses // ignore: cast_nullable_to_non_nullable
as double,expenseNote: null == expenseNote ? _self.expenseNote : expenseNote // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,sourceDailyInvoiceId: null == sourceDailyInvoiceId ? _self.sourceDailyInvoiceId : sourceDailyInvoiceId // ignore: cast_nullable_to_non_nullable
as String,importMeta: null == importMeta ? _self._importMeta : importMeta // ignore: cast_nullable_to_non_nullable
as Map<String, dynamic>,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

/// Create a copy of JobModel
/// with the given fields replaced by the non-null parameter values.
@override
@pragma('vm:prefer-inline')
$InvoiceChargesCopyWith<$Res>? get charges {
    if (_self.charges == null) {
    return null;
  }

  return $InvoiceChargesCopyWith<$Res>(_self.charges!, (value) {
    return _then(_self.copyWith(charges: value));
  });
}
}

// dart format on
