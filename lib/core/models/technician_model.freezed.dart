// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'technician_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$TechnicianPhone {

 String get e164;/// 'PK' or 'SA'.
 String get country; bool get isPrimary;
/// Create a copy of TechnicianPhone
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TechnicianPhoneCopyWith<TechnicianPhone> get copyWith => _$TechnicianPhoneCopyWithImpl<TechnicianPhone>(this as TechnicianPhone, _$identity);

  /// Serializes this TechnicianPhone to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TechnicianPhone;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TechnicianPhone&&(identical(other.e164, _this.e164) || other.e164 == _this.e164)&&(identical(other.country, _this.country) || other.country == _this.country)&&(identical(other.isPrimary, _this.isPrimary) || other.isPrimary == _this.isPrimary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TechnicianPhone;
  return Object.hash(runtimeType,_this.e164,_this.country,_this.isPrimary);
}

@override
String toString() {
  final _this = this as TechnicianPhone;
  return 'TechnicianPhone(e164: ${_this.e164}, country: ${_this.country}, isPrimary: ${_this.isPrimary})';
}


}

/// @nodoc
abstract mixin class $TechnicianPhoneCopyWith<$Res>  {
  factory $TechnicianPhoneCopyWith(TechnicianPhone value, $Res Function(TechnicianPhone) _then) = _$TechnicianPhoneCopyWithImpl;
@useResult
$Res call({
 String e164, String country, bool isPrimary
});




}
/// @nodoc
class _$TechnicianPhoneCopyWithImpl<$Res>
    implements $TechnicianPhoneCopyWith<$Res> {
  _$TechnicianPhoneCopyWithImpl(this._self, this._then);

  final TechnicianPhone _self;
  final $Res Function(TechnicianPhone) _then;

/// Create a copy of TechnicianPhone
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? e164 = null,Object? country = null,Object? isPrimary = null,}) {
  return _then(TechnicianPhone(
e164: null == e164 ? _self.e164 : e164 // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,isPrimary: null == isPrimary ? _self.isPrimary : isPrimary // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}

}


/// Adds pattern-matching-related methods to [TechnicianPhone].
extension TechnicianPhonePatterns on TechnicianPhone {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TechnicianPhone value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TechnicianPhone() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TechnicianPhone value)  $default,){
final _that = this;
switch (_that) {
case _TechnicianPhone():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TechnicianPhone value)?  $default,){
final _that = this;
switch (_that) {
case _TechnicianPhone() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String e164,  String country,  bool isPrimary)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TechnicianPhone() when $default != null:
return $default(_that.e164,_that.country,_that.isPrimary);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String e164,  String country,  bool isPrimary)  $default,) {final _that = this;
switch (_that) {
case _TechnicianPhone():
return $default(_that.e164,_that.country,_that.isPrimary);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String e164,  String country,  bool isPrimary)?  $default,) {final _that = this;
switch (_that) {
case _TechnicianPhone() when $default != null:
return $default(_that.e164,_that.country,_that.isPrimary);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _TechnicianPhone implements TechnicianPhone {
  const _TechnicianPhone({this.e164 = '', this.country = 'SA', this.isPrimary = false});
  factory _TechnicianPhone.fromJson(Map<String, dynamic> json) => _$TechnicianPhoneFromJson(json);

@override@JsonKey() final  String e164;
/// 'PK' or 'SA'.
@override@JsonKey() final  String country;
@override@JsonKey() final  bool isPrimary;

/// Create a copy of TechnicianPhone
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TechnicianPhoneCopyWith<_TechnicianPhone> get copyWith => __$TechnicianPhoneCopyWithImpl<_TechnicianPhone>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TechnicianPhoneToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TechnicianPhone&&(identical(other.e164, e164) || other.e164 == e164)&&(identical(other.country, country) || other.country == country)&&(identical(other.isPrimary, isPrimary) || other.isPrimary == isPrimary));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,e164,country,isPrimary);
}

@override
String toString() {
    return 'TechnicianPhone(e164: $e164, country: $country, isPrimary: $isPrimary)';
}


}

/// @nodoc
abstract mixin class _$TechnicianPhoneCopyWith<$Res> implements $TechnicianPhoneCopyWith<$Res> {
  factory _$TechnicianPhoneCopyWith(_TechnicianPhone value, $Res Function(_TechnicianPhone) _then) = __$TechnicianPhoneCopyWithImpl;
@override @useResult
$Res call({
 String e164, String country, bool isPrimary
});




}
/// @nodoc
class __$TechnicianPhoneCopyWithImpl<$Res>
    implements _$TechnicianPhoneCopyWith<$Res> {
  __$TechnicianPhoneCopyWithImpl(this._self, this._then);

  final _TechnicianPhone _self;
  final $Res Function(_TechnicianPhone) _then;

/// Create a copy of TechnicianPhone
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? e164 = null,Object? country = null,Object? isPrimary = null,}) {
  return _then(_TechnicianPhone(
e164: null == e164 ? _self.e164 : e164 // ignore: cast_nullable_to_non_nullable
as String,country: null == country ? _self.country : country // ignore: cast_nullable_to_non_nullable
as String,isPrimary: null == isPrimary ? _self.isPrimary : isPrimary // ignore: cast_nullable_to_non_nullable
as bool,
  ));
}


}


/// @nodoc
mixin _$TechnicianProfile {

 String get id; String get name; List<TechnicianPhone> get phones; String get note; bool get archived;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;
/// Create a copy of TechnicianProfile
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$TechnicianProfileCopyWith<TechnicianProfile> get copyWith => _$TechnicianProfileCopyWithImpl<TechnicianProfile>(this as TechnicianProfile, _$identity);

  /// Serializes this TechnicianProfile to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as TechnicianProfile;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is TechnicianProfile&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.name, _this.name) || other.name == _this.name)&&const DeepCollectionEquality().equals(other.phones, _this.phones)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.archived, _this.archived) || other.archived == _this.archived)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as TechnicianProfile;
  return Object.hash(runtimeType,_this.id,_this.name,const DeepCollectionEquality().hash(_this.phones),_this.note,_this.archived,_this.createdAt,_this.updatedAt);
}

@override
String toString() {
  final _this = this as TechnicianProfile;
  return 'TechnicianProfile(id: ${_this.id}, name: ${_this.name}, phones: ${_this.phones}, note: ${_this.note}, archived: ${_this.archived}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $TechnicianProfileCopyWith<$Res>  {
  factory $TechnicianProfileCopyWith(TechnicianProfile value, $Res Function(TechnicianProfile) _then) = _$TechnicianProfileCopyWithImpl;
@useResult
$Res call({
 String id, String name, List<TechnicianPhone> phones, String note, bool archived,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class _$TechnicianProfileCopyWithImpl<$Res>
    implements $TechnicianProfileCopyWith<$Res> {
  _$TechnicianProfileCopyWithImpl(this._self, this._then);

  final TechnicianProfile _self;
  final $Res Function(TechnicianProfile) _then;

/// Create a copy of TechnicianProfile
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? name = null,Object? phones = null,Object? note = null,Object? archived = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(TechnicianProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phones: null == phones ? _self.phones : phones // ignore: cast_nullable_to_non_nullable
as List<TechnicianPhone>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [TechnicianProfile].
extension TechnicianProfilePatterns on TechnicianProfile {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _TechnicianProfile value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _TechnicianProfile() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _TechnicianProfile value)  $default,){
final _that = this;
switch (_that) {
case _TechnicianProfile():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _TechnicianProfile value)?  $default,){
final _that = this;
switch (_that) {
case _TechnicianProfile() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String name,  List<TechnicianPhone> phones,  String note,  bool archived, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _TechnicianProfile() when $default != null:
return $default(_that.id,_that.name,_that.phones,_that.note,_that.archived,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String name,  List<TechnicianPhone> phones,  String note,  bool archived, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _TechnicianProfile():
return $default(_that.id,_that.name,_that.phones,_that.note,_that.archived,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String name,  List<TechnicianPhone> phones,  String note,  bool archived, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _TechnicianProfile() when $default != null:
return $default(_that.id,_that.name,_that.phones,_that.note,_that.archived,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _TechnicianProfile implements TechnicianProfile {
  const _TechnicianProfile({this.id = '', this.name = '',  List<TechnicianPhone> phones = const <TechnicianPhone>[], this.note = '', this.archived = false, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt}): _phones = phones;
  factory _TechnicianProfile.fromJson(Map<String, dynamic> json) => _$TechnicianProfileFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String name;
 final  List<TechnicianPhone> _phones;
@override@JsonKey() List<TechnicianPhone> get phones {
  if (_phones is EqualUnmodifiableListView) return _phones;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_phones);
}

@override@JsonKey() final  String note;
@override@JsonKey() final  bool archived;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;

/// Create a copy of TechnicianProfile
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$TechnicianProfileCopyWith<_TechnicianProfile> get copyWith => __$TechnicianProfileCopyWithImpl<_TechnicianProfile>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$TechnicianProfileToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _TechnicianProfile&&(identical(other.id, id) || other.id == id)&&(identical(other.name, name) || other.name == name)&&const DeepCollectionEquality().equals(other.phones, _phones)&&(identical(other.note, note) || other.note == note)&&(identical(other.archived, archived) || other.archived == archived)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,name,const DeepCollectionEquality().hash(_phones),note,archived,createdAt,updatedAt);
}

@override
String toString() {
    return 'TechnicianProfile(id: $id, name: $name, phones: $phones, note: $note, archived: $archived, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$TechnicianProfileCopyWith<$Res> implements $TechnicianProfileCopyWith<$Res> {
  factory _$TechnicianProfileCopyWith(_TechnicianProfile value, $Res Function(_TechnicianProfile) _then) = __$TechnicianProfileCopyWithImpl;
@override @useResult
$Res call({
 String id, String name, List<TechnicianPhone> phones, String note, bool archived,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class __$TechnicianProfileCopyWithImpl<$Res>
    implements _$TechnicianProfileCopyWith<$Res> {
  __$TechnicianProfileCopyWithImpl(this._self, this._then);

  final _TechnicianProfile _self;
  final $Res Function(_TechnicianProfile) _then;

/// Create a copy of TechnicianProfile
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? name = null,Object? phones = null,Object? note = null,Object? archived = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_TechnicianProfile(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,name: null == name ? _self.name : name // ignore: cast_nullable_to_non_nullable
as String,phones: null == phones ? _self._phones : phones // ignore: cast_nullable_to_non_nullable
as List<TechnicianPhone>,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,archived: null == archived ? _self.archived : archived // ignore: cast_nullable_to_non_nullable
as bool,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
