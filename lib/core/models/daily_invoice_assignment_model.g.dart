// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'daily_invoice_assignment_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_DailyInvoiceAssignmentModel _$DailyInvoiceAssignmentModelFromJson(
  Map<String, dynamic> json,
) => _DailyInvoiceAssignmentModel(
  id: json['id'] as String? ?? '',
  companyId: json['companyId'] as String? ?? '',
  companyName: json['companyName'] as String? ?? '',
  invoiceNumber: json['invoiceNumber'] as String? ?? '',
  customerName: json['customerName'] as String? ?? '',
  customerPhone: json['customerPhone'] as String? ?? '',
  location: json['location'] as String? ?? '',
  description: json['description'] as String? ?? '',
  splitInstallUnits: (json['splitInstallUnits'] as num?)?.toInt() ?? 0,
  splitUninstallUnits: (json['splitUninstallUnits'] as num?)?.toInt() ?? 0,
  windowInstallUnits: (json['windowInstallUnits'] as num?)?.toInt() ?? 0,
  windowUninstallUnits: (json['windowUninstallUnits'] as num?)?.toInt() ?? 0,
  freestandingInstallUnits:
      (json['freestandingInstallUnits'] as num?)?.toInt() ?? 0,
  freestandingUninstallUnits:
      (json['freestandingUninstallUnits'] as num?)?.toInt() ?? 0,
  requestType:
      $enumDecodeNullable(
        _$DailyInvoiceRequestTypeEnumMap,
        json['requestType'],
      ) ??
      DailyInvoiceRequestType.installation,
  scheduledDate: _timestampFromJson(json['scheduledDate']),
  assignmentMode:
      $enumDecodeNullable(
        _$DailyInvoiceAssignmentModeEnumMap,
        json['assignmentMode'],
      ) ??
      DailyInvoiceAssignmentMode.unassigned,
  assignedTechId: json['assignedTechId'] as String? ?? '',
  assignedTechName: json['assignedTechName'] as String? ?? '',
  assignedTechPhone: json['assignedTechPhone'] as String? ?? '',
  assignedAt: _timestampFromJson(json['assignedAt']),
  assignedBy: json['assignedBy'] as String? ?? '',
  assignedByName: json['assignedByName'] as String? ?? '',
  status:
      $enumDecodeNullable(
        _$DailyInvoiceAssignmentStatusEnumMap,
        json['status'],
      ) ??
      DailyInvoiceAssignmentStatus.unassigned,
  outcome: $enumDecodeNullable(_$DailyInvoiceOutcomeEnumMap, json['outcome']),
  approvalStatus:
      $enumDecodeNullable(
        _$DailyInvoiceApprovalStatusEnumMap,
        json['approvalStatus'],
      ) ??
      DailyInvoiceApprovalStatus.pending,
  approvedBy: json['approvedBy'] as String? ?? '',
  approvedByName: json['approvedByName'] as String? ?? '',
  approvedAt: _timestampFromJson(json['approvedAt']),
  approvalNote: json['approvalNote'] as String? ?? '',
  failureReason: $enumDecodeNullable(
    _$DailyInvoiceFailureReasonEnumMap,
    json['failureReason'],
  ),
  statusNote: json['statusNote'] as String? ?? '',
  rescheduledDate: _timestampFromJson(json['rescheduledDate']),
  linkedJobId: json['linkedJobId'] as String? ?? '',
  linkedJobIds:
      (json['linkedJobIds'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const <String>[],
  createdBy: json['createdBy'] as String? ?? '',
  createdByName: json['createdByName'] as String? ?? '',
  createdAt: _timestampFromJson(json['createdAt']),
  updatedBy: json['updatedBy'] as String? ?? '',
  updatedByName: json['updatedByName'] as String? ?? '',
  updatedAt: _timestampFromJson(json['updatedAt']),
  acceptedAt: _timestampFromJson(json['acceptedAt']),
  startedAt: _timestampFromJson(json['startedAt']),
  completedAt: _timestampFromJson(json['completedAt']),
  closedBy: json['closedBy'] as String? ?? '',
  closedByName: json['closedByName'] as String? ?? '',
  closedAt: _timestampFromJson(json['closedAt']),
  schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 2,
  isDeleted: json['isDeleted'] as bool? ?? false,
  deletedAt: _timestampFromJson(json['deletedAt']),
);

Map<String, dynamic> _$DailyInvoiceAssignmentModelToJson(
  _DailyInvoiceAssignmentModel instance,
) => <String, dynamic>{
  'id': instance.id,
  'companyId': instance.companyId,
  'companyName': instance.companyName,
  'invoiceNumber': instance.invoiceNumber,
  'customerName': instance.customerName,
  'customerPhone': instance.customerPhone,
  'location': instance.location,
  'description': instance.description,
  'splitInstallUnits': instance.splitInstallUnits,
  'splitUninstallUnits': instance.splitUninstallUnits,
  'windowInstallUnits': instance.windowInstallUnits,
  'windowUninstallUnits': instance.windowUninstallUnits,
  'freestandingInstallUnits': instance.freestandingInstallUnits,
  'freestandingUninstallUnits': instance.freestandingUninstallUnits,
  'requestType': _$DailyInvoiceRequestTypeEnumMap[instance.requestType]!,
  'scheduledDate': _timestampToJson(instance.scheduledDate),
  'assignmentMode':
      _$DailyInvoiceAssignmentModeEnumMap[instance.assignmentMode]!,
  'assignedTechId': instance.assignedTechId,
  'assignedTechName': instance.assignedTechName,
  'assignedTechPhone': instance.assignedTechPhone,
  'assignedAt': _timestampToJson(instance.assignedAt),
  'assignedBy': instance.assignedBy,
  'assignedByName': instance.assignedByName,
  'status': _$DailyInvoiceAssignmentStatusEnumMap[instance.status]!,
  'outcome': _$DailyInvoiceOutcomeEnumMap[instance.outcome],
  'approvalStatus':
      _$DailyInvoiceApprovalStatusEnumMap[instance.approvalStatus]!,
  'approvedBy': instance.approvedBy,
  'approvedByName': instance.approvedByName,
  'approvedAt': _timestampToJson(instance.approvedAt),
  'approvalNote': instance.approvalNote,
  'failureReason': _$DailyInvoiceFailureReasonEnumMap[instance.failureReason],
  'statusNote': instance.statusNote,
  'rescheduledDate': _timestampToJson(instance.rescheduledDate),
  'linkedJobId': instance.linkedJobId,
  'linkedJobIds': instance.linkedJobIds,
  'createdBy': instance.createdBy,
  'createdByName': instance.createdByName,
  'createdAt': _timestampToJson(instance.createdAt),
  'updatedBy': instance.updatedBy,
  'updatedByName': instance.updatedByName,
  'updatedAt': _timestampToJson(instance.updatedAt),
  'acceptedAt': _timestampToJson(instance.acceptedAt),
  'startedAt': _timestampToJson(instance.startedAt),
  'completedAt': _timestampToJson(instance.completedAt),
  'closedBy': instance.closedBy,
  'closedByName': instance.closedByName,
  'closedAt': _timestampToJson(instance.closedAt),
  'schemaVersion': instance.schemaVersion,
  'isDeleted': instance.isDeleted,
  'deletedAt': _timestampToJson(instance.deletedAt),
};

const _$DailyInvoiceRequestTypeEnumMap = {
  DailyInvoiceRequestType.installation: 'installation',
  DailyInvoiceRequestType.servicing: 'servicing',
  DailyInvoiceRequestType.maintenance: 'maintenance',
};

const _$DailyInvoiceAssignmentModeEnumMap = {
  DailyInvoiceAssignmentMode.unassigned: 'unassigned',
  DailyInvoiceAssignmentMode.registered: 'registered',
  DailyInvoiceAssignmentMode.nameOnly: 'name_only',
};

const _$DailyInvoiceAssignmentStatusEnumMap = {
  DailyInvoiceAssignmentStatus.unassigned: 'unassigned',
  DailyInvoiceAssignmentStatus.assigned: 'assigned',
  DailyInvoiceAssignmentStatus.accepted: 'accepted',
  DailyInvoiceAssignmentStatus.inProgress: 'in_progress',
  DailyInvoiceAssignmentStatus.awaitingOutcome: 'awaiting_outcome',
  DailyInvoiceAssignmentStatus.postponed: 'postponed',
  DailyInvoiceAssignmentStatus.completed: 'completed',
  DailyInvoiceAssignmentStatus.unableToComplete: 'unable_to_complete',
  DailyInvoiceAssignmentStatus.cancelled: 'cancelled',
  DailyInvoiceAssignmentStatus.disputed: 'disputed',
  DailyInvoiceAssignmentStatus.closed: 'closed',
};

const _$DailyInvoiceOutcomeEnumMap = {
  DailyInvoiceOutcome.completed: 'completed',
  DailyInvoiceOutcome.customerNotAnswered: 'customer_not_answered',
  DailyInvoiceOutcome.wrongCustomerContact: 'wrong_customer_contact',
  DailyInvoiceOutcome.customerPostponed: 'customer_postponed',
  DailyInvoiceOutcome.unableToComplete: 'unable_to_complete',
  DailyInvoiceOutcome.cancelled: 'cancelled',
};

const _$DailyInvoiceApprovalStatusEnumMap = {
  DailyInvoiceApprovalStatus.pending: 'pending',
  DailyInvoiceApprovalStatus.approved: 'approved',
  DailyInvoiceApprovalStatus.rejected: 'rejected',
  DailyInvoiceApprovalStatus.needsCorrection: 'needs_correction',
};

const _$DailyInvoiceFailureReasonEnumMap = {
  DailyInvoiceFailureReason.clientNotAnswering: 'client_not_answering',
  DailyInvoiceFailureReason.wrongClientNumber: 'wrong_client_number',
  DailyInvoiceFailureReason.clientPostponed: 'client_postponed',
  DailyInvoiceFailureReason.clientCancelled: 'client_cancelled',
  DailyInvoiceFailureReason.wrongLocationOrRoute: 'wrong_location_or_route',
  DailyInvoiceFailureReason.wrongAddress: 'wrong_address',
  DailyInvoiceFailureReason.duplicateRequest: 'duplicate_request',
  DailyInvoiceFailureReason.invoiceNotFound: 'invoice_not_found',
  DailyInvoiceFailureReason.missingEquipment: 'missing_equipment',
  DailyInvoiceFailureReason.missingMaterials: 'missing_materials',
  DailyInvoiceFailureReason.accessDenied: 'access_denied',
  DailyInvoiceFailureReason.vehicleOrTransportIssue:
      'vehicle_or_transport_issue',
  DailyInvoiceFailureReason.technicianUnavailable: 'technician_unavailable',
  DailyInvoiceFailureReason.technicalIssue: 'technical_issue',
  DailyInvoiceFailureReason.safetyOrWeather: 'safety_or_weather',
  DailyInvoiceFailureReason.partialWorkOnly: 'partial_work_only',
  DailyInvoiceFailureReason.other: 'other',
};
