// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get about => 'About';

  @override
  String get aboutUs => 'About Us';

  @override
  String get acInstallations => 'AC Installations';

  @override
  String get acUnits => 'AC Units';

  @override
  String get accepted => 'Accepted';

  @override
  String get activate => 'Activate';

  @override
  String get active => 'Active';

  @override
  String get add => 'Add';

  @override
  String get addCompany => 'Add Company';

  @override
  String get addEarning => 'Add Earning';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get addFirstEntry => 'Add your first IN or OUT above';

  @override
  String get addServiceFirst =>
      'Add at least one AC service before submitting.';

  @override
  String get addTechnician => 'Add Technician';

  @override
  String get addUnit => 'Add Unit';

  @override
  String get additionalCharges => 'Additional Charges';

  @override
  String get all => 'All';

  @override
  String get allJobs => 'All Jobs';

  @override
  String get allTechs => 'All Technicians';

  @override
  String get amountSar => 'Amount (SAR)';

  @override
  String get appName => 'AC Techs';

  @override
  String get appearance => 'Appearance';

  @override
  String get apply => 'Apply';

  @override
  String get approved => 'Approved';

  @override
  String get april => 'April';

  @override
  String get arabic => 'العربية';

  @override
  String get assigned => 'Assigned';

  @override
  String get august => 'August';

  @override
  String get authBackToSignIn => 'Back to sign in';

  @override
  String get authConfirmPasswordRequired => 'Re-enter your password';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authForgotBody =>
      'Enter the email you signed up with and we\'ll send you a link to set a new password.';

  @override
  String get authForgotPasswordLink => 'Forgot password?';

  @override
  String get authForgotTitle => 'Reset your password';

  @override
  String get authHaveAccountPrompt => 'Already have an account?';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authLoginSubtitle =>
      'Sign in to manage your jobs, invoices and daily money.';

  @override
  String get authNoAccountPrompt => 'New to AC Techs?';

  @override
  String get authNotVerifiedYet =>
      'Your email isn\'t verified yet. Open the link we sent, then try again.';

  @override
  String get authRegisterSubtitle =>
      'One private account for your jobs, technicians and invoices. Only you can see your data.';

  @override
  String get authRegisterTitle => 'Create your account';

  @override
  String authResendIn(int seconds) {
    return 'Resend in ${seconds}s';
  }

  @override
  String get authResendVerification => 'Resend verification email';

  @override
  String get authResetSendAgain => 'Didn\'t get it? Send again';

  @override
  String get authSendResetLink => 'Send reset link';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authTermsNote =>
      'By creating an account, you agree to our Privacy Policy.';

  @override
  String get authUseDifferentAccount => 'Sign out and use a different email';

  @override
  String authVerificationSent(String email) {
    return 'A new verification email was sent to $email.';
  }

  @override
  String get authVerifiedButton => 'I\'ve verified my email';

  @override
  String get authVerifyAutoCheck =>
      'We\'ll continue automatically once your email is verified.';

  @override
  String authVerifyBody(String email) {
    return 'We sent a verification link to $email. Open the link to activate your account, then come back here.';
  }

  @override
  String get authVerifySpamHint =>
      'Can\'t find it? Check your Spam or Junk folder.';

  @override
  String get authVerifyTitle => 'Verify your email';

  @override
  String get billingAddItem => 'Add item';

  @override
  String get billingAmountPaid => 'Paid';

  @override
  String get billingBalanceDue => 'Balance due';

  @override
  String get billingCustomerNameLabel => 'Customer name';

  @override
  String get billingCustomerNameRequired => 'Enter the customer name.';

  @override
  String get billingCustomerSection => 'Customer';

  @override
  String get billingDisclaimer =>
      'AC Techs is not a ZATCA-certified e-invoicing solution. Documents are Phase 1 level output; VAT registration status and rates remain your responsibility.';

  @override
  String get billingDiscountTotal => 'Discount';

  @override
  String get billingDraftSaved => 'Draft saved';

  @override
  String get billingEmptyTitle => 'No documents yet';

  @override
  String get billingIntakeSearchHint => 'Search name, phone or invoice number';

  @override
  String get billingIssue => 'Issue';

  @override
  String get billingIssueDateLabel => 'Issue date';

  @override
  String get billingIssuedMessage => 'Document issued';

  @override
  String get billingItemDescription => 'Description';

  @override
  String get billingItemDiscount => 'Discount';

  @override
  String get billingItemQuantity => 'Qty';

  @override
  String get billingItemUnitPrice => 'Unit price';

  @override
  String get billingItemVatRate => 'VAT %';

  @override
  String get billingItemsInvalid => 'Check the item quantities and amounts.';

  @override
  String get billingPreviewInvoice => 'Preview invoice';

  @override
  String get billingPreviewLoading => 'Rendering invoice preview…';

  @override
  String get billingItemsSection => 'Items';

  @override
  String get billingKindCashReceipt => 'Cash receipt';

  @override
  String get billingKindCreditNote => 'Credit note';

  @override
  String get billingKindDebitNote => 'Debit note';

  @override
  String get billingKindNonVatInvoice => 'Invoice (non-VAT)';

  @override
  String get billingKindSimplifiedInvoice => 'Simplified invoice';

  @override
  String get billingKindTaxInvoice => 'Tax invoice';

  @override
  String get billingNoMatches => 'No documents match these filters';

  @override
  String get billingNotFound => 'This document does not exist or was removed.';

  @override
  String get billingNoteLabel => 'Note (optional)';

  @override
  String get billingOpenInvoiceProfile => 'Open invoice profile';

  @override
  String get billingQrTitle => 'ZATCA QR code';

  @override
  String get billingReasonLabel => 'Reason';

  @override
  String get billingRemoveItem => 'Remove item';

  @override
  String get billingSaveDraft => 'Save draft';

  @override
  String get billingSellerSection => 'Seller';

  @override
  String get billingSetupAddressSection => 'Address';

  @override
  String get billingSetupBuildingInvalid => 'Enter 4 digits';

  @override
  String get billingSetupBuildingLabel => 'Building number';

  @override
  String get billingSetupBusinessNameArLabel => 'Business name (Arabic)';

  @override
  String get billingSetupBusinessNameEnLabel => 'Business name (English)';

  @override
  String get billingSetupBusinessNameRequired => 'Enter the business name';

  @override
  String get billingSetupBusinessSection => 'Business';

  @override
  String get billingSetupCityArLabel => 'City (Arabic)';

  @override
  String get billingSetupCityLabel => 'City';

  @override
  String get billingSetupContactSection => 'Contact';

  @override
  String get billingSetupCrNumberLabel => 'CR number';

  @override
  String billingSetupCrValue(String number) {
    return 'CR $number';
  }

  @override
  String get billingSetupDistrictArLabel => 'District (Arabic)';

  @override
  String get billingSetupDistrictLabel => 'District';

  @override
  String get billingSetupFooterArLabel => 'Footer (Arabic)';

  @override
  String get billingSetupFooterEnLabel => 'Footer (English)';

  @override
  String get billingSetupFooterSection => 'Invoice footer';

  @override
  String get billingSetupInvoicePrefixLabel => 'Invoice prefix';

  @override
  String get billingSetupLogoNote =>
      'The invoice logo comes from your business branding in Settings. Cloud logo uploads aren\'t available on the current plan.';

  @override
  String get billingSetupNextNumberInvalid => 'Enter 1 or more';

  @override
  String get billingSetupNextNumberLabel => 'Next number';

  @override
  String get billingSetupNumberingHint =>
      'Numbers are issued in order without gaps. Lowering a next number can create duplicates.';

  @override
  String get billingSetupNumberingSection => 'Document numbering';

  @override
  String get billingSetupPostalInvalid => 'Enter 5 digits';

  @override
  String get billingSetupPostalLabel => 'Postal code';

  @override
  String get billingSetupPrefixRequired => 'Enter a prefix';

  @override
  String billingSetupPreviewNextInvoice(String number) {
    return 'Next invoice: $number';
  }

  @override
  String get billingSetupPreviewSection => 'Header preview';

  @override
  String get billingSetupProfileSaved => 'Invoice profile saved';

  @override
  String get billingSetupProfileTitle => 'Invoice profile';

  @override
  String get billingSetupStreetArLabel => 'Street (Arabic)';

  @override
  String get billingSetupStreetLabel => 'Street';

  @override
  String get billingSetupVatInvalid =>
      'Enter 15 digits that start and end with 3';

  @override
  String get billingSetupVatNumberLabel => 'VAT number';

  @override
  String get billingSetupVatRateInvalid => 'Enter a rate between 0 and 100';

  @override
  String get billingSetupVatRateLabel => 'Default VAT rate (%)';

  @override
  String get billingSetupVatRegistered => 'VAT registered';

  @override
  String get billingSetupVatRegisteredHint =>
      'Issue tax invoices with VAT applied';

  @override
  String get billingSetupVatSection => 'VAT';

  @override
  String billingSetupVatValue(String number) {
    return 'VAT $number';
  }

  @override
  String get billingShareImage => 'Share HD image';

  @override
  String get billingSharePdf => 'Share PDF';

  @override
  String get billingStatusDraft => 'Draft';

  @override
  String get billingStatusIssued => 'Issued';

  @override
  String get billingSubtotal => 'Subtotal';

  @override
  String get billingSupplyDateLabel => 'Supply date';

  @override
  String get billingTaxableAmount => 'Taxable amount';

  @override
  String get billingTitle => 'Billing';

  @override
  String get billingVatAmount => 'VAT';

  @override
  String get billingVatNumber => 'VAT number';

  @override
  String get billingVatProfileBody =>
      'Tax and simplified invoices need a valid VAT number in your invoice profile before they can be issued.';

  @override
  String get billingWalkInCustomer => 'Walk-in customer';

  @override
  String get bracketLabel => 'Bracket';

  @override
  String get brackets => 'Brackets';

  @override
  String get call => 'Call';

  @override
  String get cancel => 'Cancel';

  @override
  String get cancelled => 'Cancelled';

  @override
  String get capsLockWarning =>
      'Caps Lock is on. Passwords are case-sensitive.';

  @override
  String get cassette => 'Cassette';

  @override
  String get catBreadRoti => 'Bread/Roti';

  @override
  String get catCassetteAc => 'Cassette AC';

  @override
  String get catChicken => 'Chicken';

  @override
  String get catCookingOil => 'Cooking Oil';

  @override
  String get catDuctAc => 'Duct AC';

  @override
  String get catFood => 'Food';

  @override
  String get catFreestandingAc => 'Freestanding AC';

  @override
  String get catGas => 'Gas';

  @override
  String get catHouseRent => 'House Rent';

  @override
  String get catInstalledBracket => 'Installed Bracket';

  @override
  String get catInstalledExtraPipe => 'Installed Extra Pipe';

  @override
  String get catInsulation => 'Insulation';

  @override
  String get catMeat => 'Meat';

  @override
  String get catMilk => 'Milk';

  @override
  String get catOldAcInstallation => 'Old AC Installation';

  @override
  String get catOldAcRemoval => 'Old AC Removal';

  @override
  String get catOther => 'Other';

  @override
  String get catOtherConsumables => 'Other Consumables';

  @override
  String get catOtherGroceries => 'Other Groceries';

  @override
  String get catPetrol => 'Petrol';

  @override
  String get catPipes => 'Pipes';

  @override
  String get catRice => 'Rice';

  @override
  String get catSoldOldAc => 'Sold Old AC';

  @override
  String get catSoldScrap => 'Sold Scrap';

  @override
  String get catSpices => 'Spices';

  @override
  String get catSplitAc => 'Split AC';

  @override
  String get catSugar => 'Sugar';

  @override
  String get catTape => 'Tape';

  @override
  String get catTea => 'Tea';

  @override
  String get catTools => 'Tools';

  @override
  String get catUninstallOldAc => 'Uninstallation (Old AC)';

  @override
  String get catVegetables => 'Vegetables';

  @override
  String get catWindowAc => 'Window AC';

  @override
  String get category => 'Category';

  @override
  String get changePassword => 'Change Password';

  @override
  String get clearFilters => 'Clear Filters';

  @override
  String get client => 'Client';

  @override
  String get clientContact => 'Client Contact';

  @override
  String get clientName => 'Client Name';

  @override
  String get clientPhone => 'Client Phone Number';

  @override
  String get closed => 'Closed';

  @override
  String get companies => 'Companies';

  @override
  String get companiesDayInvalid => 'Enter a day from 1 to 31';

  @override
  String get companiesEmpty => 'No companies yet';

  @override
  String get companiesEmptyHint =>
      'Add the companies whose invoices you install for.';

  @override
  String get companiesNameRequired => 'Enter a company name';

  @override
  String get companiesNoMatch => 'No companies match your search';

  @override
  String get company => 'Company';

  @override
  String get companyActivated => 'Company activated';

  @override
  String get companyCreated => 'Company created successfully!';

  @override
  String get companyDeactivated => 'Company deactivated';

  @override
  String get companyFieldLoadError => 'Couldn\'t load companies';

  @override
  String get companyLogo => 'Company Logo';

  @override
  String get companyName => 'Company Name';

  @override
  String get companyUpdated => 'Company updated successfully!';

  @override
  String get completed => 'Completed';

  @override
  String get confirm => 'Confirm';

  @override
  String get confirmPassword => 'Confirm password';

  @override
  String get contactLabel => 'Contact';

  @override
  String get copyDetails => 'Copy details';

  @override
  String get couldNotExport =>
      'Couldn\'t create the export file. Please try again.';

  @override
  String get currentBuild => 'Current build';

  @override
  String get dangerZone => 'Danger Zone';

  @override
  String get dashboard => 'Dashboard';

  @override
  String get date => 'Date';

  @override
  String get deactivate => 'Deactivate';

  @override
  String get december => 'December';

  @override
  String get delete => 'Delete';

  @override
  String get deleteInstallRecord => 'Delete installation record?';

  @override
  String get deleteWarning => 'This action cannot be undone.';

  @override
  String get deliveryCharge => 'Delivery Charge';

  @override
  String get deliveryLabel => 'Delivery';

  @override
  String get detailsCopied => 'Job details copied.';

  @override
  String get discardChangesMessage =>
      'You have unsaved changes. Leave this page and lose them?';

  @override
  String get discardChangesTitle => 'Discard changes?';

  @override
  String get earned => 'IN';

  @override
  String get earningsBreakdown => 'Earnings Breakdown';

  @override
  String get earningsIn => 'Earnings (IN)';

  @override
  String get editCompany => 'Edit Company';

  @override
  String get editEntry => 'Edit Entry';

  @override
  String get editJob => 'Edit Job';

  @override
  String get editTechnician => 'Edit Technician';

  @override
  String get email => 'Email';

  @override
  String get english => 'English';

  @override
  String get enterAmount => 'Enter an amount.';

  @override
  String get enterEmail => 'Please enter your email';

  @override
  String get enterPassword => 'Please enter your password';

  @override
  String get enterValidAmount => 'Enter a valid positive amount.';

  @override
  String get enterValidEmail => 'Please enter a valid email';

  @override
  String get enterValidQuantity => 'Enter a valid quantity.';

  @override
  String get entriesSaved => 'Entries saved successfully.';

  @override
  String get entryDeleted => 'Entry deleted successfully.';

  @override
  String get entryUpdated => 'Entry updated successfully.';

  @override
  String get expenseNote => 'Expense Note';

  @override
  String get expenses => 'Expenses';

  @override
  String get expensesBreakdown => 'Expenses Breakdown';

  @override
  String get expensesOut => 'Expenses (OUT)';

  @override
  String get export => 'Export';

  @override
  String get exportExcel => 'Export to Excel';

  @override
  String get exportFailed =>
      'Couldn\'t create the export file. Please try again.';

  @override
  String get exportPdf => 'Export PDF';

  @override
  String get exportToExcel => 'Export to Excel';

  @override
  String get exportToPdf => 'Export to PDF';

  @override
  String get february => 'February';

  @override
  String get filter => 'Filter';

  @override
  String get freestandingAcLabel => 'Freestanding AC';

  @override
  String get from => 'From';

  @override
  String get history => 'History';

  @override
  String get home => 'Home';

  @override
  String get homeExpenses => 'Home Expenses';

  @override
  String get imageStorageInvalidImage =>
      'This image format is not supported. Choose a PNG, JPEG, or another supported raster image.';

  @override
  String get imageStorageProcessing => 'Optimizing and uploading...';

  @override
  String get importBack => 'Back';

  @override
  String importBatchLabel(String id) {
    return 'Batch $id';
  }

  @override
  String get importBatchRolledBack => 'Rolled back';

  @override
  String importBudgetChecked(String checked) {
    return 'Checked $checked invoice numbers for duplicates.';
  }

  @override
  String importBudgetLarge(int count) {
    return 'This import uses about $count writes. Large imports use a lot of the shared daily limit; consider splitting the file over several days.';
  }

  @override
  String get importBudgetLargeTitle => 'Large import';

  @override
  String importBudgetOk(int count) {
    return 'This import uses about $count writes.';
  }

  @override
  String importBudgetUnchecked(int count) {
    return '$count invoice numbers were not checked for duplicates; any that already exist are skipped while importing.';
  }

  @override
  String get importCommitCancel => 'Stop import';

  @override
  String importCommitCancelled(int count) {
    return 'Import stopped. $count jobs were imported and can be rolled back.';
  }

  @override
  String importCommitCapReached(int count) {
    return 'Batch limit reached. $count rows are left; import them as a new batch.';
  }

  @override
  String importCommitDone(int count) {
    return 'Imported $count jobs';
  }

  @override
  String importCommitProgress(String done, int total) {
    return 'Imported $done of $total';
  }

  @override
  String get importCommitResume => 'Continue import';

  @override
  String importCommitSkippedDuplicates(int count) {
    return '$count skipped because the invoice already exists';
  }

  @override
  String get importData => 'Import Data';

  @override
  String get importFieldAddress => 'Address';

  @override
  String get importFieldBracketCount => 'Bracket count';

  @override
  String get importFieldCassetteUnits => 'Cassette units';

  @override
  String get importFieldClientContact => 'Client phone';

  @override
  String get importFieldClientName => 'Client name';

  @override
  String get importFieldCompanyName => 'Company name';

  @override
  String get importFieldDate => 'Date';

  @override
  String get importFieldDeliveryAmount => 'Delivery amount';

  @override
  String get importFieldExpenses => 'Expenses';

  @override
  String get importFieldFreestandingUnits => 'Freestanding units';

  @override
  String get importFieldInvoiceNumber => 'Invoice number';

  @override
  String get importFieldNote => 'Note';

  @override
  String get importFieldPaidAt => 'Paid on';

  @override
  String get importFieldPaymentStatus => 'Payment status';

  @override
  String get importFieldSplitUnits => 'Split units';

  @override
  String get importFieldStatus => 'Job status';

  @override
  String get importFieldTechnicianName => 'Technician name';

  @override
  String get importFieldTechnicianPhone => 'Technician phone';

  @override
  String get importFieldTotalUnits => 'Total units';

  @override
  String get importFieldUninstallUnits => 'Uninstall units';

  @override
  String get importFieldWindowUnits => 'Window units';

  @override
  String get importFileTooLarge => 'This sheet is too large to import.';

  @override
  String get importIgnoreColumn => 'Ignore this column';

  @override
  String get importIssuesTitle => 'Rows that need attention';

  @override
  String importMapIssueDuplicateField(String field) {
    return '$field is mapped to more than one column';
  }

  @override
  String importMapIssueMissingRequired(String field) {
    return 'No column is mapped to $field';
  }

  @override
  String get importMapIssueMissingUnits => 'Map at least one AC units column';

  @override
  String get importMappingHint =>
      'Match each spreadsheet column to a job field. Invoice number, client contact, date, and at least one units column are required. Client name is optional.';

  @override
  String importMoreIssues(int count) {
    return '+$count more rows';
  }

  @override
  String get importNext => 'Next';

  @override
  String get importNothingToImport =>
      'Nothing can be imported from this file. Fix the rows below and try again.';

  @override
  String importPresetApplied(String name) {
    return 'Saved layout \"$name\" was applied';
  }

  @override
  String get importPresetNameLabel => 'Layout name';

  @override
  String get importRecentEmpty => 'No imports yet';

  @override
  String get importRecentTitle => 'Recent imports';

  @override
  String get importReplaceFile => 'Choose another file';

  @override
  String get importResolutionConfirmCreate => 'Create this technician';

  @override
  String get importResolutionContactLaterHint =>
      'You can create this roster profile without a phone and add contact details later.';

  @override
  String importResolutionRows(int count) {
    return '$count rows';
  }

  @override
  String get importResolutionUnassigned => 'Import without a technician';

  @override
  String get importResolutionUseExisting => 'Use existing technician';

  @override
  String get importRollbackAction => 'Roll back';

  @override
  String importRollbackConfirm(int count) {
    return 'Delete the $count jobs created by this import? This cannot be undone.';
  }

  @override
  String get importRollbackDone => 'Import rolled back';

  @override
  String get importRowIssueHijriDate =>
      'Hijri dates are not supported; use Gregorian dates';

  @override
  String get importRowIssueInvalidDate => 'The date could not be read';

  @override
  String get importRowIssueAmbiguousDate =>
      'This date has two possible day/month meanings. Review it before import.';

  @override
  String get importRowIssueInvalidNumber => 'A number could not be read';

  @override
  String get importRowIssueInvalidPhone =>
      'The phone number is not a valid PK/SA mobile number';

  @override
  String get importRowIssueMissingDate => 'Date is missing';

  @override
  String get importRowIssueUnknownPaymentStatus =>
      'The payment text was not recognized';

  @override
  String get importRowIssueUnknownStatus =>
      'The status text was not recognized';

  @override
  String importRowNumber(int row) {
    return 'Row $row';
  }

  @override
  String importRowsWillImport(int count) {
    return '$count rows will be imported';
  }

  @override
  String get importSavePreset => 'Remember this layout for the company';

  @override
  String get importScanningFile => 'Checking the file…';

  @override
  String get importSheetLabel => 'Worksheet';

  @override
  String importSheetRowCount(int count) {
    return '$count data rows';
  }

  @override
  String get importSourceHint =>
      'Choose the company this file belongs to, then upload its Excel file.';

  @override
  String get importStagedDateMissing => 'No date; today\'s date will be used';

  @override
  String get importStagedDuplicateExisting =>
      'This invoice already exists for this company';

  @override
  String importStagedDuplicateInFile(String row) {
    return 'Repeats the invoice on row $row; the first one is imported';
  }

  @override
  String importSameFileAlreadyCommitted(String batch) {
    return 'This workbook was already committed in batch $batch.';
  }

  @override
  String get importControlTotalsTitle => 'Control totals';

  @override
  String get importStagedMissingInvoice => 'Invoice number is missing';

  @override
  String get importStagedNoUnits => 'No AC units found on this row';

  @override
  String get importStagedStatusDuplicate => 'Duplicate';

  @override
  String get importStagedStatusInvalid => 'Invalid';

  @override
  String get importStagedStatusReady => 'Ready';

  @override
  String get importStagedStatusSkipped => 'Skipped';

  @override
  String get importStagedStatusWarning => 'Needs a look';

  @override
  String get importStagedTechnicianAmbiguous =>
      'Several technicians match this name; choose one';

  @override
  String get importStagedTechnicianUnmatched =>
      'Technician is not on your roster';

  @override
  String importStartCommit(int count) {
    return 'Import $count jobs';
  }

  @override
  String get importStartNew => 'Start a new import';

  @override
  String get importStepCommit => 'Import';

  @override
  String get importStepMapping => 'Columns';

  @override
  String get importStepPreview => 'Review';

  @override
  String get importStepSource => 'File';

  @override
  String get importTechniciansTitle => 'Technicians in this file';

  @override
  String get inEarned => 'IN  (Earned)';

  @override
  String get inOut => 'In / Out';

  @override
  String get inProgress => 'In progress';

  @override
  String get inactive => 'Inactive';

  @override
  String get installStatsTitle => 'Installation stats';

  @override
  String get installations => 'Installations';

  @override
  String get installationsByType => 'Installations by Type';

  @override
  String get installationsLogged => 'Installations logged successfully.';

  @override
  String get installsFromJobsTitle => 'Installed via completed jobs';

  @override
  String installsFromJobsTotal(int count) {
    return '$count units across completed jobs';
  }

  @override
  String get intakeCustomerArea => 'Area';

  @override
  String get intakeCustomerCity => 'City';

  @override
  String get intakeUploadExcel => 'Upload Excel';

  @override
  String get invalidEmail => 'Invalid email';

  @override
  String get invalidPhone => 'Enter a valid phone number';

  @override
  String get invoice => 'Invoice';

  @override
  String get invoiceDetails => 'Invoice Details';

  @override
  String get invoiceLabel => 'Invoice';

  @override
  String get invoiceNumber => 'Invoice Number';

  @override
  String get invoicePeriod => 'Invoice Period';

  @override
  String get invoicePeriodEndDay => 'Invoice Period End Day';

  @override
  String get invoicePeriodHelp =>
      'Use a custom billing window for this company. Default is 1–31. After month-end close, the next billing period starts automatically on the next day.';

  @override
  String get invoicePeriodStartDay => 'Invoice Period Start Day';

  @override
  String invoiceUnitsLabel(int total) {
    return 'Invoice: $total units';
  }

  @override
  String get january => 'January';

  @override
  String get jobDetails => 'Job Details';

  @override
  String get jobDetailsAssign => 'Assign technician';

  @override
  String jobDetailsAssignmentFrom(String name) {
    return 'From $name';
  }

  @override
  String get jobDetailsAssignmentHistory => 'Assignment history';

  @override
  String get jobDetailsCancelBody =>
      'The job stays in your records as cancelled. You can change its status again later.';

  @override
  String get jobDetailsCancelConfirm => 'Cancel job';

  @override
  String get jobDetailsCancelTitle => 'Cancel this job?';

  @override
  String get jobDetailsCreated => 'Created';

  @override
  String get jobDetailsEditShares => 'Edit allotment';

  @override
  String get jobDetailsKeepJob => 'Keep job';

  @override
  String get jobDetailsNotFoundBody => 'This job may have been deleted.';

  @override
  String get jobDetailsNotFoundTitle => 'Job not found';

  @override
  String get jobDetailsPartialTitle => 'Mark as partial';

  @override
  String get jobDetailsPendingReasonLabel => 'Pending reason';

  @override
  String get jobDetailsReasonLabel => 'Reason (optional)';

  @override
  String get jobDetailsReassign => 'Reassign technician';

  @override
  String get jobDetailsReassigned => 'Technician updated';

  @override
  String get jobDetailsShareWork => 'Split between technicians';

  @override
  String get jobDetailsShares => 'Technician shares';

  @override
  String get jobDetailsSharesDuplicate =>
      'This technician is already in the allotment.';

  @override
  String get jobDetailsSharesMismatchHint => 'Allot every unit before saving.';

  @override
  String get jobDetailsSharesRemaining => 'Remaining';

  @override
  String get jobDetailsSharesSoloHint =>
      'Remove all technicians to keep the whole job with the assigned technician.';

  @override
  String get jobDetailsSharesUpdated => 'Allotment updated';

  @override
  String get jobDetailsStatusUpdated => 'Status updated';

  @override
  String get jobDetailsTimeline => 'Timeline';

  @override
  String jobDetailsUnitsPendingInvalid(int max) {
    return 'Enter a number between 1 and $max';
  }

  @override
  String get jobDetailsUnitsPendingLabel => 'Units pending';

  @override
  String get jobDetailsUpdated => 'Last updated';

  @override
  String get jobDetailsVisitFollowup => 'Follow-up visit';

  @override
  String get jobDetailsVisitInstall => 'Install visit';

  @override
  String get jobDetailsVisitMaintenance => 'Maintenance visit';

  @override
  String get jobHistory => 'Job History';

  @override
  String get jobSaved => 'Entry added successfully.';

  @override
  String get jobStatus => 'Job Status';

  @override
  String get jobType => 'Job type';

  @override
  String get jobTypeInstallation => 'Installation';

  @override
  String get jobTypeMaintenance => 'Maintenance';

  @override
  String get ingestTodayJobs => 'Ingest Jobs';

  @override
  String get shellTabIngest => 'Ingest';

  @override
  String get jobsLoadMore => 'Load more jobs';

  @override
  String get importFieldDuctUnits => 'Duct AC units';

  @override
  String get importAllocationHint =>
      'Map a technician column or resolve assignments in the preview. Imported installations start solo; open a saved job to allocate multiple technicians with Shared install.';

  @override
  String get importTodayDateHint =>
      'All rows will be ingested for today. The file\'s historical dates are not used in this mode.';

  @override
  String get jobStatusOpen => 'Open';

  @override
  String get jobStatusPartial => 'Partial';

  @override
  String get jobs => 'Jobs';

  @override
  String get jobsReport => 'Jobs Report';

  @override
  String get jobsReportTitle => 'Jobs Report';

  @override
  String get july => 'July';

  @override
  String get june => 'June';

  @override
  String get language => 'Language';

  @override
  String get leavePage => 'Leave';

  @override
  String get legalAboutContactBody =>
      'For questions, feedback, or support, email us any time:';

  @override
  String get legalAboutCopyright => '© 2026 A3onisLabs. All rights reserved.';

  @override
  String get legalAboutLegalSection => 'Legal';

  @override
  String get legalAboutProvidedBy => 'Provided by A3onisLabs';

  @override
  String get legalAboutWhatBody =>
      'AC Techs is a free all-in-one manager for a solo AC service business: track jobs, keep your technician roster, record company invoices, manage your personal money ledger, and send invoices to your customers.';

  @override
  String get legalAboutWhatTitle => 'What AC Techs does';

  @override
  String get legalDeletionButton => 'Open Reset data';

  @override
  String get legalDeletionIntro =>
      'You can permanently delete your AC Techs account and every record in it at any time, directly inside the app.';

  @override
  String get legalDeletionNoAccessBody =>
      'If you can no longer access your account, send a deletion request from your registered email address to:';

  @override
  String get legalDeletionNoAccessTitle => 'Can\'t sign in?';

  @override
  String get legalDeletionPermanentBody =>
      'Deleted data cannot be recovered by you or by us. Export anything you still need before you start.';

  @override
  String get legalDeletionPermanentTitle => 'Deletion is permanent';

  @override
  String get legalDeletionRemovesBody =>
      'All of your business data — jobs, technicians, companies, invoices, customers, ledger entries, and settings — and then the login account itself.';

  @override
  String get legalDeletionRemovesTitle => 'What gets deleted';

  @override
  String get legalDeletionStepsBody =>
      '1. Open Settings from the More tab.\n2. Choose Reset data.\n3. Type the confirmation word and your password.\nThe app first erases all data, then deletes the account and signs you out.';

  @override
  String get legalDeletionStepsTitle => 'How to delete in the app';

  @override
  String get legalDeletionTitle => 'Account deletion';

  @override
  String get legalPrivacyAccessBody =>
      'Only you. Each account\'s data lives in its own private area that no other account can read, and we do not browse or edit your records.';

  @override
  String get legalPrivacyAccessTitle => 'Who can access it';

  @override
  String get legalPrivacyChangesBody =>
      'If this policy changes, the updated version will appear here with a new date. For any privacy question, email us:';

  @override
  String get legalPrivacyChangesTitle => 'Policy changes and contact';

  @override
  String get legalPrivacyChildrenBody =>
      'AC Techs is a business tool and is not directed at children under 13.';

  @override
  String get legalPrivacyChildrenTitle => 'Children';

  @override
  String get legalPrivacyCollectBody =>
      'Your account email and name, plus the business records you enter yourself: jobs, technician roster names and phone numbers, companies, customer contact details, invoices, and money ledger entries.';

  @override
  String get legalPrivacyCollectTitle => 'Data we collect';

  @override
  String get legalPrivacyCrashBody =>
      'The app sends crash reports through Firebase Crashlytics so we can find and fix bugs. These reports describe the technical failure, not your business records.';

  @override
  String get legalPrivacyCrashTitle => 'Crash reports';

  @override
  String get legalPrivacyIntro =>
      'AC Techs is a free app with no ads, provided by A3onisLabs. This policy explains what the app stores and how that data is protected.';

  @override
  String get legalPrivacyLastUpdated => 'Last updated: 2026-12-08';

  @override
  String get legalPrivacyNeverBody =>
      'We never sell your data, show ads, or share your records with third parties. The only processor is Google Cloud, which hosts the data to run the service.';

  @override
  String get legalPrivacyNeverTitle => 'What we never do';

  @override
  String get legalPrivacyRetentionBody =>
      'Your data stays only as long as you keep your account. Deleting your account removes all of it from our systems.';

  @override
  String get legalPrivacyRetentionTitle => 'How long we keep it';

  @override
  String get legalPrivacyRightsBody =>
      'You can view, export, and delete your data at any time from inside the app, including deleting the entire account.';

  @override
  String get legalPrivacyRightsTitle => 'Your rights';

  @override
  String get legalPrivacyStorageBody =>
      'All data is stored on Google Firebase (Cloud Firestore) and is encrypted in transit between your device and Google\'s servers.';

  @override
  String get legalPrivacyStorageTitle => 'Where your data is stored';

  @override
  String get location => 'Location';

  @override
  String get logAcInstallations => 'Log AC Installations';

  @override
  String get logoTooLarge =>
      'Logo is too large. Please use a smaller image to keep Firestore storage clean.';

  @override
  String get loss => 'Loss';

  @override
  String get march => 'March';

  @override
  String get markAsPaid => 'Mark as Paid';

  @override
  String get may => 'May';

  @override
  String minChars(int count) {
    return 'Min $count characters';
  }

  @override
  String get monthlyInOutReport => 'Monthly In/Out Report';

  @override
  String get monthlyInOutReportDesc => 'Monthly earnings and expenses overview';

  @override
  String get monthlyStatement => 'Monthly Statement';

  @override
  String get monthlySummary => 'Monthly Summary';

  @override
  String get myShare => 'My Share';

  @override
  String nUnits(int count) {
    return '$count units';
  }

  @override
  String get name => 'Name';

  @override
  String get nameRequired => 'Enter your name';

  @override
  String get netProfit => 'Net Profit';

  @override
  String get newJob => 'New Job';

  @override
  String get newPassword => 'New Password';

  @override
  String get nextMonth => 'Next month';

  @override
  String get noCompany => 'No company';

  @override
  String get noDataForPeriod => 'No data found for the selected period.';

  @override
  String get noEntriesToday => 'No entries today';

  @override
  String get noJobsForMonth => 'No jobs recorded for this month.';

  @override
  String get noJobsFound => 'No jobs found';

  @override
  String get noJobsToday => 'No jobs submitted today';

  @override
  String get notesLabel => 'Notes';

  @override
  String get nothingToShare => 'No job details available to share.';

  @override
  String get november => 'November';

  @override
  String get october => 'October';

  @override
  String get offline => 'Offline';

  @override
  String get offlineBannerMessage =>
      'No internet connection. You are viewing cached data until the connection returns.';

  @override
  String get outSpent => 'OUT  (Spent)';

  @override
  String get paidOn => 'Paid on';

  @override
  String get pakistan => 'Pakistan';

  @override
  String get password => 'Password';

  @override
  String passwordResetSent(String email) {
    return 'Password reset email sent to $email';
  }

  @override
  String get passwordsDoNotMatch => 'Passwords do not match.';

  @override
  String get paymentMethod => 'Payment method';

  @override
  String get paymentStatusPaid => 'Paid';

  @override
  String get pending => 'Pending';

  @override
  String get phone => 'Phone Number';

  @override
  String get postponed => 'Postponed';

  @override
  String get pressBackAgainToExit => 'Press back again to exit the app.';

  @override
  String get previousMonth => 'Previous month';

  @override
  String get privacyPolicy => 'Privacy Policy';

  @override
  String get profile => 'Profile';

  @override
  String get profileUpdated => 'Profile updated successfully!';

  @override
  String get profit => 'Profit';

  @override
  String get quantity => 'Quantity';

  @override
  String get region => 'Region';

  @override
  String get rejected => 'Rejected';

  @override
  String get remarksOptional => 'Remarks (optional)';

  @override
  String get rememberMe => 'Remember Me';

  @override
  String get removeLogo => 'Remove Logo';

  @override
  String get replaceLogo => 'Replace Logo';

  @override
  String get reports => 'Reports';

  @override
  String get reportsAllCompanies => 'All companies';

  @override
  String get reportsDailyOverview => 'Daily overview';

  @override
  String reportsJobsCount(int count) {
    return '$count jobs';
  }

  @override
  String get reportsMonthlyStatementSubtitle =>
      'Jobs, totals and payments for one month';

  @override
  String get reportsPaymentsSubtitle =>
      'Mark jobs paid and review month totals';

  @override
  String get reportsPaymentsTitle => 'Payments';

  @override
  String get reportsScopeHint =>
      'Pick a month, and optionally one technician or company.';

  @override
  String get reportsSubtitle => 'Generate and share PDF and Excel reports';

  @override
  String get required => 'Required';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get saudiArabia => 'Saudi Arabia';

  @override
  String get save => 'Save';

  @override
  String get saving => 'Saving...';

  @override
  String get search => 'Search';

  @override
  String get selectCompany => 'Select company';

  @override
  String get selectCountryCode => 'Select Country Code';

  @override
  String get selectDate => 'Select Date';

  @override
  String get selectMonth => 'Select Month';

  @override
  String selectedCount(int count) {
    return '$count selected';
  }

  @override
  String get send => 'Send';

  @override
  String get september => 'September';

  @override
  String get settings => 'Settings';

  @override
  String get settingsBrandingEdit => 'Edit branding';

  @override
  String get settingsBrandingLogoTooLarge =>
      'That logo is too large. Choose a smaller image.';

  @override
  String get settingsBrandingNameLabel => 'Business name';

  @override
  String get settingsBrandingNoName => 'Add your business name';

  @override
  String get settingsBrandingPhoneLabel => 'Business phone';

  @override
  String get settingsBrandingSaved => 'Branding saved';

  @override
  String get settingsBrandingSubtitle => 'Printed on your reports and invoices';

  @override
  String get settingsBrandingTitle => 'Business branding';

  @override
  String get settingsCheckForUpdates => 'Check for updates';

  @override
  String get settingsProfileEmailNotVerified => 'Not verified';

  @override
  String get settingsProfileEmailVerified => 'Verified';

  @override
  String get settingsProfilePasswordHint =>
      'We\'ll email you a secure link to choose a new password.';

  @override
  String get settingsProfileSendReset => 'Send password reset email';

  @override
  String get settingsResetDataAction => 'Erase all data';

  @override
  String get settingsResetDataDoneBody => 'Sign in again to start fresh.';

  @override
  String get settingsResetDataInProgress =>
      'Erasing your data. Keep the app open and stay online.';

  @override
  String get settingsResetDataListTitle => 'What will be erased';

  @override
  String get settingsResetDataResumeAction => 'Finish erasing';

  @override
  String get settingsResetDataResumeOffer =>
      'An earlier erase did not finish. Finish it now to keep using the app.';

  @override
  String get settingsResetDataSubtitle =>
      'Permanently erase every job, invoice and record in this account';

  @override
  String get settingsResetDataTitle => 'Reset all data';

  @override
  String settingsResetDataTypeLabel(String word) {
    return 'Type $word to confirm';
  }

  @override
  String get settingsResetDataWarningBody =>
      'Everything listed below is erased from the cloud and cannot be recovered. Your sign-in stays, so you can start again from scratch.';

  @override
  String get settingsResetDataWarningTitle =>
      'All data in this account will be permanently deleted';

  @override
  String get settingsPhoneCountrySection => 'Phone numbers';

  @override
  String get settingsDefaultPhoneCountry => 'Default phone country';

  @override
  String get settingsDefaultPhoneCountryDescription =>
      'Used for new phone numbers and imported records unless you choose another country or enter a +/00 international prefix.';

  @override
  String get settingsPhoneCountrySaved => 'Default phone country saved.';

  @override
  String get settingsSectionAccount => 'Account';

  @override
  String get settingsSignOutFailed => 'Couldn\'t sign out. Please try again.';

  @override
  String get settingsWhatsNewSubtitle => 'See what changed in this version';

  @override
  String get settingsWipeCollectionAcInstalls => 'AC installs';

  @override
  String get settingsWipeCollectionCompanies => 'Companies';

  @override
  String get settingsWipeCollectionDailyInvoices => 'Daily invoices';

  @override
  String get settingsWipeCollectionEarnings => 'Earnings';

  @override
  String get settingsWipeCollectionExpenses => 'Expenses';

  @override
  String get settingsWipeCollectionImportBatches => 'Import history';

  @override
  String get settingsWipeCollectionImportPresets => 'Import presets';

  @override
  String get settingsWipeCollectionInvoiceClaims => 'Invoice claims';

  @override
  String get settingsWipeCollectionInvoices => 'Invoices';

  @override
  String get settingsWipeCollectionJobs => 'Jobs';

  @override
  String get settingsWipeCollectionSettings => 'Settings';

  @override
  String get settingsWipeCollectionTechnicians => 'Technicians';

  @override
  String get settingsWipeDone => 'All data erased.';

  @override
  String get settingsWipePasswordLabel => 'Confirm your password';

  @override
  String settingsWipeProgress(String collection, int count) {
    return 'Erasing $collection: $count removed';
  }

  @override
  String get shareAsImage => 'Share as image';

  @override
  String get shareViaWhatsApp => 'Share via WhatsApp';

  @override
  String get sharedInstall => 'Shared Install';

  @override
  String get sharedInstallDuplicate =>
      'Each technician can be added only once.';

  @override
  String get sharedInstallHint =>
      'Enable when one invoice is split across multiple technicians.';

  @override
  String get sharedInstallMinTwo =>
      'Add at least two technicians for a shared install.';

  @override
  String get sharedInstallMismatchHint =>
      'Allocate all invoice units: each type\'s shares must add up to the entered units.';

  @override
  String sharedInstallRemainingForType(String type, int count) {
    return 'Remaining $type: $count';
  }

  @override
  String get sharedInstallRowNoUnits =>
      'Each technician must take at least one unit.';

  @override
  String get shellTabMoney => 'Money';

  @override
  String get signIn => 'Sign In';

  @override
  String get signOut => 'Sign Out';

  @override
  String get signOutConfirm => 'Are you sure you want to sign out?';

  @override
  String get sort => 'Sort';

  @override
  String get spent => 'OUT';

  @override
  String get splitAcLabel => 'Split AC';

  @override
  String get splits => 'Splits';

  @override
  String get standing => 'Standing';

  @override
  String get status => 'Status';

  @override
  String get statusLabel => 'Status';

  @override
  String get submit => 'Submit';

  @override
  String get submitJob => 'Submit Job';

  @override
  String get tapToUploadLogo => 'Tap to upload logo';

  @override
  String get techContactCopied => 'Number copied';

  @override
  String get techContactNoPhone => 'No phone number';

  @override
  String get techPickerEmpty => 'No technicians yet. Add your first one.';

  @override
  String get techPickerFieldLabel => 'Technician';

  @override
  String get techPickerLoadError => 'Couldn\'t load technicians';

  @override
  String get techPickerNameRequired => 'Enter the technician\'s name';

  @override
  String get techPickerNoMatches => 'No technicians match your search';

  @override
  String get techPickerNone => 'No technician';

  @override
  String get techPickerSearchHint => 'Search by name or phone';

  @override
  String get techPickerTitle => 'Select technician';

  @override
  String get technician => 'Technician';

  @override
  String get technicianLabel => 'Technician';

  @override
  String technicianPhoneCountryLabel(String country) {
    return '$country phone';
  }

  @override
  String get technicianPhoneHintPk => '3XX XXXXXXX';

  @override
  String get technicianPhoneHintSa => '5X XXX XXXX';

  @override
  String get technicianPhoneInvalid =>
      'Enter a valid phone number for the selected country';

  @override
  String get technicianPhoneInvalidPk =>
      'Enter a valid Pakistan mobile number (03XX XXXXXXX)';

  @override
  String get technicianPhoneInvalidSa =>
      'Enter a valid Saudi mobile number (05X XXX XXXX)';

  @override
  String get technicianPhoneRequired => 'Enter a phone number';

  @override
  String get technicians => 'Technicians';

  @override
  String techniciansActiveTab(int count) {
    return 'Active ($count)';
  }

  @override
  String get techniciansArchive => 'Archive';

  @override
  String get techniciansArchiveBody =>
      'Archived technicians stay on their past jobs but no longer appear when you assign new work.';

  @override
  String techniciansArchiveTitle(String name) {
    return 'Archive $name?';
  }

  @override
  String get techniciansArchivedBadge => 'Archived';

  @override
  String get techniciansArchivedDone => 'Technician archived';

  @override
  String get techniciansArchivedEmpty => 'No archived technicians';

  @override
  String techniciansArchivedTab(int count) {
    return 'Archived ($count)';
  }

  @override
  String get techniciansDuplicatePhoneBody =>
      'This phone number already belongs to another technician. Save anyway?';

  @override
  String get techniciansDuplicatePhoneTitle => 'Number already in use';

  @override
  String get techniciansLast30Days => 'Last 30 days';

  @override
  String techniciansMorePhones(int count) {
    return '+$count more';
  }

  @override
  String get techniciansNoRecentJobs => 'No jobs in the last 30 days';

  @override
  String get techniciansNotFound => 'Technician not found';

  @override
  String get techniciansNoteLabel => 'Note (optional)';

  @override
  String get techniciansPhonesTitle => 'Phone numbers';

  @override
  String get techniciansPrimaryPhone => 'Primary';

  @override
  String get techniciansRestore => 'Restore';

  @override
  String get techniciansRestoreBody =>
      'This technician will be available again when you assign new work.';

  @override
  String techniciansRestoreTitle(String name) {
    return 'Restore $name?';
  }

  @override
  String get techniciansRestoredDone => 'Technician restored';

  @override
  String get techniciansSaveAnyway => 'Save anyway';

  @override
  String get techniciansSaved => 'Technician saved';

  @override
  String get techniciansUnpaidJobs => 'Unpaid jobs';

  @override
  String get techniciansViewJobs => 'View jobs';

  @override
  String get theme => 'Theme';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeHighContrast => 'High Contrast';

  @override
  String get themeLight => 'Light';

  @override
  String get thisMonth => 'This Month';

  @override
  String get today => 'Today';

  @override
  String get todaysJobs => 'Today\'s Jobs';

  @override
  String get total => 'Total';

  @override
  String get totalJobs => 'Total Jobs';

  @override
  String get totalOnInvoice => 'Total on Invoice';

  @override
  String get totalUnits => 'Total Units';

  @override
  String get tryAgain => 'Try Again';

  @override
  String get unassigned => 'Unassigned';

  @override
  String get undo => 'Undo';

  @override
  String get uninstallCassette => 'Uninstallation Cassette';

  @override
  String get uninstallDuct => 'Uninstallation Duct';

  @override
  String get uninstallSplit => 'Uninstall Split';

  @override
  String get uninstallStanding => 'Uninstall Standing';

  @override
  String get uninstallWindow => 'Uninstall Window';

  @override
  String get uninstalls => 'Uninstalls';

  @override
  String get unitType => 'Unit Type';

  @override
  String get units => 'Units';

  @override
  String get unitsLabel => 'units';

  @override
  String get unpaid => 'Unpaid';

  @override
  String get updateAvailable => 'A new version is available.';

  @override
  String get updateAvailableBuild => 'Available build';

  @override
  String get updateAvailableImportant =>
      'An important update is available. Please update now.';

  @override
  String get updateBannerAction => 'Update';

  @override
  String get updateBannerDismiss => 'Dismiss';

  @override
  String get updateBannerMessage => 'A new version is available';

  @override
  String get updateCheckAgain => 'Check again';

  @override
  String get updateCheckFailed =>
      'Couldn\'t check for updates. Please try again later.';

  @override
  String get updateChecking => 'Checking for updates…';

  @override
  String get updateDeclined => 'The update was not started.';

  @override
  String get updateDownloading => 'Downloading the update…';

  @override
  String get updateInstalledVersion => 'Installed version';

  @override
  String get updateInstalling => 'Installing the update…';

  @override
  String get updateNow => 'Update now';

  @override
  String get updateReadyToInstall =>
      'The update is downloaded. Restart to finish.';

  @override
  String get updateRestartToFinish => 'Restart to finish';

  @override
  String get updateScreenTitle => 'App updates';

  @override
  String get updateStatus => 'Update status';

  @override
  String get updateUnsupported =>
      'In-app updates are only available in the Google Play version of the Android app.';

  @override
  String get updateUpToDate => 'You\'re on the latest version.';

  @override
  String get uploadExcel => 'Upload Excel';

  @override
  String get uploadLogo => 'Upload Logo';

  @override
  String get urdu => 'اردو';

  @override
  String get version => 'Version';

  @override
  String get viewMonthlyStatement => 'View monthly statement';

  @override
  String get whatsApp => 'WhatsApp';

  @override
  String get whatsNewContinue => 'Continue';

  @override
  String get whatsNewLatest => 'Latest';

  @override
  String get whatsNewTitle => 'What’s New';

  @override
  String get windowAc => 'Window';

  @override
  String get windowAcLabel => 'Window AC';

  @override
  String get workExpenses => 'Work Expenses';

  @override
  String get yourShare => 'Your Share';

  @override
  String get shellCompanyPayments => 'Company Payments';

  @override
  String get shellCustomerInvoices => 'Customer Invoices';

  @override
  String get shellCustomerInvoicesTab => 'Invoices';

  @override
  String get companyPaymentsAmbiguous => 'Multiple matching jobs — rejected';

  @override
  String get companyPaymentsCompany => 'Company';

  @override
  String get companyPaymentsConfirmReceipt => 'Confirm company receipts';

  @override
  String get companyPaymentsDuplicate =>
      'Duplicate spreadsheet invoice — rejected';

  @override
  String get companyPaymentsEmpty => 'No jobs on this page.';

  @override
  String get companyPaymentsFirstPage => 'Back to first page';

  @override
  String get companyPaymentsHeader => 'Header row';

  @override
  String get companyPaymentsLegacy =>
      'Legacy paid status applies to the technicians currently assigned when first migrated. Older individual payouts cannot be reconstructed. This is not proof of a company receipt.';

  @override
  String get companyPaymentsLoadError => 'Could not load company payments.';

  @override
  String get companyPaymentsLoading => 'Loading company jobs…';

  @override
  String get companyPaymentsManualReceipt => 'Preview this receipt';

  @override
  String get companyPaymentsMatched => 'Matched — ready to confirm';

  @override
  String get companyPaymentsNextPage => 'Load next 10 jobs';

  @override
  String get companyPaymentsNoCompanies =>
      'Add a company before reconciling receipts.';

  @override
  String get companyPaymentsNoTechnicians => 'No assigned technicians.';

  @override
  String get companyPaymentsNotReceived => 'Company receipt not confirmed';

  @override
  String get companyPaymentsPageScope =>
      'Receipt matching uses this company\'s invoice claims across all months and pages. Browsing below is month-scoped. Missing or inconsistent claims cannot be confirmed.';

  @override
  String get companyPaymentsPayoutHelp =>
      'Mark each assigned technician paid separately. The job is paid out only when every assigned technician is paid. This does not change lifecycle or company receipt.';

  @override
  String get companyPaymentsPayouts => 'Technician payouts';

  @override
  String get companyPaymentsPreview => 'Preview matches';

  @override
  String get companyPaymentsPreviewHelp =>
      'Select up to 5 matched receipts, then confirm. Duplicate, ambiguous and unfinished rows cannot be selected.';

  @override
  String get companyPaymentsReceiptOnly =>
      'Company receipts and technician payouts are separate. Confirming a receipt never pays a technician.';

  @override
  String get companyPaymentsReceived => 'Company receipt confirmed';

  @override
  String get companyPaymentsReference => 'Company receipt reference (optional)';

  @override
  String get companyPaymentsRetry => 'Try again';

  @override
  String get companyPaymentsSaving => 'Saving…';

  @override
  String get companyPaymentsSheet => 'Sheet';

  @override
  String get companyPaymentsTechPaid => 'Technician paid';

  @override
  String get companyPaymentsTechUnpaid => 'Technician unpaid';

  @override
  String get companyPaymentsTitle => 'Company Payments';

  @override
  String get companyPaymentsUnfinished =>
      'Not a completed installation — rejected';

  @override
  String get companyPaymentsUnmatched =>
      'No live job found through this company\'s invoice claim';

  @override
  String get companyPaymentsUpload => 'Upload received-payment Excel (.xlsx)';

  @override
  String get companyPaymentsWorkbook => 'Received-payment workbook';

  @override
  String get companyPaymentsWorkbookHelp =>
      'Choose the sheet, header row and invoice column. Only invoice numbers are imported; amounts and payout columns are ignored. Maximum 2,000 non-empty data rows and 5 MB; larger files are rejected, never truncated. Match and confirm 5 reference rows at a time.';

  @override
  String get customerInvoiceBankName => 'Bank name';

  @override
  String get customerInvoiceAddress => 'Customer address';

  @override
  String get customerInvoiceBuyerVatOptional =>
      'Customer VAT number (optional)';

  @override
  String get customerInvoiceCountryCode => 'Country code (2 letters)';

  @override
  String get customerInvoiceCreate => 'Create invoice';

  @override
  String get customerInvoiceDesign => 'Design invoice';

  @override
  String get customerInvoiceCustomerArabic => 'Customer name (Arabic)';

  @override
  String get customerInvoiceDescriptionArabic => 'Description (Arabic)';

  @override
  String get customerInvoiceEditDraft => 'Edit draft';

  @override
  String get customerInvoiceExtraServices => 'Extra services';

  @override
  String get customerInvoiceExtraServicesHint =>
      'Invoice customer extras such as brackets, extra pipes, tape and labour. Enter customer details or optionally select an existing job to prefill and link it; company installation payments are not included. Every PDF includes English and Arabic together.';

  @override
  String get customerInvoiceIban => 'IBAN';

  @override
  String get customerInvoiceJobOptionalHint =>
      'Enter customer details below, or select an existing job to prefill and link this invoice.';

  @override
  String get customerInvoiceLabour => 'Labour';

  @override
  String get customerInvoiceSelectJob => 'Select existing job / customer';

  @override
  String get customerInvoiceTermsArabic => 'Terms (Arabic)';

  @override
  String get customerInvoiceTermsEnglish => 'Terms (English)';

  @override
  String get customerInvoiceUnit => 'Unit';

  @override
  String get customerInvoicesTitle => 'Customer Invoices';

  @override
  String get sharedInstallSplitEvenly => 'Split whole units evenly';

  @override
  String get sharedInstallWholeUnitsHint =>
      'Choose each AC type and allocate whole units. An even split leaves any remainder for you to assign by agreement; no fractions or points.';

  @override
  String get companyPaymentsFirstCompanies => 'Back to first companies';

  @override
  String get companyPaymentsNextCompanies => 'Next 10 companies';

  @override
  String get companyPaymentsRecordedPayouts =>
      'Recorded payouts (latest timestamp per technician; not current paid state)';

  @override
  String get companyPaymentsArchivedPayouts => 'Archived payout records';

  @override
  String get companyPaymentsNoArchivedPayouts => 'No archived payout records.';

  @override
  String get companyPaymentsLoadingPayoutHistory => 'Loading payout history…';

  @override
  String get companyPaymentsLoadMorePayoutHistory => 'Load more payout history';

  @override
  String get companyPaymentsBatchRows => 'Workbook reference rows';

  @override
  String get companyPaymentsNextBatch => 'Match next 5 reference rows';

  @override
  String get companyPaymentsPreviousBatch => 'Match previous 5 reference rows';

  @override
  String get importPaymentSeparate =>
      'Job import does not confirm company receipts or technician payouts. Any source payment columns are kept as reference only. Reconcile receipts and record each technician\'s payout in Company Payments.';

  @override
  String get ingestHistoricalHint =>
      'Add past installation or maintenance jobs manually with their original date, or upload Excel using its mapped dates.';

  @override
  String get ingestHistoricalMode => 'Historical';

  @override
  String get ingestTodayHint =>
      'Enter today\'s installation or maintenance job, or upload the company\'s Excel.';

  @override
  String get ingestTodayMode => 'Today';

  @override
  String get whatsNewHistory => 'Release history';

  @override
  String get whatsNewLoadFailed =>
      'Couldn\'t open release notes. Try again from Settings.';

  @override
  String get importStagedMissingClientContact => 'Client contact is missing';

  @override
  String get customerInvoiceActions => 'Invoice actions';

  @override
  String get customerInvoiceAmountReceived => 'Total amount received to date';

  @override
  String get customerInvoiceBadDebt => 'Write off as bad debt';

  @override
  String customerInvoiceBadDebtAmount(String amount) {
    return 'Written-off amount: $amount';
  }

  @override
  String customerInvoiceBadDebtDate(String date) {
    return 'Written off on $date';
  }

  @override
  String get customerInvoiceBadDebtReason => 'Write-off reason';

  @override
  String get customerInvoiceBadDebtSaved => 'Remaining balance written off.';

  @override
  String get customerInvoiceInvalidPaymentAmount =>
      'Enter a valid amount. A partial payment must be greater than 0 and less than the invoice total.';

  @override
  String get customerInvoiceIssuerRequired =>
      'Select the roster technician who requested this invoice.';

  @override
  String get customerInvoiceIssuerTechnician =>
      'Technician requesting this invoice';

  @override
  String customerInvoiceJobDate(String date) {
    return 'Job date: $date';
  }

  @override
  String customerInvoiceJobReference(String reference) {
    return 'Job ref $reference';
  }

  @override
  String customerInvoiceJobSourceInvoice(String invoiceNumber) {
    return 'Source company invoice: $invoiceNumber';
  }

  @override
  String customerInvoiceJobTechnicians(String names) {
    return 'Assigned technicians: $names';
  }

  @override
  String get customerInvoiceMarkPaid => 'Mark paid';

  @override
  String get customerInvoiceMarkUnpaid => 'Mark unpaid';

  @override
  String get customerInvoicePaymentBadDebt => 'Bad debt';

  @override
  String get customerInvoicePaymentNoHistory =>
      'Changing payment status replaces the current total received. No payment history is stored, and invoice payments do not update Money.';

  @override
  String get customerInvoicePaymentPaid => 'Paid';

  @override
  String get customerInvoicePaymentPartial => 'Partially paid';

  @override
  String get customerInvoicePaymentState => 'Payment status';

  @override
  String get customerInvoicePaymentUnpaid => 'Unpaid';

  @override
  String get customerInvoicePaymentUpdated => 'Invoice payment status updated.';

  @override
  String get customerInvoiceSetPartial => 'Set partial payment';

  @override
  String get customerInvoiceUnlinkJob => 'Remove job link';

  @override
  String get importColumnExamples => 'Examples from rows';

  @override
  String get importColumnNoExamples =>
      'No non-empty sample cells found in the preview rows.';

  @override
  String get importMappingContinue => 'Preview rows';

  @override
  String get customerInvoiceBadDebtReasonRequired =>
      'Enter a write-off reason.';

  @override
  String get customerInvoiceInvalidWriteOffAmount =>
      'Enter an amount received of 0 or more and less than the invoice total.';

  @override
  String get customerInvoiceLinkJob => 'Link or change linked job';

  @override
  String get importRowIssueFormulaReview =>
      'Mapped value is a formula or spreadsheet error. Replace it with a reviewed fixed value before import.';

  @override
  String get importRowIssueRepeatedHeader =>
      'This row repeats the detected column headers and is blocked from import.';

  @override
  String importScanEmptySheets(int count) {
    return '$count empty worksheet(s) found; no records will be imported from them.';
  }

  @override
  String importScanFormulaCells(int count) {
    return '$count formula/error cell(s) found in this worksheet. Mapped formula cells are blocked for review.';
  }

  @override
  String importScanNoHeaderSheets(int count) {
    return '$count worksheet(s) with content have no detected header and are excluded from import. Review them in the source workbook.';
  }

  @override
  String importScanRepeatedHeaders(int count) {
    return '$count repeated header row(s) detected and blocked for review.';
  }

  @override
  String get importScanVisibilityUnavailable =>
      'This reader cannot identify hidden sheets, rows, or columns. Check the original workbook before importing.';

  @override
  String get importRowIssueUnmappedExtraValues =>
      'This row has values outside the detected headers. Review its column alignment before import.';

  @override
  String importScanEmptySheetNames(String names) {
    return 'Empty sheets: $names';
  }

  @override
  String importScanExtraValues(int count) {
    return '$count row(s) have values beyond the detected headers and are blocked for review.';
  }

  @override
  String importScanNoHeaderSheetNames(String names) {
    return 'Sheets needing header review: $names';
  }
}
