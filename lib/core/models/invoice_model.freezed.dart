// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_model.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InvoiceModel {

 String get id;/// `{prefix}-{year}-{6-digit seq}`; '' while a draft.
 String get number;@JsonKey(unknownEnumValue: InvoiceKind.taxInvoice) InvoiceKind get kind;@JsonKey(unknownEnumValue: InvoiceStatus.draft) InvoiceStatus get status;/// 'vat' | 'nonVat'.
 String get vatMode;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get issueDate;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get supplyDate;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get dueDate; String get customerName; String get customerNameAr; String get customerVat; String get customerPhone; String get customerAddress; String get issuerTechnicianId; String get issuerTechnicianName; String get linkedJobId; String get linkedCompanyInvoiceNumber;/// Original invoice id for credit/debit notes.
 String get referenceInvoiceId; String get referenceReason; List<InvoiceLine> get lines; double get subtotal; double get discountTotal; double get taxableAmount; double get vatAmount; double get total; double get amountPaid; double get writtenOffAmount;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get writtenOffAt; String get writeOffReason;/// 'cash' | 'bank' | 'card' | 'other'.
 String get paymentMethod;/// 'ar' | 'ur'.
 String get language; String get uuid; int get icv; String get previousHash; String get invoiceHash; String get qrBase64;@JsonKey(unknownEnumValue: ZatcaStatus.notApplicable) ZatcaStatus get zatcaStatus; String get note;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get createdAt;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;@JsonKey(defaultValue: false) bool get isDeleted;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get deletedAt;
/// Create a copy of InvoiceModel
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceModelCopyWith<InvoiceModel> get copyWith => _$InvoiceModelCopyWithImpl<InvoiceModel>(this as InvoiceModel, _$identity);

  /// Serializes this InvoiceModel to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InvoiceModel;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceModel&&(identical(other.id, _this.id) || other.id == _this.id)&&(identical(other.number, _this.number) || other.number == _this.number)&&(identical(other.kind, _this.kind) || other.kind == _this.kind)&&(identical(other.status, _this.status) || other.status == _this.status)&&(identical(other.vatMode, _this.vatMode) || other.vatMode == _this.vatMode)&&(identical(other.issueDate, _this.issueDate) || other.issueDate == _this.issueDate)&&(identical(other.supplyDate, _this.supplyDate) || other.supplyDate == _this.supplyDate)&&(identical(other.dueDate, _this.dueDate) || other.dueDate == _this.dueDate)&&(identical(other.customerName, _this.customerName) || other.customerName == _this.customerName)&&(identical(other.customerNameAr, _this.customerNameAr) || other.customerNameAr == _this.customerNameAr)&&(identical(other.customerVat, _this.customerVat) || other.customerVat == _this.customerVat)&&(identical(other.customerPhone, _this.customerPhone) || other.customerPhone == _this.customerPhone)&&(identical(other.customerAddress, _this.customerAddress) || other.customerAddress == _this.customerAddress)&&(identical(other.issuerTechnicianId, _this.issuerTechnicianId) || other.issuerTechnicianId == _this.issuerTechnicianId)&&(identical(other.issuerTechnicianName, _this.issuerTechnicianName) || other.issuerTechnicianName == _this.issuerTechnicianName)&&(identical(other.linkedJobId, _this.linkedJobId) || other.linkedJobId == _this.linkedJobId)&&(identical(other.linkedCompanyInvoiceNumber, _this.linkedCompanyInvoiceNumber) || other.linkedCompanyInvoiceNumber == _this.linkedCompanyInvoiceNumber)&&(identical(other.referenceInvoiceId, _this.referenceInvoiceId) || other.referenceInvoiceId == _this.referenceInvoiceId)&&(identical(other.referenceReason, _this.referenceReason) || other.referenceReason == _this.referenceReason)&&const DeepCollectionEquality().equals(other.lines, _this.lines)&&(identical(other.subtotal, _this.subtotal) || other.subtotal == _this.subtotal)&&(identical(other.discountTotal, _this.discountTotal) || other.discountTotal == _this.discountTotal)&&(identical(other.taxableAmount, _this.taxableAmount) || other.taxableAmount == _this.taxableAmount)&&(identical(other.vatAmount, _this.vatAmount) || other.vatAmount == _this.vatAmount)&&(identical(other.total, _this.total) || other.total == _this.total)&&(identical(other.amountPaid, _this.amountPaid) || other.amountPaid == _this.amountPaid)&&(identical(other.writtenOffAmount, _this.writtenOffAmount) || other.writtenOffAmount == _this.writtenOffAmount)&&(identical(other.writtenOffAt, _this.writtenOffAt) || other.writtenOffAt == _this.writtenOffAt)&&(identical(other.writeOffReason, _this.writeOffReason) || other.writeOffReason == _this.writeOffReason)&&(identical(other.paymentMethod, _this.paymentMethod) || other.paymentMethod == _this.paymentMethod)&&(identical(other.language, _this.language) || other.language == _this.language)&&(identical(other.uuid, _this.uuid) || other.uuid == _this.uuid)&&(identical(other.icv, _this.icv) || other.icv == _this.icv)&&(identical(other.previousHash, _this.previousHash) || other.previousHash == _this.previousHash)&&(identical(other.invoiceHash, _this.invoiceHash) || other.invoiceHash == _this.invoiceHash)&&(identical(other.qrBase64, _this.qrBase64) || other.qrBase64 == _this.qrBase64)&&(identical(other.zatcaStatus, _this.zatcaStatus) || other.zatcaStatus == _this.zatcaStatus)&&(identical(other.note, _this.note) || other.note == _this.note)&&(identical(other.createdAt, _this.createdAt) || other.createdAt == _this.createdAt)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt)&&(identical(other.isDeleted, _this.isDeleted) || other.isDeleted == _this.isDeleted)&&(identical(other.deletedAt, _this.deletedAt) || other.deletedAt == _this.deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvoiceModel;
  return Object.hashAll([runtimeType,_this.id,_this.number,_this.kind,_this.status,_this.vatMode,_this.issueDate,_this.supplyDate,_this.dueDate,_this.customerName,_this.customerNameAr,_this.customerVat,_this.customerPhone,_this.customerAddress,_this.issuerTechnicianId,_this.issuerTechnicianName,_this.linkedJobId,_this.linkedCompanyInvoiceNumber,_this.referenceInvoiceId,_this.referenceReason,const DeepCollectionEquality().hash(_this.lines),_this.subtotal,_this.discountTotal,_this.taxableAmount,_this.vatAmount,_this.total,_this.amountPaid,_this.writtenOffAmount,_this.writtenOffAt,_this.writeOffReason,_this.paymentMethod,_this.language,_this.uuid,_this.icv,_this.previousHash,_this.invoiceHash,_this.qrBase64,_this.zatcaStatus,_this.note,_this.createdAt,_this.updatedAt,_this.isDeleted,_this.deletedAt]);
}

@override
String toString() {
  final _this = this as InvoiceModel;
  return 'InvoiceModel(id: ${_this.id}, number: ${_this.number}, kind: ${_this.kind}, status: ${_this.status}, vatMode: ${_this.vatMode}, issueDate: ${_this.issueDate}, supplyDate: ${_this.supplyDate}, dueDate: ${_this.dueDate}, customerName: ${_this.customerName}, customerNameAr: ${_this.customerNameAr}, customerVat: ${_this.customerVat}, customerPhone: ${_this.customerPhone}, customerAddress: ${_this.customerAddress}, issuerTechnicianId: ${_this.issuerTechnicianId}, issuerTechnicianName: ${_this.issuerTechnicianName}, linkedJobId: ${_this.linkedJobId}, linkedCompanyInvoiceNumber: ${_this.linkedCompanyInvoiceNumber}, referenceInvoiceId: ${_this.referenceInvoiceId}, referenceReason: ${_this.referenceReason}, lines: ${_this.lines}, subtotal: ${_this.subtotal}, discountTotal: ${_this.discountTotal}, taxableAmount: ${_this.taxableAmount}, vatAmount: ${_this.vatAmount}, total: ${_this.total}, amountPaid: ${_this.amountPaid}, writtenOffAmount: ${_this.writtenOffAmount}, writtenOffAt: ${_this.writtenOffAt}, writeOffReason: ${_this.writeOffReason}, paymentMethod: ${_this.paymentMethod}, language: ${_this.language}, uuid: ${_this.uuid}, icv: ${_this.icv}, previousHash: ${_this.previousHash}, invoiceHash: ${_this.invoiceHash}, qrBase64: ${_this.qrBase64}, zatcaStatus: ${_this.zatcaStatus}, note: ${_this.note}, createdAt: ${_this.createdAt}, updatedAt: ${_this.updatedAt}, isDeleted: ${_this.isDeleted}, deletedAt: ${_this.deletedAt})';
}


}

/// @nodoc
abstract mixin class $InvoiceModelCopyWith<$Res>  {
  factory $InvoiceModelCopyWith(InvoiceModel value, $Res Function(InvoiceModel) _then) = _$InvoiceModelCopyWithImpl;
@useResult
$Res call({
 String id, String number,@JsonKey(unknownEnumValue: InvoiceKind.taxInvoice) InvoiceKind kind,@JsonKey(unknownEnumValue: InvoiceStatus.draft) InvoiceStatus status, String vatMode,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? issueDate,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? supplyDate,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? dueDate, String customerName, String customerNameAr, String customerVat, String customerPhone, String customerAddress, String issuerTechnicianId, String issuerTechnicianName, String linkedJobId, String linkedCompanyInvoiceNumber, String referenceInvoiceId, String referenceReason, List<InvoiceLine> lines, double subtotal, double discountTotal, double taxableAmount, double vatAmount, double total, double amountPaid, double writtenOffAmount,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? writtenOffAt, String writeOffReason, String paymentMethod, String language, String uuid, int icv, String previousHash, String invoiceHash, String qrBase64,@JsonKey(unknownEnumValue: ZatcaStatus.notApplicable) ZatcaStatus zatcaStatus, String note,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? deletedAt
});




}
/// @nodoc
class _$InvoiceModelCopyWithImpl<$Res>
    implements $InvoiceModelCopyWith<$Res> {
  _$InvoiceModelCopyWithImpl(this._self, this._then);

  final InvoiceModel _self;
  final $Res Function(InvoiceModel) _then;

/// Create a copy of InvoiceModel
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? id = null,Object? number = null,Object? kind = null,Object? status = null,Object? vatMode = null,Object? issueDate = freezed,Object? supplyDate = freezed,Object? dueDate = freezed,Object? customerName = null,Object? customerNameAr = null,Object? customerVat = null,Object? customerPhone = null,Object? customerAddress = null,Object? issuerTechnicianId = null,Object? issuerTechnicianName = null,Object? linkedJobId = null,Object? linkedCompanyInvoiceNumber = null,Object? referenceInvoiceId = null,Object? referenceReason = null,Object? lines = null,Object? subtotal = null,Object? discountTotal = null,Object? taxableAmount = null,Object? vatAmount = null,Object? total = null,Object? amountPaid = null,Object? writtenOffAmount = null,Object? writtenOffAt = freezed,Object? writeOffReason = null,Object? paymentMethod = null,Object? language = null,Object? uuid = null,Object? icv = null,Object? previousHash = null,Object? invoiceHash = null,Object? qrBase64 = null,Object? zatcaStatus = null,Object? note = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(InvoiceModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as InvoiceKind,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InvoiceStatus,vatMode: null == vatMode ? _self.vatMode : vatMode // ignore: cast_nullable_to_non_nullable
as String,issueDate: freezed == issueDate ? _self.issueDate : issueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,supplyDate: freezed == supplyDate ? _self.supplyDate : supplyDate // ignore: cast_nullable_to_non_nullable
as DateTime?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,customerNameAr: null == customerNameAr ? _self.customerNameAr : customerNameAr // ignore: cast_nullable_to_non_nullable
as String,customerVat: null == customerVat ? _self.customerVat : customerVat // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,customerAddress: null == customerAddress ? _self.customerAddress : customerAddress // ignore: cast_nullable_to_non_nullable
as String,issuerTechnicianId: null == issuerTechnicianId ? _self.issuerTechnicianId : issuerTechnicianId // ignore: cast_nullable_to_non_nullable
as String,issuerTechnicianName: null == issuerTechnicianName ? _self.issuerTechnicianName : issuerTechnicianName // ignore: cast_nullable_to_non_nullable
as String,linkedJobId: null == linkedJobId ? _self.linkedJobId : linkedJobId // ignore: cast_nullable_to_non_nullable
as String,linkedCompanyInvoiceNumber: null == linkedCompanyInvoiceNumber ? _self.linkedCompanyInvoiceNumber : linkedCompanyInvoiceNumber // ignore: cast_nullable_to_non_nullable
as String,referenceInvoiceId: null == referenceInvoiceId ? _self.referenceInvoiceId : referenceInvoiceId // ignore: cast_nullable_to_non_nullable
as String,referenceReason: null == referenceReason ? _self.referenceReason : referenceReason // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self.lines : lines // ignore: cast_nullable_to_non_nullable
as List<InvoiceLine>,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,discountTotal: null == discountTotal ? _self.discountTotal : discountTotal // ignore: cast_nullable_to_non_nullable
as double,taxableAmount: null == taxableAmount ? _self.taxableAmount : taxableAmount // ignore: cast_nullable_to_non_nullable
as double,vatAmount: null == vatAmount ? _self.vatAmount : vatAmount // ignore: cast_nullable_to_non_nullable
as double,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,amountPaid: null == amountPaid ? _self.amountPaid : amountPaid // ignore: cast_nullable_to_non_nullable
as double,writtenOffAmount: null == writtenOffAmount ? _self.writtenOffAmount : writtenOffAmount // ignore: cast_nullable_to_non_nullable
as double,writtenOffAt: freezed == writtenOffAt ? _self.writtenOffAt : writtenOffAt // ignore: cast_nullable_to_non_nullable
as DateTime?,writeOffReason: null == writeOffReason ? _self.writeOffReason : writeOffReason // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,uuid: null == uuid ? _self.uuid : uuid // ignore: cast_nullable_to_non_nullable
as String,icv: null == icv ? _self.icv : icv // ignore: cast_nullable_to_non_nullable
as int,previousHash: null == previousHash ? _self.previousHash : previousHash // ignore: cast_nullable_to_non_nullable
as String,invoiceHash: null == invoiceHash ? _self.invoiceHash : invoiceHash // ignore: cast_nullable_to_non_nullable
as String,qrBase64: null == qrBase64 ? _self.qrBase64 : qrBase64 // ignore: cast_nullable_to_non_nullable
as String,zatcaStatus: null == zatcaStatus ? _self.zatcaStatus : zatcaStatus // ignore: cast_nullable_to_non_nullable
as ZatcaStatus,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoiceModel].
extension InvoiceModelPatterns on InvoiceModel {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvoiceModel value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvoiceModel() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvoiceModel value)  $default,){
final _that = this;
switch (_that) {
case _InvoiceModel():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvoiceModel value)?  $default,){
final _that = this;
switch (_that) {
case _InvoiceModel() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( String id,  String number, @JsonKey(unknownEnumValue: InvoiceKind.taxInvoice)  InvoiceKind kind, @JsonKey(unknownEnumValue: InvoiceStatus.draft)  InvoiceStatus status,  String vatMode, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? issueDate, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? supplyDate, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? dueDate,  String customerName,  String customerNameAr,  String customerVat,  String customerPhone,  String customerAddress,  String issuerTechnicianId,  String issuerTechnicianName,  String linkedJobId,  String linkedCompanyInvoiceNumber,  String referenceInvoiceId,  String referenceReason,  List<InvoiceLine> lines,  double subtotal,  double discountTotal,  double taxableAmount,  double vatAmount,  double total,  double amountPaid,  double writtenOffAmount, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? writtenOffAt,  String writeOffReason,  String paymentMethod,  String language,  String uuid,  int icv,  String previousHash,  String invoiceHash,  String qrBase64, @JsonKey(unknownEnumValue: ZatcaStatus.notApplicable)  ZatcaStatus zatcaStatus,  String note, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvoiceModel() when $default != null:
return $default(_that.id,_that.number,_that.kind,_that.status,_that.vatMode,_that.issueDate,_that.supplyDate,_that.dueDate,_that.customerName,_that.customerNameAr,_that.customerVat,_that.customerPhone,_that.customerAddress,_that.issuerTechnicianId,_that.issuerTechnicianName,_that.linkedJobId,_that.linkedCompanyInvoiceNumber,_that.referenceInvoiceId,_that.referenceReason,_that.lines,_that.subtotal,_that.discountTotal,_that.taxableAmount,_that.vatAmount,_that.total,_that.amountPaid,_that.writtenOffAmount,_that.writtenOffAt,_that.writeOffReason,_that.paymentMethod,_that.language,_that.uuid,_that.icv,_that.previousHash,_that.invoiceHash,_that.qrBase64,_that.zatcaStatus,_that.note,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( String id,  String number, @JsonKey(unknownEnumValue: InvoiceKind.taxInvoice)  InvoiceKind kind, @JsonKey(unknownEnumValue: InvoiceStatus.draft)  InvoiceStatus status,  String vatMode, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? issueDate, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? supplyDate, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? dueDate,  String customerName,  String customerNameAr,  String customerVat,  String customerPhone,  String customerAddress,  String issuerTechnicianId,  String issuerTechnicianName,  String linkedJobId,  String linkedCompanyInvoiceNumber,  String referenceInvoiceId,  String referenceReason,  List<InvoiceLine> lines,  double subtotal,  double discountTotal,  double taxableAmount,  double vatAmount,  double total,  double amountPaid,  double writtenOffAmount, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? writtenOffAt,  String writeOffReason,  String paymentMethod,  String language,  String uuid,  int icv,  String previousHash,  String invoiceHash,  String qrBase64, @JsonKey(unknownEnumValue: ZatcaStatus.notApplicable)  ZatcaStatus zatcaStatus,  String note, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)  $default,) {final _that = this;
switch (_that) {
case _InvoiceModel():
return $default(_that.id,_that.number,_that.kind,_that.status,_that.vatMode,_that.issueDate,_that.supplyDate,_that.dueDate,_that.customerName,_that.customerNameAr,_that.customerVat,_that.customerPhone,_that.customerAddress,_that.issuerTechnicianId,_that.issuerTechnicianName,_that.linkedJobId,_that.linkedCompanyInvoiceNumber,_that.referenceInvoiceId,_that.referenceReason,_that.lines,_that.subtotal,_that.discountTotal,_that.taxableAmount,_that.vatAmount,_that.total,_that.amountPaid,_that.writtenOffAmount,_that.writtenOffAt,_that.writeOffReason,_that.paymentMethod,_that.language,_that.uuid,_that.icv,_that.previousHash,_that.invoiceHash,_that.qrBase64,_that.zatcaStatus,_that.note,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( String id,  String number, @JsonKey(unknownEnumValue: InvoiceKind.taxInvoice)  InvoiceKind kind, @JsonKey(unknownEnumValue: InvoiceStatus.draft)  InvoiceStatus status,  String vatMode, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? issueDate, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? supplyDate, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? dueDate,  String customerName,  String customerNameAr,  String customerVat,  String customerPhone,  String customerAddress,  String issuerTechnicianId,  String issuerTechnicianName,  String linkedJobId,  String linkedCompanyInvoiceNumber,  String referenceInvoiceId,  String referenceReason,  List<InvoiceLine> lines,  double subtotal,  double discountTotal,  double taxableAmount,  double vatAmount,  double total,  double amountPaid,  double writtenOffAmount, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? writtenOffAt,  String writeOffReason,  String paymentMethod,  String language,  String uuid,  int icv,  String previousHash,  String invoiceHash,  String qrBase64, @JsonKey(unknownEnumValue: ZatcaStatus.notApplicable)  ZatcaStatus zatcaStatus,  String note, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt, @JsonKey(defaultValue: false)  bool isDeleted, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? deletedAt)?  $default,) {final _that = this;
switch (_that) {
case _InvoiceModel() when $default != null:
return $default(_that.id,_that.number,_that.kind,_that.status,_that.vatMode,_that.issueDate,_that.supplyDate,_that.dueDate,_that.customerName,_that.customerNameAr,_that.customerVat,_that.customerPhone,_that.customerAddress,_that.issuerTechnicianId,_that.issuerTechnicianName,_that.linkedJobId,_that.linkedCompanyInvoiceNumber,_that.referenceInvoiceId,_that.referenceReason,_that.lines,_that.subtotal,_that.discountTotal,_that.taxableAmount,_that.vatAmount,_that.total,_that.amountPaid,_that.writtenOffAmount,_that.writtenOffAt,_that.writeOffReason,_that.paymentMethod,_that.language,_that.uuid,_that.icv,_that.previousHash,_that.invoiceHash,_that.qrBase64,_that.zatcaStatus,_that.note,_that.createdAt,_that.updatedAt,_that.isDeleted,_that.deletedAt);case _:
  return null;

}
}

}

/// @nodoc

@JsonSerializable(explicitToJson: true)
class _InvoiceModel implements InvoiceModel {
  const _InvoiceModel({this.id = '', this.number = '', @JsonKey(unknownEnumValue: InvoiceKind.taxInvoice) this.kind = InvoiceKind.taxInvoice, @JsonKey(unknownEnumValue: InvoiceStatus.draft) this.status = InvoiceStatus.draft, this.vatMode = 'vat', @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.issueDate, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.supplyDate, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.dueDate, this.customerName = '', this.customerNameAr = '', this.customerVat = '', this.customerPhone = '', this.customerAddress = '', this.issuerTechnicianId = '', this.issuerTechnicianName = '', this.linkedJobId = '', this.linkedCompanyInvoiceNumber = '', this.referenceInvoiceId = '', this.referenceReason = '',  List<InvoiceLine> lines = const <InvoiceLine>[], this.subtotal = 0.0, this.discountTotal = 0.0, this.taxableAmount = 0.0, this.vatAmount = 0.0, this.total = 0.0, this.amountPaid = 0.0, this.writtenOffAmount = 0.0, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.writtenOffAt, this.writeOffReason = '', this.paymentMethod = 'cash', this.language = 'ar', this.uuid = '', this.icv = 0, this.previousHash = '', this.invoiceHash = '', this.qrBase64 = '', @JsonKey(unknownEnumValue: ZatcaStatus.notApplicable) this.zatcaStatus = ZatcaStatus.notApplicable, this.note = '', @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.createdAt, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt, @JsonKey(defaultValue: false) this.isDeleted = false, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.deletedAt}): _lines = lines;
  factory _InvoiceModel.fromJson(Map<String, dynamic> json) => _$InvoiceModelFromJson(json);

@override@JsonKey() final  String id;
/// `{prefix}-{year}-{6-digit seq}`; '' while a draft.
@override@JsonKey() final  String number;
@override@JsonKey(unknownEnumValue: InvoiceKind.taxInvoice) final  InvoiceKind kind;
@override@JsonKey(unknownEnumValue: InvoiceStatus.draft) final  InvoiceStatus status;
/// 'vat' | 'nonVat'.
@override@JsonKey() final  String vatMode;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? issueDate;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? supplyDate;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? dueDate;
@override@JsonKey() final  String customerName;
@override@JsonKey() final  String customerNameAr;
@override@JsonKey() final  String customerVat;
@override@JsonKey() final  String customerPhone;
@override@JsonKey() final  String customerAddress;
@override@JsonKey() final  String issuerTechnicianId;
@override@JsonKey() final  String issuerTechnicianName;
@override@JsonKey() final  String linkedJobId;
@override@JsonKey() final  String linkedCompanyInvoiceNumber;
/// Original invoice id for credit/debit notes.
@override@JsonKey() final  String referenceInvoiceId;
@override@JsonKey() final  String referenceReason;
 final  List<InvoiceLine> _lines;
@override@JsonKey() List<InvoiceLine> get lines {
  if (_lines is EqualUnmodifiableListView) return _lines;
  // ignore: implicit_dynamic_type
  return EqualUnmodifiableListView(_lines);
}

@override@JsonKey() final  double subtotal;
@override@JsonKey() final  double discountTotal;
@override@JsonKey() final  double taxableAmount;
@override@JsonKey() final  double vatAmount;
@override@JsonKey() final  double total;
@override@JsonKey() final  double amountPaid;
@override@JsonKey() final  double writtenOffAmount;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? writtenOffAt;
@override@JsonKey() final  String writeOffReason;
/// 'cash' | 'bank' | 'card' | 'other'.
@override@JsonKey() final  String paymentMethod;
/// 'ar' | 'ur'.
@override@JsonKey() final  String language;
@override@JsonKey() final  String uuid;
@override@JsonKey() final  int icv;
@override@JsonKey() final  String previousHash;
@override@JsonKey() final  String invoiceHash;
@override@JsonKey() final  String qrBase64;
@override@JsonKey(unknownEnumValue: ZatcaStatus.notApplicable) final  ZatcaStatus zatcaStatus;
@override@JsonKey() final  String note;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? createdAt;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;
@override@JsonKey(defaultValue: false) final  bool isDeleted;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? deletedAt;

/// Create a copy of InvoiceModel
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoiceModelCopyWith<_InvoiceModel> get copyWith => __$InvoiceModelCopyWithImpl<_InvoiceModel>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvoiceModelToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvoiceModel&&(identical(other.id, id) || other.id == id)&&(identical(other.number, number) || other.number == number)&&(identical(other.kind, kind) || other.kind == kind)&&(identical(other.status, status) || other.status == status)&&(identical(other.vatMode, vatMode) || other.vatMode == vatMode)&&(identical(other.issueDate, issueDate) || other.issueDate == issueDate)&&(identical(other.supplyDate, supplyDate) || other.supplyDate == supplyDate)&&(identical(other.dueDate, dueDate) || other.dueDate == dueDate)&&(identical(other.customerName, customerName) || other.customerName == customerName)&&(identical(other.customerNameAr, customerNameAr) || other.customerNameAr == customerNameAr)&&(identical(other.customerVat, customerVat) || other.customerVat == customerVat)&&(identical(other.customerPhone, customerPhone) || other.customerPhone == customerPhone)&&(identical(other.customerAddress, customerAddress) || other.customerAddress == customerAddress)&&(identical(other.issuerTechnicianId, issuerTechnicianId) || other.issuerTechnicianId == issuerTechnicianId)&&(identical(other.issuerTechnicianName, issuerTechnicianName) || other.issuerTechnicianName == issuerTechnicianName)&&(identical(other.linkedJobId, linkedJobId) || other.linkedJobId == linkedJobId)&&(identical(other.linkedCompanyInvoiceNumber, linkedCompanyInvoiceNumber) || other.linkedCompanyInvoiceNumber == linkedCompanyInvoiceNumber)&&(identical(other.referenceInvoiceId, referenceInvoiceId) || other.referenceInvoiceId == referenceInvoiceId)&&(identical(other.referenceReason, referenceReason) || other.referenceReason == referenceReason)&&const DeepCollectionEquality().equals(other.lines, _lines)&&(identical(other.subtotal, subtotal) || other.subtotal == subtotal)&&(identical(other.discountTotal, discountTotal) || other.discountTotal == discountTotal)&&(identical(other.taxableAmount, taxableAmount) || other.taxableAmount == taxableAmount)&&(identical(other.vatAmount, vatAmount) || other.vatAmount == vatAmount)&&(identical(other.total, total) || other.total == total)&&(identical(other.amountPaid, amountPaid) || other.amountPaid == amountPaid)&&(identical(other.writtenOffAmount, writtenOffAmount) || other.writtenOffAmount == writtenOffAmount)&&(identical(other.writtenOffAt, writtenOffAt) || other.writtenOffAt == writtenOffAt)&&(identical(other.writeOffReason, writeOffReason) || other.writeOffReason == writeOffReason)&&(identical(other.paymentMethod, paymentMethod) || other.paymentMethod == paymentMethod)&&(identical(other.language, language) || other.language == language)&&(identical(other.uuid, uuid) || other.uuid == uuid)&&(identical(other.icv, icv) || other.icv == icv)&&(identical(other.previousHash, previousHash) || other.previousHash == previousHash)&&(identical(other.invoiceHash, invoiceHash) || other.invoiceHash == invoiceHash)&&(identical(other.qrBase64, qrBase64) || other.qrBase64 == qrBase64)&&(identical(other.zatcaStatus, zatcaStatus) || other.zatcaStatus == zatcaStatus)&&(identical(other.note, note) || other.note == note)&&(identical(other.createdAt, createdAt) || other.createdAt == createdAt)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt)&&(identical(other.isDeleted, isDeleted) || other.isDeleted == isDeleted)&&(identical(other.deletedAt, deletedAt) || other.deletedAt == deletedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hashAll([runtimeType,id,number,kind,status,vatMode,issueDate,supplyDate,dueDate,customerName,customerNameAr,customerVat,customerPhone,customerAddress,issuerTechnicianId,issuerTechnicianName,linkedJobId,linkedCompanyInvoiceNumber,referenceInvoiceId,referenceReason,const DeepCollectionEquality().hash(_lines),subtotal,discountTotal,taxableAmount,vatAmount,total,amountPaid,writtenOffAmount,writtenOffAt,writeOffReason,paymentMethod,language,uuid,icv,previousHash,invoiceHash,qrBase64,zatcaStatus,note,createdAt,updatedAt,isDeleted,deletedAt]);
}

@override
String toString() {
    return 'InvoiceModel(id: $id, number: $number, kind: $kind, status: $status, vatMode: $vatMode, issueDate: $issueDate, supplyDate: $supplyDate, dueDate: $dueDate, customerName: $customerName, customerNameAr: $customerNameAr, customerVat: $customerVat, customerPhone: $customerPhone, customerAddress: $customerAddress, issuerTechnicianId: $issuerTechnicianId, issuerTechnicianName: $issuerTechnicianName, linkedJobId: $linkedJobId, linkedCompanyInvoiceNumber: $linkedCompanyInvoiceNumber, referenceInvoiceId: $referenceInvoiceId, referenceReason: $referenceReason, lines: $lines, subtotal: $subtotal, discountTotal: $discountTotal, taxableAmount: $taxableAmount, vatAmount: $vatAmount, total: $total, amountPaid: $amountPaid, writtenOffAmount: $writtenOffAmount, writtenOffAt: $writtenOffAt, writeOffReason: $writeOffReason, paymentMethod: $paymentMethod, language: $language, uuid: $uuid, icv: $icv, previousHash: $previousHash, invoiceHash: $invoiceHash, qrBase64: $qrBase64, zatcaStatus: $zatcaStatus, note: $note, createdAt: $createdAt, updatedAt: $updatedAt, isDeleted: $isDeleted, deletedAt: $deletedAt)';
}


}

/// @nodoc
abstract mixin class _$InvoiceModelCopyWith<$Res> implements $InvoiceModelCopyWith<$Res> {
  factory _$InvoiceModelCopyWith(_InvoiceModel value, $Res Function(_InvoiceModel) _then) = __$InvoiceModelCopyWithImpl;
@override @useResult
$Res call({
 String id, String number,@JsonKey(unknownEnumValue: InvoiceKind.taxInvoice) InvoiceKind kind,@JsonKey(unknownEnumValue: InvoiceStatus.draft) InvoiceStatus status, String vatMode,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? issueDate,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? supplyDate,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? dueDate, String customerName, String customerNameAr, String customerVat, String customerPhone, String customerAddress, String issuerTechnicianId, String issuerTechnicianName, String linkedJobId, String linkedCompanyInvoiceNumber, String referenceInvoiceId, String referenceReason, List<InvoiceLine> lines, double subtotal, double discountTotal, double taxableAmount, double vatAmount, double total, double amountPaid, double writtenOffAmount,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? writtenOffAt, String writeOffReason, String paymentMethod, String language, String uuid, int icv, String previousHash, String invoiceHash, String qrBase64,@JsonKey(unknownEnumValue: ZatcaStatus.notApplicable) ZatcaStatus zatcaStatus, String note,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? createdAt,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt,@JsonKey(defaultValue: false) bool isDeleted,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? deletedAt
});




}
/// @nodoc
class __$InvoiceModelCopyWithImpl<$Res>
    implements _$InvoiceModelCopyWith<$Res> {
  __$InvoiceModelCopyWithImpl(this._self, this._then);

  final _InvoiceModel _self;
  final $Res Function(_InvoiceModel) _then;

/// Create a copy of InvoiceModel
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? id = null,Object? number = null,Object? kind = null,Object? status = null,Object? vatMode = null,Object? issueDate = freezed,Object? supplyDate = freezed,Object? dueDate = freezed,Object? customerName = null,Object? customerNameAr = null,Object? customerVat = null,Object? customerPhone = null,Object? customerAddress = null,Object? issuerTechnicianId = null,Object? issuerTechnicianName = null,Object? linkedJobId = null,Object? linkedCompanyInvoiceNumber = null,Object? referenceInvoiceId = null,Object? referenceReason = null,Object? lines = null,Object? subtotal = null,Object? discountTotal = null,Object? taxableAmount = null,Object? vatAmount = null,Object? total = null,Object? amountPaid = null,Object? writtenOffAmount = null,Object? writtenOffAt = freezed,Object? writeOffReason = null,Object? paymentMethod = null,Object? language = null,Object? uuid = null,Object? icv = null,Object? previousHash = null,Object? invoiceHash = null,Object? qrBase64 = null,Object? zatcaStatus = null,Object? note = null,Object? createdAt = freezed,Object? updatedAt = freezed,Object? isDeleted = null,Object? deletedAt = freezed,}) {
  return _then(_InvoiceModel(
id: null == id ? _self.id : id // ignore: cast_nullable_to_non_nullable
as String,number: null == number ? _self.number : number // ignore: cast_nullable_to_non_nullable
as String,kind: null == kind ? _self.kind : kind // ignore: cast_nullable_to_non_nullable
as InvoiceKind,status: null == status ? _self.status : status // ignore: cast_nullable_to_non_nullable
as InvoiceStatus,vatMode: null == vatMode ? _self.vatMode : vatMode // ignore: cast_nullable_to_non_nullable
as String,issueDate: freezed == issueDate ? _self.issueDate : issueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,supplyDate: freezed == supplyDate ? _self.supplyDate : supplyDate // ignore: cast_nullable_to_non_nullable
as DateTime?,dueDate: freezed == dueDate ? _self.dueDate : dueDate // ignore: cast_nullable_to_non_nullable
as DateTime?,customerName: null == customerName ? _self.customerName : customerName // ignore: cast_nullable_to_non_nullable
as String,customerNameAr: null == customerNameAr ? _self.customerNameAr : customerNameAr // ignore: cast_nullable_to_non_nullable
as String,customerVat: null == customerVat ? _self.customerVat : customerVat // ignore: cast_nullable_to_non_nullable
as String,customerPhone: null == customerPhone ? _self.customerPhone : customerPhone // ignore: cast_nullable_to_non_nullable
as String,customerAddress: null == customerAddress ? _self.customerAddress : customerAddress // ignore: cast_nullable_to_non_nullable
as String,issuerTechnicianId: null == issuerTechnicianId ? _self.issuerTechnicianId : issuerTechnicianId // ignore: cast_nullable_to_non_nullable
as String,issuerTechnicianName: null == issuerTechnicianName ? _self.issuerTechnicianName : issuerTechnicianName // ignore: cast_nullable_to_non_nullable
as String,linkedJobId: null == linkedJobId ? _self.linkedJobId : linkedJobId // ignore: cast_nullable_to_non_nullable
as String,linkedCompanyInvoiceNumber: null == linkedCompanyInvoiceNumber ? _self.linkedCompanyInvoiceNumber : linkedCompanyInvoiceNumber // ignore: cast_nullable_to_non_nullable
as String,referenceInvoiceId: null == referenceInvoiceId ? _self.referenceInvoiceId : referenceInvoiceId // ignore: cast_nullable_to_non_nullable
as String,referenceReason: null == referenceReason ? _self.referenceReason : referenceReason // ignore: cast_nullable_to_non_nullable
as String,lines: null == lines ? _self._lines : lines // ignore: cast_nullable_to_non_nullable
as List<InvoiceLine>,subtotal: null == subtotal ? _self.subtotal : subtotal // ignore: cast_nullable_to_non_nullable
as double,discountTotal: null == discountTotal ? _self.discountTotal : discountTotal // ignore: cast_nullable_to_non_nullable
as double,taxableAmount: null == taxableAmount ? _self.taxableAmount : taxableAmount // ignore: cast_nullable_to_non_nullable
as double,vatAmount: null == vatAmount ? _self.vatAmount : vatAmount // ignore: cast_nullable_to_non_nullable
as double,total: null == total ? _self.total : total // ignore: cast_nullable_to_non_nullable
as double,amountPaid: null == amountPaid ? _self.amountPaid : amountPaid // ignore: cast_nullable_to_non_nullable
as double,writtenOffAmount: null == writtenOffAmount ? _self.writtenOffAmount : writtenOffAmount // ignore: cast_nullable_to_non_nullable
as double,writtenOffAt: freezed == writtenOffAt ? _self.writtenOffAt : writtenOffAt // ignore: cast_nullable_to_non_nullable
as DateTime?,writeOffReason: null == writeOffReason ? _self.writeOffReason : writeOffReason // ignore: cast_nullable_to_non_nullable
as String,paymentMethod: null == paymentMethod ? _self.paymentMethod : paymentMethod // ignore: cast_nullable_to_non_nullable
as String,language: null == language ? _self.language : language // ignore: cast_nullable_to_non_nullable
as String,uuid: null == uuid ? _self.uuid : uuid // ignore: cast_nullable_to_non_nullable
as String,icv: null == icv ? _self.icv : icv // ignore: cast_nullable_to_non_nullable
as int,previousHash: null == previousHash ? _self.previousHash : previousHash // ignore: cast_nullable_to_non_nullable
as String,invoiceHash: null == invoiceHash ? _self.invoiceHash : invoiceHash // ignore: cast_nullable_to_non_nullable
as String,qrBase64: null == qrBase64 ? _self.qrBase64 : qrBase64 // ignore: cast_nullable_to_non_nullable
as String,zatcaStatus: null == zatcaStatus ? _self.zatcaStatus : zatcaStatus // ignore: cast_nullable_to_non_nullable
as ZatcaStatus,note: null == note ? _self.note : note // ignore: cast_nullable_to_non_nullable
as String,createdAt: freezed == createdAt ? _self.createdAt : createdAt // ignore: cast_nullable_to_non_nullable
as DateTime?,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,isDeleted: null == isDeleted ? _self.isDeleted : isDeleted // ignore: cast_nullable_to_non_nullable
as bool,deletedAt: freezed == deletedAt ? _self.deletedAt : deletedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
