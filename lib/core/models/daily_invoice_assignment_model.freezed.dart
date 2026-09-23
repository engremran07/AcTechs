// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'daily_invoice_assignment_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$DailyInvoiceAssignmentModel {

 String get id; String get companyId; String get companyName; String get invoiceNumber; String get customerName; String get customerPhone; String get location; String get description; int get splitInstallUnits; int get splitUninstallUnits; int get windowInstallUnits; int get windowUninstallUnits; int get freestandingInstallUnits; int get freestandingUninstallUnits; DailyInvoiceRequestType get requestType;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get scheduledDate; DailyInvoiceAssignmentMode get assignmentMode; String get assignedTechId; String get assignedTechName; String get assignedTechPhone;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get assignedAt; String get assignedBy; String get assignedByName; DailyInvoiceAssignmentStatus get status; DailyInvoiceOutcome? get outcome; DailyInvoiceApprovalStatus get approvalStatus; String get approvedBy; String get approvedByName;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get approvedAt; String get approvalNote; DailyInvoiceFailureReason? get failureReason; String get statusNote;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get rescheduledDate; String get linkedJobId; List<String> get linkedJobIds; String get createdBy; String get createdByName;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get createdAt; String get updatedBy; String get updatedByName;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get updatedAt;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get acceptedAt;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get startedAt;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get completedAt; String get closedBy; String get closedByName;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get closedAt; int get schemaVersion;@JsonKey(defaultValue: false) bool get isDeleted;@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? get deletedAt;
/// Create a copy of DailyInvoiceAssignmentModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$DailyInvoiceAssignmentModelCopyWith<DailyInvoiceAssignmentModel> get copyWith => _$DailyInvoiceAssignmentModelCopyWithImpl<DailyInvoiceAssignmentModel>(this as DailyInvoiceAssignmentModel, _$identity);

  /// Serializes this DailyInvoiceAssignmentModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is DailyInvoiceAssignmentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.location, location) || other.location == location)&&(identical(other.description, description) || other.description == description)&&(identical(other.splitInstallUnits, splitInstallUnits) || other.splitInstallUnits == splitInstallUnits)&&(identical(other.splitUninstallUnits, splitUninstallUnits) || other.splitUninstallUnits == splitUninstallUnits)&&(identical(other.windowInstallUnits, windowInstallUnits) || other.windowInstallUnits == windowInstallUnits)&&(identical(other.windowUninstallUnits, windowUninstallUnits) || other.windowUninstallUnits == windowUninstallUnits)&&(identical(other.freestandingInstallUnits, freestandingInstallUnits) || other.freestandingInstallUnits == freestandingInstallUnits)&&(identical(other.freestandingUninstallUnits, freestandingUninstallUnits) || other.freestandingUninstallUnits == freestandingUninstallUnits)&&(identical(other.requestType, requestType) || other.requestType == requestType)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.assignmentMode, assignmentMode) || other.assignmentMode == assignmentMode)&&(identical(other.assignedTechId, assignedTechId) || other.assignedTechId == assignedTechId)&&(identical(other.assignedTechName, assignedTechName) || other.assignedTechName == assignedTechName)&&(identical(other.assignedTechPhone, assignedTechPhone) || other.assignedTechPhone == assignedTechPhone)&&(identical(other.assignedAt, assignedAt) || other.assignedAt == assignedAt)&&(identical(other.assignedBy, assignedBy) || other.assignedBy == assignedBy)&&(identical(other.assignedByName, assignedByName) || other.assignedByName == assignedByName)&&(identical(other.status, status) || other.status == status)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.approvalStatus, approvalStatus) || other.approvalStatus == approvalStatus)&&(identical(other.approvedBy, approvedBy) || other.approvedBy == approvedBy)&&(identical(other.approvedByName, approvedByName) || other.approvedByName == approvedByName)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.approvalNote, approvalNote) || other.approvalNote == approvalNote)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.statusNote, statusNote) || other.statusNote == statusNote)&&(identical(other.rescheduledDate, rescheduledDate) || other.rescheduledDate == rescheduledDate)&&(identical(other.linkedJobId, linkedJobId) || other.linkedJobId == linkedJobId)&&const DeepCollectionEquality().equals(other.linkedJobIds, linkedJobIds)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.acceptedAt, acceptedAt) || other.acceptedAt == acceptedAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.closedBy, closedBy) || other.closedBy == closedBy)&&(identical(other.closedByName, closedByName) || other.closedByName == closedByName)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,companyId,companyName,invoiceNumber,customerName,customerPhone,location,description,splitInstallUnits,splitUninstallUnits,windowInstallUnits,windowUninstallUnits,freestandingInstallUnits,freestandingUninstallUnits,requestType,scheduledDate,assignmentMode,assignedTechId,assignedTechName,assignedTechPhone,assignedAt,assignedBy,assignedByName,status,outcome,approvalStatus,approvedBy,approvedByName,approvedAt,approvalNote,failureReason,statusNote,rescheduledDate,linkedJobId,const DeepCollectionEquality().hash(linkedJobIds),createdBy,createdByName,createdAt,updatedBy,updatedByName,updatedAt,acceptedAt,startedAt,completedAt,closedBy,closedByName,closedAt,schemaVersion,isDeleted,deletedAt]);

@override
String toString() {
  return 'DailyInvoiceAssignmentModel(id: $id, companyId: $companyId, companyName: $companyName, invoiceNumber: $invoiceNumber, customerName: $customerName, customerPhone: $customerPhone, location: $location, description: $description, splitInstallUnits: $splitInstallUnits, splitUninstallUnits: $splitUninstallUnits, windowInstallUnits: $windowInstallUnits, windowUninstallUnits: $windowUninstallUnits, freestandingInstallUnits: $freestandingInstallUnits, freestandingUninstallUnits: $freestandingUninstallUnits, requestType: $requestType, scheduledDate: $scheduledDate, assignmentMode: $assignmentMode, assignedTechId: $assignedTechId, assignedTechName: $assignedTechName, assignedTechPhone: $assignedTechPhone, assignedAt: $assignedAt, assignedBy: $assignedBy, assignedByName: $assignedByName, status: $status, outcome: $outcome, approvalStatus: $approvalStatus, approvedBy: $approvedBy, approvedByName: $approvedByName, approvedAt: $approvedAt, approvalNote: $approvalNote, failureReason: $failureReason, statusNote: $statusNote, rescheduledDate: $rescheduledDate, linkedJobId: $linkedJobId, linkedJobIds: $linkedJobIds, createdBy: $createdBy, createdByName: $createdByName, createdAt: $createdAt, updatedBy: $updatedBy, updatedByName: $updatedByName, updatedAt: $updatedAt, acceptedAt: $acceptedAt, startedAt: $startedAt, completedAt: $completedAt, closedBy: $closedBy, closedByName: $closedByName, closedAt: $closedAt, schemaVersion: $schemaVersion, isDeleted: $isDeleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class $DailyInvoiceAssignmentModelCopyWith<$Res>  {
  factory $DailyInvoiceAssignmentModelCopyWith(DailyInvoiceAssignmentModel value, $Res Function(DailyInvoiceAssignmentModel) _then) = _$DailyInvoiceAssignmentModelCopyWithImpl;
@useResult
$Res call({
 String id, String companyId, String companyName, String invoiceNumber, String customerName, String customerPhone, String location, String description, int splitInstallUnits, int splitUninstallUnits, int windowInstallUnits, int windowUninstallUnits, int freestandingInstallUnits, int freestandingUninstallUnits, DailyInvoiceRequestType requestType,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? scheduledDate, DailyInvoiceAssignmentMode assignmentMode, String assignedTechId, String assignedTechName, String assignedTechPhone,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? assignedAt, String assignedBy, String assignedByName, DailyInvoiceAssignmentStatus status, DailyInvoiceOutcome? outcome, DailyInvoiceApprovalStatus approvalStatus, String approvedBy, String approvedByName,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? approvedAt, String approvalNote, DailyInvoiceFailureReason? failureReason, String statusNote,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? rescheduledDate, String linkedJobId, List<String> linkedJobIds, String createdBy, String createdByName,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? createdAt, String updatedBy, String updatedByName,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? updatedAt,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? acceptedAt,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? startedAt,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? completedAt, String closedBy, String closedByName,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? closedAt, int schemaVersion,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? deletedAt
});




}
/// @nodoc
class _$DailyInvoiceAssignmentModelCopyWithImpl<$Res>
    implements $DailyInvoiceAssignmentModelCopyWith<$Res> {
  _$DailyInvoiceAssignmentModelCopyWithImpl(this._self, this._then);

  final DailyInvoiceAssignmentModel _self;
  final $Res Function(DailyInvoiceAssignmentModel) _then;

/// Create a copy of DailyInvoiceAssignmentModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? invoiceNumber = null,Object? customerName = null,Object? customerPhone = null,Object? location = null,Object? description = null,Object? splitInstallUnits = null,Object? splitUninstallUnits = null,Object? windowInstallUnits = null,Object? windowUninstallUnits = null,Object? freestandingInstallUnits = null,Object? freestandingUninstallUnits = null,Object? requestType = null,Object? scheduledDate = freezed,Object? assignmentMode = null,Object? assignedTechId = null,Object? assignedTechName = null,Object? assignedTechPhone = null,Object? assignedAt = freezed,Object? assignedBy = null,Object? assignedByName = null,Object? status = null,Object? outcome = freezed,Object? approvalStatus = null,Object? approvedBy = null,Object? approvedByName = null,Object? approvedAt = freezed,Object? approvalNote = null,Object? failureReason = freezed,Object? statusNote = null,Object? rescheduledDate = freezed,Object? linkedJobId = null,Object? linkedJobIds = null,Object? createdBy = null,Object? createdByName = null,Object? createdAt = freezed,Object? updatedBy = null,Object? updatedByName = null,Object? updatedAt = freezed,Object? acceptedAt = freezed,Object? startedAt = freezed,Object? completedAt = freezed,Object? closedBy = null,Object? closedByName = null,Object? closedAt = freezed,Object? schemaVersion = null,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(_self.copyWith(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,splitInstallUnits: null == splitInstallUnits ? _self.splitInstallUnits : splitInstallUnits // ignore: cast_nullable_to_non_nullable
as int,splitUninstallUnits: null == splitUninstallUnits ? _self.splitUninstallUnits : splitUninstallUnits // ignore: cast_nullable_to_non_nullable
as int,windowInstallUnits: null == windowInstallUnits ? _self.windowInstallUnits : windowInstallUnits // ignore: cast_nullable_to_non_nullable
as int,windowUninstallUnits: null == windowUninstallUnits ? _self.windowUninstallUnits : windowUninstallUnits // ignore: cast_nullable_to_non_nullable
as int,freestandingInstallUnits: null == freestandingInstallUnits ? _self.freestandingInstallUnits : freestandingInstallUnits // ignore: cast_nullable_to_non_nullable
as int,freestandingUninstallUnits: null == freestandingUninstallUnits ? _self.freestandingUninstallUnits : freestandingUninstallUnits // ignore: cast_nullable_to_non_nullable
as int,requestType: null == requestType ? _self.requestType : requestType // ignore: cast_nullable_to_non_nullable
as DailyInvoiceRequestType,scheduledDate: freezed == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime?,assignmentMode: null == assignmentMode ? _self.assignmentMode : assignmentMode // ignore: cast_nullable_to_non_nullable
as DailyInvoiceAssignmentMode,assignedTechId: null == assignedTechId ? _self.assignedTechId : assignedTechId // ignore: cast_nullable_to_non_nullable
as String,assignedTechName: null == assignedTechName ? _self.assignedTechName : assignedTechName // ignore: cast_nullable_to_non_nullable
as String,assignedTechPhone: null == assignedTechPhone ? _self.assignedTechPhone : assignedTechPhone // ignore: cast_nullable_to_non_nullable
as String,assignedAt: freezed == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,assignedBy: null == assignedBy ? _self.assignedBy : assignedBy // ignore: cast_nullable_to_non_nullable
as String,assignedByName: null == assignedByName ? _self.assignedByName : assignedByName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DailyInvoiceAssignmentStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as DailyInvoiceOutcome?,approvalStatus: null == approvalStatus ? _self.approvalStatus : approvalStatus // ignore: cast_nullable_to_non_nullable
as DailyInvoiceApprovalStatus,approvedBy: null == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String,approvedByName: null == approvedByName ? _self.approvedByName : approvedByName // ignore: cast_nullable_to_non_nullable
as String,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,approvalNote: null == approvalNote ? _self.approvalNote : approvalNote // ignore: cast_nullable_to_non_nullable
as String,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as DailyInvoiceFailureReason?,statusNote: null == statusNote ? _self.statusNote : statusNote // ignore: cast_nullable_to_non_nullable
as String,rescheduledDate: freezed == rescheduledDate ? _self.rescheduledDate : rescheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime?,linkedJobId: null == linkedJobId ? _self.linkedJobId : linkedJobId // ignore: cast_nullable_to_non_nullable
as String,linkedJobIds: null == linkedJobIds ? _self.linkedJobIds : linkedJobIds // ignore: cast_nullable_to_non_nullable
as List<String>,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdByName: null == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedBy: null == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String,updatedByName: null == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedBy: null == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as String,closedByName: null == closedByName ? _self.closedByName : closedByName // ignore: cast_nullable_to_non_nullable
as String,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [DailyInvoiceAssignmentModel].
extension DailyInvoiceAssignmentModelPatterns on DailyInvoiceAssignmentModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _DailyInvoiceAssignmentModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _DailyInvoiceAssignmentModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _DailyInvoiceAssignmentModel value)  $default,){
final _that = this;
switch (_that) {
case _DailyInvoiceAssignmentModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _DailyInvoiceAssignmentModel value)?  $default,){
final _that = this;
switch (_that) {
case _DailyInvoiceAssignmentModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String customerName,  String customerPhone,  String location,  String description,  int splitInstallUnits,  int splitUninstallUnits,  int windowInstallUnits,  int windowUninstallUnits,  int freestandingInstallUnits,  int freestandingUninstallUnits,  DailyInvoiceRequestType requestType, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? scheduledDate,  DailyInvoiceAssignmentMode assignmentMode,  String assignedTechId,  String assignedTechName,  String assignedTechPhone, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? assignedAt,  String assignedBy,  String assignedByName,  DailyInvoiceAssignmentStatus status,  DailyInvoiceOutcome? outcome,  DailyInvoiceApprovalStatus approvalStatus,  String approvedBy,  String approvedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? approvedAt,  String approvalNote,  DailyInvoiceFailureReason? failureReason,  String statusNote, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? rescheduledDate,  String linkedJobId,  List<String> linkedJobIds,  String createdBy,  String createdByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? createdAt,  String updatedBy,  String updatedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? updatedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? acceptedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? startedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? completedAt,  String closedBy,  String closedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? closedAt,  int schemaVersion, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _DailyInvoiceAssignmentModel() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.customerName,_that.customerPhone,_that.location,_that.description,_that.splitInstallUnits,_that.splitUninstallUnits,_that.windowInstallUnits,_that.windowUninstallUnits,_that.freestandingInstallUnits,_that.freestandingUninstallUnits,_that.requestType,_that.scheduledDate,_that.assignmentMode,_that.assignedTechId,_that.assignedTechName,_that.assignedTechPhone,_that.assignedAt,_that.assignedBy,_that.assignedByName,_that.status,_that.outcome,_that.approvalStatus,_that.approvedBy,_that.approvedByName,_that.approvedAt,_that.approvalNote,_that.failureReason,_that.statusNote,_that.rescheduledDate,_that.linkedJobId,_that.linkedJobIds,_that.createdBy,_that.createdByName,_that.createdAt,_that.updatedBy,_that.updatedByName,_that.updatedAt,_that.acceptedAt,_that.startedAt,_that.completedAt,_that.closedBy,_that.closedByName,_that.closedAt,_that.schemaVersion,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String customerName,  String customerPhone,  String location,  String description,  int splitInstallUnits,  int splitUninstallUnits,  int windowInstallUnits,  int windowUninstallUnits,  int freestandingInstallUnits,  int freestandingUninstallUnits,  DailyInvoiceRequestType requestType, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? scheduledDate,  DailyInvoiceAssignmentMode assignmentMode,  String assignedTechId,  String assignedTechName,  String assignedTechPhone, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? assignedAt,  String assignedBy,  String assignedByName,  DailyInvoiceAssignmentStatus status,  DailyInvoiceOutcome? outcome,  DailyInvoiceApprovalStatus approvalStatus,  String approvedBy,  String approvedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? approvedAt,  String approvalNote,  DailyInvoiceFailureReason? failureReason,  String statusNote, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? rescheduledDate,  String linkedJobId,  List<String> linkedJobIds,  String createdBy,  String createdByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? createdAt,  String updatedBy,  String updatedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? updatedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? acceptedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? startedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? completedAt,  String closedBy,  String closedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? closedAt,  int schemaVersion, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _DailyInvoiceAssignmentModel():
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.customerName,_that.customerPhone,_that.location,_that.description,_that.splitInstallUnits,_that.splitUninstallUnits,_that.windowInstallUnits,_that.windowUninstallUnits,_that.freestandingInstallUnits,_that.freestandingUninstallUnits,_that.requestType,_that.scheduledDate,_that.assignmentMode,_that.assignedTechId,_that.assignedTechName,_that.assignedTechPhone,_that.assignedAt,_that.assignedBy,_that.assignedByName,_that.status,_that.outcome,_that.approvalStatus,_that.approvedBy,_that.approvedByName,_that.approvedAt,_that.approvalNote,_that.failureReason,_that.statusNote,_that.rescheduledDate,_that.linkedJobId,_that.linkedJobIds,_that.createdBy,_that.createdByName,_that.createdAt,_that.updatedBy,_that.updatedByName,_that.updatedAt,_that.acceptedAt,_that.startedAt,_that.completedAt,_that.closedBy,_that.closedByName,_that.closedAt,_that.schemaVersion,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String companyId,  String companyName,  String invoiceNumber,  String customerName,  String customerPhone,  String location,  String description,  int splitInstallUnits,  int splitUninstallUnits,  int windowInstallUnits,  int windowUninstallUnits,  int freestandingInstallUnits,  int freestandingUninstallUnits,  DailyInvoiceRequestType requestType, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? scheduledDate,  DailyInvoiceAssignmentMode assignmentMode,  String assignedTechId,  String assignedTechName,  String assignedTechPhone, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? assignedAt,  String assignedBy,  String assignedByName,  DailyInvoiceAssignmentStatus status,  DailyInvoiceOutcome? outcome,  DailyInvoiceApprovalStatus approvalStatus,  String approvedBy,  String approvedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? approvedAt,  String approvalNote,  DailyInvoiceFailureReason? failureReason,  String statusNote, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? rescheduledDate,  String linkedJobId,  List<String> linkedJobIds,  String createdBy,  String createdByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? createdAt,  String updatedBy,  String updatedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? updatedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? acceptedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? startedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? completedAt,  String closedBy,  String closedByName, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? closedAt,  int schemaVersion, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _DailyInvoiceAssignmentModel() when $default != null:
return $default(_that.id,_that.companyId,_that.companyName,_that.invoiceNumber,_that.customerName,_that.customerPhone,_that.location,_that.description,_that.splitInstallUnits,_that.splitUninstallUnits,_that.windowInstallUnits,_that.windowUninstallUnits,_that.freestandingInstallUnits,_that.freestandingUninstallUnits,_that.requestType,_that.scheduledDate,_that.assignmentMode,_that.assignedTechId,_that.assignedTechName,_that.assignedTechPhone,_that.assignedAt,_that.assignedBy,_that.assignedByName,_that.status,_that.outcome,_that.approvalStatus,_that.approvedBy,_that.approvedByName,_that.approvedAt,_that.approvalNote,_that.failureReason,_that.statusNote,_that.rescheduledDate,_that.linkedJobId,_that.linkedJobIds,_that.createdBy,_that.createdByName,_that.createdAt,_that.updatedBy,_that.updatedByName,_that.updatedAt,_that.acceptedAt,_that.startedAt,_that.completedAt,_that.closedBy,_that.closedByName,_that.closedAt,_that.schemaVersion,_that.isDeleted,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _DailyInvoiceAssignmentModel implements DailyInvoiceAssignmentModel {
  const _DailyInvoiceAssignmentModel({this.id = '', this.companyId = '', this.companyName = '', this.invoiceNumber = '', this.customerName = '', this.customerPhone = '', this.location = '', this.description = '', this.splitInstallUnits = 0, this.splitUninstallUnits = 0, this.windowInstallUnits = 0, this.windowUninstallUnits = 0, this.freestandingInstallUnits = 0, this.freestandingUninstallUnits = 0, this.requestType = DailyInvoiceRequestType.installation, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.scheduledDate, this.assignmentMode = DailyInvoiceAssignmentMode.unassigned, this.assignedTechId = '', this.assignedTechName = '', this.assignedTechPhone = '', @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.assignedAt, this.assignedBy = '', this.assignedByName = '', this.status = DailyInvoiceAssignmentStatus.unassigned, this.outcome, this.approvalStatus = DailyInvoiceApprovalStatus.pending, this.approvedBy = '', this.approvedByName = '', @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.approvedAt, this.approvalNote = '', this.failureReason, this.statusNote = '', @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.rescheduledDate, this.linkedJobId = '', final  List<String> linkedJobIds = const <String>[], this.createdBy = '', this.createdByName = '', @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.createdAt, this.updatedBy = '', this.updatedByName = '', @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.updatedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.acceptedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.startedAt, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.completedAt, this.closedBy = '', this.closedByName = '', @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.closedAt, this.schemaVersion = 2, @JsonKey(defaultValue: false) this.isDeleted = false, @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) this.deletedAt}): _linkedJobIds = linkedJobIds;
  factory _DailyInvoiceAssignmentModel.fromJson(Map<String, dynamic> json) => _$DailyInvoiceAssignmentModelFromJson(json);

@override@JsonKey() final  String id;
@override@JsonKey() final  String companyId;
@override@JsonKey() final  String companyName;
@override@JsonKey() final  String invoiceNumber;
@override@JsonKey() final  String customerName;
@override@JsonKey() final  String customerPhone;
@override@JsonKey() final  String location;
@override@JsonKey() final  String description;
@override@JsonKey() final  int splitInstallUnits;
@override@JsonKey() final  int splitUninstallUnits;
@override@JsonKey() final  int windowInstallUnits;
@override@JsonKey() final  int windowUninstallUnits;
@override@JsonKey() final  int freestandingInstallUnits;
@override@JsonKey() final  int freestandingUninstallUnits;
@override@JsonKey() final  DailyInvoiceRequestType requestType;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? scheduledDate;
@override@JsonKey() final  DailyInvoiceAssignmentMode assignmentMode;
@override@JsonKey() final  String assignedTechId;
@override@JsonKey() final  String assignedTechName;
@override@JsonKey() final  String assignedTechPhone;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? assignedAt;
@override@JsonKey() final  String assignedBy;
@override@JsonKey() final  String assignedByName;
@override@JsonKey() final  DailyInvoiceAssignmentStatus status;
@override final  DailyInvoiceOutcome? outcome;
@override@JsonKey() final  DailyInvoiceApprovalStatus approvalStatus;
@override@JsonKey() final  String approvedBy;
@override@JsonKey() final  String approvedByName;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? approvedAt;
@override@JsonKey() final  String approvalNote;
@override final  DailyInvoiceFailureReason? failureReason;
@override@JsonKey() final  String statusNote;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? rescheduledDate;
@override@JsonKey() final  String linkedJobId;
 final  List<String> _linkedJobIds;
@override@JsonKey() List<String> get linkedJobIds {
  if (_linkedJobIds is EqualUnmodifiableListView) return _linkedJobIds;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_linkedJobIds);
}

@override@JsonKey() final  String createdBy;
@override@JsonKey() final  String createdByName;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? createdAt;
@override@JsonKey() final  String updatedBy;
@override@JsonKey() final  String updatedByName;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? updatedAt;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? acceptedAt;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? startedAt;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? completedAt;
@override@JsonKey() final  String closedBy;
@override@JsonKey() final  String closedByName;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? closedAt;
@override@JsonKey() final  int schemaVersion;
@override@JsonKey(defaultValue: false) final  bool isDeleted;
@override@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) final  DateTime? deletedAt;

/// Create a copy of DailyInvoiceAssignmentModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$DailyInvoiceAssignmentModelCopyWith<_DailyInvoiceAssignmentModel> get copyWith => __$DailyInvoiceAssignmentModelCopyWithImpl<_DailyInvoiceAssignmentModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$DailyInvoiceAssignmentModelToJson(this, );
}

@override
bool operator ==(Object other) {
  return identical(this, other) || (other.runtimeType == runtimeType&&other is _DailyInvoiceAssignmentModel&&(identical(other.id, id) || other.id == id)&&(identical(other.companyId, companyId) || other.companyId == companyId)&&(identical(other.companyName, companyName) || other.companyName == companyName)&&(identical(other.invoiceNumber, invoiceNumber) || other.invoiceNumber == invoiceNumber)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.location, location) || other.location == location)&&(identical(other.description, description) || other.description == description)&&(identical(other.splitInstallUnits, splitInstallUnits) || other.splitInstallUnits == splitInstallUnits)&&(identical(other.splitUninstallUnits, splitUninstallUnits) || other.splitUninstallUnits == splitUninstallUnits)&&(identical(other.windowInstallUnits, windowInstallUnits) || other.windowInstallUnits == windowInstallUnits)&&(identical(other.windowUninstallUnits, windowUninstallUnits) || other.windowUninstallUnits == windowUninstallUnits)&&(identical(other.freestandingInstallUnits, freestandingInstallUnits) || other.freestandingInstallUnits == freestandingInstallUnits)&&(identical(other.freestandingUninstallUnits, freestandingUninstallUnits) || other.freestandingUninstallUnits == freestandingUninstallUnits)&&(identical(other.requestType, requestType) || other.requestType == requestType)&&(identical(other.scheduledDate, scheduledDate) || other.scheduledDate == scheduledDate)&&(identical(other.assignmentMode, assignmentMode) || other.assignmentMode == assignmentMode)&&(identical(other.assignedTechId, assignedTechId) || other.assignedTechId == assignedTechId)&&(identical(other.assignedTechName, assignedTechName) || other.assignedTechName == assignedTechName)&&(identical(other.assignedTechPhone, assignedTechPhone) || other.assignedTechPhone == assignedTechPhone)&&(identical(other.assignedAt, assignedAt) || other.assignedAt == assignedAt)&&(identical(other.assignedBy, assignedBy) || other.assignedBy == assignedBy)&&(identical(other.assignedByName, assignedByName) || other.assignedByName == assignedByName)&&(identical(other.status, status) || other.status == status)&&(identical(other.outcome, outcome) || other.outcome == outcome)&&(identical(other.approvalStatus, approvalStatus) || other.approvalStatus == approvalStatus)&&(identical(other.approvedBy, approvedBy) || other.approvedBy == approvedBy)&&(identical(other.approvedByName, approvedByName) || other.approvedByName == approvedByName)&&(identical(other.approvedAt, approvedAt) || other.approvedAt == approvedAt)&&(identical(other.approvalNote, approvalNote) || other.approvalNote == approvalNote)&&(identical(other.failureReason, failureReason) || other.failureReason == failureReason)&&(identical(other.statusNote, statusNote) || other.statusNote == statusNote)&&(identical(other.rescheduledDate, rescheduledDate) || other.rescheduledDate == rescheduledDate)&&(identical(other.linkedJobId, linkedJobId) || other.linkedJobId == linkedJobId)&&const DeepCollectionEquality().equals(other._linkedJobIds, _linkedJobIds)&&(identical(other.createdBy, createdBy) || other.createdBy == createdBy)&&(identical(other.createdByName, createdByName) || other.createdByName == createdByName)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedBy, updatedBy) || other.updatedBy == updatedBy)&&(identical(other.updatedByName, updatedByName) || other.updatedByName == updatedByName)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.acceptedAt, acceptedAt) || other.acceptedAt == acceptedAt)&&(identical(other.startedAt, startedAt) || other.startedAt == startedAt)&&(identical(other.completedAt, completedAt) || other.completedAt == completedAt)&&(identical(other.closedBy, closedBy) || other.closedBy == closedBy)&&(identical(other.closedByName, closedByName) || other.closedByName == closedByName)&&(identical(other.closedAt, closedAt) || other.closedAt == closedAt)&&(identical(other.schemaVersion, schemaVersion) || other.schemaVersion == schemaVersion)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode => Object.hashAll([runtimeType,id,companyId,companyName,invoiceNumber,customerName,customerPhone,location,description,splitInstallUnits,splitUninstallUnits,windowInstallUnits,windowUninstallUnits,freestandingInstallUnits,freestandingUninstallUnits,requestType,scheduledDate,assignmentMode,assignedTechId,assignedTechName,assignedTechPhone,assignedAt,assignedBy,assignedByName,status,outcome,approvalStatus,approvedBy,approvedByName,approvedAt,approvalNote,failureReason,statusNote,rescheduledDate,linkedJobId,const DeepCollectionEquality().hash(_linkedJobIds),createdBy,createdByName,createdAt,updatedBy,updatedByName,updatedAt,acceptedAt,startedAt,completedAt,closedBy,closedByName,closedAt,schemaVersion,isDeleted,deletedAt]);

@override
String toString() {
  return 'DailyInvoiceAssignmentModel(id: $id, companyId: $companyId, companyName: $companyName, invoiceNumber: $invoiceNumber, customerName: $customerName, customerPhone: $customerPhone, location: $location, description: $description, splitInstallUnits: $splitInstallUnits, splitUninstallUnits: $splitUninstallUnits, windowInstallUnits: $windowInstallUnits, windowUninstallUnits: $windowUninstallUnits, freestandingInstallUnits: $freestandingInstallUnits, freestandingUninstallUnits: $freestandingUninstallUnits, requestType: $requestType, scheduledDate: $scheduledDate, assignmentMode: $assignmentMode, assignedTechId: $assignedTechId, assignedTechName: $assignedTechName, assignedTechPhone: $assignedTechPhone, assignedAt: $assignedAt, assignedBy: $assignedBy, assignedByName: $assignedByName, status: $status, outcome: $outcome, approvalStatus: $approvalStatus, approvedBy: $approvedBy, approvedByName: $approvedByName, approvedAt: $approvedAt, approvalNote: $approvalNote, failureReason: $failureReason, statusNote: $statusNote, rescheduledDate: $rescheduledDate, linkedJobId: $linkedJobId, linkedJobIds: $linkedJobIds, createdBy: $createdBy, createdByName: $createdByName, createdAt: $createdAt, updatedBy: $updatedBy, updatedByName: $updatedByName, updatedAt: $updatedAt, acceptedAt: $acceptedAt, startedAt: $startedAt, completedAt: $completedAt, closedBy: $closedBy, closedByName: $closedByName, closedAt: $closedAt, schemaVersion: $schemaVersion, isDeleted: $isDeleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$DailyInvoiceAssignmentModelCopyWith<$Res> implements $DailyInvoiceAssignmentModelCopyWith<$Res> {
  factory _$DailyInvoiceAssignmentModelCopyWith(_DailyInvoiceAssignmentModel value, $Res Function(_DailyInvoiceAssignmentModel) _then) = __$DailyInvoiceAssignmentModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String companyId, String companyName, String invoiceNumber, String customerName, String customerPhone, String location, String description, int splitInstallUnits, int splitUninstallUnits, int windowInstallUnits, int windowUninstallUnits, int freestandingInstallUnits, int freestandingUninstallUnits, DailyInvoiceRequestType requestType,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? scheduledDate, DailyInvoiceAssignmentMode assignmentMode, String assignedTechId, String assignedTechName, String assignedTechPhone,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? assignedAt, String assignedBy, String assignedByName, DailyInvoiceAssignmentStatus status, DailyInvoiceOutcome? outcome, DailyInvoiceApprovalStatus approvalStatus, String approvedBy, String approvedByName,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? approvedAt, String approvalNote, DailyInvoiceFailureReason? failureReason, String statusNote,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? rescheduledDate, String linkedJobId, List<String> linkedJobIds, String createdBy, String createdByName,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? createdAt, String updatedBy, String updatedByName,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? updatedAt,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? acceptedAt,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? startedAt,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? completedAt, String closedBy, String closedByName,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? closedAt, int schemaVersion,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson) DateTime? deletedAt
});




}
/// @nodoc
class __$DailyInvoiceAssignmentModelCopyWithImpl<$Res>
    implements _$DailyInvoiceAssignmentModelCopyWith<$Res> {
  __$DailyInvoiceAssignmentModelCopyWithImpl(this._self, this._then);

  final _DailyInvoiceAssignmentModel _self;
  final $Res Function(_DailyInvoiceAssignmentModel) _then;

/// Create a copy of DailyInvoiceAssignmentModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? companyId = null,Object? companyName = null,Object? invoiceNumber = null,Object? customerName = null,Object? customerPhone = null,Object? location = null,Object? description = null,Object? splitInstallUnits = null,Object? splitUninstallUnits = null,Object? windowInstallUnits = null,Object? windowUninstallUnits = null,Object? freestandingInstallUnits = null,Object? freestandingUninstallUnits = null,Object? requestType = null,Object? scheduledDate = freezed,Object? assignmentMode = null,Object? assignedTechId = null,Object? assignedTechName = null,Object? assignedTechPhone = null,Object? assignedAt = freezed,Object? assignedBy = null,Object? assignedByName = null,Object? status = null,Object? outcome = freezed,Object? approvalStatus = null,Object? approvedBy = null,Object? approvedByName = null,Object? approvedAt = freezed,Object? approvalNote = null,Object? failureReason = freezed,Object? statusNote = null,Object? rescheduledDate = freezed,Object? linkedJobId = null,Object? linkedJobIds = null,Object? createdBy = null,Object? createdByName = null,Object? createdAt = freezed,Object? updatedBy = null,Object? updatedByName = null,Object? updatedAt = freezed,Object? acceptedAt = freezed,Object? startedAt = freezed,Object? completedAt = freezed,Object? closedBy = null,Object? closedByName = null,Object? closedAt = freezed,Object? schemaVersion = null,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(_DailyInvoiceAssignmentModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,companyId: null == companyId ? _self.companyId : companyId // ignore: cast_nullable_to_non_nullable
as String,companyName: null == companyName ? _self.companyName : companyName // ignore: cast_nullable_to_non_nullable
as String,invoiceNumber: null == invoiceNumber ? _self.invoiceNumber : invoiceNumber // ignore: cast_nullable_to_non_nullable
as String,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,location: null == location ? _self.location : location // ignore: cast_nullable_to_non_nullable
as String,description: null == description ? _self.description : description // ignore: cast_nullable_to_non_nullable
as String,splitInstallUnits: null == splitInstallUnits ? _self.splitInstallUnits : splitInstallUnits // ignore: cast_nullable_to_non_nullable
as int,splitUninstallUnits: null == splitUninstallUnits ? _self.splitUninstallUnits : splitUninstallUnits // ignore: cast_nullable_to_non_nullable
as int,windowInstallUnits: null == windowInstallUnits ? _self.windowInstallUnits : windowInstallUnits // ignore: cast_nullable_to_non_nullable
as int,windowUninstallUnits: null == windowUninstallUnits ? _self.windowUninstallUnits : windowUninstallUnits // ignore: cast_nullable_to_non_nullable
as int,freestandingInstallUnits: null == freestandingInstallUnits ? _self.freestandingInstallUnits : freestandingInstallUnits // ignore: cast_nullable_to_non_nullable
as int,freestandingUninstallUnits: null == freestandingUninstallUnits ? _self.freestandingUninstallUnits : freestandingUninstallUnits // ignore: cast_nullable_to_non_nullable
as int,requestType: null == requestType ? _self.requestType : requestType // ignore: cast_nullable_to_non_nullable
as DailyInvoiceRequestType,scheduledDate: freezed == scheduledDate ? _self.scheduledDate : scheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime?,assignmentMode: null == assignmentMode ? _self.assignmentMode : assignmentMode // ignore: cast_nullable_to_non_nullable
as DailyInvoiceAssignmentMode,assignedTechId: null == assignedTechId ? _self.assignedTechId : assignedTechId // ignore: cast_nullable_to_non_nullable
as String,assignedTechName: null == assignedTechName ? _self.assignedTechName : assignedTechName // ignore: cast_nullable_to_non_nullable
as String,assignedTechPhone: null == assignedTechPhone ? _self.assignedTechPhone : assignedTechPhone // ignore: cast_nullable_to_non_nullable
as String,assignedAt: freezed == assignedAt ? _self.assignedAt : assignedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,assignedBy: null == assignedBy ? _self.assignedBy : assignedBy // ignore: cast_nullable_to_non_nullable
as String,assignedByName: null == assignedByName ? _self.assignedByName : assignedByName // ignore: cast_nullable_to_non_nullable
as String,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as DailyInvoiceAssignmentStatus,outcome: freezed == outcome ? _self.outcome : outcome // ignore: cast_nullable_to_non_nullable
as DailyInvoiceOutcome?,approvalStatus: null == approvalStatus ? _self.approvalStatus : approvalStatus // ignore: cast_nullable_to_non_nullable
as DailyInvoiceApprovalStatus,approvedBy: null == approvedBy ? _self.approvedBy : approvedBy // ignore: cast_nullable_to_non_nullable
as String,approvedByName: null == approvedByName ? _self.approvedByName : approvedByName // ignore: cast_nullable_to_non_nullable
as String,approvedAt: freezed == approvedAt ? _self.approvedAt : approvedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,approvalNote: null == approvalNote ? _self.approvalNote : approvalNote // ignore: cast_nullable_to_non_nullable
as String,failureReason: freezed == failureReason ? _self.failureReason : failureReason // ignore: cast_nullable_to_non_nullable
as DailyInvoiceFailureReason?,statusNote: null == statusNote ? _self.statusNote : statusNote // ignore: cast_nullable_to_non_nullable
as String,rescheduledDate: freezed == rescheduledDate ? _self.rescheduledDate : rescheduledDate // ignore: cast_nullable_to_non_nullable
as DateTime?,linkedJobId: null == linkedJobId ? _self.linkedJobId : linkedJobId // ignore: cast_nullable_to_non_nullable
as String,linkedJobIds: null == linkedJobIds ? _self._linkedJobIds : linkedJobIds // ignore: cast_nullable_to_non_nullable
as List<String>,createdBy: null == createdBy ? _self.createdBy : createdBy // ignore: cast_nullable_to_non_nullable
as String,createdByName: null == createdByName ? _self.createdByName : createdByName // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedBy: null == updatedBy ? _self.updatedBy : updatedBy // ignore: cast_nullable_to_non_nullable
as String,updatedByName: null == updatedByName ? _self.updatedByName : updatedByName // ignore: cast_nullable_to_non_nullable
as String,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,acceptedAt: freezed == acceptedAt ? _self.acceptedAt : acceptedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,startedAt: freezed == startedAt ? _self.startedAt : startedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,completedAt: freezed == completedAt ? _self.completedAt : completedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,closedBy: null == closedBy ? _self.closedBy : closedBy // ignore: cast_nullable_to_non_nullable
as String,closedByName: null == closedByName ? _self.closedByName : closedByName // ignore: cast_nullable_to_non_nullable
as String,closedAt: freezed == closedAt ? _self.closedAt : closedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,schemaVersion: null == schemaVersion ? _self.schemaVersion : schemaVersion // ignore: cast_nullable_to_non_nullable
as int,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
