// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'expense_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$ExpenseModel {

 String get id; String get category; double get amount; String get note;/// 'work' for regular expenses, 'home' for home chores.
 String get expenseType;/// Optional attribution to a roster technician; '' means the owner.
 String get technicianId; String get technicianName;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get date;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;@JsonKey(defaultValue: false) bool get isDeleted;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get deletedAt;
/// Create a copy of ExpenseModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$ExpenseModelCopyWith<ExpenseModel> get copyWith => _$ExpenseModelCopyWithImpl<ExpenseModel>(this as ExpenseModel, _$identity);

  /// Serializes this ExpenseModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as ExpenseModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is ExpenseModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.category, _this.category) || other.category == _this.category)&&(identical(other.amount, _this.amount) || other.amount == _this.amount)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.expenseType, _this.expenseType) || other.expenseType == _this.expenseType)&&(identical(other.technicianId, _this.technicianId) || other.technicianId == _this.technicianId)&&(identical(other.technicianName, _this.technicianName) || other.technicianName == _this.technicianName)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as ExpenseModel;
  return Object.hash(runtimeType,_this.id,_this.category,_this.amount,_this.note,_this.expenseType,_this.technicianId,_this.technicianName,_this.date,_this.createdAt,_this.updatedAt,_this.isDeleted,_this.deletedAt);
}

@override
String toString() {
  final _this = this as ExpenseModel;
  return 'ExpenseModel(id: ${_this.id}, category: ${_this.category}, amount: ${_this.amount}, note: ${_this.note}, expenseType: ${_this.expenseType}, technicianId: ${_this.technicianId}, technicianName: ${_this.technicianName}, date: ${_this.date}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, isDeleted: ${_this.isDeleted}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $ExpenseModelCopyWith<$Res>  {
  factory $ExpenseModelCopyWith(ExpenseModel value, $Res Function(ExpenseModel) _then) = _$ExpenseModelCopyWithImpl;
@useResult
$Res call({
 String id, String category, double amount, String note, String expenseType, String technicianId, String technicianName,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? date,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? deletedAt
});




}
/// @nodoc
class _$ExpenseModelCopyWithImpl<$Res>
    implements $ExpenseModelCopyWith<$Res> {
  _$ExpenseModelCopyWithImpl(this._self, this._then);

  final ExpenseModel _self;
  final $Res Function(ExpenseModel) _then;

/// Create a copy of ExpenseModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? category = null,Object? amount = null,Object? note = null,Object? expenseType = null,Object? technicianId = null,Object? technicianName = null,Object? date = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(ExpenseModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,expenseType: null == expenseType ? _self.expenseType : expenseType // ignore: cast_nullable_to_non_nullable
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


/// Adds pattern-matching-related methods to [ExpenseModel].
extension ExpenseModelPatterns on ExpenseModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _ExpenseModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _ExpenseModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _ExpenseModel value)  $default,){
final _that = this;
switch (_that) {
case _ExpenseModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _ExpenseModel value)?  $default,){
final _that = this;
switch (_that) {
case _ExpenseModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String category,  double amount,  String note,  String expenseType,  String technicianId,  String technicianName, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _ExpenseModel() when $default != null:
return $default(_that.id,_that.category,_that.amount,_that.note,_that.expenseType,_that.technicianId,_that.technicianName,_that.date,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String category,  double amount,  String note,  String expenseType,  String technicianId,  String technicianName, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _ExpenseModel():
return $default(_that.id,_that.category,_that.amount,_that.note,_that.expenseType,_that.technicianId,_that.technicianName,_that.date,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String category,  double amount,  String note,  String expenseType,  String technicianId,  String technicianName, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _ExpenseModel() when $default != null:
return $default(_that.id,_that.category,_that.amount,_that.note,_that.expenseType,_that.technicianId,_that.technicianName,_that.date,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _ExpenseModel implements ExpenseModel {
  const _ExpenseModel({this.id = '', this.category = '', this.amount = 0.0, this.note = '', this.expenseType = 'work', this.technicianId = '', this.technicianName = '', @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.date, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt, @JsonKey(defaultValue: false) this.isDeleted = false, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.deletedAt});
  factory _ExpenseModel.fromJson(Map<String, dynamic> json) => _$ExpenseModelFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String category;
@override@JsonKey() final  double amount;
@override@JsonKey() final  String note;
/// 'work' for regular expenses, 'home' for home chores.
@override@JsonKey() final  String expenseType;
/// Optional attribution to a roster technician; '' means the owner.
@override@JsonKey() final  String technicianId;
@override@JsonKey() final  String technicianName;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? date;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;
@override@JsonKey(defaultValue: false) final  bool isDeleted;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? deletedAt;

/// Create a copy of ExpenseModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$ExpenseModelCopyWith<_ExpenseModel> get copyWith => __$ExpenseModelCopyWithImpl<_ExpenseModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$ExpenseModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _ExpenseModel&&(identical(other.id, id) || other.id == id)&&(identical(other.category, category) || other.category == category)&&(identical(other.amount, amount) || other.amount == amount)&&(identical(other.note, note) || other.note == note)&&(identical(other.expenseType, expenseType) || other.expenseType == expenseType)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.technicianName, technicianName) || other.technicianName == technicianName)&&(identical(other.date, date) || other.date == date)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,id,category,amount,note,expenseType,technicianId,technicianName,date,createdAt,updatedAt,isDeleted,deletedAt);
}

@override
String toString() {
    return 'ExpenseModel(id: $id, category: $category, amount: $amount, note: $note, expenseType: $expenseType, technicianId: $technicianId, technicianName: $technicianName, date: $date, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$ExpenseModelCopyWith<$Res> implements $ExpenseModelCopyWith<$Res> {
  factory _$ExpenseModelCopyWith(_ExpenseModel value, $Res Function(_ExpenseModel) _then) = __$ExpenseModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String category, double amount, String note, String expenseType, String technicianId, String technicianName,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? date,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? deletedAt
});




}
/// @nodoc
class __$ExpenseModelCopyWithImpl<$Res>
    implements _$ExpenseModelCopyWith<$Res> {
  __$ExpenseModelCopyWithImpl(this._self, this._then);

  final _ExpenseModel _self;
  final $Res Function(_ExpenseModel) _then;

/// Create a copy of ExpenseModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? category = null,Object? amount = null,Object? note = null,Object? expenseType = null,Object? technicianId = null,Object? technicianName = null,Object? date = freezed,Object? createdAt = freezed,Object? updatedAt = freezed,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(_ExpenseModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,category: null == category ? _self.category : category // ignore: cast_nullable_to_non_nullable
as String,amount: null == amount ? _self.amount : amount // ignore: cast_nullable_to_non_nullable
as double,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,expenseType: null == expenseType ? _self.expenseType : expenseType // ignore: cast_nullable_to_non_nullable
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
