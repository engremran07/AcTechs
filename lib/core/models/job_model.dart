// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import 'model_json.dart';

part 'job_model.freezed.dart';
part 'job_model.g.dart';

enum JobStatus { open, completed, partial, postponed, cancelled }

enum JobPaymentStatus { unpaid, paid }

enum JobType { installation, maintenance }

/// Represents one AC service line item on an invoice.
@freezed
abstract class AcUnit with _$AcUnit {
  const factory AcUnit({required String type, @Default(1) int quantity}) =
      _AcUnit;

  factory AcUnit.fromJson(Map<String, dynamic> json) => _$AcUnitFromJson(json);
}

/// Additional charges that may appear on an invoice.
@freezed
abstract class InvoiceCharges with _$InvoiceCharges {
  const factory InvoiceCharges({
    @Default(false) bool acBracket,
    @Default(0) int bracketCount,
    @Default(0.0) double bracketAmount,
    @Default(false) bool deliveryCharge,
    @Default(0.0) double deliveryAmount,
    @Default('') String deliveryNote,
  }) = _InvoiceCharges;

  factory InvoiceCharges.fromJson(Map<String, dynamic> json) =>
      _$InvoiceChargesFromJson(json);
}

/// One site visit on a job (install, maintenance, or follow-up).
@freezed
abstract class JobVisit with _$JobVisit {
  const factory JobVisit({
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? at,
    @Default('') String technicianId,
    @Default('') String technicianName,

    /// 'install' | 'maintenance' | 'followup'.
    @Default('install') String kind,
    @Default(0) int unitsDone,
    @Default('') String note,
  }) = _JobVisit;

  factory JobVisit.fromJson(Map<String, dynamic> json) =>
      _$JobVisitFromJson(json);
}

/// Audit entry written whenever a job is reassigned to another technician.
@freezed
abstract class TechnicianAssignmentEntry with _$TechnicianAssignmentEntry {
  const factory TechnicianAssignmentEntry({
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson) DateTime? at,
    @Default('') String fromTechnicianId,
    @Default('') String fromTechnicianName,
    @Default('') String toTechnicianId,
    @Default('') String toTechnicianName,
  }) = _TechnicianAssignmentEntry;

  factory TechnicianAssignmentEntry.fromJson(Map<String, dynamic> json) =>
      _$TechnicianAssignmentEntryFromJson(json);
}

/// A technician's portion of a job when several technicians split the work.
@freezed
abstract class TechnicianShare with _$TechnicianShare {
  @JsonSerializable(explicitToJson: true)
  const factory TechnicianShare({
    @Default('') String technicianId,
    @Default('') String technicianName,
    @Default('') String technicianPhone,
    @Default(<AcUnit>[]) List<AcUnit> units,
    @Default(0) int bracketCount,
  }) = _TechnicianShare;

  factory TechnicianShare.fromJson(Map<String, dynamic> json) =>
      _$TechnicianShareFromJson(json);
}

/// An invoice job owned by the signed-in owner. Technician name/phone are
/// snapshots taken at assignment time.
@freezed
abstract class JobModel with _$JobModel {
  @JsonSerializable(explicitToJson: true)
  const factory JobModel({
    @Default('') String id,
    @Default('') String companyId,
    @Default('') String companyName,
    required String invoiceNumber,
    required String clientName,
    @Default('') String clientContact,
    @Default('') String customerCity,
    @Default('') String customerArea,
    @JsonKey(unknownEnumValue: JobType.installation)
    @Default(JobType.installation)
    JobType jobType,
    @Default(<AcUnit>[]) List<AcUnit> acUnits,
    InvoiceCharges? charges,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? date,
    @Default('') String technicianId,
    @Default('') String technicianName,
    @Default('') String technicianPhone,
    @JsonKey(unknownEnumValue: JobStatus.open)
    @Default(JobStatus.open)
    JobStatus status,
    @JsonKey(unknownEnumValue: JobPaymentStatus.unpaid)
    @Default(JobPaymentStatus.unpaid)
    JobPaymentStatus paymentStatus,

    /// Absent on legacy documents: the old aggregate applies to the then
    /// assigned technicians. Materialized before any assignment change.
    @Default(<String, dynamic>{}) Map<String, dynamic> technicianPayouts,
    @Default(<String, dynamic>{}) Map<String, dynamic> activeTechnicianPayouts,
    @Default(false) bool payoutsVersioned,
    @Default(<String>[]) List<String> paidTechnicianIds,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? companyReceivedAt,
    @Default('') String companyReceiptReference,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? paidAt,
    @Default(0) int unitsPending,
    @Default('') String pendingReason,
    @Default(<JobVisit>[]) List<JobVisit> visits,
    @Default(<TechnicianAssignmentEntry>[])
    List<TechnicianAssignmentEntry> assignmentLog,
    @Default(<TechnicianShare>[]) List<TechnicianShare> technicianShares,
    @Default(0.0) double expenses,
    @Default('') String expenseNote,
    @Default('') String note,
    @Default('') String sourceDailyInvoiceId,
    @Default(<String, dynamic>{}) Map<String, dynamic> importMeta,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? createdAt,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? updatedAt,
    @JsonKey(defaultValue: false) @Default(false) bool isDeleted,
    @JsonKey(fromJson: timestampFromJson, toJson: timestampToJson)
    DateTime? deletedAt,
  }) = _JobModel;

  factory JobModel.fromJson(Map<String, dynamic> json) =>
      _$JobModelFromJson(json);

  factory JobModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return JobModel.fromJson({
      ...withStringDefaults(data, const ['invoiceNumber', 'clientName']),
      'id': doc.id,
    });
  }
}

extension JobModelX on JobModel {
  bool get isOpen => status == JobStatus.open;
  bool get isCompleted => status == JobStatus.completed;
  bool get isPartial => status == JobStatus.partial;
  bool get isPostponed => status == JobStatus.postponed;
  bool get isCancelled => status == JobStatus.cancelled;

  bool get isPaid => paymentStatus == JobPaymentStatus.paid;

  /// Shares define the assignment when present; the lead is not an extra share.
  Set<String> get assignedTechnicianIds => technicianShares.isNotEmpty
      ? technicianShares
            .map((s) => s.technicianId)
            .where((id) => id.isNotEmpty)
            .toSet()
      : {if (technicianId.isNotEmpty) technicianId};

  bool technicianIsPaid(String id) => payoutsVersioned
      ? paidTechnicianIds.contains(id)
      : isPaid && assignedTechnicianIds.contains(id);

  DateTime? technicianPaidAt(String id) => payoutsVersioned
      ? timestampFromJson(activeTechnicianPayouts[id] ?? technicianPayouts[id])
      : technicianIsPaid(id)
      ? paidAt
      : null;

  /// Current-assignee timestamps stay bounded; legacy history remains intact.
  Map<String, dynamic> materializedActivePayouts(DateTime now) {
    final active = <String, dynamic>{};
    final legacy = technicianPayouts;
    for (final id in assignedTechnicianIds) {
      final timestamp =
          activeTechnicianPayouts[id] ??
          legacy[id] ??
          (isPaid ? paidAt ?? updatedAt ?? createdAt : null);
      if (timestamp != null) active[id] = timestamp;
    }
    return active;
  }

  bool get hasTechnician =>
      technicianId.isNotEmpty || technicianName.trim().isNotEmpty;

  int get totalUnits => acUnits.fold(0, (total, unit) => total + unit.quantity);

  /// Units per AC type (types repeated across lines are summed).
  Map<String, int> get unitsByType => _sumUnits(acUnits);

  int unitsForType(String type) => unitsByType[type] ?? 0;

  /// True when the per-technician shares add up, per AC type, to the units on
  /// the invoice. Jobs without shares always match.
  bool get sharesMatchUnits {
    if (technicianShares.isEmpty) return true;
    final shared = _sumUnits(technicianShares.expand((share) => share.units));
    final expected = unitsByType;
    final types = {...shared.keys, ...expected.keys};
    return types.every((type) => (shared[type] ?? 0) == (expected[type] ?? 0));
  }

  /// Total of all additional charges on this invoice.
  double get totalCharges {
    final c = charges;
    if (c == null) return 0;
    return (c.acBracket ? c.bracketAmount : 0) +
        (c.deliveryCharge ? c.deliveryAmount : 0);
  }

  int get effectiveBracketCount {
    final currentCharges = charges;
    if (currentCharges == null) return 0;
    if (currentCharges.bracketCount > 0) return currentCharges.bracketCount;
    if (currentCharges.acBracket || currentCharges.bracketAmount > 0) {
      return 1;
    }
    return 0;
  }

  bool get hasInvoiceConflict => importMeta['invoiceConflict'] == true;

  List<String> get invoiceConflictCompanies {
    final raw = importMeta['invoiceConflictCompanies'];
    if (raw is! List) return const <String>[];
    return raw
        .map((value) => value?.toString().trim() ?? '')
        .where((value) => value.isNotEmpty)
        .toSet()
        .toList(growable: false);
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}

Map<String, int> _sumUnits(Iterable<AcUnit> units) {
  final totals = <String, int>{};
  for (final unit in units) {
    totals[unit.type] = (totals[unit.type] ?? 0) + unit.quantity;
  }
  return totals;
}
