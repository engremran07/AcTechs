// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'ac_install_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$AcInstallModel {

 String get id; int get splitTotal; int get splitShare; int get windowTotal; int get windowShare; int get freestandingTotal; int get freestandingShare; String get note;/// Optional attribution to a roster technician; '' means the owner.
 String get technicianId; String get technicianName;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get date;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;@JsonKey(defaultValue: false) bool get isDeleted;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get deletedAt;
/// Create a copy of AcInstallModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$AcInstallModelCopyWith<AcInstallModel> get copyWith => _$AcInstallModelCopyWithImpl<AcInstallModel>(this as AcInstallModel, _$identity);

  /// Serializes this AcInstallModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as AcInstallModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is AcInstallModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.splitTotal, _this.splitTotal) || other.splitTotal == _this.splitTotal)&&(identical(other.splitShare, _this.splitShare) || other.splitShare == _this.splitShare)&&(identical(other.windowTotal, _this.windowTotal) || other.windowTotal == _this.windowTotal)&&(identical(other.windowShare, _this.windowShare) || other.windowShare == _this.windowShare)&&(identical(other.freestandingTotal, _this.freestandingTotal) || other.freestandingTotal == _this.freestandingTotal)&&(identical(other.freestandingShare, _this.freestandingShare) || other.freestandingShare == _this.freestandingShare)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.technicianId, _this.technicianId) || other.technicianId == _this.technicianId)&&(identical(other.technicianName, _this.technicianName) || other.technicianName == _this.technicianName)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as AcInstallModel;
  return Object.hash(runtimeType,_this.id,_this.splitTotal,_this.splitShare,_this.windowTotal,_this.windowShare,_this.freestandingTotal,_this.freestandingShare,_this.note,_this.technicianId,_this.technicianName,_this.date,_this.createdAt,_this.updatedAt,_this.isDeleted,_this.deletedAt);
}

@override
String toString() {
  final _this = this as AcInstallModel;
  return 'AcInstallModel(id: ${_this.id}, splitTotal: ${_this.splitTotal}, splitShare: ${_this.splitShare}, windowTotal: ${_this.windowTotal}, windowShare: ${_this.windowShare}, freestandingTotal: ${_this.freestandingTotal}, freestandingShare: ${_this.freestandingShare}, note: ${_this.note}, technicianId: ${_this.technicianId}, technicianName: ${_this.technicianName}, date: ${_this.date}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, isDeleted: ${_this.isDeleted}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $AcInstallModelCopyWith<$Res>  {
  factory $AcInstallModelCopyWith(AcInstallModel value, $Res Function(AcInstallModel) _then) = _$AcInstallModelCopyWithImpl;
@useResult
$Res call({
 String id, int splitTotal, int splitShare, int windowTotal, int windowShare, int freestandingTotal, int freestandingShare, String note, String technicianId, String technicianName,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? date,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? deletedAt
});




}
/// @nodoc
class _$AcInstallModelCopyWithImpl<$Res>
    implements $AcInstallModelCopyWith<$Res> {
  _$AcInstallModelCopyWithImpl(this._self, this._then);

  final AcInstallModel _self;
  final $Res Function(AcInstallModel) _then;

/// Create a copy of AcInstallModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? splitTotal = null,Object? splitShare = null,Object? windowTotal = null,Object? windowShare = null,Object? freestandingTotal = null,Object? freestandingShare = null,Object? note = null,Object? technicianId = null,Object? technicianName = null,Object? date = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(AcInstallModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,splitTotal: null == splitTotal ? _self.splitTotal : splitTotal // ignore: cast_nullable_to_non_nullable
as int,splitShare: null == splitShare ? _self.splitShare : splitShare // ignore: cast_nullable_to_non_nullable
as int,windowTotal: null == windowTotal ? _self.windowTotal : windowTotal // ignore: cast_nullable_to_non_nullable
as int,windowShare: null == windowShare ? _self.windowShare : windowShare // ignore: cast_nullable_to_non_nullable
as int,freestandingTotal: null == freestandingTotal ? _self.freestandingTotal : freestandingTotal // ignore: cast_nullable_to_non_nullable
as int,freestandingShare: null == freestandingShare ? _self.freestandingShare : freestandingShare // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [AcInstallModel].
extension AcInstallModelPatterns on AcInstallModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _AcInstallModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _AcInstallModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _AcInstallModel value)  $default,){
final _that = this;
switch (_that) {
case _AcInstallModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _AcInstallModel value)?  $default,){
final _that = this;
switch (_that) {
case _AcInstallModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  int splitTotal,  int splitShare,  int windowTotal,  int windowShare,  int freestandingTotal,  int freestandingShare,  String note,  String technicianId,  String technicianName, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _AcInstallModel() when $default != null:
return $default(_that.id,_that.splitTotal,_that.splitShare,_that.windowTotal,_that.windowShare,_that.freestandingTotal,_that.freestandingShare,_that.note,_that.technicianId,_that.technicianName,_that.date,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  int splitTotal,  int splitShare,  int windowTotal,  int windowShare,  int freestandingTotal,  int freestandingShare,  String note,  String technicianId,  String technicianName, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _AcInstallModel():
return $default(_that.id,_that.splitTotal,_that.splitShare,_that.windowTotal,_that.windowShare,_that.freestandingTotal,_that.freestandingShare,_that.note,_that.technicianId,_that.technicianName,_that.date,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  int splitTotal,  int splitShare,  int windowTotal,  int windowShare,  int freestandingTotal,  int freestandingShare,  String note,  String technicianId,  String technicianName, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _AcInstallModel() when $default != null:
return $default(_that.id,_that.splitTotal,_that.splitShare,_that.windowTotal,_that.windowShare,_that.freestandingTotal,_that.freestandingShare,_that.note,_that.technicianId,_that.technicianName,_that.date,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _AcInstallModel implements AcInstallModel {
  const _AcInstallModel({this.id = '', this.splitTotal = 0, this.splitShare = 0, this.windowTotal = 0, this.windowShare = 0, this.freestandingTotal = 0, this.freestandingShare = 0, this.note = '', this.technicianId = '', this.technicianName = '', @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.date, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt, @JsonKey(defaultValue: false) this.isDeleted = false, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.deletedAt});
  factory _AcInstallModel.fromJson(Map<String, dynamic> json) => _$AcInstallModelFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  int splitTotal;
@override@JsonKey() final  int splitShare;
@override@JsonKey() final  int windowTotal;
@override@JsonKey() final  int windowShare;
@override@JsonKey() final  int freestandingTotal;
@override@JsonKey() final  int freestandingShare;
@override@JsonKey() final  String note;
/// Optional attribution to a roster technician; '' means the owner.
@override@JsonKey() final  String technicianId;
@override@JsonKey() final  String technicianName;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? date;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;
@override@JsonKey(defaultValue: false) final  bool isDeleted;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? deletedAt;

/// Create a copy of AcInstallModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$AcInstallModelCopyWith<_AcInstallModel> get copyWith => __$AcInstallModelCopyWithImpl<_AcInstallModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$AcInstallModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _AcInstallModel&&(identical(other.id, id) || other.id == id)&&(identical(other.splitTotal, splitTotal) || other.splitTotal == splitTotal)&&(identical(other.splitShare, splitShare) || other.splitShare == splitShare)&&(identical(other.windowTotal, windowTotal) || other.windowTotal == windowTotal)&&(identical(other.windowShare, windowShare) || other.windowShare == windowShare)&&(identical(other.freestandingTotal, freestandingTotal) || other.freestandingTotal == freestandingTotal)&&(identical(other.freestandingShare, freestandingShare) || other.freestandingShare == freestandingShare)&&(identical(other.note, note) || other.note == note)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.technicianName, technicianName) || other.technicianName == technicianName)&&(identical(other.date, date) || other.date == date)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,splitTotal,splitShare,windowTotal,windowShare,freestandingTotal,freestandingShare,note,technicianId,technicianName,date,createdAt,updatedAt,isDeleted,deletedAt);
}

@override
String toString() {
    return 'AcInstallModel(id: $id, splitTotal: $splitTotal, splitShare: $splitShare, windowTotal: $windowTotal, windowShare: $windowShare, freestandingTotal: $freestandingTotal, freestandingShare: $freestandingShare, note: $note, technicianId: $technicianId, technicianName: $technicianName, date: $date, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$AcInstallModelCopyWith<$Res> implements $AcInstallModelCopyWith<$Res> {
  factory _$AcInstallModelCopyWith(_AcInstallModel value, $Res Function(_AcInstallModel) _then) = __$AcInstallModelCopyWithImpl;
@override @useResult
$Res call({
 String id, int splitTotal, int splitShare, int windowTotal, int windowShare, int freestandingTotal, int freestandingShare, String note, String technicianId, String technicianName,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? date,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? deletedAt
});




}
/// @nodoc
class __$AcInstallModelCopyWithImpl<$Res>
    implements _$AcInstallModelCopyWith<$Res> {
  __$AcInstallModelCopyWithImpl(this._self, this._then);

  final _AcInstallModel _self;
  final $Res Function(_AcInstallModel) _then;

/// Create a copy of AcInstallModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? splitTotal = null,Object? splitShare = null,Object? windowTotal = null,Object? windowShare = null,Object? freestandingTotal = null,Object? freestandingShare = null,Object? note = null,Object? technicianId = null,Object? technicianName = null,Object? date = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(_AcInstallModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,splitTotal: null == splitTotal ? _self.splitTotal : splitTotal // ignore: cast_nullable_to_non_nullable
as int,splitShare: null == splitShare ? _self.splitShare : splitShare // ignore: cast_nullable_to_non_nullable
as int,windowTotal: null == windowTotal ? _self.windowTotal : windowTotal // ignore: cast_nullable_to_non_nullable
as int,windowShare: null == windowShare ? _self.windowShare : windowShare // ignore: cast_nullable_to_non_nullable
as int,freestandingTotal: null == freestandingTotal ? _self.freestandingTotal : freestandingTotal // ignore: cast_nullable_to_non_nullable
as int,freestandingShare: null == freestandingShare ? _self.freestandingShare : freestandingShare // ignore: cast_nullable_to_non_nullable
as int,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
