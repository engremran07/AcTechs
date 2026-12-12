// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_batch.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ImportBatch {

 String get id; String get companyId; String get companyName; String get fileName; String get fileSha; String get presetId; int get rowCount; int get importedCount; int get skippedCount; List<String> get jobIds;@JsonKey(defaultValue: false) bool get rolledBack;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get rolledBackAt;
/// Create a copy of ImportBatch
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportBatchCopyWith<ImportBatch> get copyWith => _$ImportBatchCopyWithImpl<ImportBatch>(this as ImportBatch, _$identity);

  /// Serializes this ImportBatch to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ImportBatch;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportBatch&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.companyId, _this.companyId) || other.companyId == _this.companyId)&&(identical(other.companyName, _this.companyName) || other.companyName == _this.companyName)&&(identical(other.fileName, _this.fileName) || other.fileName == _this.fileName)&&(identical(other.fileSha, _this.fileSha) || other.fileSha == _this.fileSha)&&(identical(other.presetId, _this.presetId) || other.presetId == _this.presetId)&&(identical(other.rowCount, _this.rowCount) || other.rowCount == _this.rowCount)&&(identical(other.importedCount, _this.importedCount) || other.importedCount == _this.importedCount)&&(identical(other.skippedCount, _this.skippedCount) || other.skippedCount == _this.skippedCount)&&const DeepCollectionEquality().equals(other.jobIds, _this.jobIds)&&(identical(other.rolledBack, _this.rolledBack) || other.rolledBack == _this.rolledBack)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.rolledBackAt, _this.rolledBackAt) || other.rolledBackAt == _this.rolledBackAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImportBatch;
  return Object.hash(runtimeType,_this.id,_this.companyId,_this.companyName,_this.fileName,_this.fileSha,_this.presetId,_this.rowCount,_this.importedCount,_this.skippedCount,const DeepCollectionEquality().hash(_this.jobIds),_this.rolledBack,_this.createdAt,_this.rolledBackAt);
}

@override
String toString() {
  final _this = this as ImportBatch;
  return 'ImportBatch(id: ${_this.id}, companyId: ${_this.companyId}, companyName: ${_this.companyName}, fileName: ${_this.fileName}, fileSha: ${_this.fileSha}, presetId: ${_this.presetId}, rowCount: ${_this.rowCount}, importedCount: ${_this.importedCount}, skippedCount: ${_this.skippedCount}, jobIds: ${_this.jobIds}, rolledBack: ${_this.rolledBack}, createdAt: ${_this.createdAt}, rolledBackAt: ${_this.rolledBackAt})';
}


}

/// @nodoc
abstract mixin class $ImportBatchCopyWith<$Res>  {
  factory $ImportBatchCopyWith(ImportBatch value, $Res Function(ImportBatch) _then) = _$ImportBatchCopyWithImpl;
@useResult
$Res call({
 String id, String companyId, String companyName, String fileName, String fileSha, String presetId, int rowCount, int importedCount, int skippedCount, List<String> jobIds,@JsonKey(defaultValue: false) bool rolledBack,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? rolledBackAt
});




}
/// @nodoc
class _$ImportBatchCopyWithImpl<$Res>
    implements $ImportBatchCopyWith<$Res> {
  _$ImportBatchCopyWithImpl(this._self, this._then);

  final ImportBatch _self;
  final $Res Function(ImportBatch) _then;

/// Create a copy of ImportBatch
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? fileName = null,Object? fileSha = null,Object? presetId = null,Object? rowCount = null,Object? importedCount = null,Object? skippedCount = null,Object? jobIds = null,Object? rolledBack = null,Object? createdAt = freezed,Object? rolledBackAt = freezed,}) {
  return _then(ImportBatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,fileSha: null == fileSha ? _self.fileSha : fileSha // ignore: cast_nullable_to_non_nullable
as String,presetId: null == presetId ? _self.presetId : presetId // ignore: cast_nullable_to_non_nullable
as String,rowCount: null == rowCount ? _self.rowCount : rowCount // ignore: cast_nullable_to_non_nullable
as int,importedCount: null == importedCount ? _self.importedCount : importedCount // ignore: cast_nullable_to_non_nullable
as int,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,jobIds: null == jobIds ? _self.jobIds : jobIds // ignore: cast_nullable_to_non_nullable
as List<String>,rolledBack: null == rolledBack ? _self.rolledBack : rolledBack // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rolledBackAt: freezed == rolledBackAt ? _self.rolledBackAt : rolledBackAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportBatch].
extension ImportBatchPatterns on ImportBatch {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportBatch value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportBatch() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportBatch value)  $default,){
final _that = this;
switch (_that) {
case _ImportBatch():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportBatch value)?  $default,){
final _that = this;
switch (_that) {
case _ImportBatch() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String fileName,  String fileSha,  String presetId,  int rowCount,  int importedCount,  int skippedCount,  List<String> jobIds, @JsonKey(defaultValue: false)  bool rolledBack, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? rolledBackAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportBatch() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.fileName,_that.fileSha,_that.presetId,_that.rowCount,_that.importedCount,_that.skippedCount,_that.jobIds,_that.rolledBack,_that.createdAt,_that.rolledBackAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String fileName,  String fileSha,  String presetId,  int rowCount,  int importedCount,  int skippedCount,  List<String> jobIds, @JsonKey(defaultValue: false)  bool rolledBack, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? rolledBackAt)  $default,) {final _that = this;
switch (_that) {
case _ImportBatch():
return $default(_that.id,_that.companyId,_that.companyName,_that.fileName,_that.fileSha,_that.presetId,_that.rowCount,_that.importedCount,_that.skippedCount,_that.jobIds,_that.rolledBack,_that.createdAt,_that.rolledBackAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String companyId,  String companyName,  String fileName,  String fileSha,  String presetId,  int rowCount,  int importedCount,  int skippedCount,  List<String> jobIds, @JsonKey(defaultValue: false)  bool rolledBack, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? rolledBackAt)?  $default,) {final _that = this;
switch (_that) {
case _ImportBatch() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.fileName,_that.fileSha,_that.presetId,_that.rowCount,_that.importedCount,_that.skippedCount,_that.jobIds,_that.rolledBack,_that.createdAt,_that.rolledBackAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImportBatch implements ImportBatch {
  const _ImportBatch({this.id = '', this.companyId = '', this.companyName = '', this.fileName = '', this.fileSha = '', this.presetId = '', this.rowCount = 0, this.importedCount = 0, this.skippedCount = 0,  List<String> jobIds = const <String>[], @JsonKey(defaultValue: false) this.rolledBack = false, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.rolledBackAt}): _jobIds = jobIds;
  factory _ImportBatch.fromJson(Map<String, dynamic> json) => _$ImportBatchFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String companyId;
@override@JsonKey() final  String companyName;
@override@JsonKey() final  String fileName;
@override@JsonKey() final  String fileSha;
@override@JsonKey() final  String presetId;
@override@JsonKey() final  int rowCount;
@override@JsonKey() final  int importedCount;
@override@JsonKey() final  int skippedCount;
 final  List<String> _jobIds;
@override@JsonKey() List<String> get jobIds {
  if (_jobIds is EqualUnmodifiableListView) return _jobIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_jobIds);
}

@override@JsonKey(defaultValue: false) final  bool rolledBack;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? rolledBackAt;

/// Create a copy of ImportBatch
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportBatchCopyWith<_ImportBatch> get copyWith => __$ImportBatchCopyWithImpl<_ImportBatch>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImportBatchToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportBatch&&(identical(other.id, id) || other.id == id)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.fileName, fileName) || other.fileName == fileName)&&(identical(other.fileSha, fileSha) || other.fileSha == fileSha)&&(identical(other.presetId, presetId) || other.presetId == presetId)&&(identical(other.rowCount, rowCount) || other.rowCount == rowCount)&&(identical(other.importedCount, importedCount) || other.importedCount == importedCount)&&(identical(other.skippedCount, skippedCount) || other.skippedCount == skippedCount)&&const DeepCollectionEquality().equals(other.jobIds, _jobIds)&&(identical(other.rolledBack, rolledBack) || other.rolledBack == rolledBack)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.rolledBackAt, rolledBackAt) || other.rolledBackAt == rolledBackAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,companyId,companyName,fileName,fileSha,presetId,rowCount,importedCount,skippedCount,const DeepCollectionEquality().hash(_jobIds),rolledBack,createdAt,rolledBackAt);
}

@override
String toString() {
    return 'ImportBatch(id: $id, companyId: $companyId, companyName: $companyName, fileName: $fileName, fileSha: $fileSha, presetId: $presetId, rowCount: $rowCount, importedCount: $importedCount, skippedCount: $skippedCount, jobIds: $jobIds, rolledBack: $rolledBack, createdAt: $createdAt, rolledBackAt: $rolledBackAt)';
}


}

/// @nodoc
abstract mixin class _$ImportBatchCopyWith<$Res> implements $ImportBatchCopyWith<$Res> {
  factory _$ImportBatchCopyWith(_ImportBatch value, $Res Function(_ImportBatch) _then) = __$ImportBatchCopyWithImpl;
@override @useResult
$Res call({
 String id, String companyId, String companyName, String fileName, String fileSha, String presetId, int rowCount, int importedCount, int skippedCount, List<String> jobIds,@JsonKey(defaultValue: false) bool rolledBack,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? rolledBackAt
});




}
/// @nodoc
class __$ImportBatchCopyWithImpl<$Res>
    implements _$ImportBatchCopyWith<$Res> {
  __$ImportBatchCopyWithImpl(this._self, this._then);

  final _ImportBatch _self;
  final $Res Function(_ImportBatch) _then;

/// Create a copy of ImportBatch
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? fileName = null,Object? fileSha = null,Object? presetId = null,Object? rowCount = null,Object? importedCount = null,Object? skippedCount = null,Object? jobIds = null,Object? rolledBack = null,Object? createdAt = freezed,Object? rolledBackAt = freezed,}) {
  return _then(_ImportBatch(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,fileName: null == fileName ? _self.fileName : fileName // ignore: cast_nullable_to_non_nullable
as String,fileSha: null == fileSha ? _self.fileSha : fileSha // ignore: cast_nullable_to_non_nullable
as String,presetId: null == presetId ? _self.presetId : presetId // ignore: cast_nullable_to_non_nullable
as String,rowCount: null == rowCount ? _self.rowCount : rowCount // ignore: cast_nullable_to_non_nullable
as int,importedCount: null == importedCount ? _self.importedCount : importedCount // ignore: cast_nullable_to_non_nullable
as int,skippedCount: null == skippedCount ? _self.skippedCount : skippedCount // ignore: cast_nullable_to_non_nullable
as int,jobIds: null == jobIds ? _self._jobIds : jobIds // ignore: cast_nullable_to_non_nullable
as List<String>,rolledBack: null == rolledBack ? _self.rolledBack : rolledBack // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,rolledBackAt: freezed == rolledBackAt ? _self.rolledBackAt : rolledBackAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
