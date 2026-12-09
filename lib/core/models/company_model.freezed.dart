// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'company_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$CompanyModel {

 String get id; String get name; int get invoicePeriodStartDay; int get invoicePeriodEndDay; bool get isActive; String get logoBase64;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;
/// Create a copy of CompanyModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$CompanyModelCopyWith<CompanyModel> get copyWith => _$CompanyModelCopyWithImpl<CompanyModel>(this as CompanyModel, _$identity);

  /// Serializes this CompanyModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as CompanyModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is CompanyModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.invoicePeriodStartDay, _this.invoicePeriodStartDay) || other.invoicePeriodStartDay == _this.invoicePeriodStartDay)&&(identical(other.invoicePeriodEndDay, _this.invoicePeriodEndDay) || other.invoicePeriodEndDay == _this.invoicePeriodEndDay)&&(identical(other.isActive, _this.isActive) || other.isActive == _this.isActive)&&(identical(other.logoBase64, _this.logoBase64) || other.logoBase64 == _this.logoBase64)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as CompanyModel;
  return Object.hash(runtimeType,_this.id,_this.name,_this.invoicePeriodStartDay,_this.invoicePeriodEndDay,_this.isActive,_this.logoBase64,_this.createdAt);
}

@override
String toString() {
  final _this = this as CompanyModel;
  return 'CompanyModel(id: ${_this.id}, name: ${_this.name}, invoicePeriodStartDay: ${_this.invoicePeriodStartDay}, invoicePeriodEndDay: ${_this.invoicePeriodEndDay}, isActive: ${_this.isActive}, logoBase64: ${_this.logoBase64}, createdAt: ${_this.createdAt})';
}


}

/// @nodoc
abstract mixin class $CompanyModelCopyWith<$Res>  {
  factory $CompanyModelCopyWith(CompanyModel value, $Res Function(CompanyModel) _then) = _$CompanyModelCopyWithImpl;
@useResult
$Res call({
 String id, String name, int invoicePeriodStartDay, int invoicePeriodEndDay, bool isActive, String logoBase64,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt
});




}
/// @nodoc
class _$CompanyModelCopyWithImpl<$Res>
    implements $CompanyModelCopyWith<$Res> {
  _$CompanyModelCopyWithImpl(this._self, this._then);

  final CompanyModel _self;
  final $Res Function(CompanyModel) _then;

/// Create a copy of CompanyModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? invoicePeriodStartDay = null,Object? invoicePeriodEndDay = null,Object? isActive = null,Object? logoBase64 = null,Object? createdAt = freezed,}) {
  return _then(CompanyModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,invoicePeriodStartDay: null == invoicePeriodStartDay ? _self.invoicePeriodStartDay : invoicePeriodStartDay // ignore: cast_nullable_to_non_nullable
as int,invoicePeriodEndDay: null == invoicePeriodEndDay ? _self.invoicePeriodEndDay : invoicePeriodEndDay // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,logoBase64: null == logoBase64 ? _self.logoBase64 : logoBase64 // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [CompanyModel].
extension CompanyModelPatterns on CompanyModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _CompanyModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _CompanyModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _CompanyModel value)  $default,){
final _that = this;
switch (_that) {
case _CompanyModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _CompanyModel value)?  $default,){
final _that = this;
switch (_that) {
case _CompanyModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  int invoicePeriodStartDay,  int invoicePeriodEndDay,  bool isActive,  String logoBase64, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _CompanyModel() when $default != null:
return $default(_that.id,_that.name,_that.invoicePeriodStartDay,_that.invoicePeriodEndDay,_that.isActive,_that.logoBase64,_that.createdAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  int invoicePeriodStartDay,  int invoicePeriodEndDay,  bool isActive,  String logoBase64, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt)  $default,) {final _that = this;
switch (_that) {
case _CompanyModel():
return $default(_that.id,_that.name,_that.invoicePeriodStartDay,_that.invoicePeriodEndDay,_that.isActive,_that.logoBase64,_that.createdAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  int invoicePeriodStartDay,  int invoicePeriodEndDay,  bool isActive,  String logoBase64, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt)?  $default,) {final _that = this;
switch (_that) {
case _CompanyModel() when $default != null:
return $default(_that.id,_that.name,_that.invoicePeriodStartDay,_that.invoicePeriodEndDay,_that.isActive,_that.logoBase64,_that.createdAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _CompanyModel implements CompanyModel {
  const _CompanyModel({this.id = '', required this.name, this.invoicePeriodStartDay = 1, this.invoicePeriodEndDay = 31, this.isActive = true, this.logoBase64 = '', @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt});
  factory _CompanyModel.fromJson(Map<String, dynamic> json) => _$CompanyModelFromJson(json);

@override@JsonKey() final  String id;
@override final  String name;
@override@JsonKey() final  int invoicePeriodStartDay;
@override@JsonKey() final  int invoicePeriodEndDay;
@override@JsonKey() final  bool isActive;
@override@JsonKey() final  String logoBase64;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;

/// Create a copy of CompanyModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$CompanyModelCopyWith<_CompanyModel> get copyWith => __$CompanyModelCopyWithImpl<_CompanyModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$CompanyModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _CompanyModel&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&(identical(other.invoicePeriodStartDay, invoicePeriodStartDay) || other.invoicePeriodStartDay == invoicePeriodStartDay)&&(identical(other.invoicePeriodEndDay, invoicePeriodEndDay) || other.invoicePeriodEndDay == invoicePeriodEndDay)&&(identical(other.isActive, isActive) || other.isActive == isActive)&&(identical(other.logoBase64, logoBase64) || other.logoBase64 == logoBase64)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,invoicePeriodStartDay,invoicePeriodEndDay,isActive,logoBase64,createdAt);
}

@override
String toString() {
    return 'CompanyModel(id: $id, name: $name, invoicePeriodStartDay: $invoicePeriodStartDay, invoicePeriodEndDay: $invoicePeriodEndDay, isActive: $isActive, logoBase64: $logoBase64, createdAt: $createdAt)';
}


}

/// @nodoc
abstract mixin class _$CompanyModelCopyWith<$Res> implements $CompanyModelCopyWith<$Res> {
  factory _$CompanyModelCopyWith(_CompanyModel value, $Res Function(_CompanyModel) _then) = __$CompanyModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, int invoicePeriodStartDay, int invoicePeriodEndDay, bool isActive, String logoBase64,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt
});




}
/// @nodoc
class __$CompanyModelCopyWithImpl<$Res>
    implements _$CompanyModelCopyWith<$Res> {
  __$CompanyModelCopyWithImpl(this._self, this._then);

  final _CompanyModel _self;
  final $Res Function(_CompanyModel) _then;

/// Create a copy of CompanyModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? invoicePeriodStartDay = null,Object? invoicePeriodEndDay = null,Object? isActive = null,Object? logoBase64 = null,Object? createdAt = freezed,}) {
  return _then(_CompanyModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,invoicePeriodStartDay: null == invoicePeriodStartDay ? _self.invoicePeriodStartDay : invoicePeriodStartDay // ignore: cast_nullable_to_non_nullable
as int,invoicePeriodEndDay: null == invoicePeriodEndDay ? _self.invoicePeriodEndDay : invoicePeriodEndDay // ignore: cast_nullable_to_non_nullable
as int,isActive: null == isActive ? _self.isActive : isActive // ignore: cast_nullable_to_non_nullable
as bool,logoBase64: null == logoBase64 ? _self.logoBase64 : logoBase64 // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
