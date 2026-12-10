import 'package:ac_techs/core/constants/app_constants.dart';
import 'package:ac_techs/core/models/import_field.dart';
import 'package:ac_techs/core/models/job_model.dart';
import 'package:ac_techs/core/models/technician_model.dart';
import 'package:ac_techs/features/import/mapping/row_parser.dart';

ParsedImportRow parsedRow(
  int rowNumber,
  String invoice, {
  String client = 'Client',
  String clientContact = '03001234567',
  int units = 1,
  String? techName,
  String? techPhone,
  List<RowIssue> issues = const <RowIssue>[],
  Map<ImportField, Object?> extra = const <ImportField, Object?>{},
}) {
  return ParsedImportRow(
    rowNumber: rowNumber,
    values: <ImportField, Object?>{
      ImportField.invoiceNumber: invoice,
      ImportField.clientName: client,
      ImportField.clientContact: clientContact,
      ImportField.date: DateTime(2026, 3, 5),
      ImportField.status: JobStatus.completed,
      ImportField.technicianName: ?techName,
      ImportField.technicianPhone: ?techPhone,
      ...extra,
    },
    issues: issues,
    units: units == 0
        ? const <AcUnit>[]
        : [AcUnit(type: AppConstants.unitTypeSplitAc, quantity: units)],
  );
}

TechnicianProfile techProfile(
  String id,
  String name, {
  String? phone,
  bool archived = false,
}) {
  return TechnicianProfile(
    id: id,
    name: name,
    archived: archived,
    phones: phone == null
        ? const <TechnicianPhone>[]
        : [TechnicianPhone(e164: phone, country: 'PK', isPrimary: true)],
  );
}
