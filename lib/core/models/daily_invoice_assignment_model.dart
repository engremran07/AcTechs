// ignore_for_file: invalid_annotation_target
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

part 'daily_invoice_assignment_model.freezed.dart';
part 'daily_invoice_assignment_model.g.dart';

enum DailyInvoiceRequestType {
  @JsonValue('installation')
  installation,
  @JsonValue('servicing')
  servicing,
  @JsonValue('maintenance')
  maintenance,
}

extension DailyInvoiceRequestTypeX on DailyInvoiceRequestType {
  String get firestoreValue => switch (this) {
    DailyInvoiceRequestType.installation => 'installation',
    DailyInvoiceRequestType.servicing => 'servicing',
    DailyInvoiceRequestType.maintenance => 'maintenance',
  };
}

enum DailyInvoiceAssignmentMode {
  @JsonValue('unassigned')
  unassigned,
  @JsonValue('registered')
  registered,
  @JsonValue('name_only')
  nameOnly,
}

extension DailyInvoiceAssignmentModeX on DailyInvoiceAssignmentMode {
  String get firestoreValue => switch (this) {
    DailyInvoiceAssignmentMode.unassigned => 'unassigned',
    DailyInvoiceAssignmentMode.registered => 'registered',
    DailyInvoiceAssignmentMode.nameOnly => 'name_only',
  };
}

enum DailyInvoiceAssignmentStatus {
  @JsonValue('unassigned')
  unassigned,
  @JsonValue('assigned')
  assigned,
  @JsonValue('accepted')
  accepted,
  @JsonValue('in_progress')
  inProgress,
  @JsonValue('awaiting_outcome')
  awaitingOutcome,
  @JsonValue('postponed')
  postponed,
  @JsonValue('completed')
  completed,
  @JsonValue('unable_to_complete')
  unableToComplete,
  @JsonValue('cancelled')
  cancelled,
  @JsonValue('disputed')
  disputed,
  @JsonValue('closed')
  closed,
}

extension DailyInvoiceAssignmentStatusX on DailyInvoiceAssignmentStatus {
  String get firestoreValue => switch (this) {
    DailyInvoiceAssignmentStatus.unassigned => 'unassigned',
    DailyInvoiceAssignmentStatus.assigned => 'assigned',
    DailyInvoiceAssignmentStatus.accepted => 'accepted',
    DailyInvoiceAssignmentStatus.inProgress => 'in_progress',
    DailyInvoiceAssignmentStatus.awaitingOutcome => 'awaiting_outcome',
    DailyInvoiceAssignmentStatus.postponed => 'postponed',
    DailyInvoiceAssignmentStatus.completed => 'completed',
    DailyInvoiceAssignmentStatus.unableToComplete => 'unable_to_complete',
    DailyInvoiceAssignmentStatus.cancelled => 'cancelled',
    DailyInvoiceAssignmentStatus.disputed => 'disputed',
    DailyInvoiceAssignmentStatus.closed => 'closed',
  };
}

enum DailyInvoiceFailureReason {
  @JsonValue('client_not_answering')
  clientNotAnswering,
  @JsonValue('wrong_client_number')
  wrongClientNumber,
  @JsonValue('client_postponed')
  clientPostponed,
  @JsonValue('client_cancelled')
  clientCancelled,
  @JsonValue('wrong_location_or_route')
  wrongLocationOrRoute,
  @JsonValue('wrong_address')
  wrongAddress,
  @JsonValue('duplicate_request')
  duplicateRequest,
  @JsonValue('invoice_not_found')
  invoiceNotFound,
  @JsonValue('missing_equipment')
  missingEquipment,
  @JsonValue('missing_materials')
  missingMaterials,
  @JsonValue('access_denied')
  accessDenied,
  @JsonValue('vehicle_or_transport_issue')
  vehicleOrTransportIssue,
  @JsonValue('technician_unavailable')
  technicianUnavailable,
  @JsonValue('technical_issue')
  technicalIssue,
  @JsonValue('safety_or_weather')
  safetyOrWeather,
  @JsonValue('partial_work_only')
  partialWorkOnly,
  @JsonValue('other')
  other,
}

enum DailyInvoiceOutcome {
  @JsonValue('completed')
  completed,
  @JsonValue('customer_not_answered')
  customerNotAnswered,
  @JsonValue('wrong_customer_contact')
  wrongCustomerContact,
  @JsonValue('customer_postponed')
  customerPostponed,
  @JsonValue('unable_to_complete')
  unableToComplete,
  @JsonValue('cancelled')
  cancelled,
}

extension DailyInvoiceOutcomeX on DailyInvoiceOutcome {
  String get firestoreValue => switch (this) {
    DailyInvoiceOutcome.completed => 'completed',
    DailyInvoiceOutcome.customerNotAnswered => 'customer_not_answered',
    DailyInvoiceOutcome.wrongCustomerContact => 'wrong_customer_contact',
    DailyInvoiceOutcome.customerPostponed => 'customer_postponed',
    DailyInvoiceOutcome.unableToComplete => 'unable_to_complete',
    DailyInvoiceOutcome.cancelled => 'cancelled',
  };
}

enum DailyInvoiceApprovalStatus {
  @JsonValue('pending')
  pending,
  @JsonValue('approved')
  approved,
  @JsonValue('rejected')
  rejected,
  @JsonValue('needs_correction')
  needsCorrection,
}

extension DailyInvoiceApprovalStatusX on DailyInvoiceApprovalStatus {
  String get firestoreValue => switch (this) {
    DailyInvoiceApprovalStatus.pending => 'pending',
    DailyInvoiceApprovalStatus.approved => 'approved',
    DailyInvoiceApprovalStatus.rejected => 'rejected',
    DailyInvoiceApprovalStatus.needsCorrection => 'needs_correction',
  };
}

extension DailyInvoiceFailureReasonX on DailyInvoiceFailureReason {
  String get firestoreValue => switch (this) {
    DailyInvoiceFailureReason.clientNotAnswering => 'client_not_answering',
    DailyInvoiceFailureReason.wrongClientNumber => 'wrong_client_number',
    DailyInvoiceFailureReason.clientPostponed => 'client_postponed',
    DailyInvoiceFailureReason.clientCancelled => 'client_cancelled',
    DailyInvoiceFailureReason.wrongLocationOrRoute => 'wrong_location_or_route',
    DailyInvoiceFailureReason.wrongAddress => 'wrong_address',
    DailyInvoiceFailureReason.duplicateRequest => 'duplicate_request',
    DailyInvoiceFailureReason.invoiceNotFound => 'invoice_not_found',
    DailyInvoiceFailureReason.missingEquipment => 'missing_equipment',
    DailyInvoiceFailureReason.missingMaterials => 'missing_materials',
    DailyInvoiceFailureReason.accessDenied => 'access_denied',
    DailyInvoiceFailureReason.vehicleOrTransportIssue =>
      'vehicle_or_transport_issue',
    DailyInvoiceFailureReason.technicianUnavailable => 'technician_unavailable',
    DailyInvoiceFailureReason.technicalIssue => 'technical_issue',
    DailyInvoiceFailureReason.safetyOrWeather => 'safety_or_weather',
    DailyInvoiceFailureReason.partialWorkOnly => 'partial_work_only',
    DailyInvoiceFailureReason.other => 'other',
  };
}

@freezed
abstract class DailyInvoiceAssignmentModel with _$DailyInvoiceAssignmentModel {
  @JsonSerializable(explicitToJson: true)
  const factory DailyInvoiceAssignmentModel({
    @Default('') String id,
    @Default('') String companyId,
    @Default('') String companyName,
    @Default('') String invoiceNumber,
    @Default('') String customerName,
    @Default('') String customerPhone,
    @Default('') String location,
    @Default('') String description,
    @Default(0) int splitInstallUnits,
    @Default(0) int splitUninstallUnits,
    @Default(0) int windowInstallUnits,
    @Default(0) int windowUninstallUnits,
    @Default(0) int freestandingInstallUnits,
    @Default(0) int freestandingUninstallUnits,
    @Default(DailyInvoiceRequestType.installation)
    DailyInvoiceRequestType requestType,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? scheduledDate,
    @Default(DailyInvoiceAssignmentMode.unassigned)
    DailyInvoiceAssignmentMode assignmentMode,
    @Default('') String assignedTechId,
    @Default('') String assignedTechName,
    @Default('') String assignedTechPhone,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? assignedAt,
    @Default('') String assignedBy,
    @Default('') String assignedByName,
    @Default(DailyInvoiceAssignmentStatus.unassigned)
    DailyInvoiceAssignmentStatus status,
    DailyInvoiceOutcome? outcome,
    @Default(DailyInvoiceApprovalStatus.pending)
    DailyInvoiceApprovalStatus approvalStatus,
    @Default('') String approvedBy,
    @Default('') String approvedByName,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? approvedAt,
    @Default('') String approvalNote,
    DailyInvoiceFailureReason? failureReason,
    @Default('') String statusNote,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? rescheduledDate,
    @Default('') String linkedJobId,
    @Default(<String>[]) List<String> linkedJobIds,
    @Default('') String createdBy,
    @Default('') String createdByName,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? createdAt,
    @Default('') String updatedBy,
    @Default('') String updatedByName,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? updatedAt,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? acceptedAt,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? startedAt,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? completedAt,
    @Default('') String closedBy,
    @Default('') String closedByName,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? closedAt,
    @Default(2) int schemaVersion,
    @JsonKey(defaultValue: false) @Default(false) bool isDeleted,
    @JsonKey(fromJson: _timestampFromJson, toJson: _timestampToJson)
    DateTime? deletedAt,
  }) = _DailyInvoiceAssignmentModel;

  factory DailyInvoiceAssignmentModel.fromJson(Map<String, dynamic> json) =>
      _$DailyInvoiceAssignmentModelFromJson(json);

  factory DailyInvoiceAssignmentModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return DailyInvoiceAssignmentModel.fromJson({'id': doc.id, ...data});
  }
}

DateTime? _timestampFromJson(dynamic value) {
  if (value is Timestamp) return value.toDate();
  if (value is String) return DateTime.tryParse(value);
  return null;
}

dynamic _timestampToJson(DateTime? date) {
  if (date == null) return null;
  return Timestamp.fromDate(date);
}

extension DailyInvoiceAssignmentModelX on DailyInvoiceAssignmentModel {
  bool get isTerminal =>
      status == DailyInvoiceAssignmentStatus.completed ||
      status == DailyInvoiceAssignmentStatus.cancelled ||
      status == DailyInvoiceAssignmentStatus.closed;

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }
}
