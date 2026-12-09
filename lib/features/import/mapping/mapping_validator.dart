import 'package:ac_techs/core/models/models.dart';

/// Machine code for a mapping problem; the UI maps it to
/// `importMapIssue<Name>` strings.
enum MappingIssueType {
  /// A required field has no column (and no preset default).
  missingRequired(isError: true),

  /// The same field is assigned to more than one column.
  duplicateField(isError: true),

  /// No client-name column: the importer will use a placeholder name.
  clientNameUnmapped(isError: false);

  const MappingIssueType({required this.isError});

  final bool isError;
}

class MappingIssue {
  const MappingIssue(
    this.type, {
    this.field,
    this.columns = const <int>[],
    this.group = '',
  });

  final MappingIssueType type;

  /// The field concerned; null for the "some unit column" requirement, which
  /// is reported with [group] `units`.
  final ImportField? field;

  /// Columns involved (duplicates).
  final List<int> columns;
  final String group;

  bool get isError => type.isError;

  @override
  String toString() => 'MappingIssue(${type.name}, ${field?.key}, $group)';
}

class MappingValidation {
  const MappingValidation(this.issues);

  final List<MappingIssue> issues;

  List<MappingIssue> get errors =>
      issues.where((i) => i.isError).toList(growable: false);
  List<MappingIssue> get warnings =>
      issues.where((i) => !i.isError).toList(growable: false);

  bool get canProceed => errors.isEmpty;
}

/// Checks a confirmed column → field mapping before rows are parsed.
class MappingValidator {
  const MappingValidator();

  static const String unitsGroup = 'units';

  /// Any of these satisfies the "some units or a total" requirement.
  static const List<ImportField> unitFields = [
    ImportField.splitUnits,
    ImportField.windowUnits,
    ImportField.freestandingUnits,
    ImportField.cassetteUnits,
    ImportField.ductUnits,
    ImportField.uninstallUnits,
    ImportField.totalUnits,
  ];

  /// [defaults] are the preset's literal fallbacks (field key → value); a
  /// non-blank default satisfies a required field that has no column.
  MappingValidation validate(
    Map<int, ImportField?> mapping, {
    Map<String, String> defaults = const {},
    bool requireUnits = true,
    bool requireDate = true,
  }) {
    final columnsByField = <ImportField, List<int>>{};
    final columns = mapping.keys.toList()..sort();
    for (final column in columns) {
      final field = mapping[column];
      if (field != null) {
        columnsByField.putIfAbsent(field, () => []).add(column);
      }
    }

    bool covered(ImportField field) =>
        columnsByField.containsKey(field) ||
        (defaults[field.key]?.trim().isNotEmpty ?? false);

    final issues = <MappingIssue>[];
    for (final field in [
      ImportField.invoiceNumber,
      if (requireDate) ImportField.date,
    ]) {
      if (!covered(field)) {
        issues.add(
          MappingIssue(MappingIssueType.missingRequired, field: field),
        );
      }
    }
    if (requireUnits && !unitFields.any(covered)) {
      issues.add(
        const MappingIssue(MappingIssueType.missingRequired, group: unitsGroup),
      );
    }
    for (final entry in columnsByField.entries) {
      if (entry.value.length > 1) {
        issues.add(
          MappingIssue(
            MappingIssueType.duplicateField,
            field: entry.key,
            columns: entry.value,
          ),
        );
      }
    }
    if (!covered(ImportField.clientName)) {
      issues.add(
        const MappingIssue(
          MappingIssueType.clientNameUnmapped,
          field: ImportField.clientName,
        ),
      );
    }
    return MappingValidation(issues);
  }
}
