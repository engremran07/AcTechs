// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'technician_payout_history.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TechnicianPayoutHistory {

 String get id; String get jobId; String get technicianId;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get paidAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;
/// Create a copy of TechnicianPayoutHistory
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TechnicianPayoutHistoryCopyWith<TechnicianPayoutHistory> get copyWith => _$TechnicianPayoutHistoryCopyWithImpl<TechnicianPayoutHistory>(this as TechnicianPayoutHistory, _$identity);

  /// Serializes this TechnicianPayoutHistory to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TechnicianPayoutHistory;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TechnicianPayoutHistory&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.jobId, _this.jobId) || other.jobId == _this.jobId)&&(identical(other.technicianId, _this.technicianId) || other.technicianId == _this.technicianId)&&(identical(other.paidAt, _this.paidAt) || other.paidAt == _this.paidAt)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TechnicianPayoutHistory;
  return Object.hash(runtimeType,_this.id,_this.jobId,_this.technicianId,_this.paidAt,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as TechnicianPayoutHistory;
  return 'TechnicianPayoutHistory(id: ${_this.id}, jobId: ${_this.jobId}, technicianId: ${_this.technicianId}, paidAt: ${_this.paidAt}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TechnicianPayoutHistoryCopyWith<$Res>  {
  factory $TechnicianPayoutHistoryCopyWith(TechnicianPayoutHistory value, $Res Function(TechnicianPayoutHistory) _then) = _$TechnicianPayoutHistoryCopyWithImpl;
@useResult
$Res call({
 String id, String jobId, String technicianId,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? paidAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class _$TechnicianPayoutHistoryCopyWithImpl<$Res>
    implements $TechnicianPayoutHistoryCopyWith<$Res> {
  _$TechnicianPayoutHistoryCopyWithImpl(this._self, this._then);

  final TechnicianPayoutHistory _self;
  final $Res Function(TechnicianPayoutHistory) _then;

/// Create a copy of TechnicianPayoutHistory
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? jobId = null,Object? technicianId = null,Object? paidAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(TechnicianPayoutHistory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TechnicianPayoutHistory].
extension TechnicianPayoutHistoryPatterns on TechnicianPayoutHistory {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TechnicianPayoutHistory value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TechnicianPayoutHistory() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TechnicianPayoutHistory value)  $default,){
final _that = this;
switch (_that) {
case _TechnicianPayoutHistory():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TechnicianPayoutHistory value)?  $default,){
final _that = this;
switch (_that) {
case _TechnicianPayoutHistory() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String jobId,  String technicianId, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? paidAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TechnicianPayoutHistory() when $default != null:
return $default(_that.id,_that.jobId,_that.technicianId,_that.paidAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String jobId,  String technicianId, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? paidAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TechnicianPayoutHistory():
return $default(_that.id,_that.jobId,_that.technicianId,_that.paidAt,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String jobId,  String technicianId, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? paidAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TechnicianPayoutHistory() when $default != null:
return $default(_that.id,_that.jobId,_that.technicianId,_that.paidAt,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TechnicianPayoutHistory implements TechnicianPayoutHistory {
  const _TechnicianPayoutHistory({this.id = '', this.jobId = '', this.technicianId = '', @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.paidAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt});
  factory _TechnicianPayoutHistory.fromJson(Map<String, dynamic> json) => _$TechnicianPayoutHistoryFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String jobId;
@override@JsonKey() final  String technicianId;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? paidAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;

/// Create a copy of TechnicianPayoutHistory
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TechnicianPayoutHistoryCopyWith<_TechnicianPayoutHistory> get copyWith => __$TechnicianPayoutHistoryCopyWithImpl<_TechnicianPayoutHistory>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TechnicianPayoutHistoryToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TechnicianPayoutHistory&&(identical(other.id, id) || other.id == id)&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.paidAt, paidAt) || other.paidAt == paidAt)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,jobId,technicianId,paidAt,createdAt,updatedAt);
}

@override
String toString() {
    return 'TechnicianPayoutHistory(id: $id, jobId: $jobId, technicianId: $technicianId, paidAt: $paidAt, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TechnicianPayoutHistoryCopyWith<$Res> implements $TechnicianPayoutHistoryCopyWith<$Res> {
  factory _$TechnicianPayoutHistoryCopyWith(_TechnicianPayoutHistory value, $Res Function(_TechnicianPayoutHistory) _then) = __$TechnicianPayoutHistoryCopyWithImpl;
@override @useResult
$Res call({
 String id, String jobId, String technicianId,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? paidAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class __$TechnicianPayoutHistoryCopyWithImpl<$Res>
    implements _$TechnicianPayoutHistoryCopyWith<$Res> {
  __$TechnicianPayoutHistoryCopyWithImpl(this._self, this._then);

  final _TechnicianPayoutHistory _self;
  final $Res Function(_TechnicianPayoutHistory) _then;

/// Create a copy of TechnicianPayoutHistory
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? jobId = null,Object? technicianId = null,Object? paidAt = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_TechnicianPayoutHistory(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,paidAt: freezed == paidAt ? _self.paidAt : paidAt // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
