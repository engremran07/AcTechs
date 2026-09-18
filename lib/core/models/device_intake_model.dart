import 'package:cloud_firestore/cloud_firestore.dart';

/// Installation outcome status for a daily device-intake row.
///
/// Stored as a lowercase string in Firestore. [DeviceIntakeStatus.pending] is
/// the default until a matching technician job is found (→ [installed]) or the
/// admin marks the row [unsuccessful].
enum DeviceIntakeStatus {
  pending,
  installed,
  unsuccessful;

  String get firestoreValue => name;

  static DeviceIntakeStatus fromValue(String? value) {
    switch (value) {
      case 'installed':
        return DeviceIntakeStatus.installed;
      case 'unsuccessful':
        return DeviceIntakeStatus.unsuccessful;
      default:
        return DeviceIntakeStatus.pending;
    }
  }
}

/// A single daily device-intake record: one job/device a company expected a
/// technician to install on a given day. Admins upload these in bulk from an
/// Excel sheet; the app compares them against the `jobs` collection (by
/// normalised invoice number + company) to determine installed vs unsuccessful
/// outcomes for end-of-period reconciliation.
///
/// Domain note: this is a NEW, fourth admin-side reconciliation collection
/// (`device_intake`). It is independent of Jobs, In/Out, and AC Installs. It
/// records the company's EXPECTED work, not a technician submission.
class DeviceIntakeModel {
  const DeviceIntakeModel({
    this.id = '',
    this.companyId = '',
    this.companyName = '',
    this.invoiceNumber = '',
    this.customerName = '',
    this.customerPhone = '',
    this.location = '',
    this.deviceInfo = '',
    this.intakeDate,
    this.status = DeviceIntakeStatus.pending,
    this.remarks = '',
    this.matchedJobId = '',
    this.createdBy = '',
    this.createdAt,
    this.updatedAt,
    this.isDeleted = false,
    this.deletedAt,
  });

  /// Firestore document id (deterministic: `{companyId}-{normalizedInvoice}`).
  final String id;
  final String companyId;
  final String companyName;

  /// Normalised invoice number (Western digits, no prefix).
  final String invoiceNumber;
  final String customerName;
  final String customerPhone;
  final String location;

  /// Free-text device/unit description from the company sheet (optional).
  final String deviceInfo;

  /// The day this device was scheduled / handed over for installation.
  final DateTime? intakeDate;

  final DeviceIntakeStatus status;

  /// Admin remarks (e.g. reason for an unsuccessful attempt).
  final String remarks;

  /// Id of the technician [JobModel] that fulfilled this intake (if matched).
  final String matchedJobId;

  final String createdBy;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final bool isDeleted;
  final DateTime? deletedAt;

  factory DeviceIntakeModel.fromJson(Map<String, dynamic> json) {
    return DeviceIntakeModel(
      id: (json['id'] ?? '').toString(),
      companyId: (json['companyId'] ?? '').toString(),
      companyName: (json['companyName'] ?? '').toString(),
      invoiceNumber: (json['invoiceNumber'] ?? '').toString(),
      customerName: (json['customerName'] ?? '').toString(),
      customerPhone: (json['customerPhone'] ?? '').toString(),
      location: (json['location'] ?? '').toString(),
      deviceInfo: (json['deviceInfo'] ?? '').toString(),
      intakeDate: _timestampFromJson(json['intakeDate']),
      status: DeviceIntakeStatus.fromValue(json['status']?.toString()),
      remarks: (json['remarks'] ?? '').toString(),
      matchedJobId: (json['matchedJobId'] ?? '').toString(),
      createdBy: (json['createdBy'] ?? '').toString(),
      createdAt: _timestampFromJson(json['createdAt']),
      updatedAt: _timestampFromJson(json['updatedAt']),
      isDeleted: json['isDeleted'] == true,
      deletedAt: _timestampFromJson(json['deletedAt']),
    );
  }

  factory DeviceIntakeModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return DeviceIntakeModel.fromJson({'id': doc.id, ...data});
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'companyId': companyId,
      'companyName': companyName,
      'invoiceNumber': invoiceNumber,
      'customerName': customerName,
      'customerPhone': customerPhone,
      'location': location,
      'deviceInfo': deviceInfo,
      'intakeDate': _timestampToJson(intakeDate),
      'status': status.firestoreValue,
      'remarks': remarks,
      'matchedJobId': matchedJobId,
      'createdBy': createdBy,
      'createdAt': _timestampToJson(createdAt),
      'updatedAt': _timestampToJson(updatedAt),
      'isDeleted': isDeleted,
      'deletedAt': _timestampToJson(deletedAt),
    };
  }

  Map<String, dynamic> toFirestore() {
    final json = toJson();
    json.remove('id');
    return json;
  }

  DeviceIntakeModel copyWith({
    String? location,
    DeviceIntakeStatus? status,
    String? remarks,
    String? matchedJobId,
  }) {
    return DeviceIntakeModel(
      id: id,
      companyId: companyId,
      companyName: companyName,
      invoiceNumber: invoiceNumber,
      customerName: customerName,
      customerPhone: customerPhone,
      location: location ?? this.location,
      deviceInfo: deviceInfo,
      intakeDate: intakeDate,
      status: status ?? this.status,
      remarks: remarks ?? this.remarks,
      matchedJobId: matchedJobId ?? this.matchedJobId,
      createdBy: createdBy,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isDeleted: isDeleted,
      deletedAt: deletedAt,
    );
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
