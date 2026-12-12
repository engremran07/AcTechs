import 'package:material_ui/material_ui.dart';

import 'package:ac_techs/core/models/models.dart';
import 'package:ac_techs/core/theme/arctic_theme.dart';
import 'package:ac_techs/features/import/mapping/mapping_validator.dart';
import 'package:ac_techs/features/import/mapping/row_parser.dart';
import 'package:ac_techs/features/import/staging/import_staging_service.dart';
import 'package:ac_techs/l10n/app_localizations.dart';

/// Localized label of an [ImportField] (`importField<LabelKey>` keys).
String importFieldLabel(AppLocalizations l, ImportField field) {
  return switch (field) {
    ImportField.date => l.importFieldDate,
    ImportField.invoiceNumber => l.importFieldInvoiceNumber,
    ImportField.clientName => l.importFieldClientName,
    ImportField.clientContact => l.importFieldClientContact,
    ImportField.address => l.importFieldAddress,
    ImportField.customerCity => l.intakeCustomerCity,
    ImportField.customerArea => l.intakeCustomerArea,
    ImportField.technicianName => l.importFieldTechnicianName,
    ImportField.technicianPhone => l.importFieldTechnicianPhone,
    ImportField.companyName => l.importFieldCompanyName,
    ImportField.splitUnits => l.importFieldSplitUnits,
    ImportField.windowUnits => l.importFieldWindowUnits,
    ImportField.freestandingUnits => l.importFieldFreestandingUnits,
    ImportField.cassetteUnits => l.importFieldCassetteUnits,
    ImportField.ductUnits => l.importFieldDuctUnits,
    ImportField.uninstallUnits => l.importFieldUninstallUnits,
    ImportField.totalUnits => l.importFieldTotalUnits,
    ImportField.bracketCount => l.importFieldBracketCount,
    ImportField.deliveryAmount => l.importFieldDeliveryAmount,
    ImportField.expenses => l.importFieldExpenses,
    ImportField.status => l.importFieldStatus,
    ImportField.paymentStatus => l.importFieldPaymentStatus,
    ImportField.paidAt => l.importFieldPaidAt,
    ImportField.note => l.importFieldNote,
  };
}

/// Localized text of one mapping problem.
String mappingIssueLabel(AppLocalizations l, MappingIssue issue) {
  switch (issue.type) {
    case MappingIssueType.missingRequired:
      final field = issue.field;
      if (field == null) return l.importMapIssueMissingUnits;
      return l.importMapIssueMissingRequired(importFieldLabel(l, field));
    case MappingIssueType.duplicateField:
      final field = issue.field;
      if (field == null) return l.importMapIssueMissingUnits;
      return l.importMapIssueDuplicateField(importFieldLabel(l, field));
  }
}

/// Localized text of one parser row issue.
String rowIssueLabel(AppLocalizations l, RowIssueType type) {
  return switch (type) {
    RowIssueType.missingInvoice => l.importStagedMissingInvoice,
    RowIssueType.missingDate => l.importRowIssueMissingDate,
    RowIssueType.invalidDate => l.importRowIssueInvalidDate,
    RowIssueType.ambiguousDate => l.importRowIssueAmbiguousDate,
    RowIssueType.formulaRequiresReview => l.importRowIssueFormulaReview,
    RowIssueType.repeatedHeader => l.importRowIssueRepeatedHeader,
    RowIssueType.unmappedExtraValues => l.importRowIssueUnmappedExtraValues,
    RowIssueType.hijriDate => l.importRowIssueHijriDate,
    RowIssueType.missingUnits => l.importStagedNoUnits,
    RowIssueType.invalidNumber => l.importRowIssueInvalidNumber,
    RowIssueType.invalidPhone => l.importRowIssueInvalidPhone,
    RowIssueType.unknownStatus => l.importRowIssueUnknownStatus,
    RowIssueType.unknownPaymentStatus => l.importRowIssueUnknownPaymentStatus,
  };
}

/// Localized text of one staged-row message code (see [StagedMessages]).
String stagedMessageLabel(AppLocalizations l, String message) {
  final code = StagedMessages.codeOf(message);
  final arg = StagedMessages.argOf(message);
  switch (code) {
    case StagedMessages.missingInvoice:
      return l.importStagedMissingInvoice;
    case StagedMessages.missingClientContact:
      return l.importStagedMissingClientContact;
    case StagedMessages.noUnits:
      return l.importStagedNoUnits;
    case StagedMessages.duplicateExisting:
      return l.importStagedDuplicateExisting;
    case StagedMessages.duplicateInFile:
      return l.importStagedDuplicateInFile(arg);
    case StagedMessages.dateMissing:
      return l.importStagedDateMissing;
    case StagedMessages.technicianUnmatched:
      return l.importStagedTechnicianUnmatched;
    case StagedMessages.technicianAmbiguous:
      return l.importStagedTechnicianAmbiguous;
    case StagedMessages.paymentSeparate:
      return l.importPaymentSeparate;
    case StagedMessages.rowIssue:
      for (final type in RowIssueType.values) {
        if (type.name == arg) return rowIssueLabel(l, type);
      }
      return l.importStagedStatusInvalid;
    default:
      return l.importStagedStatusInvalid;
  }
}

/// Localized label of a staged-row status.
String stagedStatusLabel(AppLocalizations l, StagedStatus status) {
  return switch (status) {
    StagedStatus.ready => l.importStagedStatusReady,
    StagedStatus.warning => l.importStagedStatusWarning,
    StagedStatus.duplicate => l.importStagedStatusDuplicate,
    StagedStatus.invalid => l.importStagedStatusInvalid,
    StagedStatus.skipped => l.importStagedStatusSkipped,
  };
}

/// Theme-token color of a staged-row status badge.
Color stagedStatusColor(StagedStatus status) {
  return switch (status) {
    StagedStatus.ready => ArcticTheme.arcticSuccess,
    StagedStatus.warning => ArcticTheme.arcticWarning,
    StagedStatus.duplicate => ArcticTheme.arcticPending,
    StagedStatus.invalid => ArcticTheme.arcticError,
    StagedStatus.skipped => ArcticTheme.arcticTextSecondary,
  };
}
