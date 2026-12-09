// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_invoice_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyInvoiceModel {

 String get id; String get companyId; String get companyName; String get invoiceNumber; String get clientName; String get clientContact; String get customerCity; String get customerArea;@JsonKey(unknownEnumValue: JobType.installation) JobType get jobType;/// Per-type unit breakdown (installs and uninstalls, including ducts).
/// When present, [DailyInvoiceModelX.totalUnits] derives from it.
 List<AcUnit> get acUnits; int get unitsExpected;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get date; String get technicianId; String get technicianName; String get technicianPhone;@JsonKey(unknownEnumValue: DailyInvoiceStatus.pending) DailyInvoiceStatus get status; String get jobId;/// 'manual' | 'excel' | 'ocr'.
 String get source; String get note;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;
/// Create a copy of DailyInvoiceModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyInvoiceModelCopyWith<DailyInvoiceModel> get copyWith => _$DailyInvoiceModelCopyWithImpl<DailyInvoiceModel>(this as DailyInvoiceModel, _$identity);

  /// Serializes this DailyInvoiceModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as DailyInvoiceModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyInvoiceModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.companyId, _this.companyId) || other.companyId == _this.companyId)&&(identical(other.companyName, _this.companyName) || other.companyName == _this.companyName)&&(identical(other.invoiceNumber, _this.invoiceNumber) || other.invoiceNumber == _this.invoiceNumber)&&(identical(other.clientName, _this.clientName) || other.clientName == _this.clientName)&&(identical(other.clientContact, _this.clientContact) || other.clientContact == _this.clientContact)&&(identical(other.customerCity, _this.customerCity) || other.customerCity == _this.customerCity)&&(identical(other.customerArea, _this.customerArea) || other.customerArea == _this.customerArea)&&(identical(other.jobType, _this.jobType) || other.jobType == _this.jobType)&&const DeepCollectionEquality().equals(other.acUnits, _this.acUnits)&&(identical(other.unitsExpected, _this.unitsExpected) || other.unitsExpected == _this.unitsExpected)&&(identical(other.date, _this.date) || other.date == _this.date)&&(identical(other.technicianId, _this.technicianId) || other.technicianId == _this.technicianId)&&(identical(other.technicianName, _this.technicianName) || other.technicianName == _this.technicianName)&&(identical(other.technicianPhone, _this.technicianPhone) || other.technicianPhone == _this.technicianPhone)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.jobId, _this.jobId) || other.jobId == _this.jobId)&&(identical(other.source, _this.source) || other.source == _this.source)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as DailyInvoiceModel;
  return Object.hashAll([runtimeType,_this.id,_this.companyId,_this.companyName,_this.invoiceNumber,_this.clientName,_this.clientContact,_this.customerCity,_this.customerArea,_this.jobType,const DeepCollectionEquality().hash(_this.acUnits),_this.unitsExpected,_this.date,_this.technicianId,_this.technicianName,_this.technicianPhone,_this.status,_this.jobId,_this.source,_this.note,_this.createdAt,_this.updatedAt]);
}

@override
String toString() {
  final _this = this as DailyInvoiceModel;
  return 'DailyInvoiceModel(id: ${_this.id}, companyId: ${_this.companyId}, companyName: ${_this.companyName}, invoiceNumber: ${_this.invoiceNumber}, clientName: ${_this.clientName}, clientContact: ${_this.clientContact}, customerCity: ${_this.customerCity}, customerArea: ${_this.customerArea}, jobType: ${_this.jobType}, acUnits: ${_this.acUnits}, unitsExpected: ${_this.unitsExpected}, date: ${_this.date}, technicianId: ${_this.technicianId}, technicianName: ${_this.technicianName}, technicianPhone: ${_this.technicianPhone}, status: ${_this.status}, jobId: ${_this.jobId}, source: ${_this.source}, note: ${_this.note}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $DailyInvoiceModelCopyWith<$Res>  {
  factory $DailyInvoiceModelCopyWith(DailyInvoiceModel value, $Res Function(DailyInvoiceModel) _then) = _$DailyInvoiceModelCopyWithImpl;
@useResult
$Res call({
 String id, String companyId, String companyName, String invoiceNumber, String clientName, String clientContact, String customerCity, String customerArea,@JsonKey(unknownEnumValue: JobType.installation) JobType jobType, List<AcUnit> acUnits, int unitsExpected,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? date, String technicianId, String technicianName, String technicianPhone,@JsonKey(unknownEnumValue: DailyInvoiceStatus.pending) DailyInvoiceStatus status, String jobId, String source, String note,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class _$DailyInvoiceModelCopyWithImpl<$Res>
    implements $DailyInvoiceModelCopyWith<$Res> {
  _$DailyInvoiceModelCopyWithImpl(this._self, this._then);

  final DailyInvoiceModel _self;
  final $Res Function(DailyInvoiceModel) _then;

/// Create a copy of DailyInvoiceModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? invoiceNumber = null,Object? clientName = null,Object? clientContact = null,Object? customerCity = null,Object? customerArea = null,Object? jobType = null,Object? acUnits = null,Object? unitsExpected = null,Object? date = freezed,Object? technicianId = null,Object? technicianName = null,Object? technicianPhone = null,Object? status = null,Object? jobId = null,Object? source = null,Object? note = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(DailyInvoiceModel(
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
as List<AcUnit>,unitsExpected: null == unitsExpected ? _self.unitsExpected : unitsExpected // ignore: cast_nullable_to_non_nullable
as int,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,technicianPhone: null == technicianPhone ? _self.technicianPhone : technicianPhone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DailyInvoiceStatus,jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyInvoiceModel].
extension DailyInvoiceModelPatterns on DailyInvoiceModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyInvoiceModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyInvoiceModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyInvoiceModel value)  $default,){
final _that = this;
switch (_that) {
case _DailyInvoiceModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyInvoiceModel value)?  $default,){
final _that = this;
switch (_that) {
case _DailyInvoiceModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String clientName,  String clientContact,  String customerCity,  String customerArea, @JsonKey(unknownEnumValue: JobType.installation)  JobType jobType,  List<AcUnit> acUnits,  int unitsExpected, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date,  String technicianId,  String technicianName,  String technicianPhone, @JsonKey(unknownEnumValue: DailyInvoiceStatus.pending)  DailyInvoiceStatus status,  String jobId,  String source,  String note, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyInvoiceModel() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.clientName,_that.clientContact,_that.customerCity,_that.customerArea,_that.jobType,_that.acUnits,_that.unitsExpected,_that.date,_that.technicianId,_that.technicianName,_that.technicianPhone,_that.status,_that.jobId,_that.source,_that.note,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String clientName,  String clientContact,  String customerCity,  String customerArea, @JsonKey(unknownEnumValue: JobType.installation)  JobType jobType,  List<AcUnit> acUnits,  int unitsExpected, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date,  String technicianId,  String technicianName,  String technicianPhone, @JsonKey(unknownEnumValue: DailyInvoiceStatus.pending)  DailyInvoiceStatus status,  String jobId,  String source,  String note, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _DailyInvoiceModel():
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.clientName,_that.clientContact,_that.customerCity,_that.customerArea,_that.jobType,_that.acUnits,_that.unitsExpected,_that.date,_that.technicianId,_that.technicianName,_that.technicianPhone,_that.status,_that.jobId,_that.source,_that.note,_that.createdAt,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String clientName,  String clientContact,  String customerCity,  String customerArea, @JsonKey(unknownEnumValue: JobType.installation)  JobType jobType,  List<AcUnit> acUnits,  int unitsExpected, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? date,  String technicianId,  String technicianName,  String technicianPhone, @JsonKey(unknownEnumValue: DailyInvoiceStatus.pending)  DailyInvoiceStatus status,  String jobId,  String source,  String note, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _DailyInvoiceModel() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.clientName,_that.clientContact,_that.customerCity,_that.customerArea,_that.jobType,_that.acUnits,_that.unitsExpected,_that.date,_that.technicianId,_that.technicianName,_that.technicianPhone,_that.status,_that.jobId,_that.source,_that.note,_that.createdAt,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _DailyInvoiceModel implements DailyInvoiceModel {
  const _DailyInvoiceModel({this.id = '', this.companyId = '', this.companyName = '', this.invoiceNumber = '', this.clientName = '', this.clientContact = '', this.customerCity = '', this.customerArea = '', @JsonKey(unknownEnumValue: JobType.installation) this.jobType = JobType.installation,  List<AcUnit> acUnits = const <AcUnit>[], this.unitsExpected = 0, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.date, this.technicianId = '', this.technicianName = '', this.technicianPhone = '', @JsonKey(unknownEnumValue: DailyInvoiceStatus.pending) this.status = DailyInvoiceStatus.pending, this.jobId = '', this.source = 'manual', this.note = '', @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt}): _acUnits = acUnits;
  factory _DailyInvoiceModel.fromJson(Map<String, dynamic> json) => _$DailyInvoiceModelFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String companyId;
@override@JsonKey() final  String companyName;
@override@JsonKey() final  String invoiceNumber;
@override@JsonKey() final  String clientName;
@override@JsonKey() final  String clientContact;
@override@JsonKey() final  String customerCity;
@override@JsonKey() final  String customerArea;
@override@JsonKey(unknownEnumValue: JobType.installation) final  JobType jobType;
/// Per-type unit breakdown (installs and uninstalls, including ducts).
/// When present, [DailyInvoiceModelX.totalUnits] derives from it.
 final  List<AcUnit> _acUnits;
/// Per-type unit breakdown (installs and uninstalls, including ducts).
/// When present, [DailyInvoiceModelX.totalUnits] derives from it.
@override@JsonKey() List<AcUnit> get acUnits {
  if (_acUnits is EqualUnmodifiableListView) return _acUnits;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_acUnits);
}

@override@JsonKey() final  int unitsExpected;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? date;
@override@JsonKey() final  String technicianId;
@override@JsonKey() final  String technicianName;
@override@JsonKey() final  String technicianPhone;
@override@JsonKey(unknownEnumValue: DailyInvoiceStatus.pending) final  DailyInvoiceStatus status;
@override@JsonKey() final  String jobId;
/// 'manual' | 'excel' | 'ocr'.
@override@JsonKey() final  String source;
@override@JsonKey() final  String note;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;

/// Create a copy of DailyInvoiceModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyInvoiceModelCopyWith<_DailyInvoiceModel> get copyWith => __$DailyInvoiceModelCopyWithImpl<_DailyInvoiceModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyInvoiceModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyInvoiceModel&&(identical(other.id, id) || other.id == id)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.clientName, clientName) || other.clientName == clientName)&&(identical(other.clientContact, clientContact) || other.clientContact == clientContact)&&(identical(other.customerCity, customerCity) || other.customerCity == customerCity)&&(identical(other.customerArea, customerArea) || other.customerArea == customerArea)&&(identical(other.jobType, jobType) || other.jobType == jobType)&&const DeepCollectionEquality().equals(other.acUnits, _acUnits)&&(identical(other.unitsExpected, unitsExpected) || other.unitsExpected == unitsExpected)&&(identical(other.date, date) || other.date == date)&&(identical(other.technicianId, technicianId) || other.technicianId == technicianId)&&(identical(other.technicianName, technicianName) || other.technicianName == technicianName)&&(identical(other.technicianPhone, technicianPhone) || other.technicianPhone == technicianPhone)&&(identical(other.status, status) || other.status == status)&&(identical(other.jobId, jobId) || other.jobId == jobId)&&(identical(other.source, source) || other.source == source)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,companyId,companyName,invoiceNumber,clientName,clientContact,customerCity,customerArea,jobType,const DeepCollectionEquality().hash(_acUnits),unitsExpected,date,technicianId,technicianName,technicianPhone,status,jobId,source,note,createdAt,updatedAt]);
}

@override
String toString() {
    return 'DailyInvoiceModel(id: $id, companyId: $companyId, companyName: $companyName, invoiceNumber: $invoiceNumber, clientName: $clientName, clientContact: $clientContact, customerCity: $customerCity, customerArea: $customerArea, jobType: $jobType, acUnits: $acUnits, unitsExpected: $unitsExpected, date: $date, technicianId: $technicianId, technicianName: $technicianName, technicianPhone: $technicianPhone, status: $status, jobId: $jobId, source: $source, note: $note, createdAt: $createdAt, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$DailyInvoiceModelCopyWith<$Res> implements $DailyInvoiceModelCopyWith<$Res> {
  factory _$DailyInvoiceModelCopyWith(_DailyInvoiceModel value, $Res Function(_DailyInvoiceModel) _then) = __$DailyInvoiceModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String companyId, String companyName, String invoiceNumber, String clientName, String clientContact, String customerCity, String customerArea,@JsonKey(unknownEnumValue: JobType.installation) JobType jobType, List<AcUnit> acUnits, int unitsExpected,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? date, String technicianId, String technicianName, String technicianPhone,@JsonKey(unknownEnumValue: DailyInvoiceStatus.pending) DailyInvoiceStatus status, String jobId, String source, String note,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class __$DailyInvoiceModelCopyWithImpl<$Res>
    implements _$DailyInvoiceModelCopyWith<$Res> {
  __$DailyInvoiceModelCopyWithImpl(this._self, this._then);

  final _DailyInvoiceModel _self;
  final $Res Function(_DailyInvoiceModel) _then;

/// Create a copy of DailyInvoiceModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? invoiceNumber = null,Object? clientName = null,Object? clientContact = null,Object? customerCity = null,Object? customerArea = null,Object? jobType = null,Object? acUnits = null,Object? unitsExpected = null,Object? date = freezed,Object? technicianId = null,Object? technicianName = null,Object? technicianPhone = null,Object? status = null,Object? jobId = null,Object? source = null,Object? note = null,Object? createdAt = freezed,Object? updatedAt = freezed,}) {
  return _then(_DailyInvoiceModel(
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
as List<AcUnit>,unitsExpected: null == unitsExpected ? _self.unitsExpected : unitsExpected // ignore: cast_nullable_to_non_nullable
as int,date: freezed == date ? _self.date : date // ignore: cast_nullable_to_non_nullable
as DateTime?,technicianId: null == technicianId ? _self.technicianId : technicianId // ignore: cast_nullable_to_non_nullable
as String,technicianName: null == technicianName ? _self.technicianName : technicianName // ignore: cast_nullable_to_non_nullable
as String,technicianPhone: null == technicianPhone ? _self.technicianPhone : technicianPhone // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DailyInvoiceStatus,jobId: null == jobId ? _self.jobId : jobId // ignore: cast_nullable_to_non_nullable
as String,source: null == source ? _self.source : source // ignore: cast_nullable_to_non_nullable
as String,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
