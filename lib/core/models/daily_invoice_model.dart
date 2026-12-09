// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'job_model.dart';
import 'model_json.dart';

part 'daily_invoice_model.freezed.dart';
part 'daily_invoice_model.g.dart';

enum DailyInvoiceStatus { pending, converted, dismissed }

/// An expected invoice the owner lists for a day (manual, Excel or OCR) before
/// it is converted into a [JobModel] or dismissed.
@freezed
abstract class DailyInvoiceModel with _$DailyInvoiceModel {
  @JsonSerializable(explicitToJson: true)
  const factory DailyInvoiceModel({
    @Default('') String id,
    @Default('') String companyId,
    @Default('') String companyName,
    @Default('') String invoiceNumber,
    @Default('') String clientName,
    @Default('') String clientContact,
    @Default('') String customerCity,
    @Default('') String customerArea,
    @JsonKey(unknownEnumValue: JobType.installation)
    @Default(JobType.installation)
    JobType jobType,

    /// Per-type unit breakdown (installs and uninstalls, including ducts).
    /// When present, [DailyInvoiceModelX.totalUnits] derives from it.
    @Default(<AcUnit>[]) List<AcUnit> acUnits,
    @Default(0) int unitsExpected,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? date,
    @Default('') String technicianId,
    @Default('') String technicianName,
    @Default('') String technicianPhone,
    @JsonKey(unknownEnumValue: DailyInvoiceStatus.pending)
    @Default(DailyInvoiceStatus.pending)
    DailyInvoiceStatus status,
    @Default('') String jobId,

    /// 'manual' | 'excel' | 'ocr'.
    @Default('manual') String source,
    @Default('') String note,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
  }) = _DailyInvoiceModel;

  factory DailyInvoiceModel.fromJson(Map<String, dynamic> json) =>
      _$DailyInvoiceModelFromJson(json);

  factory DailyInvoiceModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return DailyInvoiceModel.fromJson({...data, 'id': doc.id});
  }
}

extension DailyInvoiceModelX on DailyInvoiceModel {
  bool get isPending => status == DailyInvoiceStatus.pending;
  bool get isConverted => status == DailyInvoiceStatus.converted;
  bool get isDismissed => status == DailyInvoiceStatus.dismissed;
  bool get hasTechnician =>
      technicianId.isNotEmpty || technicianName.trim().isNotEmpty;

  /// Total units: the per-type breakdown when captured, else [unitsExpected].
  int get totalUnits => acUnits.isEmpty
      ? unitsExpected
      : acUnits.fold(0, (total, unit) => total + unit.quantity);

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
