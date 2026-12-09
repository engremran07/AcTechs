// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'import_preset.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ImportPreset {

 String get id; String get companyId; String get companyName; String get name; String get sheetName; int get headerRow;/// Hash of the normalized header row, used to auto-select this preset.
 String get fingerprint;@JsonKey(fromJson: _stringMapFromJson) Map<String, String> get mappings;@JsonKey(fromJson: _stringMapFromJson) Map<String, String> get defaults; String get dateFormat; bool get hasTotalsRow;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get lastUsedAt;
/// Create a copy of ImportPreset
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ImportPresetCopyWith<ImportPreset> get copyWith => _$ImportPresetCopyWithImpl<ImportPreset>(this as ImportPreset, _$identity);

  /// Serializes this ImportPreset to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ImportPreset;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ImportPreset&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.companyId, _this.companyId) || other.companyId == _this.companyId)&&(identical(other.companyName, _this.companyName) || other.companyName == _this.companyName)&&(identical(other.name, _this.name) || other.name == _this.name)&&(identical(other.sheetName, _this.sheetName) || other.sheetName == _this.sheetName)&&(identical(other.headerRow, _this.headerRow) || other.headerRow == _this.headerRow)&&(identical(other.fingerprint, _this.fingerprint) || other.fingerprint == _this.fingerprint)&&const DeepCollectionEquality().equals(other.mappings, _this.mappings)&&const DeepCollectionEquality().equals(other.defaults, _this.defaults)&&(identical(other.dateFormat, _this.dateFormat) || other.dateFormat == _this.dateFormat)&&(identical(other.hasTotalsRow, _this.hasTotalsRow) || other.hasTotalsRow == _this.hasTotalsRow)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.lastUsedAt, _this.lastUsedAt) || other.lastUsedAt == _this.lastUsedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ImportPreset;
  return Object.hash(runtimeType,_this.id,_this.companyId,_this.companyName,_this.name,_this.sheetName,_this.headerRow,_this.fingerprint,const DeepCollectionEquality().hash(_this.mappings),const DeepCollectionEquality().hash(_this.defaults),_this.dateFormat,_this.hasTotalsRow,_this.createdAt,_this.updatedAt,_this.lastUsedAt);
}

@override
String toString() {
  final _this = this as ImportPreset;
  return 'ImportPreset(id: ${_this.id}, companyId: ${_this.companyId}, companyName: ${_this.companyName}, name: ${_this.name}, sheetName: ${_this.sheetName}, headerRow: ${_this.headerRow}, fingerprint: ${_this.fingerprint}, mappings: ${_this.mappings}, defaults: ${_this.defaults}, dateFormat: ${_this.dateFormat}, hasTotalsRow: ${_this.hasTotalsRow}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, lastUsedAt: ${_this.lastUsedAt})';
}


}

/// @nodoc
abstract mixin class $ImportPresetCopyWith<$Res>  {
  factory $ImportPresetCopyWith(ImportPreset value, $Res Function(ImportPreset) _then) = _$ImportPresetCopyWithImpl;
@useResult
$Res call({
 String id, String companyId, String companyName, String name, String sheetName, int headerRow, String fingerprint,@JsonKey(fromJson: _stringMapFromJson) Map<String, String> mappings,@JsonKey(fromJson: _stringMapFromJson) Map<String, String> defaults, String dateFormat, bool hasTotalsRow,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? lastUsedAt
});




}
/// @nodoc
class _$ImportPresetCopyWithImpl<$Res>
    implements $ImportPresetCopyWith<$Res> {
  _$ImportPresetCopyWithImpl(this._self, this._then);

  final ImportPreset _self;
  final $Res Function(ImportPreset) _then;

/// Create a copy of ImportPreset
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? name = null,Object? sheetName = null,Object? headerRow = null,Object? fingerprint = null,Object? mappings = null,Object? defaults = null,Object? dateFormat = null,Object? hasTotalsRow = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? lastUsedAt = freezed,}) {
  return _then(ImportPreset(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sheetName: null == sheetName ? _self.sheetName : sheetName // ignore: cast_nullable_to_non_nullable
as String,headerRow: null == headerRow ? _self.headerRow : headerRow // ignore: cast_nullable_to_non_nullable
as int,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,mappings: null == mappings ? _self.mappings : mappings // ignore: cast_nullable_to_non_nullable
as Map<String, String>,defaults: null == defaults ? _self.defaults : defaults // ignore: cast_nullable_to_non_nullable
as Map<String, String>,dateFormat: null == dateFormat ? _self.dateFormat : dateFormat // ignore: cast_nullable_to_non_nullable
as String,hasTotalsRow: null == hasTotalsRow ? _self.hasTotalsRow : hasTotalsRow // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [ImportPreset].
extension ImportPresetPatterns on ImportPreset {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ImportPreset value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ImportPreset() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ImportPreset value)  $default,){
final _that = this;
switch (_that) {
case _ImportPreset():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ImportPreset value)?  $default,){
final _that = this;
switch (_that) {
case _ImportPreset() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String name,  String sheetName,  int headerRow,  String fingerprint, @JsonKey(fromJson: _stringMapFromJson)  Map<String, String> mappings, @JsonKey(fromJson: _stringMapFromJson)  Map<String, String> defaults,  String dateFormat,  bool hasTotalsRow, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? lastUsedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ImportPreset() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.name,_that.sheetName,_that.headerRow,_that.fingerprint,_that.mappings,_that.defaults,_that.dateFormat,_that.hasTotalsRow,_that.createdAt,_that.updatedAt,_that.lastUsedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String name,  String sheetName,  int headerRow,  String fingerprint, @JsonKey(fromJson: _stringMapFromJson)  Map<String, String> mappings, @JsonKey(fromJson: _stringMapFromJson)  Map<String, String> defaults,  String dateFormat,  bool hasTotalsRow, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? lastUsedAt)  $default,) {final _that = this;
switch (_that) {
case _ImportPreset():
return $default(_that.id,_that.companyId,_that.companyName,_that.name,_that.sheetName,_that.headerRow,_that.fingerprint,_that.mappings,_that.defaults,_that.dateFormat,_that.hasTotalsRow,_that.createdAt,_that.updatedAt,_that.lastUsedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String companyId,  String companyName,  String name,  String sheetName,  int headerRow,  String fingerprint, @JsonKey(fromJson: _stringMapFromJson)  Map<String, String> mappings, @JsonKey(fromJson: _stringMapFromJson)  Map<String, String> defaults,  String dateFormat,  bool hasTotalsRow, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? lastUsedAt)?  $default,) {final _that = this;
switch (_that) {
case _ImportPreset() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.name,_that.sheetName,_that.headerRow,_that.fingerprint,_that.mappings,_that.defaults,_that.dateFormat,_that.hasTotalsRow,_that.createdAt,_that.updatedAt,_that.lastUsedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ImportPreset implements ImportPreset {
  const _ImportPreset({this.id = '', this.companyId = '', this.companyName = '', this.name = '', this.sheetName = '', this.headerRow = 0, this.fingerprint = '', @JsonKey(fromJson: _stringMapFromJson)  Map<String, String> mappings = const <String, String>{}, @JsonKey(fromJson: _stringMapFromJson)  Map<String, String> defaults = const <String, String>{}, this.dateFormat = 'auto', this.hasTotalsRow = false, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.lastUsedAt}): _mappings = mappings,_defaults = defaults;
  factory _ImportPreset.fromJson(Map<String, dynamic> json) => _$ImportPresetFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String companyId;
@override@JsonKey() final  String companyName;
@override@JsonKey() final  String name;
@override@JsonKey() final  String sheetName;
@override@JsonKey() final  int headerRow;
/// Hash of the normalized header row, used to auto-select this preset.
@override@JsonKey() final  String fingerprint;
 final  Map<String, String> _mappings;
@override@JsonKey(fromJson: _stringMapFromJson) Map<String, String> get mappings {
  if (_mappings is EqualUnmodifiableMapView) return _mappings;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_mappings);
}

 final  Map<String, String> _defaults;
@override@JsonKey(fromJson: _stringMapFromJson) Map<String, String> get defaults {
  if (_defaults is EqualUnmodifiableMapView) return _defaults;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableMapView(_defaults);
}

@override@JsonKey() final  String dateFormat;
@override@JsonKey() final  bool hasTotalsRow;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? lastUsedAt;

/// Create a copy of ImportPreset
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ImportPresetCopyWith<_ImportPreset> get copyWith => __$ImportPresetCopyWithImpl<_ImportPreset>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ImportPresetToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ImportPreset&&(identical(other.id, id) || other.id == id)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.name, name) || other.name == name)&&(identical(other.sheetName, sheetName) || other.sheetName == sheetName)&&(identical(other.headerRow, headerRow) || other.headerRow == headerRow)&&(identical(other.fingerprint, fingerprint) || other.fingerprint == fingerprint)&&const DeepCollectionEquality().equals(other.mappings, _mappings)&&const DeepCollectionEquality().equals(other.defaults, _defaults)&&(identical(other.dateFormat, dateFormat) || other.dateFormat == dateFormat)&&(identical(other.hasTotalsRow, hasTotalsRow) || other.hasTotalsRow == hasTotalsRow)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.lastUsedAt, lastUsedAt) || other.lastUsedAt == lastUsedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,companyId,companyName,name,sheetName,headerRow,fingerprint,const DeepCollectionEquality().hash(_mappings),const DeepCollectionEquality().hash(_defaults),dateFormat,hasTotalsRow,createdAt,updatedAt,lastUsedAt);
}

@override
String toString() {
    return 'ImportPreset(id: $id, companyId: $companyId, companyName: $companyName, name: $name, sheetName: $sheetName, headerRow: $headerRow, fingerprint: $fingerprint, mappings: $mappings, defaults: $defaults, dateFormat: $dateFormat, hasTotalsRow: $hasTotalsRow, createdAt: $createdAt, updatedAt: $updatedAt, lastUsedAt: $lastUsedAt)';
}


}

/// @nodoc
abstract mixin class _$ImportPresetCopyWith<$Res> implements $ImportPresetCopyWith<$Res> {
  factory _$ImportPresetCopyWith(_ImportPreset value, $Res Function(_ImportPreset) _then) = __$ImportPresetCopyWithImpl;
@override @useResult
$Res call({
 String id, String companyId, String companyName, String name, String sheetName, int headerRow, String fingerprint,@JsonKey(fromJson: _stringMapFromJson) Map<String, String> mappings,@JsonKey(fromJson: _stringMapFromJson) Map<String, String> defaults, String dateFormat, bool hasTotalsRow,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? lastUsedAt
});




}
/// @nodoc
class __$ImportPresetCopyWithImpl<$Res>
    implements _$ImportPresetCopyWith<$Res> {
  __$ImportPresetCopyWithImpl(this._self, this._then);

  final _ImportPreset _self;
  final $Res Function(_ImportPreset) _then;

/// Create a copy of ImportPreset
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? name = null,Object? sheetName = null,Object? headerRow = null,Object? fingerprint = null,Object? mappings = null,Object? defaults = null,Object? dateFormat = null,Object? hasTotalsRow = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? lastUsedAt = freezed,}) {
  return _then(_ImportPreset(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,sheetName: null == sheetName ? _self.sheetName : sheetName // ignore: cast_nullable_to_non_nullable
as String,headerRow: null == headerRow ? _self.headerRow : headerRow // ignore: cast_nullable_to_non_nullable
as int,fingerprint: null == fingerprint ? _self.fingerprint : fingerprint // ignore: cast_nullable_to_non_nullable
as String,mappings: null == mappings ? _self._mappings : mappings // ignore: cast_nullable_to_non_nullable
as Map<String, String>,defaults: null == defaults ? _self._defaults : defaults // ignore: cast_nullable_to_non_nullable
as Map<String, String>,dateFormat: null == dateFormat ? _self.dateFormat : dateFormat // ignore: cast_nullable_to_non_nullable
as String,hasTotalsRow: null == hasTotalsRow ? _self.hasTotalsRow : hasTotalsRow // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,lastUsedAt: freezed == lastUsedAt ? _self.lastUsedAt : lastUsedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
