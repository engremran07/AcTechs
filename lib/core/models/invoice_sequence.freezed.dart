// GENERATED CODE - DO NOT MODIFY BY HAND
// coverage:ignore-file
// ignore_for_file: type=lint, type=warning, deprecated_member_use, deprecated_member_use_from_same_package
// ignore_for_file: unused_element, deprecated_member_use, deprecated_member_use_from_same_package, use_function_type_syntax_for_parameters, unnecessary_const, avoid_init_to_null, invalid_override_different_default_values_named, prefer_expression_function_bodies, annotate_overrides, invalid_annotation_target, unnecessary_question_mark

part of 'invoice_sequence.dart';

// **************************************************************************
// FreezedGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format off
T _$identity<T>(T value) => value;

/// @nodoc
mixin _$InvoiceSequence {

 int get invoiceNext; int get receiptNext; int get creditNext; int get debitNext;/// Counter of the last issued VAT document.
 int get icv;/// Base64 SHA-256 of the last issued VAT document; '' before the first.
 String get lastHash;/// Calendar year the counters belong to (0 = not yet started).
 int get year;@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? get updatedAt;
/// Create a copy of InvoiceSequence
/// with the given fields replaced by the non-null parameter values.
@JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
$InvoiceSequenceCopyWith<InvoiceSequence> get copyWith => _$InvoiceSequenceCopyWithImpl<InvoiceSequence>(this as InvoiceSequence, _$identity);

  /// Serializes this InvoiceSequence to a JSON map.
  Map<String, dynamic> toJson();


@override
bool operator ==(Object other) {
  final _this = this as InvoiceSequence;
  return identical(this, other) || (other.runtimeType == runtimeType&&other is InvoiceSequence&&(identical(other.invoiceNext, _this.invoiceNext) || other.invoiceNext == _this.invoiceNext)&&(identical(other.receiptNext, _this.receiptNext) || other.receiptNext == _this.receiptNext)&&(identical(other.creditNext, _this.creditNext) || other.creditNext == _this.creditNext)&&(identical(other.debitNext, _this.debitNext) || other.debitNext == _this.debitNext)&&(identical(other.icv, _this.icv) || other.icv == _this.icv)&&(identical(other.lastHash, _this.lastHash) || other.lastHash == _this.lastHash)&&(identical(other.year, _this.year) || other.year == _this.year)&&(identical(other.updatedAt, _this.updatedAt) || other.updatedAt == _this.updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
  final _this = this as InvoiceSequence;
  return Object.hash(runtimeType,_this.invoiceNext,_this.receiptNext,_this.creditNext,_this.debitNext,_this.icv,_this.lastHash,_this.year,_this.updatedAt);
}

@override
String toString() {
  final _this = this as InvoiceSequence;
  return 'InvoiceSequence(invoiceNext: ${_this.invoiceNext}, receiptNext: ${_this.receiptNext}, creditNext: ${_this.creditNext}, debitNext: ${_this.debitNext}, icv: ${_this.icv}, lastHash: ${_this.lastHash}, year: ${_this.year}, updatedAt: ${_this.updatedAt})';
}


}

/// @nodoc
abstract mixin class $InvoiceSequenceCopyWith<$Res>  {
  factory $InvoiceSequenceCopyWith(InvoiceSequence value, $Res Function(InvoiceSequence) _then) = _$InvoiceSequenceCopyWithImpl;
@useResult
$Res call({
 int invoiceNext, int receiptNext, int creditNext, int debitNext, int icv, String lastHash, int year,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class _$InvoiceSequenceCopyWithImpl<$Res>
    implements $InvoiceSequenceCopyWith<$Res> {
  _$InvoiceSequenceCopyWithImpl(this._self, this._then);

  final InvoiceSequence _self;
  final $Res Function(InvoiceSequence) _then;

/// Create a copy of InvoiceSequence
/// with the given fields replaced by the non-null parameter values.
@pragma('vm:prefer-inline') @override $Res call({Object? invoiceNext = null,Object? receiptNext = null,Object? creditNext = null,Object? debitNext = null,Object? icv = null,Object? lastHash = null,Object? year = null,Object? updatedAt = freezed,}) {
  return _then(InvoiceSequence(
invoiceNext: null == invoiceNext ? _self.invoiceNext : invoiceNext // ignore: cast_nullable_to_non_nullable
as int,receiptNext: null == receiptNext ? _self.receiptNext : receiptNext // ignore: cast_nullable_to_non_nullable
as int,creditNext: null == creditNext ? _self.creditNext : creditNext // ignore: cast_nullable_to_non_nullable
as int,debitNext: null == debitNext ? _self.debitNext : debitNext // ignore: cast_nullable_to_non_nullable
as int,icv: null == icv ? _self.icv : icv // ignore: cast_nullable_to_non_nullable
as int,lastHash: null == lastHash ? _self.lastHash : lastHash // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}

}


/// Adds pattern-matching-related methods to [InvoiceSequence].
extension InvoiceSequencePatterns on InvoiceSequence {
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

@optionalTypeArgs TResult maybeMap<TResult extends Object?>(TResult Function( _InvoiceSequence value)?  $default,{required TResult orElse(),}){
final _that = this;
switch (_that) {
case _InvoiceSequence() when $default != null:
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

@optionalTypeArgs TResult map<TResult extends Object?>(TResult Function( _InvoiceSequence value)  $default,){
final _that = this;
switch (_that) {
case _InvoiceSequence():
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

@optionalTypeArgs TResult? mapOrNull<TResult extends Object?>(TResult? Function( _InvoiceSequence value)?  $default,){
final _that = this;
switch (_that) {
case _InvoiceSequence() when $default != null:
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

@optionalTypeArgs TResult maybeWhen<TResult extends Object?>(TResult Function( int invoiceNext,  int receiptNext,  int creditNext,  int debitNext,  int icv,  String lastHash,  int year, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,{required TResult orElse(),}) {final _that = this;
switch (_that) {
case _InvoiceSequence() when $default != null:
return $default(_that.invoiceNext,_that.receiptNext,_that.creditNext,_that.debitNext,_that.icv,_that.lastHash,_that.year,_that.updatedAt);case _:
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

@optionalTypeArgs TResult when<TResult extends Object?>(TResult Function( int invoiceNext,  int receiptNext,  int creditNext,  int debitNext,  int icv,  String lastHash,  int year, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)  $default,) {final _that = this;
switch (_that) {
case _InvoiceSequence():
return $default(_that.invoiceNext,_that.receiptNext,_that.creditNext,_that.debitNext,_that.icv,_that.lastHash,_that.year,_that.updatedAt);case _:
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

@optionalTypeArgs TResult? whenOrNull<TResult extends Object?>(TResult? Function( int invoiceNext,  int receiptNext,  int creditNext,  int debitNext,  int icv,  String lastHash,  int year, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)  DateTime? updatedAt)?  $default,) {final _that = this;
switch (_that) {
case _InvoiceSequence() when $default != null:
return $default(_that.invoiceNext,_that.receiptNext,_that.creditNext,_that.debitNext,_that.icv,_that.lastHash,_that.year,_that.updatedAt);case _:
  return null;

}
}

}

/// @nodoc
@JsonSerializable()

class _InvoiceSequence implements InvoiceSequence {
  const _InvoiceSequence({this.invoiceNext = 1, this.receiptNext = 1, this.creditNext = 1, this.debitNext = 1, this.icv = 0, this.lastHash = '', this.year = 0, @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) this.updatedAt});
  factory _InvoiceSequence.fromJson(Map<String, dynamic> json) => _$InvoiceSequenceFromJson(json);

@override@JsonKey() final  int invoiceNext;
@override@JsonKey() final  int receiptNext;
@override@JsonKey() final  int creditNext;
@override@JsonKey() final  int debitNext;
/// Counter of the last issued VAT document.
@override@JsonKey() final  int icv;
/// Base64 SHA-256 of the last issued VAT document; '' before the first.
@override@JsonKey() final  String lastHash;
/// Calendar year the counters belong to (0 = not yet started).
@override@JsonKey() final  int year;
@override@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) final  DateTime? updatedAt;

/// Create a copy of InvoiceSequence
/// with the given fields replaced by the non-null parameter values.
@override @JsonKey(includeFromJson: false, includeToJson: false)
@pragma('vm:prefer-inline')
_$InvoiceSequenceCopyWith<_InvoiceSequence> get copyWith => __$InvoiceSequenceCopyWithImpl<_InvoiceSequence>(this, _$identity);

@override
Map<String, dynamic> toJson() {
  return _$InvoiceSequenceToJson(this, );
}

@override
bool operator ==(Object other) {
    return identical(this, other) || (other.runtimeType == runtimeType&&other is _InvoiceSequence&&(identical(other.invoiceNext, invoiceNext) || other.invoiceNext == invoiceNext)&&(identical(other.receiptNext, receiptNext) || other.receiptNext == receiptNext)&&(identical(other.creditNext, creditNext) || other.creditNext == creditNext)&&(identical(other.debitNext, debitNext) || other.debitNext == debitNext)&&(identical(other.icv, icv) || other.icv == icv)&&(identical(other.lastHash, lastHash) || other.lastHash == lastHash)&&(identical(other.year, year) || other.year == year)&&(identical(other.updatedAt, updatedAt) || other.updatedAt == updatedAt));
}

@JsonKey(includeFromJson: false, includeToJson: false)
@override
int get hashCode {
    return Object.hash(runtimeType,invoiceNext,receiptNext,creditNext,debitNext,icv,lastHash,year,updatedAt);
}

@override
String toString() {
    return 'InvoiceSequence(invoiceNext: $invoiceNext, receiptNext: $receiptNext, creditNext: $creditNext, debitNext: $debitNext, icv: $icv, lastHash: $lastHash, year: $year, updatedAt: $updatedAt)';
}


}

/// @nodoc
abstract mixin class _$InvoiceSequenceCopyWith<$Res> implements $InvoiceSequenceCopyWith<$Res> {
  factory _$InvoiceSequenceCopyWith(_InvoiceSequence value, $Res Function(_InvoiceSequence) _then) = __$InvoiceSequenceCopyWithImpl;
@override @useResult
$Res call({
 int invoiceNext, int receiptNext, int creditNext, int debitNext, int icv, String lastHash, int year,@JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? updatedAt
});




}
/// @nodoc
class __$InvoiceSequenceCopyWithImpl<$Res>
    implements _$InvoiceSequenceCopyWith<$Res> {
  __$InvoiceSequenceCopyWithImpl(this._self, this._then);

  final _InvoiceSequence _self;
  final $Res Function(_InvoiceSequence) _then;

/// Create a copy of InvoiceSequence
/// with the given fields replaced by the non-null parameter values.
@override @pragma('vm:prefer-inline') $Res call({Object? invoiceNext = null,Object? receiptNext = null,Object? creditNext = null,Object? debitNext = null,Object? icv = null,Object? lastHash = null,Object? year = null,Object? updatedAt = freezed,}) {
  return _then(_InvoiceSequence(
invoiceNext: null == invoiceNext ? _self.invoiceNext : invoiceNext // ignore: cast_nullable_to_non_nullable
as int,receiptNext: null == receiptNext ? _self.receiptNext : receiptNext // ignore: cast_nullable_to_non_nullable
as int,creditNext: null == creditNext ? _self.creditNext : creditNext // ignore: cast_nullable_to_non_nullable
as int,debitNext: null == debitNext ? _self.debitNext : debitNext // ignore: cast_nullable_to_non_nullable
as int,icv: null == icv ? _self.icv : icv // ignore: cast_nullable_to_non_nullable
as int,lastHash: null == lastHash ? _self.lastHash : lastHash // ignore: cast_nullable_to_non_nullable
as String,year: null == year ? _self.year : year // ignore: cast_nullable_to_non_nullable
as int,updatedAt: freezed == updatedAt ? _self.updatedAt : updatedAt // ignore: cast_nullable_to_non_nullable
as DateTime?,
  ));
}


}

// dart format on
