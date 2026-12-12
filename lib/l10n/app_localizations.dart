import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_en.dart';
import 'app_localizations_ur.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('en'),
    Locale('ur'),
  ];

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @aboutUs.
  ///
  /// In en, this message translates to:
  /// **'About Us'**
  String get aboutUs;

  /// No description provided for @acInstallations.
  ///
  /// In en, this message translates to:
  /// **'AC Installations'**
  String get acInstallations;

  /// No description provided for @acUnits.
  ///
  /// In en, this message translates to:
  /// **'AC Units'**
  String get acUnits;

  /// No description provided for @accepted.
  ///
  /// In en, this message translates to:
  /// **'Accepted'**
  String get accepted;

  /// No description provided for @activate.
  ///
  /// In en, this message translates to:
  /// **'Activate'**
  String get activate;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addCompany.
  ///
  /// In en, this message translates to:
  /// **'Add Company'**
  String get addCompany;

  /// No description provided for @addEarning.
  ///
  /// In en, this message translates to:
  /// **'Add Earning'**
  String get addEarning;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @addFirstEntry.
  ///
  /// In en, this message translates to:
  /// **'Add your first IN or OUT above'**
  String get addFirstEntry;

  /// No description provided for @addServiceFirst.
  ///
  /// In en, this message translates to:
  /// **'Add at least one AC service before submitting.'**
  String get addServiceFirst;

  /// No description provided for @addTechnician.
  ///
  /// In en, this message translates to:
  /// **'Add Technician'**
  String get addTechnician;

  /// No description provided for @addUnit.
  ///
  /// In en, this message translates to:
  /// **'Add Unit'**
  String get addUnit;

  /// No description provided for @additionalCharges.
  ///
  /// In en, this message translates to:
  /// **'Additional Charges'**
  String get additionalCharges;

  /// No description provided for @all.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No description provided for @allJobs.
  ///
  /// In en, this message translates to:
  /// **'All Jobs'**
  String get allJobs;

  /// No description provided for @allTechs.
  ///
  /// In en, this message translates to:
  /// **'All Technicians'**
  String get allTechs;

  /// No description provided for @amountSar.
  ///
  /// In en, this message translates to:
  /// **'Amount (SAR)'**
  String get amountSar;

  /// No description provided for @appName.
  ///
  /// In en, this message translates to:
  /// **'AC Techs'**
  String get appName;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get approved;

  /// No description provided for @april.
  ///
  /// In en, this message translates to:
  /// **'April'**
  String get april;

  /// No description provided for @arabic.
  ///
  /// In en, this message translates to:
  /// **'العربية'**
  String get arabic;

  /// No description provided for @assigned.
  ///
  /// In en, this message translates to:
  /// **'Assigned'**
  String get assigned;

  /// No description provided for @august.
  ///
  /// In en, this message translates to:
  /// **'August'**
  String get august;

  /// No description provided for @authBackToSignIn.
  ///
  /// In en, this message translates to:
  /// **'Back to sign in'**
  String get authBackToSignIn;

  /// No description provided for @authConfirmPasswordRequired.
  ///
  /// In en, this message translates to:
  /// **'Re-enter your password'**
  String get authConfirmPasswordRequired;

  /// No description provided for @authCreateAccount.
  ///
  /// In en, this message translates to:
  /// **'Create account'**
  String get authCreateAccount;

  /// No description provided for @authForgotBody.
  ///
  /// In en, this message translates to:
  /// **'Enter the email you signed up with and we\'ll send you a link to set a new password.'**
  String get authForgotBody;

  /// No description provided for @authForgotPasswordLink.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPasswordLink;

  /// No description provided for @authForgotTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset your password'**
  String get authForgotTitle;

  /// No description provided for @authHaveAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get authHaveAccountPrompt;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to manage your jobs, invoices and daily money.'**
  String get authLoginSubtitle;

  /// No description provided for @authNoAccountPrompt.
  ///
  /// In en, this message translates to:
  /// **'New to AC Techs?'**
  String get authNoAccountPrompt;

  /// No description provided for @authNotVerifiedYet.
  ///
  /// In en, this message translates to:
  /// **'Your email isn\'t verified yet. Open the link we sent, then try again.'**
  String get authNotVerifiedYet;

  /// No description provided for @authRegisterSubtitle.
  ///
  /// In en, this message translates to:
  /// **'One private account for your jobs, technicians and invoices. Only you can see your data.'**
  String get authRegisterSubtitle;

  /// No description provided for @authRegisterTitle.
  ///
  /// In en, this message translates to:
  /// **'Create your account'**
  String get authRegisterTitle;

  /// No description provided for @authResendIn.
  ///
  /// In en, this message translates to:
  /// **'Resend in {seconds}s'**
  String authResendIn(int seconds);

  /// No description provided for @authResendVerification.
  ///
  /// In en, this message translates to:
  /// **'Resend verification email'**
  String get authResendVerification;

  /// No description provided for @authResetSendAgain.
  ///
  /// In en, this message translates to:
  /// **'Didn\'t get it? Send again'**
  String get authResetSendAgain;

  /// No description provided for @authSendResetLink.
  ///
  /// In en, this message translates to:
  /// **'Send reset link'**
  String get authSendResetLink;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authTermsNote.
  ///
  /// In en, this message translates to:
  /// **'By creating an account, you agree to our Privacy Policy.'**
  String get authTermsNote;

  /// No description provided for @authUseDifferentAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign out and use a different email'**
  String get authUseDifferentAccount;

  /// No description provided for @authVerificationSent.
  ///
  /// In en, this message translates to:
  /// **'A new verification email was sent to {email}.'**
  String authVerificationSent(String email);

  /// No description provided for @authVerifiedButton.
  ///
  /// In en, this message translates to:
  /// **'I\'ve verified my email'**
  String get authVerifiedButton;

  /// No description provided for @authVerifyAutoCheck.
  ///
  /// In en, this message translates to:
  /// **'We\'ll continue automatically once your email is verified.'**
  String get authVerifyAutoCheck;

  /// No description provided for @authVerifyBody.
  ///
  /// In en, this message translates to:
  /// **'We sent a verification link to {email}. Open the link to activate your account, then come back here.'**
  String authVerifyBody(String email);

  /// No description provided for @authVerifySpamHint.
  ///
  /// In en, this message translates to:
  /// **'Can\'t find it? Check your Spam or Junk folder.'**
  String get authVerifySpamHint;

  /// No description provided for @authVerifyTitle.
  ///
  /// In en, this message translates to:
  /// **'Verify your email'**
  String get authVerifyTitle;

  /// No description provided for @billingAddItem.
  ///
  /// In en, this message translates to:
  /// **'Add item'**
  String get billingAddItem;

  /// No description provided for @billingAmountPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get billingAmountPaid;

  /// No description provided for @billingBalanceDue.
  ///
  /// In en, this message translates to:
  /// **'Balance due'**
  String get billingBalanceDue;

  /// No description provided for @billingCustomerNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Customer name'**
  String get billingCustomerNameLabel;

  /// No description provided for @billingCustomerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the customer name.'**
  String get billingCustomerNameRequired;

  /// No description provided for @billingCustomerSection.
  ///
  /// In en, this message translates to:
  /// **'Customer'**
  String get billingCustomerSection;

  /// No description provided for @billingDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'AC Techs is not a ZATCA-certified e-invoicing solution. Documents are Phase 1 level output; VAT registration status and rates remain your responsibility.'**
  String get billingDisclaimer;

  /// No description provided for @billingDiscountTotal.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get billingDiscountTotal;

  /// No description provided for @billingDraftSaved.
  ///
  /// In en, this message translates to:
  /// **'Draft saved'**
  String get billingDraftSaved;

  /// No description provided for @billingEmptyTitle.
  ///
  /// In en, this message translates to:
  /// **'No documents yet'**
  String get billingEmptyTitle;

  /// No description provided for @billingIntakeSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search name, phone or invoice number'**
  String get billingIntakeSearchHint;

  /// No description provided for @billingIssue.
  ///
  /// In en, this message translates to:
  /// **'Issue'**
  String get billingIssue;

  /// No description provided for @billingIssueDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Issue date'**
  String get billingIssueDateLabel;

  /// No description provided for @billingIssuedMessage.
  ///
  /// In en, this message translates to:
  /// **'Document issued'**
  String get billingIssuedMessage;

  /// No description provided for @billingItemDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get billingItemDescription;

  /// No description provided for @billingItemDiscount.
  ///
  /// In en, this message translates to:
  /// **'Discount'**
  String get billingItemDiscount;

  /// No description provided for @billingItemQuantity.
  ///
  /// In en, this message translates to:
  /// **'Qty'**
  String get billingItemQuantity;

  /// No description provided for @billingItemUnitPrice.
  ///
  /// In en, this message translates to:
  /// **'Unit price'**
  String get billingItemUnitPrice;

  /// No description provided for @billingItemVatRate.
  ///
  /// In en, this message translates to:
  /// **'VAT %'**
  String get billingItemVatRate;

  /// No description provided for @billingItemsInvalid.
  ///
  /// In en, this message translates to:
  /// **'Check the item quantities and amounts.'**
  String get billingItemsInvalid;

  /// No description provided for @billingPreviewInvoice.
  ///
  /// In en, this message translates to:
  /// **'Preview invoice'**
  String get billingPreviewInvoice;

  /// No description provided for @billingPreviewLoading.
  ///
  /// In en, this message translates to:
  /// **'Rendering invoice preview…'**
  String get billingPreviewLoading;

  /// No description provided for @billingItemsSection.
  ///
  /// In en, this message translates to:
  /// **'Items'**
  String get billingItemsSection;

  /// No description provided for @billingKindCashReceipt.
  ///
  /// In en, this message translates to:
  /// **'Cash receipt'**
  String get billingKindCashReceipt;

  /// No description provided for @billingKindCreditNote.
  ///
  /// In en, this message translates to:
  /// **'Credit note'**
  String get billingKindCreditNote;

  /// No description provided for @billingKindDebitNote.
  ///
  /// In en, this message translates to:
  /// **'Debit note'**
  String get billingKindDebitNote;

  /// No description provided for @billingKindNonVatInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice (non-VAT)'**
  String get billingKindNonVatInvoice;

  /// No description provided for @billingKindSimplifiedInvoice.
  ///
  /// In en, this message translates to:
  /// **'Simplified invoice'**
  String get billingKindSimplifiedInvoice;

  /// No description provided for @billingKindTaxInvoice.
  ///
  /// In en, this message translates to:
  /// **'Tax invoice'**
  String get billingKindTaxInvoice;

  /// No description provided for @billingNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No documents match these filters'**
  String get billingNoMatches;

  /// No description provided for @billingNotFound.
  ///
  /// In en, this message translates to:
  /// **'This document does not exist or was removed.'**
  String get billingNotFound;

  /// No description provided for @billingNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get billingNoteLabel;

  /// No description provided for @billingOpenInvoiceProfile.
  ///
  /// In en, this message translates to:
  /// **'Open invoice profile'**
  String get billingOpenInvoiceProfile;

  /// No description provided for @billingQrTitle.
  ///
  /// In en, this message translates to:
  /// **'ZATCA QR code'**
  String get billingQrTitle;

  /// No description provided for @billingReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason'**
  String get billingReasonLabel;

  /// No description provided for @billingRemoveItem.
  ///
  /// In en, this message translates to:
  /// **'Remove item'**
  String get billingRemoveItem;

  /// No description provided for @billingSaveDraft.
  ///
  /// In en, this message translates to:
  /// **'Save draft'**
  String get billingSaveDraft;

  /// No description provided for @billingSellerSection.
  ///
  /// In en, this message translates to:
  /// **'Seller'**
  String get billingSellerSection;

  /// No description provided for @billingSetupAddressSection.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get billingSetupAddressSection;

  /// No description provided for @billingSetupBuildingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 4 digits'**
  String get billingSetupBuildingInvalid;

  /// No description provided for @billingSetupBuildingLabel.
  ///
  /// In en, this message translates to:
  /// **'Building number'**
  String get billingSetupBuildingLabel;

  /// No description provided for @billingSetupBusinessNameArLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name (Arabic)'**
  String get billingSetupBusinessNameArLabel;

  /// No description provided for @billingSetupBusinessNameEnLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name (English)'**
  String get billingSetupBusinessNameEnLabel;

  /// No description provided for @billingSetupBusinessNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the business name'**
  String get billingSetupBusinessNameRequired;

  /// No description provided for @billingSetupBusinessSection.
  ///
  /// In en, this message translates to:
  /// **'Business'**
  String get billingSetupBusinessSection;

  /// No description provided for @billingSetupCityArLabel.
  ///
  /// In en, this message translates to:
  /// **'City (Arabic)'**
  String get billingSetupCityArLabel;

  /// No description provided for @billingSetupCityLabel.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get billingSetupCityLabel;

  /// No description provided for @billingSetupContactSection.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get billingSetupContactSection;

  /// No description provided for @billingSetupCrNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'CR number'**
  String get billingSetupCrNumberLabel;

  /// No description provided for @billingSetupCrValue.
  ///
  /// In en, this message translates to:
  /// **'CR {number}'**
  String billingSetupCrValue(String number);

  /// No description provided for @billingSetupDistrictArLabel.
  ///
  /// In en, this message translates to:
  /// **'District (Arabic)'**
  String get billingSetupDistrictArLabel;

  /// No description provided for @billingSetupDistrictLabel.
  ///
  /// In en, this message translates to:
  /// **'District'**
  String get billingSetupDistrictLabel;

  /// No description provided for @billingSetupFooterArLabel.
  ///
  /// In en, this message translates to:
  /// **'Footer (Arabic)'**
  String get billingSetupFooterArLabel;

  /// No description provided for @billingSetupFooterEnLabel.
  ///
  /// In en, this message translates to:
  /// **'Footer (English)'**
  String get billingSetupFooterEnLabel;

  /// No description provided for @billingSetupFooterSection.
  ///
  /// In en, this message translates to:
  /// **'Invoice footer'**
  String get billingSetupFooterSection;

  /// No description provided for @billingSetupInvoicePrefixLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice prefix'**
  String get billingSetupInvoicePrefixLabel;

  /// No description provided for @billingSetupLogoNote.
  ///
  /// In en, this message translates to:
  /// **'The invoice logo comes from your business branding in Settings. Cloud logo uploads aren\'t available on the current plan.'**
  String get billingSetupLogoNote;

  /// No description provided for @billingSetupNextNumberInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 1 or more'**
  String get billingSetupNextNumberInvalid;

  /// No description provided for @billingSetupNextNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Next number'**
  String get billingSetupNextNumberLabel;

  /// No description provided for @billingSetupNumberingHint.
  ///
  /// In en, this message translates to:
  /// **'Numbers are issued in order without gaps. Lowering a next number can create duplicates.'**
  String get billingSetupNumberingHint;

  /// No description provided for @billingSetupNumberingSection.
  ///
  /// In en, this message translates to:
  /// **'Document numbering'**
  String get billingSetupNumberingSection;

  /// No description provided for @billingSetupPostalInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 5 digits'**
  String get billingSetupPostalInvalid;

  /// No description provided for @billingSetupPostalLabel.
  ///
  /// In en, this message translates to:
  /// **'Postal code'**
  String get billingSetupPostalLabel;

  /// No description provided for @billingSetupPrefixRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a prefix'**
  String get billingSetupPrefixRequired;

  /// No description provided for @billingSetupPreviewNextInvoice.
  ///
  /// In en, this message translates to:
  /// **'Next invoice: {number}'**
  String billingSetupPreviewNextInvoice(String number);

  /// No description provided for @billingSetupPreviewSection.
  ///
  /// In en, this message translates to:
  /// **'Header preview'**
  String get billingSetupPreviewSection;

  /// No description provided for @billingSetupProfileSaved.
  ///
  /// In en, this message translates to:
  /// **'Invoice profile saved'**
  String get billingSetupProfileSaved;

  /// No description provided for @billingSetupProfileTitle.
  ///
  /// In en, this message translates to:
  /// **'Invoice profile'**
  String get billingSetupProfileTitle;

  /// No description provided for @billingSetupStreetArLabel.
  ///
  /// In en, this message translates to:
  /// **'Street (Arabic)'**
  String get billingSetupStreetArLabel;

  /// No description provided for @billingSetupStreetLabel.
  ///
  /// In en, this message translates to:
  /// **'Street'**
  String get billingSetupStreetLabel;

  /// No description provided for @billingSetupVatInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter 15 digits that start and end with 3'**
  String get billingSetupVatInvalid;

  /// No description provided for @billingSetupVatNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'VAT number'**
  String get billingSetupVatNumberLabel;

  /// No description provided for @billingSetupVatRateInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a rate between 0 and 100'**
  String get billingSetupVatRateInvalid;

  /// No description provided for @billingSetupVatRateLabel.
  ///
  /// In en, this message translates to:
  /// **'Default VAT rate (%)'**
  String get billingSetupVatRateLabel;

  /// No description provided for @billingSetupVatRegistered.
  ///
  /// In en, this message translates to:
  /// **'VAT registered'**
  String get billingSetupVatRegistered;

  /// No description provided for @billingSetupVatRegisteredHint.
  ///
  /// In en, this message translates to:
  /// **'Issue tax invoices with VAT applied'**
  String get billingSetupVatRegisteredHint;

  /// No description provided for @billingSetupVatSection.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get billingSetupVatSection;

  /// No description provided for @billingSetupVatValue.
  ///
  /// In en, this message translates to:
  /// **'VAT {number}'**
  String billingSetupVatValue(String number);

  /// No description provided for @billingShareImage.
  ///
  /// In en, this message translates to:
  /// **'Share HD image'**
  String get billingShareImage;

  /// No description provided for @billingSharePdf.
  ///
  /// In en, this message translates to:
  /// **'Share PDF'**
  String get billingSharePdf;

  /// No description provided for @billingStatusDraft.
  ///
  /// In en, this message translates to:
  /// **'Draft'**
  String get billingStatusDraft;

  /// No description provided for @billingStatusIssued.
  ///
  /// In en, this message translates to:
  /// **'Issued'**
  String get billingStatusIssued;

  /// No description provided for @billingSubtotal.
  ///
  /// In en, this message translates to:
  /// **'Subtotal'**
  String get billingSubtotal;

  /// No description provided for @billingSupplyDateLabel.
  ///
  /// In en, this message translates to:
  /// **'Supply date'**
  String get billingSupplyDateLabel;

  /// No description provided for @billingTaxableAmount.
  ///
  /// In en, this message translates to:
  /// **'Taxable amount'**
  String get billingTaxableAmount;

  /// No description provided for @billingTitle.
  ///
  /// In en, this message translates to:
  /// **'Billing'**
  String get billingTitle;

  /// No description provided for @billingVatAmount.
  ///
  /// In en, this message translates to:
  /// **'VAT'**
  String get billingVatAmount;

  /// No description provided for @billingVatNumber.
  ///
  /// In en, this message translates to:
  /// **'VAT number'**
  String get billingVatNumber;

  /// No description provided for @billingVatProfileBody.
  ///
  /// In en, this message translates to:
  /// **'Tax and simplified invoices need a valid VAT number in your invoice profile before they can be issued.'**
  String get billingVatProfileBody;

  /// No description provided for @billingWalkInCustomer.
  ///
  /// In en, this message translates to:
  /// **'Walk-in customer'**
  String get billingWalkInCustomer;

  /// No description provided for @bracketLabel.
  ///
  /// In en, this message translates to:
  /// **'Bracket'**
  String get bracketLabel;

  /// No description provided for @brackets.
  ///
  /// In en, this message translates to:
  /// **'Brackets'**
  String get brackets;

  /// No description provided for @call.
  ///
  /// In en, this message translates to:
  /// **'Call'**
  String get call;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @cancelled.
  ///
  /// In en, this message translates to:
  /// **'Cancelled'**
  String get cancelled;

  /// No description provided for @capsLockWarning.
  ///
  /// In en, this message translates to:
  /// **'Caps Lock is on. Passwords are case-sensitive.'**
  String get capsLockWarning;

  /// No description provided for @cassette.
  ///
  /// In en, this message translates to:
  /// **'Cassette'**
  String get cassette;

  /// No description provided for @catBreadRoti.
  ///
  /// In en, this message translates to:
  /// **'Bread/Roti'**
  String get catBreadRoti;

  /// No description provided for @catCassetteAc.
  ///
  /// In en, this message translates to:
  /// **'Cassette AC'**
  String get catCassetteAc;

  /// No description provided for @catChicken.
  ///
  /// In en, this message translates to:
  /// **'Chicken'**
  String get catChicken;

  /// No description provided for @catCookingOil.
  ///
  /// In en, this message translates to:
  /// **'Cooking Oil'**
  String get catCookingOil;

  /// No description provided for @catDuctAc.
  ///
  /// In en, this message translates to:
  /// **'Duct AC'**
  String get catDuctAc;

  /// No description provided for @catFood.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get catFood;

  /// No description provided for @catFreestandingAc.
  ///
  /// In en, this message translates to:
  /// **'Freestanding AC'**
  String get catFreestandingAc;

  /// No description provided for @catGas.
  ///
  /// In en, this message translates to:
  /// **'Gas'**
  String get catGas;

  /// No description provided for @catHouseRent.
  ///
  /// In en, this message translates to:
  /// **'House Rent'**
  String get catHouseRent;

  /// No description provided for @catInstalledBracket.
  ///
  /// In en, this message translates to:
  /// **'Installed Bracket'**
  String get catInstalledBracket;

  /// No description provided for @catInstalledExtraPipe.
  ///
  /// In en, this message translates to:
  /// **'Installed Extra Pipe'**
  String get catInstalledExtraPipe;

  /// No description provided for @catInsulation.
  ///
  /// In en, this message translates to:
  /// **'Insulation'**
  String get catInsulation;

  /// No description provided for @catMeat.
  ///
  /// In en, this message translates to:
  /// **'Meat'**
  String get catMeat;

  /// No description provided for @catMilk.
  ///
  /// In en, this message translates to:
  /// **'Milk'**
  String get catMilk;

  /// No description provided for @catOldAcInstallation.
  ///
  /// In en, this message translates to:
  /// **'Old AC Installation'**
  String get catOldAcInstallation;

  /// No description provided for @catOldAcRemoval.
  ///
  /// In en, this message translates to:
  /// **'Old AC Removal'**
  String get catOldAcRemoval;

  /// No description provided for @catOther.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get catOther;

  /// No description provided for @catOtherConsumables.
  ///
  /// In en, this message translates to:
  /// **'Other Consumables'**
  String get catOtherConsumables;

  /// No description provided for @catOtherGroceries.
  ///
  /// In en, this message translates to:
  /// **'Other Groceries'**
  String get catOtherGroceries;

  /// No description provided for @catPetrol.
  ///
  /// In en, this message translates to:
  /// **'Petrol'**
  String get catPetrol;

  /// No description provided for @catPipes.
  ///
  /// In en, this message translates to:
  /// **'Pipes'**
  String get catPipes;

  /// No description provided for @catRice.
  ///
  /// In en, this message translates to:
  /// **'Rice'**
  String get catRice;

  /// No description provided for @catSoldOldAc.
  ///
  /// In en, this message translates to:
  /// **'Sold Old AC'**
  String get catSoldOldAc;

  /// No description provided for @catSoldScrap.
  ///
  /// In en, this message translates to:
  /// **'Sold Scrap'**
  String get catSoldScrap;

  /// No description provided for @catSpices.
  ///
  /// In en, this message translates to:
  /// **'Spices'**
  String get catSpices;

  /// No description provided for @catSplitAc.
  ///
  /// In en, this message translates to:
  /// **'Split AC'**
  String get catSplitAc;

  /// No description provided for @catSugar.
  ///
  /// In en, this message translates to:
  /// **'Sugar'**
  String get catSugar;

  /// No description provided for @catTape.
  ///
  /// In en, this message translates to:
  /// **'Tape'**
  String get catTape;

  /// No description provided for @catTea.
  ///
  /// In en, this message translates to:
  /// **'Tea'**
  String get catTea;

  /// No description provided for @catTools.
  ///
  /// In en, this message translates to:
  /// **'Tools'**
  String get catTools;

  /// No description provided for @catUninstallOldAc.
  ///
  /// In en, this message translates to:
  /// **'Uninstallation (Old AC)'**
  String get catUninstallOldAc;

  /// No description provided for @catVegetables.
  ///
  /// In en, this message translates to:
  /// **'Vegetables'**
  String get catVegetables;

  /// No description provided for @catWindowAc.
  ///
  /// In en, this message translates to:
  /// **'Window AC'**
  String get catWindowAc;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @changePassword.
  ///
  /// In en, this message translates to:
  /// **'Change Password'**
  String get changePassword;

  /// No description provided for @clearFilters.
  ///
  /// In en, this message translates to:
  /// **'Clear Filters'**
  String get clearFilters;

  /// No description provided for @client.
  ///
  /// In en, this message translates to:
  /// **'Client'**
  String get client;

  /// No description provided for @clientContact.
  ///
  /// In en, this message translates to:
  /// **'Client Contact'**
  String get clientContact;

  /// No description provided for @clientName.
  ///
  /// In en, this message translates to:
  /// **'Client Name'**
  String get clientName;

  /// No description provided for @clientPhone.
  ///
  /// In en, this message translates to:
  /// **'Client Phone Number'**
  String get clientPhone;

  /// No description provided for @closed.
  ///
  /// In en, this message translates to:
  /// **'Closed'**
  String get closed;

  /// No description provided for @companies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get companies;

  /// No description provided for @companiesDayInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a day from 1 to 31'**
  String get companiesDayInvalid;

  /// No description provided for @companiesEmpty.
  ///
  /// In en, this message translates to:
  /// **'No companies yet'**
  String get companiesEmpty;

  /// No description provided for @companiesEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Add the companies whose invoices you install for.'**
  String get companiesEmptyHint;

  /// No description provided for @companiesNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a company name'**
  String get companiesNameRequired;

  /// No description provided for @companiesNoMatch.
  ///
  /// In en, this message translates to:
  /// **'No companies match your search'**
  String get companiesNoMatch;

  /// No description provided for @company.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get company;

  /// No description provided for @companyActivated.
  ///
  /// In en, this message translates to:
  /// **'Company activated'**
  String get companyActivated;

  /// No description provided for @companyCreated.
  ///
  /// In en, this message translates to:
  /// **'Company created successfully!'**
  String get companyCreated;

  /// No description provided for @companyDeactivated.
  ///
  /// In en, this message translates to:
  /// **'Company deactivated'**
  String get companyDeactivated;

  /// No description provided for @companyFieldLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load companies'**
  String get companyFieldLoadError;

  /// No description provided for @companyLogo.
  ///
  /// In en, this message translates to:
  /// **'Company Logo'**
  String get companyLogo;

  /// No description provided for @companyName.
  ///
  /// In en, this message translates to:
  /// **'Company Name'**
  String get companyName;

  /// No description provided for @companyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Company updated successfully!'**
  String get companyUpdated;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm password'**
  String get confirmPassword;

  /// No description provided for @contactLabel.
  ///
  /// In en, this message translates to:
  /// **'Contact'**
  String get contactLabel;

  /// No description provided for @copyDetails.
  ///
  /// In en, this message translates to:
  /// **'Copy details'**
  String get copyDetails;

  /// No description provided for @couldNotExport.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the export file. Please try again.'**
  String get couldNotExport;

  /// No description provided for @currentBuild.
  ///
  /// In en, this message translates to:
  /// **'Current build'**
  String get currentBuild;

  /// No description provided for @dangerZone.
  ///
  /// In en, this message translates to:
  /// **'Danger Zone'**
  String get dangerZone;

  /// No description provided for @dashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get dashboard;

  /// No description provided for @date.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get date;

  /// No description provided for @deactivate.
  ///
  /// In en, this message translates to:
  /// **'Deactivate'**
  String get deactivate;

  /// No description provided for @december.
  ///
  /// In en, this message translates to:
  /// **'December'**
  String get december;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @deleteInstallRecord.
  ///
  /// In en, this message translates to:
  /// **'Delete installation record?'**
  String get deleteInstallRecord;

  /// No description provided for @deleteWarning.
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get deleteWarning;

  /// No description provided for @deliveryCharge.
  ///
  /// In en, this message translates to:
  /// **'Delivery Charge'**
  String get deliveryCharge;

  /// No description provided for @deliveryLabel.
  ///
  /// In en, this message translates to:
  /// **'Delivery'**
  String get deliveryLabel;

  /// No description provided for @detailsCopied.
  ///
  /// In en, this message translates to:
  /// **'Job details copied.'**
  String get detailsCopied;

  /// No description provided for @discardChangesMessage.
  ///
  /// In en, this message translates to:
  /// **'You have unsaved changes. Leave this page and lose them?'**
  String get discardChangesMessage;

  /// No description provided for @discardChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard changes?'**
  String get discardChangesTitle;

  /// No description provided for @earned.
  ///
  /// In en, this message translates to:
  /// **'IN'**
  String get earned;

  /// No description provided for @earningsBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Earnings Breakdown'**
  String get earningsBreakdown;

  /// No description provided for @earningsIn.
  ///
  /// In en, this message translates to:
  /// **'Earnings (IN)'**
  String get earningsIn;

  /// No description provided for @editCompany.
  ///
  /// In en, this message translates to:
  /// **'Edit Company'**
  String get editCompany;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit Entry'**
  String get editEntry;

  /// No description provided for @editJob.
  ///
  /// In en, this message translates to:
  /// **'Edit Job'**
  String get editJob;

  /// No description provided for @editTechnician.
  ///
  /// In en, this message translates to:
  /// **'Edit Technician'**
  String get editTechnician;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @enterAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount.'**
  String get enterAmount;

  /// No description provided for @enterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get enterEmail;

  /// No description provided for @enterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get enterPassword;

  /// No description provided for @enterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid positive amount.'**
  String get enterValidAmount;

  /// No description provided for @enterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get enterValidEmail;

  /// No description provided for @enterValidQuantity.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid quantity.'**
  String get enterValidQuantity;

  /// No description provided for @entriesSaved.
  ///
  /// In en, this message translates to:
  /// **'Entries saved successfully.'**
  String get entriesSaved;

  /// No description provided for @entryDeleted.
  ///
  /// In en, this message translates to:
  /// **'Entry deleted successfully.'**
  String get entryDeleted;

  /// No description provided for @entryUpdated.
  ///
  /// In en, this message translates to:
  /// **'Entry updated successfully.'**
  String get entryUpdated;

  /// No description provided for @expenseNote.
  ///
  /// In en, this message translates to:
  /// **'Expense Note'**
  String get expenseNote;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @expensesBreakdown.
  ///
  /// In en, this message translates to:
  /// **'Expenses Breakdown'**
  String get expensesBreakdown;

  /// No description provided for @expensesOut.
  ///
  /// In en, this message translates to:
  /// **'Expenses (OUT)'**
  String get expensesOut;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @exportExcel.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get exportExcel;

  /// No description provided for @exportFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t create the export file. Please try again.'**
  String get exportFailed;

  /// No description provided for @exportPdf.
  ///
  /// In en, this message translates to:
  /// **'Export PDF'**
  String get exportPdf;

  /// No description provided for @exportToExcel.
  ///
  /// In en, this message translates to:
  /// **'Export to Excel'**
  String get exportToExcel;

  /// No description provided for @exportToPdf.
  ///
  /// In en, this message translates to:
  /// **'Export to PDF'**
  String get exportToPdf;

  /// No description provided for @february.
  ///
  /// In en, this message translates to:
  /// **'February'**
  String get february;

  /// No description provided for @filter.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter;

  /// No description provided for @freestandingAcLabel.
  ///
  /// In en, this message translates to:
  /// **'Freestanding AC'**
  String get freestandingAcLabel;

  /// No description provided for @from.
  ///
  /// In en, this message translates to:
  /// **'From'**
  String get from;

  /// No description provided for @history.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @homeExpenses.
  ///
  /// In en, this message translates to:
  /// **'Home Expenses'**
  String get homeExpenses;

  /// No description provided for @imageStorageInvalidImage.
  ///
  /// In en, this message translates to:
  /// **'This image format is not supported. Choose a PNG, JPEG, or another supported raster image.'**
  String get imageStorageInvalidImage;

  /// No description provided for @imageStorageProcessing.
  ///
  /// In en, this message translates to:
  /// **'Optimizing and uploading...'**
  String get imageStorageProcessing;

  /// No description provided for @importBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get importBack;

  /// No description provided for @importBatchLabel.
  ///
  /// In en, this message translates to:
  /// **'Batch {id}'**
  String importBatchLabel(String id);

  /// No description provided for @importBatchRolledBack.
  ///
  /// In en, this message translates to:
  /// **'Rolled back'**
  String get importBatchRolledBack;

  /// No description provided for @importBudgetChecked.
  ///
  /// In en, this message translates to:
  /// **'Checked {checked} invoice numbers for duplicates.'**
  String importBudgetChecked(String checked);

  /// No description provided for @importBudgetLarge.
  ///
  /// In en, this message translates to:
  /// **'This import uses about {count} writes. Large imports use a lot of the shared daily limit; consider splitting the file over several days.'**
  String importBudgetLarge(int count);

  /// No description provided for @importBudgetLargeTitle.
  ///
  /// In en, this message translates to:
  /// **'Large import'**
  String get importBudgetLargeTitle;

  /// No description provided for @importBudgetOk.
  ///
  /// In en, this message translates to:
  /// **'This import uses about {count} writes.'**
  String importBudgetOk(int count);

  /// No description provided for @importBudgetUnchecked.
  ///
  /// In en, this message translates to:
  /// **'{count} invoice numbers were not checked for duplicates; any that already exist are skipped while importing.'**
  String importBudgetUnchecked(int count);

  /// No description provided for @importCommitCancel.
  ///
  /// In en, this message translates to:
  /// **'Stop import'**
  String get importCommitCancel;

  /// No description provided for @importCommitCancelled.
  ///
  /// In en, this message translates to:
  /// **'Import stopped. {count} jobs were imported and can be rolled back.'**
  String importCommitCancelled(int count);

  /// No description provided for @importCommitCapReached.
  ///
  /// In en, this message translates to:
  /// **'Batch limit reached. {count} rows are left; import them as a new batch.'**
  String importCommitCapReached(int count);

  /// No description provided for @importCommitDone.
  ///
  /// In en, this message translates to:
  /// **'Imported {count} jobs'**
  String importCommitDone(int count);

  /// No description provided for @importCommitProgress.
  ///
  /// In en, this message translates to:
  /// **'Imported {done} of {total}'**
  String importCommitProgress(String done, int total);

  /// No description provided for @importCommitResume.
  ///
  /// In en, this message translates to:
  /// **'Continue import'**
  String get importCommitResume;

  /// No description provided for @importCommitSkippedDuplicates.
  ///
  /// In en, this message translates to:
  /// **'{count} skipped because the invoice already exists'**
  String importCommitSkippedDuplicates(int count);

  /// No description provided for @importData.
  ///
  /// In en, this message translates to:
  /// **'Import Data'**
  String get importData;

  /// No description provided for @importFieldAddress.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get importFieldAddress;

  /// No description provided for @importFieldBracketCount.
  ///
  /// In en, this message translates to:
  /// **'Bracket count'**
  String get importFieldBracketCount;

  /// No description provided for @importFieldCassetteUnits.
  ///
  /// In en, this message translates to:
  /// **'Cassette units'**
  String get importFieldCassetteUnits;

  /// No description provided for @importFieldClientContact.
  ///
  /// In en, this message translates to:
  /// **'Client phone'**
  String get importFieldClientContact;

  /// No description provided for @importFieldClientName.
  ///
  /// In en, this message translates to:
  /// **'Client name'**
  String get importFieldClientName;

  /// No description provided for @importFieldCompanyName.
  ///
  /// In en, this message translates to:
  /// **'Company name'**
  String get importFieldCompanyName;

  /// No description provided for @importFieldDate.
  ///
  /// In en, this message translates to:
  /// **'Date'**
  String get importFieldDate;

  /// No description provided for @importFieldDeliveryAmount.
  ///
  /// In en, this message translates to:
  /// **'Delivery amount'**
  String get importFieldDeliveryAmount;

  /// No description provided for @importFieldExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get importFieldExpenses;

  /// No description provided for @importFieldFreestandingUnits.
  ///
  /// In en, this message translates to:
  /// **'Freestanding units'**
  String get importFieldFreestandingUnits;

  /// No description provided for @importFieldInvoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice number'**
  String get importFieldInvoiceNumber;

  /// No description provided for @importFieldNote.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get importFieldNote;

  /// No description provided for @importFieldPaidAt.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get importFieldPaidAt;

  /// No description provided for @importFieldPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get importFieldPaymentStatus;

  /// No description provided for @importFieldSplitUnits.
  ///
  /// In en, this message translates to:
  /// **'Split units'**
  String get importFieldSplitUnits;

  /// No description provided for @importFieldStatus.
  ///
  /// In en, this message translates to:
  /// **'Job status'**
  String get importFieldStatus;

  /// No description provided for @importFieldTechnicianName.
  ///
  /// In en, this message translates to:
  /// **'Technician name'**
  String get importFieldTechnicianName;

  /// No description provided for @importFieldTechnicianPhone.
  ///
  /// In en, this message translates to:
  /// **'Technician phone'**
  String get importFieldTechnicianPhone;

  /// No description provided for @importFieldTotalUnits.
  ///
  /// In en, this message translates to:
  /// **'Total units'**
  String get importFieldTotalUnits;

  /// No description provided for @importFieldUninstallUnits.
  ///
  /// In en, this message translates to:
  /// **'Uninstall units'**
  String get importFieldUninstallUnits;

  /// No description provided for @importFieldWindowUnits.
  ///
  /// In en, this message translates to:
  /// **'Window units'**
  String get importFieldWindowUnits;

  /// No description provided for @importFileTooLarge.
  ///
  /// In en, this message translates to:
  /// **'This sheet is too large to import.'**
  String get importFileTooLarge;

  /// No description provided for @importIgnoreColumn.
  ///
  /// In en, this message translates to:
  /// **'Ignore this column'**
  String get importIgnoreColumn;

  /// No description provided for @importIssuesTitle.
  ///
  /// In en, this message translates to:
  /// **'Rows that need attention'**
  String get importIssuesTitle;

  /// No description provided for @importMapIssueDuplicateField.
  ///
  /// In en, this message translates to:
  /// **'{field} is mapped to more than one column'**
  String importMapIssueDuplicateField(String field);

  /// No description provided for @importMapIssueMissingRequired.
  ///
  /// In en, this message translates to:
  /// **'No column is mapped to {field}'**
  String importMapIssueMissingRequired(String field);

  /// No description provided for @importMapIssueMissingUnits.
  ///
  /// In en, this message translates to:
  /// **'Map at least one AC units column'**
  String get importMapIssueMissingUnits;

  /// No description provided for @importMappingHint.
  ///
  /// In en, this message translates to:
  /// **'Match each spreadsheet column to a job field. Invoice number, client contact, date, and at least one units column are required. Client name is optional.'**
  String get importMappingHint;

  /// No description provided for @importMoreIssues.
  ///
  /// In en, this message translates to:
  /// **'+{count} more rows'**
  String importMoreIssues(int count);

  /// No description provided for @importNext.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get importNext;

  /// No description provided for @importNothingToImport.
  ///
  /// In en, this message translates to:
  /// **'Nothing can be imported from this file. Fix the rows below and try again.'**
  String get importNothingToImport;

  /// No description provided for @importPresetApplied.
  ///
  /// In en, this message translates to:
  /// **'Saved layout \"{name}\" was applied'**
  String importPresetApplied(String name);

  /// No description provided for @importPresetNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Layout name'**
  String get importPresetNameLabel;

  /// No description provided for @importRecentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No imports yet'**
  String get importRecentEmpty;

  /// No description provided for @importRecentTitle.
  ///
  /// In en, this message translates to:
  /// **'Recent imports'**
  String get importRecentTitle;

  /// No description provided for @importReplaceFile.
  ///
  /// In en, this message translates to:
  /// **'Choose another file'**
  String get importReplaceFile;

  /// No description provided for @importResolutionConfirmCreate.
  ///
  /// In en, this message translates to:
  /// **'Create this technician'**
  String get importResolutionConfirmCreate;

  /// No description provided for @importResolutionContactLaterHint.
  ///
  /// In en, this message translates to:
  /// **'You can create this roster profile without a phone and add contact details later.'**
  String get importResolutionContactLaterHint;

  /// No description provided for @importResolutionRows.
  ///
  /// In en, this message translates to:
  /// **'{count} rows'**
  String importResolutionRows(int count);

  /// No description provided for @importResolutionUnassigned.
  ///
  /// In en, this message translates to:
  /// **'Import without a technician'**
  String get importResolutionUnassigned;

  /// No description provided for @importResolutionUseExisting.
  ///
  /// In en, this message translates to:
  /// **'Use existing technician'**
  String get importResolutionUseExisting;

  /// No description provided for @importRollbackAction.
  ///
  /// In en, this message translates to:
  /// **'Roll back'**
  String get importRollbackAction;

  /// No description provided for @importRollbackConfirm.
  ///
  /// In en, this message translates to:
  /// **'Delete the {count} jobs created by this import? This cannot be undone.'**
  String importRollbackConfirm(int count);

  /// No description provided for @importRollbackDone.
  ///
  /// In en, this message translates to:
  /// **'Import rolled back'**
  String get importRollbackDone;

  /// No description provided for @importRowIssueHijriDate.
  ///
  /// In en, this message translates to:
  /// **'Hijri dates are not supported; use Gregorian dates'**
  String get importRowIssueHijriDate;

  /// No description provided for @importRowIssueInvalidDate.
  ///
  /// In en, this message translates to:
  /// **'The date could not be read'**
  String get importRowIssueInvalidDate;

  /// No description provided for @importRowIssueAmbiguousDate.
  ///
  /// In en, this message translates to:
  /// **'This date has two possible day/month meanings. Review it before import.'**
  String get importRowIssueAmbiguousDate;

  /// No description provided for @importRowIssueInvalidNumber.
  ///
  /// In en, this message translates to:
  /// **'A number could not be read'**
  String get importRowIssueInvalidNumber;

  /// No description provided for @importRowIssueInvalidPhone.
  ///
  /// In en, this message translates to:
  /// **'The phone number is not a valid PK/SA mobile number'**
  String get importRowIssueInvalidPhone;

  /// No description provided for @importRowIssueMissingDate.
  ///
  /// In en, this message translates to:
  /// **'Date is missing'**
  String get importRowIssueMissingDate;

  /// No description provided for @importRowIssueUnknownPaymentStatus.
  ///
  /// In en, this message translates to:
  /// **'The payment text was not recognized'**
  String get importRowIssueUnknownPaymentStatus;

  /// No description provided for @importRowIssueUnknownStatus.
  ///
  /// In en, this message translates to:
  /// **'The status text was not recognized'**
  String get importRowIssueUnknownStatus;

  /// No description provided for @importRowNumber.
  ///
  /// In en, this message translates to:
  /// **'Row {row}'**
  String importRowNumber(int row);

  /// No description provided for @importRowsWillImport.
  ///
  /// In en, this message translates to:
  /// **'{count} rows will be imported'**
  String importRowsWillImport(int count);

  /// No description provided for @importSavePreset.
  ///
  /// In en, this message translates to:
  /// **'Remember this layout for the company'**
  String get importSavePreset;

  /// No description provided for @importScanningFile.
  ///
  /// In en, this message translates to:
  /// **'Checking the file…'**
  String get importScanningFile;

  /// No description provided for @importSheetLabel.
  ///
  /// In en, this message translates to:
  /// **'Worksheet'**
  String get importSheetLabel;

  /// No description provided for @importSheetRowCount.
  ///
  /// In en, this message translates to:
  /// **'{count} data rows'**
  String importSheetRowCount(int count);

  /// No description provided for @importSourceHint.
  ///
  /// In en, this message translates to:
  /// **'Choose the company this file belongs to, then upload its Excel file.'**
  String get importSourceHint;

  /// No description provided for @importStagedDateMissing.
  ///
  /// In en, this message translates to:
  /// **'No date; today\'s date will be used'**
  String get importStagedDateMissing;

  /// No description provided for @importStagedDuplicateExisting.
  ///
  /// In en, this message translates to:
  /// **'This invoice already exists for this company'**
  String get importStagedDuplicateExisting;

  /// No description provided for @importStagedDuplicateInFile.
  ///
  /// In en, this message translates to:
  /// **'Repeats the invoice on row {row}; the first one is imported'**
  String importStagedDuplicateInFile(String row);

  /// No description provided for @importSameFileAlreadyCommitted.
  ///
  /// In en, this message translates to:
  /// **'This workbook was already committed in batch {batch}.'**
  String importSameFileAlreadyCommitted(String batch);

  /// No description provided for @importControlTotalsTitle.
  ///
  /// In en, this message translates to:
  /// **'Control totals'**
  String get importControlTotalsTitle;

  /// No description provided for @importStagedMissingInvoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice number is missing'**
  String get importStagedMissingInvoice;

  /// No description provided for @importStagedNoUnits.
  ///
  /// In en, this message translates to:
  /// **'No AC units found on this row'**
  String get importStagedNoUnits;

  /// No description provided for @importStagedStatusDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate'**
  String get importStagedStatusDuplicate;

  /// No description provided for @importStagedStatusInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid'**
  String get importStagedStatusInvalid;

  /// No description provided for @importStagedStatusReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get importStagedStatusReady;

  /// No description provided for @importStagedStatusSkipped.
  ///
  /// In en, this message translates to:
  /// **'Skipped'**
  String get importStagedStatusSkipped;

  /// No description provided for @importStagedStatusWarning.
  ///
  /// In en, this message translates to:
  /// **'Needs a look'**
  String get importStagedStatusWarning;

  /// No description provided for @importStagedTechnicianAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Several technicians match this name; choose one'**
  String get importStagedTechnicianAmbiguous;

  /// No description provided for @importStagedTechnicianUnmatched.
  ///
  /// In en, this message translates to:
  /// **'Technician is not on your roster'**
  String get importStagedTechnicianUnmatched;

  /// No description provided for @importStartCommit.
  ///
  /// In en, this message translates to:
  /// **'Import {count} jobs'**
  String importStartCommit(int count);

  /// No description provided for @importStartNew.
  ///
  /// In en, this message translates to:
  /// **'Start a new import'**
  String get importStartNew;

  /// No description provided for @importStepCommit.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get importStepCommit;

  /// No description provided for @importStepMapping.
  ///
  /// In en, this message translates to:
  /// **'Columns'**
  String get importStepMapping;

  /// No description provided for @importStepPreview.
  ///
  /// In en, this message translates to:
  /// **'Review'**
  String get importStepPreview;

  /// No description provided for @importStepSource.
  ///
  /// In en, this message translates to:
  /// **'File'**
  String get importStepSource;

  /// No description provided for @importTechniciansTitle.
  ///
  /// In en, this message translates to:
  /// **'Technicians in this file'**
  String get importTechniciansTitle;

  /// No description provided for @inEarned.
  ///
  /// In en, this message translates to:
  /// **'IN  (Earned)'**
  String get inEarned;

  /// No description provided for @inOut.
  ///
  /// In en, this message translates to:
  /// **'In / Out'**
  String get inOut;

  /// No description provided for @inProgress.
  ///
  /// In en, this message translates to:
  /// **'In progress'**
  String get inProgress;

  /// No description provided for @inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get inactive;

  /// No description provided for @installStatsTitle.
  ///
  /// In en, this message translates to:
  /// **'Installation stats'**
  String get installStatsTitle;

  /// No description provided for @installations.
  ///
  /// In en, this message translates to:
  /// **'Installations'**
  String get installations;

  /// No description provided for @installationsByType.
  ///
  /// In en, this message translates to:
  /// **'Installations by Type'**
  String get installationsByType;

  /// No description provided for @installationsLogged.
  ///
  /// In en, this message translates to:
  /// **'Installations logged successfully.'**
  String get installationsLogged;

  /// No description provided for @installsFromJobsTitle.
  ///
  /// In en, this message translates to:
  /// **'Installed via completed jobs'**
  String get installsFromJobsTitle;

  /// No description provided for @installsFromJobsTotal.
  ///
  /// In en, this message translates to:
  /// **'{count} units across completed jobs'**
  String installsFromJobsTotal(int count);

  /// No description provided for @intakeCustomerArea.
  ///
  /// In en, this message translates to:
  /// **'Area'**
  String get intakeCustomerArea;

  /// No description provided for @intakeCustomerCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get intakeCustomerCity;

  /// No description provided for @intakeUploadExcel.
  ///
  /// In en, this message translates to:
  /// **'Upload Excel'**
  String get intakeUploadExcel;

  /// No description provided for @invalidEmail.
  ///
  /// In en, this message translates to:
  /// **'Invalid email'**
  String get invalidEmail;

  /// No description provided for @invalidPhone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get invalidPhone;

  /// No description provided for @invoice.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoice;

  /// No description provided for @invoiceDetails.
  ///
  /// In en, this message translates to:
  /// **'Invoice Details'**
  String get invoiceDetails;

  /// No description provided for @invoiceLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice'**
  String get invoiceLabel;

  /// No description provided for @invoiceNumber.
  ///
  /// In en, this message translates to:
  /// **'Invoice Number'**
  String get invoiceNumber;

  /// No description provided for @invoicePeriod.
  ///
  /// In en, this message translates to:
  /// **'Invoice Period'**
  String get invoicePeriod;

  /// No description provided for @invoicePeriodEndDay.
  ///
  /// In en, this message translates to:
  /// **'Invoice Period End Day'**
  String get invoicePeriodEndDay;

  /// No description provided for @invoicePeriodHelp.
  ///
  /// In en, this message translates to:
  /// **'Use a custom billing window for this company. Default is 1–31. After month-end close, the next billing period starts automatically on the next day.'**
  String get invoicePeriodHelp;

  /// No description provided for @invoicePeriodStartDay.
  ///
  /// In en, this message translates to:
  /// **'Invoice Period Start Day'**
  String get invoicePeriodStartDay;

  /// No description provided for @invoiceUnitsLabel.
  ///
  /// In en, this message translates to:
  /// **'Invoice: {total} units'**
  String invoiceUnitsLabel(int total);

  /// No description provided for @january.
  ///
  /// In en, this message translates to:
  /// **'January'**
  String get january;

  /// No description provided for @jobDetails.
  ///
  /// In en, this message translates to:
  /// **'Job Details'**
  String get jobDetails;

  /// No description provided for @jobDetailsAssign.
  ///
  /// In en, this message translates to:
  /// **'Assign technician'**
  String get jobDetailsAssign;

  /// No description provided for @jobDetailsAssignmentFrom.
  ///
  /// In en, this message translates to:
  /// **'From {name}'**
  String jobDetailsAssignmentFrom(String name);

  /// No description provided for @jobDetailsAssignmentHistory.
  ///
  /// In en, this message translates to:
  /// **'Assignment history'**
  String get jobDetailsAssignmentHistory;

  /// No description provided for @jobDetailsCancelBody.
  ///
  /// In en, this message translates to:
  /// **'The job stays in your records as cancelled. You can change its status again later.'**
  String get jobDetailsCancelBody;

  /// No description provided for @jobDetailsCancelConfirm.
  ///
  /// In en, this message translates to:
  /// **'Cancel job'**
  String get jobDetailsCancelConfirm;

  /// No description provided for @jobDetailsCancelTitle.
  ///
  /// In en, this message translates to:
  /// **'Cancel this job?'**
  String get jobDetailsCancelTitle;

  /// No description provided for @jobDetailsCreated.
  ///
  /// In en, this message translates to:
  /// **'Created'**
  String get jobDetailsCreated;

  /// No description provided for @jobDetailsEditShares.
  ///
  /// In en, this message translates to:
  /// **'Edit allotment'**
  String get jobDetailsEditShares;

  /// No description provided for @jobDetailsKeepJob.
  ///
  /// In en, this message translates to:
  /// **'Keep job'**
  String get jobDetailsKeepJob;

  /// No description provided for @jobDetailsNotFoundBody.
  ///
  /// In en, this message translates to:
  /// **'This job may have been deleted.'**
  String get jobDetailsNotFoundBody;

  /// No description provided for @jobDetailsNotFoundTitle.
  ///
  /// In en, this message translates to:
  /// **'Job not found'**
  String get jobDetailsNotFoundTitle;

  /// No description provided for @jobDetailsPartialTitle.
  ///
  /// In en, this message translates to:
  /// **'Mark as partial'**
  String get jobDetailsPartialTitle;

  /// No description provided for @jobDetailsPendingReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Pending reason'**
  String get jobDetailsPendingReasonLabel;

  /// No description provided for @jobDetailsReasonLabel.
  ///
  /// In en, this message translates to:
  /// **'Reason (optional)'**
  String get jobDetailsReasonLabel;

  /// No description provided for @jobDetailsReassign.
  ///
  /// In en, this message translates to:
  /// **'Reassign technician'**
  String get jobDetailsReassign;

  /// No description provided for @jobDetailsReassigned.
  ///
  /// In en, this message translates to:
  /// **'Technician updated'**
  String get jobDetailsReassigned;

  /// No description provided for @jobDetailsShareWork.
  ///
  /// In en, this message translates to:
  /// **'Split between technicians'**
  String get jobDetailsShareWork;

  /// No description provided for @jobDetailsShares.
  ///
  /// In en, this message translates to:
  /// **'Technician shares'**
  String get jobDetailsShares;

  /// No description provided for @jobDetailsSharesDuplicate.
  ///
  /// In en, this message translates to:
  /// **'This technician is already in the allotment.'**
  String get jobDetailsSharesDuplicate;

  /// No description provided for @jobDetailsSharesMismatchHint.
  ///
  /// In en, this message translates to:
  /// **'Allot every unit before saving.'**
  String get jobDetailsSharesMismatchHint;

  /// No description provided for @jobDetailsSharesRemaining.
  ///
  /// In en, this message translates to:
  /// **'Remaining'**
  String get jobDetailsSharesRemaining;

  /// No description provided for @jobDetailsSharesSoloHint.
  ///
  /// In en, this message translates to:
  /// **'Remove all technicians to keep the whole job with the assigned technician.'**
  String get jobDetailsSharesSoloHint;

  /// No description provided for @jobDetailsSharesUpdated.
  ///
  /// In en, this message translates to:
  /// **'Allotment updated'**
  String get jobDetailsSharesUpdated;

  /// No description provided for @jobDetailsStatusUpdated.
  ///
  /// In en, this message translates to:
  /// **'Status updated'**
  String get jobDetailsStatusUpdated;

  /// No description provided for @jobDetailsTimeline.
  ///
  /// In en, this message translates to:
  /// **'Timeline'**
  String get jobDetailsTimeline;

  /// No description provided for @jobDetailsUnitsPendingInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a number between 1 and {max}'**
  String jobDetailsUnitsPendingInvalid(int max);

  /// No description provided for @jobDetailsUnitsPendingLabel.
  ///
  /// In en, this message translates to:
  /// **'Units pending'**
  String get jobDetailsUnitsPendingLabel;

  /// No description provided for @jobDetailsUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated'**
  String get jobDetailsUpdated;

  /// No description provided for @jobDetailsVisitFollowup.
  ///
  /// In en, this message translates to:
  /// **'Follow-up visit'**
  String get jobDetailsVisitFollowup;

  /// No description provided for @jobDetailsVisitInstall.
  ///
  /// In en, this message translates to:
  /// **'Install visit'**
  String get jobDetailsVisitInstall;

  /// No description provided for @jobDetailsVisitMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance visit'**
  String get jobDetailsVisitMaintenance;

  /// No description provided for @jobHistory.
  ///
  /// In en, this message translates to:
  /// **'Job History'**
  String get jobHistory;

  /// No description provided for @jobSaved.
  ///
  /// In en, this message translates to:
  /// **'Entry added successfully.'**
  String get jobSaved;

  /// No description provided for @jobStatus.
  ///
  /// In en, this message translates to:
  /// **'Job Status'**
  String get jobStatus;

  /// No description provided for @jobType.
  ///
  /// In en, this message translates to:
  /// **'Job type'**
  String get jobType;

  /// No description provided for @jobTypeInstallation.
  ///
  /// In en, this message translates to:
  /// **'Installation'**
  String get jobTypeInstallation;

  /// No description provided for @jobTypeMaintenance.
  ///
  /// In en, this message translates to:
  /// **'Maintenance'**
  String get jobTypeMaintenance;

  /// No description provided for @ingestTodayJobs.
  ///
  /// In en, this message translates to:
  /// **'Ingest Jobs'**
  String get ingestTodayJobs;

  /// No description provided for @shellTabIngest.
  ///
  /// In en, this message translates to:
  /// **'Ingest'**
  String get shellTabIngest;

  /// No description provided for @jobsLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Load more jobs'**
  String get jobsLoadMore;

  /// No description provided for @importFieldDuctUnits.
  ///
  /// In en, this message translates to:
  /// **'Duct AC units'**
  String get importFieldDuctUnits;

  /// No description provided for @importAllocationHint.
  ///
  /// In en, this message translates to:
  /// **'Map a technician column or resolve assignments in the preview. Imported installations start solo; open a saved job to allocate multiple technicians with Shared install.'**
  String get importAllocationHint;

  /// No description provided for @importTodayDateHint.
  ///
  /// In en, this message translates to:
  /// **'All rows will be ingested for today. The file\'s historical dates are not used in this mode.'**
  String get importTodayDateHint;

  /// No description provided for @jobStatusOpen.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get jobStatusOpen;

  /// No description provided for @jobStatusPartial.
  ///
  /// In en, this message translates to:
  /// **'Partial'**
  String get jobStatusPartial;

  /// No description provided for @jobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get jobs;

  /// No description provided for @jobsReport.
  ///
  /// In en, this message translates to:
  /// **'Jobs Report'**
  String get jobsReport;

  /// No description provided for @jobsReportTitle.
  ///
  /// In en, this message translates to:
  /// **'Jobs Report'**
  String get jobsReportTitle;

  /// No description provided for @july.
  ///
  /// In en, this message translates to:
  /// **'July'**
  String get july;

  /// No description provided for @june.
  ///
  /// In en, this message translates to:
  /// **'June'**
  String get june;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @leavePage.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leavePage;

  /// No description provided for @legalAboutContactBody.
  ///
  /// In en, this message translates to:
  /// **'For questions, feedback, or support, email us any time:'**
  String get legalAboutContactBody;

  /// No description provided for @legalAboutCopyright.
  ///
  /// In en, this message translates to:
  /// **'© 2026 A3onisLabs. All rights reserved.'**
  String get legalAboutCopyright;

  /// No description provided for @legalAboutLegalSection.
  ///
  /// In en, this message translates to:
  /// **'Legal'**
  String get legalAboutLegalSection;

  /// No description provided for @legalAboutProvidedBy.
  ///
  /// In en, this message translates to:
  /// **'Provided by A3onisLabs'**
  String get legalAboutProvidedBy;

  /// No description provided for @legalAboutWhatBody.
  ///
  /// In en, this message translates to:
  /// **'AC Techs is a free all-in-one manager for a solo AC service business: track jobs, keep your technician roster, record company invoices, manage your personal money ledger, and send invoices to your customers.'**
  String get legalAboutWhatBody;

  /// No description provided for @legalAboutWhatTitle.
  ///
  /// In en, this message translates to:
  /// **'What AC Techs does'**
  String get legalAboutWhatTitle;

  /// No description provided for @legalDeletionButton.
  ///
  /// In en, this message translates to:
  /// **'Open Reset data'**
  String get legalDeletionButton;

  /// No description provided for @legalDeletionIntro.
  ///
  /// In en, this message translates to:
  /// **'You can permanently delete your AC Techs account and every record in it at any time, directly inside the app.'**
  String get legalDeletionIntro;

  /// No description provided for @legalDeletionNoAccessBody.
  ///
  /// In en, this message translates to:
  /// **'If you can no longer access your account, send a deletion request from your registered email address to:'**
  String get legalDeletionNoAccessBody;

  /// No description provided for @legalDeletionNoAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Can\'t sign in?'**
  String get legalDeletionNoAccessTitle;

  /// No description provided for @legalDeletionPermanentBody.
  ///
  /// In en, this message translates to:
  /// **'Deleted data cannot be recovered by you or by us. Export anything you still need before you start.'**
  String get legalDeletionPermanentBody;

  /// No description provided for @legalDeletionPermanentTitle.
  ///
  /// In en, this message translates to:
  /// **'Deletion is permanent'**
  String get legalDeletionPermanentTitle;

  /// No description provided for @legalDeletionRemovesBody.
  ///
  /// In en, this message translates to:
  /// **'All of your business data — jobs, technicians, companies, invoices, customers, ledger entries, and settings — and then the login account itself.'**
  String get legalDeletionRemovesBody;

  /// No description provided for @legalDeletionRemovesTitle.
  ///
  /// In en, this message translates to:
  /// **'What gets deleted'**
  String get legalDeletionRemovesTitle;

  /// No description provided for @legalDeletionStepsBody.
  ///
  /// In en, this message translates to:
  /// **'1. Open Settings from the More tab.\n2. Choose Reset data.\n3. Type the confirmation word and your password.\nThe app first erases all data, then deletes the account and signs you out.'**
  String get legalDeletionStepsBody;

  /// No description provided for @legalDeletionStepsTitle.
  ///
  /// In en, this message translates to:
  /// **'How to delete in the app'**
  String get legalDeletionStepsTitle;

  /// No description provided for @legalDeletionTitle.
  ///
  /// In en, this message translates to:
  /// **'Account deletion'**
  String get legalDeletionTitle;

  /// No description provided for @legalPrivacyAccessBody.
  ///
  /// In en, this message translates to:
  /// **'Only you. Each account\'s data lives in its own private area that no other account can read, and we do not browse or edit your records.'**
  String get legalPrivacyAccessBody;

  /// No description provided for @legalPrivacyAccessTitle.
  ///
  /// In en, this message translates to:
  /// **'Who can access it'**
  String get legalPrivacyAccessTitle;

  /// No description provided for @legalPrivacyChangesBody.
  ///
  /// In en, this message translates to:
  /// **'If this policy changes, the updated version will appear here with a new date. For any privacy question, email us:'**
  String get legalPrivacyChangesBody;

  /// No description provided for @legalPrivacyChangesTitle.
  ///
  /// In en, this message translates to:
  /// **'Policy changes and contact'**
  String get legalPrivacyChangesTitle;

  /// No description provided for @legalPrivacyChildrenBody.
  ///
  /// In en, this message translates to:
  /// **'AC Techs is a business tool and is not directed at children under 13.'**
  String get legalPrivacyChildrenBody;

  /// No description provided for @legalPrivacyChildrenTitle.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get legalPrivacyChildrenTitle;

  /// No description provided for @legalPrivacyCollectBody.
  ///
  /// In en, this message translates to:
  /// **'Your account email and name, plus the business records you enter yourself: jobs, technician roster names and phone numbers, companies, customer contact details, invoices, and money ledger entries.'**
  String get legalPrivacyCollectBody;

  /// No description provided for @legalPrivacyCollectTitle.
  ///
  /// In en, this message translates to:
  /// **'Data we collect'**
  String get legalPrivacyCollectTitle;

  /// No description provided for @legalPrivacyCrashBody.
  ///
  /// In en, this message translates to:
  /// **'The app sends crash reports through Firebase Crashlytics so we can find and fix bugs. These reports describe the technical failure, not your business records.'**
  String get legalPrivacyCrashBody;

  /// No description provided for @legalPrivacyCrashTitle.
  ///
  /// In en, this message translates to:
  /// **'Crash reports'**
  String get legalPrivacyCrashTitle;

  /// No description provided for @legalPrivacyIntro.
  ///
  /// In en, this message translates to:
  /// **'AC Techs is a free app with no ads, provided by A3onisLabs. This policy explains what the app stores and how that data is protected.'**
  String get legalPrivacyIntro;

  /// No description provided for @legalPrivacyLastUpdated.
  ///
  /// In en, this message translates to:
  /// **'Last updated: 2026-12-08'**
  String get legalPrivacyLastUpdated;

  /// No description provided for @legalPrivacyNeverBody.
  ///
  /// In en, this message translates to:
  /// **'We never sell your data, show ads, or share your records with third parties. The only processor is Google Cloud, which hosts the data to run the service.'**
  String get legalPrivacyNeverBody;

  /// No description provided for @legalPrivacyNeverTitle.
  ///
  /// In en, this message translates to:
  /// **'What we never do'**
  String get legalPrivacyNeverTitle;

  /// No description provided for @legalPrivacyRetentionBody.
  ///
  /// In en, this message translates to:
  /// **'Your data stays only as long as you keep your account. Deleting your account removes all of it from our systems.'**
  String get legalPrivacyRetentionBody;

  /// No description provided for @legalPrivacyRetentionTitle.
  ///
  /// In en, this message translates to:
  /// **'How long we keep it'**
  String get legalPrivacyRetentionTitle;

  /// No description provided for @legalPrivacyRightsBody.
  ///
  /// In en, this message translates to:
  /// **'You can view, export, and delete your data at any time from inside the app, including deleting the entire account.'**
  String get legalPrivacyRightsBody;

  /// No description provided for @legalPrivacyRightsTitle.
  ///
  /// In en, this message translates to:
  /// **'Your rights'**
  String get legalPrivacyRightsTitle;

  /// No description provided for @legalPrivacyStorageBody.
  ///
  /// In en, this message translates to:
  /// **'All data is stored on Google Firebase (Cloud Firestore) and is encrypted in transit between your device and Google\'s servers.'**
  String get legalPrivacyStorageBody;

  /// No description provided for @legalPrivacyStorageTitle.
  ///
  /// In en, this message translates to:
  /// **'Where your data is stored'**
  String get legalPrivacyStorageTitle;

  /// No description provided for @location.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get location;

  /// No description provided for @logAcInstallations.
  ///
  /// In en, this message translates to:
  /// **'Log AC Installations'**
  String get logAcInstallations;

  /// No description provided for @logoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Logo is too large. Please use a smaller image to keep Firestore storage clean.'**
  String get logoTooLarge;

  /// No description provided for @loss.
  ///
  /// In en, this message translates to:
  /// **'Loss'**
  String get loss;

  /// No description provided for @march.
  ///
  /// In en, this message translates to:
  /// **'March'**
  String get march;

  /// No description provided for @markAsPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark as Paid'**
  String get markAsPaid;

  /// No description provided for @may.
  ///
  /// In en, this message translates to:
  /// **'May'**
  String get may;

  /// No description provided for @minChars.
  ///
  /// In en, this message translates to:
  /// **'Min {count} characters'**
  String minChars(int count);

  /// No description provided for @monthlyInOutReport.
  ///
  /// In en, this message translates to:
  /// **'Monthly In/Out Report'**
  String get monthlyInOutReport;

  /// No description provided for @monthlyInOutReportDesc.
  ///
  /// In en, this message translates to:
  /// **'Monthly earnings and expenses overview'**
  String get monthlyInOutReportDesc;

  /// No description provided for @monthlyStatement.
  ///
  /// In en, this message translates to:
  /// **'Monthly Statement'**
  String get monthlyStatement;

  /// No description provided for @monthlySummary.
  ///
  /// In en, this message translates to:
  /// **'Monthly Summary'**
  String get monthlySummary;

  /// No description provided for @myShare.
  ///
  /// In en, this message translates to:
  /// **'My Share'**
  String get myShare;

  /// No description provided for @nUnits.
  ///
  /// In en, this message translates to:
  /// **'{count} units'**
  String nUnits(int count);

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @nameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter your name'**
  String get nameRequired;

  /// No description provided for @netProfit.
  ///
  /// In en, this message translates to:
  /// **'Net Profit'**
  String get netProfit;

  /// No description provided for @newJob.
  ///
  /// In en, this message translates to:
  /// **'New Job'**
  String get newJob;

  /// No description provided for @newPassword.
  ///
  /// In en, this message translates to:
  /// **'New Password'**
  String get newPassword;

  /// No description provided for @nextMonth.
  ///
  /// In en, this message translates to:
  /// **'Next month'**
  String get nextMonth;

  /// No description provided for @noCompany.
  ///
  /// In en, this message translates to:
  /// **'No company'**
  String get noCompany;

  /// No description provided for @noDataForPeriod.
  ///
  /// In en, this message translates to:
  /// **'No data found for the selected period.'**
  String get noDataForPeriod;

  /// No description provided for @noEntriesToday.
  ///
  /// In en, this message translates to:
  /// **'No entries today'**
  String get noEntriesToday;

  /// No description provided for @noJobsForMonth.
  ///
  /// In en, this message translates to:
  /// **'No jobs recorded for this month.'**
  String get noJobsForMonth;

  /// No description provided for @noJobsFound.
  ///
  /// In en, this message translates to:
  /// **'No jobs found'**
  String get noJobsFound;

  /// No description provided for @noJobsToday.
  ///
  /// In en, this message translates to:
  /// **'No jobs submitted today'**
  String get noJobsToday;

  /// No description provided for @notesLabel.
  ///
  /// In en, this message translates to:
  /// **'Notes'**
  String get notesLabel;

  /// No description provided for @nothingToShare.
  ///
  /// In en, this message translates to:
  /// **'No job details available to share.'**
  String get nothingToShare;

  /// No description provided for @november.
  ///
  /// In en, this message translates to:
  /// **'November'**
  String get november;

  /// No description provided for @october.
  ///
  /// In en, this message translates to:
  /// **'October'**
  String get october;

  /// No description provided for @offline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// No description provided for @offlineBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. You are viewing cached data until the connection returns.'**
  String get offlineBannerMessage;

  /// No description provided for @outSpent.
  ///
  /// In en, this message translates to:
  /// **'OUT  (Spent)'**
  String get outSpent;

  /// No description provided for @paidOn.
  ///
  /// In en, this message translates to:
  /// **'Paid on'**
  String get paidOn;

  /// No description provided for @pakistan.
  ///
  /// In en, this message translates to:
  /// **'Pakistan'**
  String get pakistan;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @passwordResetSent.
  ///
  /// In en, this message translates to:
  /// **'Password reset email sent to {email}'**
  String passwordResetSent(String email);

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match.'**
  String get passwordsDoNotMatch;

  /// No description provided for @paymentMethod.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get paymentMethod;

  /// No description provided for @paymentStatusPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get paymentStatusPaid;

  /// No description provided for @pending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get pending;

  /// No description provided for @phone.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phone;

  /// No description provided for @postponed.
  ///
  /// In en, this message translates to:
  /// **'Postponed'**
  String get postponed;

  /// No description provided for @pressBackAgainToExit.
  ///
  /// In en, this message translates to:
  /// **'Press back again to exit the app.'**
  String get pressBackAgainToExit;

  /// No description provided for @previousMonth.
  ///
  /// In en, this message translates to:
  /// **'Previous month'**
  String get previousMonth;

  /// No description provided for @privacyPolicy.
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacyPolicy;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @profileUpdated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated successfully!'**
  String get profileUpdated;

  /// No description provided for @profit.
  ///
  /// In en, this message translates to:
  /// **'Profit'**
  String get profit;

  /// No description provided for @quantity.
  ///
  /// In en, this message translates to:
  /// **'Quantity'**
  String get quantity;

  /// No description provided for @region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get region;

  /// No description provided for @rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get rejected;

  /// No description provided for @remarksOptional.
  ///
  /// In en, this message translates to:
  /// **'Remarks (optional)'**
  String get remarksOptional;

  /// No description provided for @rememberMe.
  ///
  /// In en, this message translates to:
  /// **'Remember Me'**
  String get rememberMe;

  /// No description provided for @removeLogo.
  ///
  /// In en, this message translates to:
  /// **'Remove Logo'**
  String get removeLogo;

  /// No description provided for @replaceLogo.
  ///
  /// In en, this message translates to:
  /// **'Replace Logo'**
  String get replaceLogo;

  /// No description provided for @reports.
  ///
  /// In en, this message translates to:
  /// **'Reports'**
  String get reports;

  /// No description provided for @reportsAllCompanies.
  ///
  /// In en, this message translates to:
  /// **'All companies'**
  String get reportsAllCompanies;

  /// No description provided for @reportsDailyOverview.
  ///
  /// In en, this message translates to:
  /// **'Daily overview'**
  String get reportsDailyOverview;

  /// No description provided for @reportsJobsCount.
  ///
  /// In en, this message translates to:
  /// **'{count} jobs'**
  String reportsJobsCount(int count);

  /// No description provided for @reportsMonthlyStatementSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Jobs, totals and payments for one month'**
  String get reportsMonthlyStatementSubtitle;

  /// No description provided for @reportsPaymentsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Mark jobs paid and review month totals'**
  String get reportsPaymentsSubtitle;

  /// No description provided for @reportsPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Payments'**
  String get reportsPaymentsTitle;

  /// No description provided for @reportsScopeHint.
  ///
  /// In en, this message translates to:
  /// **'Pick a month, and optionally one technician or company.'**
  String get reportsScopeHint;

  /// No description provided for @reportsSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Generate and share PDF and Excel reports'**
  String get reportsSubtitle;

  /// No description provided for @required.
  ///
  /// In en, this message translates to:
  /// **'Required'**
  String get required;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @saudiArabia.
  ///
  /// In en, this message translates to:
  /// **'Saudi Arabia'**
  String get saudiArabia;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving...'**
  String get saving;

  /// No description provided for @search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search;

  /// No description provided for @selectCompany.
  ///
  /// In en, this message translates to:
  /// **'Select company'**
  String get selectCompany;

  /// No description provided for @selectCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Select Country Code'**
  String get selectCountryCode;

  /// No description provided for @selectDate.
  ///
  /// In en, this message translates to:
  /// **'Select Date'**
  String get selectDate;

  /// No description provided for @selectMonth.
  ///
  /// In en, this message translates to:
  /// **'Select Month'**
  String get selectMonth;

  /// No description provided for @selectedCount.
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selectedCount(int count);

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @september.
  ///
  /// In en, this message translates to:
  /// **'September'**
  String get september;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsBrandingEdit.
  ///
  /// In en, this message translates to:
  /// **'Edit branding'**
  String get settingsBrandingEdit;

  /// No description provided for @settingsBrandingLogoTooLarge.
  ///
  /// In en, this message translates to:
  /// **'That logo is too large. Choose a smaller image.'**
  String get settingsBrandingLogoTooLarge;

  /// No description provided for @settingsBrandingNameLabel.
  ///
  /// In en, this message translates to:
  /// **'Business name'**
  String get settingsBrandingNameLabel;

  /// No description provided for @settingsBrandingNoName.
  ///
  /// In en, this message translates to:
  /// **'Add your business name'**
  String get settingsBrandingNoName;

  /// No description provided for @settingsBrandingPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Business phone'**
  String get settingsBrandingPhoneLabel;

  /// No description provided for @settingsBrandingSaved.
  ///
  /// In en, this message translates to:
  /// **'Branding saved'**
  String get settingsBrandingSaved;

  /// No description provided for @settingsBrandingSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Printed on your reports and invoices'**
  String get settingsBrandingSubtitle;

  /// No description provided for @settingsBrandingTitle.
  ///
  /// In en, this message translates to:
  /// **'Business branding'**
  String get settingsBrandingTitle;

  /// No description provided for @settingsCheckForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get settingsCheckForUpdates;

  /// No description provided for @settingsProfileEmailNotVerified.
  ///
  /// In en, this message translates to:
  /// **'Not verified'**
  String get settingsProfileEmailNotVerified;

  /// No description provided for @settingsProfileEmailVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get settingsProfileEmailVerified;

  /// No description provided for @settingsProfilePasswordHint.
  ///
  /// In en, this message translates to:
  /// **'We\'ll email you a secure link to choose a new password.'**
  String get settingsProfilePasswordHint;

  /// No description provided for @settingsProfileSendReset.
  ///
  /// In en, this message translates to:
  /// **'Send password reset email'**
  String get settingsProfileSendReset;

  /// No description provided for @settingsResetDataAction.
  ///
  /// In en, this message translates to:
  /// **'Erase all data'**
  String get settingsResetDataAction;

  /// No description provided for @settingsResetDataDoneBody.
  ///
  /// In en, this message translates to:
  /// **'Sign in again to start fresh.'**
  String get settingsResetDataDoneBody;

  /// No description provided for @settingsResetDataInProgress.
  ///
  /// In en, this message translates to:
  /// **'Erasing your data. Keep the app open and stay online.'**
  String get settingsResetDataInProgress;

  /// No description provided for @settingsResetDataListTitle.
  ///
  /// In en, this message translates to:
  /// **'What will be erased'**
  String get settingsResetDataListTitle;

  /// No description provided for @settingsResetDataResumeAction.
  ///
  /// In en, this message translates to:
  /// **'Finish erasing'**
  String get settingsResetDataResumeAction;

  /// No description provided for @settingsResetDataResumeOffer.
  ///
  /// In en, this message translates to:
  /// **'An earlier erase did not finish. Finish it now to keep using the app.'**
  String get settingsResetDataResumeOffer;

  /// No description provided for @settingsResetDataSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Permanently erase every job, invoice and record in this account'**
  String get settingsResetDataSubtitle;

  /// No description provided for @settingsResetDataTitle.
  ///
  /// In en, this message translates to:
  /// **'Reset all data'**
  String get settingsResetDataTitle;

  /// No description provided for @settingsResetDataTypeLabel.
  ///
  /// In en, this message translates to:
  /// **'Type {word} to confirm'**
  String settingsResetDataTypeLabel(String word);

  /// No description provided for @settingsResetDataWarningBody.
  ///
  /// In en, this message translates to:
  /// **'Everything listed below is erased from the cloud and cannot be recovered. Your sign-in stays, so you can start again from scratch.'**
  String get settingsResetDataWarningBody;

  /// No description provided for @settingsResetDataWarningTitle.
  ///
  /// In en, this message translates to:
  /// **'All data in this account will be permanently deleted'**
  String get settingsResetDataWarningTitle;

  /// No description provided for @settingsPhoneCountrySection.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers'**
  String get settingsPhoneCountrySection;

  /// No description provided for @settingsDefaultPhoneCountry.
  ///
  /// In en, this message translates to:
  /// **'Default phone country'**
  String get settingsDefaultPhoneCountry;

  /// No description provided for @settingsDefaultPhoneCountryDescription.
  ///
  /// In en, this message translates to:
  /// **'Used for new phone numbers and imported records unless you choose another country or enter a +/00 international prefix.'**
  String get settingsDefaultPhoneCountryDescription;

  /// No description provided for @settingsPhoneCountrySaved.
  ///
  /// In en, this message translates to:
  /// **'Default phone country saved.'**
  String get settingsPhoneCountrySaved;

  /// No description provided for @settingsSectionAccount.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get settingsSectionAccount;

  /// No description provided for @settingsSignOutFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t sign out. Please try again.'**
  String get settingsSignOutFailed;

  /// No description provided for @settingsWhatsNewSubtitle.
  ///
  /// In en, this message translates to:
  /// **'See what changed in this version'**
  String get settingsWhatsNewSubtitle;

  /// No description provided for @settingsWipeCollectionAcInstalls.
  ///
  /// In en, this message translates to:
  /// **'AC installs'**
  String get settingsWipeCollectionAcInstalls;

  /// No description provided for @settingsWipeCollectionCompanies.
  ///
  /// In en, this message translates to:
  /// **'Companies'**
  String get settingsWipeCollectionCompanies;

  /// No description provided for @settingsWipeCollectionDailyInvoices.
  ///
  /// In en, this message translates to:
  /// **'Daily invoices'**
  String get settingsWipeCollectionDailyInvoices;

  /// No description provided for @settingsWipeCollectionEarnings.
  ///
  /// In en, this message translates to:
  /// **'Earnings'**
  String get settingsWipeCollectionEarnings;

  /// No description provided for @settingsWipeCollectionExpenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get settingsWipeCollectionExpenses;

  /// No description provided for @settingsWipeCollectionImportBatches.
  ///
  /// In en, this message translates to:
  /// **'Import history'**
  String get settingsWipeCollectionImportBatches;

  /// No description provided for @settingsWipeCollectionImportPresets.
  ///
  /// In en, this message translates to:
  /// **'Import presets'**
  String get settingsWipeCollectionImportPresets;

  /// No description provided for @settingsWipeCollectionInvoiceClaims.
  ///
  /// In en, this message translates to:
  /// **'Invoice claims'**
  String get settingsWipeCollectionInvoiceClaims;

  /// No description provided for @settingsWipeCollectionInvoices.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get settingsWipeCollectionInvoices;

  /// No description provided for @settingsWipeCollectionJobs.
  ///
  /// In en, this message translates to:
  /// **'Jobs'**
  String get settingsWipeCollectionJobs;

  /// No description provided for @settingsWipeCollectionSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsWipeCollectionSettings;

  /// No description provided for @settingsWipeCollectionTechnicians.
  ///
  /// In en, this message translates to:
  /// **'Technicians'**
  String get settingsWipeCollectionTechnicians;

  /// No description provided for @settingsWipeDone.
  ///
  /// In en, this message translates to:
  /// **'All data erased.'**
  String get settingsWipeDone;

  /// No description provided for @settingsWipePasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Confirm your password'**
  String get settingsWipePasswordLabel;

  /// No description provided for @settingsWipeProgress.
  ///
  /// In en, this message translates to:
  /// **'Erasing {collection}: {count} removed'**
  String settingsWipeProgress(String collection, int count);

  /// No description provided for @shareAsImage.
  ///
  /// In en, this message translates to:
  /// **'Share as image'**
  String get shareAsImage;

  /// No description provided for @shareViaWhatsApp.
  ///
  /// In en, this message translates to:
  /// **'Share via WhatsApp'**
  String get shareViaWhatsApp;

  /// No description provided for @sharedInstall.
  ///
  /// In en, this message translates to:
  /// **'Shared Install'**
  String get sharedInstall;

  /// No description provided for @sharedInstallDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Each technician can be added only once.'**
  String get sharedInstallDuplicate;

  /// No description provided for @sharedInstallHint.
  ///
  /// In en, this message translates to:
  /// **'Enable when one invoice is split across multiple technicians.'**
  String get sharedInstallHint;

  /// No description provided for @sharedInstallMinTwo.
  ///
  /// In en, this message translates to:
  /// **'Add at least two technicians for a shared install.'**
  String get sharedInstallMinTwo;

  /// No description provided for @sharedInstallMismatchHint.
  ///
  /// In en, this message translates to:
  /// **'Allocate all invoice units: each type\'s shares must add up to the entered units.'**
  String get sharedInstallMismatchHint;

  /// Live counter in the shared-install editor: units of one AC type still unallocated (entered minus allocated).
  ///
  /// In en, this message translates to:
  /// **'Remaining {type}: {count}'**
  String sharedInstallRemainingForType(String type, int count);

  /// No description provided for @sharedInstallRowNoUnits.
  ///
  /// In en, this message translates to:
  /// **'Each technician must take at least one unit.'**
  String get sharedInstallRowNoUnits;

  /// No description provided for @shellTabMoney.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get shellTabMoney;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @signOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to sign out?'**
  String get signOutConfirm;

  /// No description provided for @sort.
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort;

  /// No description provided for @spent.
  ///
  /// In en, this message translates to:
  /// **'OUT'**
  String get spent;

  /// No description provided for @splitAcLabel.
  ///
  /// In en, this message translates to:
  /// **'Split AC'**
  String get splitAcLabel;

  /// No description provided for @splits.
  ///
  /// In en, this message translates to:
  /// **'Splits'**
  String get splits;

  /// No description provided for @standing.
  ///
  /// In en, this message translates to:
  /// **'Standing'**
  String get standing;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @statusLabel.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get statusLabel;

  /// No description provided for @submit.
  ///
  /// In en, this message translates to:
  /// **'Submit'**
  String get submit;

  /// No description provided for @submitJob.
  ///
  /// In en, this message translates to:
  /// **'Submit Job'**
  String get submitJob;

  /// No description provided for @tapToUploadLogo.
  ///
  /// In en, this message translates to:
  /// **'Tap to upload logo'**
  String get tapToUploadLogo;

  /// No description provided for @techContactCopied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get techContactCopied;

  /// No description provided for @techContactNoPhone.
  ///
  /// In en, this message translates to:
  /// **'No phone number'**
  String get techContactNoPhone;

  /// No description provided for @techPickerEmpty.
  ///
  /// In en, this message translates to:
  /// **'No technicians yet. Add your first one.'**
  String get techPickerEmpty;

  /// No description provided for @techPickerFieldLabel.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get techPickerFieldLabel;

  /// No description provided for @techPickerLoadError.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t load technicians'**
  String get techPickerLoadError;

  /// No description provided for @techPickerNameRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter the technician\'s name'**
  String get techPickerNameRequired;

  /// No description provided for @techPickerNoMatches.
  ///
  /// In en, this message translates to:
  /// **'No technicians match your search'**
  String get techPickerNoMatches;

  /// No description provided for @techPickerNone.
  ///
  /// In en, this message translates to:
  /// **'No technician'**
  String get techPickerNone;

  /// No description provided for @techPickerSearchHint.
  ///
  /// In en, this message translates to:
  /// **'Search by name or phone'**
  String get techPickerSearchHint;

  /// No description provided for @techPickerTitle.
  ///
  /// In en, this message translates to:
  /// **'Select technician'**
  String get techPickerTitle;

  /// No description provided for @technician.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get technician;

  /// No description provided for @technicianLabel.
  ///
  /// In en, this message translates to:
  /// **'Technician'**
  String get technicianLabel;

  /// No description provided for @technicianPhoneCountryLabel.
  ///
  /// In en, this message translates to:
  /// **'{country} phone'**
  String technicianPhoneCountryLabel(String country);

  /// No description provided for @technicianPhoneHintPk.
  ///
  /// In en, this message translates to:
  /// **'3XX XXXXXXX'**
  String get technicianPhoneHintPk;

  /// No description provided for @technicianPhoneHintSa.
  ///
  /// In en, this message translates to:
  /// **'5X XXX XXXX'**
  String get technicianPhoneHintSa;

  /// No description provided for @technicianPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number for the selected country'**
  String get technicianPhoneInvalid;

  /// No description provided for @technicianPhoneInvalidPk.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Pakistan mobile number (03XX XXXXXXX)'**
  String get technicianPhoneInvalidPk;

  /// No description provided for @technicianPhoneInvalidSa.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid Saudi mobile number (05X XXX XXXX)'**
  String get technicianPhoneInvalidSa;

  /// No description provided for @technicianPhoneRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a phone number'**
  String get technicianPhoneRequired;

  /// No description provided for @technicians.
  ///
  /// In en, this message translates to:
  /// **'Technicians'**
  String get technicians;

  /// No description provided for @techniciansActiveTab.
  ///
  /// In en, this message translates to:
  /// **'Active ({count})'**
  String techniciansActiveTab(int count);

  /// No description provided for @techniciansArchive.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get techniciansArchive;

  /// No description provided for @techniciansArchiveBody.
  ///
  /// In en, this message translates to:
  /// **'Archived technicians stay on their past jobs but no longer appear when you assign new work.'**
  String get techniciansArchiveBody;

  /// No description provided for @techniciansArchiveTitle.
  ///
  /// In en, this message translates to:
  /// **'Archive {name}?'**
  String techniciansArchiveTitle(String name);

  /// No description provided for @techniciansArchivedBadge.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get techniciansArchivedBadge;

  /// No description provided for @techniciansArchivedDone.
  ///
  /// In en, this message translates to:
  /// **'Technician archived'**
  String get techniciansArchivedDone;

  /// No description provided for @techniciansArchivedEmpty.
  ///
  /// In en, this message translates to:
  /// **'No archived technicians'**
  String get techniciansArchivedEmpty;

  /// No description provided for @techniciansArchivedTab.
  ///
  /// In en, this message translates to:
  /// **'Archived ({count})'**
  String techniciansArchivedTab(int count);

  /// No description provided for @techniciansDuplicatePhoneBody.
  ///
  /// In en, this message translates to:
  /// **'This phone number already belongs to another technician. Save anyway?'**
  String get techniciansDuplicatePhoneBody;

  /// No description provided for @techniciansDuplicatePhoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Number already in use'**
  String get techniciansDuplicatePhoneTitle;

  /// No description provided for @techniciansLast30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get techniciansLast30Days;

  /// No description provided for @techniciansMorePhones.
  ///
  /// In en, this message translates to:
  /// **'+{count} more'**
  String techniciansMorePhones(int count);

  /// No description provided for @techniciansNoRecentJobs.
  ///
  /// In en, this message translates to:
  /// **'No jobs in the last 30 days'**
  String get techniciansNoRecentJobs;

  /// No description provided for @techniciansNotFound.
  ///
  /// In en, this message translates to:
  /// **'Technician not found'**
  String get techniciansNotFound;

  /// No description provided for @techniciansNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get techniciansNoteLabel;

  /// No description provided for @techniciansPhonesTitle.
  ///
  /// In en, this message translates to:
  /// **'Phone numbers'**
  String get techniciansPhonesTitle;

  /// No description provided for @techniciansPrimaryPhone.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get techniciansPrimaryPhone;

  /// No description provided for @techniciansRestore.
  ///
  /// In en, this message translates to:
  /// **'Restore'**
  String get techniciansRestore;

  /// No description provided for @techniciansRestoreBody.
  ///
  /// In en, this message translates to:
  /// **'This technician will be available again when you assign new work.'**
  String get techniciansRestoreBody;

  /// No description provided for @techniciansRestoreTitle.
  ///
  /// In en, this message translates to:
  /// **'Restore {name}?'**
  String techniciansRestoreTitle(String name);

  /// No description provided for @techniciansRestoredDone.
  ///
  /// In en, this message translates to:
  /// **'Technician restored'**
  String get techniciansRestoredDone;

  /// No description provided for @techniciansSaveAnyway.
  ///
  /// In en, this message translates to:
  /// **'Save anyway'**
  String get techniciansSaveAnyway;

  /// No description provided for @techniciansSaved.
  ///
  /// In en, this message translates to:
  /// **'Technician saved'**
  String get techniciansSaved;

  /// No description provided for @techniciansUnpaidJobs.
  ///
  /// In en, this message translates to:
  /// **'Unpaid jobs'**
  String get techniciansUnpaidJobs;

  /// No description provided for @techniciansViewJobs.
  ///
  /// In en, this message translates to:
  /// **'View jobs'**
  String get techniciansViewJobs;

  /// No description provided for @theme.
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// No description provided for @themeAuto.
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get themeAuto;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeHighContrast.
  ///
  /// In en, this message translates to:
  /// **'High Contrast'**
  String get themeHighContrast;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This Month'**
  String get thisMonth;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @todaysJobs.
  ///
  /// In en, this message translates to:
  /// **'Today\'s Jobs'**
  String get todaysJobs;

  /// No description provided for @total.
  ///
  /// In en, this message translates to:
  /// **'Total'**
  String get total;

  /// No description provided for @totalJobs.
  ///
  /// In en, this message translates to:
  /// **'Total Jobs'**
  String get totalJobs;

  /// No description provided for @totalOnInvoice.
  ///
  /// In en, this message translates to:
  /// **'Total on Invoice'**
  String get totalOnInvoice;

  /// No description provided for @totalUnits.
  ///
  /// In en, this message translates to:
  /// **'Total Units'**
  String get totalUnits;

  /// No description provided for @tryAgain.
  ///
  /// In en, this message translates to:
  /// **'Try Again'**
  String get tryAgain;

  /// No description provided for @unassigned.
  ///
  /// In en, this message translates to:
  /// **'Unassigned'**
  String get unassigned;

  /// No description provided for @undo.
  ///
  /// In en, this message translates to:
  /// **'Undo'**
  String get undo;

  /// No description provided for @uninstallCassette.
  ///
  /// In en, this message translates to:
  /// **'Uninstallation Cassette'**
  String get uninstallCassette;

  /// No description provided for @uninstallDuct.
  ///
  /// In en, this message translates to:
  /// **'Uninstallation Duct'**
  String get uninstallDuct;

  /// No description provided for @uninstallSplit.
  ///
  /// In en, this message translates to:
  /// **'Uninstall Split'**
  String get uninstallSplit;

  /// No description provided for @uninstallStanding.
  ///
  /// In en, this message translates to:
  /// **'Uninstall Standing'**
  String get uninstallStanding;

  /// No description provided for @uninstallWindow.
  ///
  /// In en, this message translates to:
  /// **'Uninstall Window'**
  String get uninstallWindow;

  /// No description provided for @uninstalls.
  ///
  /// In en, this message translates to:
  /// **'Uninstalls'**
  String get uninstalls;

  /// No description provided for @unitType.
  ///
  /// In en, this message translates to:
  /// **'Unit Type'**
  String get unitType;

  /// No description provided for @units.
  ///
  /// In en, this message translates to:
  /// **'Units'**
  String get units;

  /// No description provided for @unitsLabel.
  ///
  /// In en, this message translates to:
  /// **'units'**
  String get unitsLabel;

  /// No description provided for @unpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get unpaid;

  /// No description provided for @updateAvailable.
  ///
  /// In en, this message translates to:
  /// **'A new version is available.'**
  String get updateAvailable;

  /// No description provided for @updateAvailableBuild.
  ///
  /// In en, this message translates to:
  /// **'Available build'**
  String get updateAvailableBuild;

  /// No description provided for @updateAvailableImportant.
  ///
  /// In en, this message translates to:
  /// **'An important update is available. Please update now.'**
  String get updateAvailableImportant;

  /// No description provided for @updateBannerAction.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get updateBannerAction;

  /// No description provided for @updateBannerDismiss.
  ///
  /// In en, this message translates to:
  /// **'Dismiss'**
  String get updateBannerDismiss;

  /// No description provided for @updateBannerMessage.
  ///
  /// In en, this message translates to:
  /// **'A new version is available'**
  String get updateBannerMessage;

  /// No description provided for @updateCheckAgain.
  ///
  /// In en, this message translates to:
  /// **'Check again'**
  String get updateCheckAgain;

  /// No description provided for @updateCheckFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t check for updates. Please try again later.'**
  String get updateCheckFailed;

  /// No description provided for @updateChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for updates…'**
  String get updateChecking;

  /// No description provided for @updateDeclined.
  ///
  /// In en, this message translates to:
  /// **'The update was not started.'**
  String get updateDeclined;

  /// No description provided for @updateDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading the update…'**
  String get updateDownloading;

  /// No description provided for @updateInstalledVersion.
  ///
  /// In en, this message translates to:
  /// **'Installed version'**
  String get updateInstalledVersion;

  /// No description provided for @updateInstalling.
  ///
  /// In en, this message translates to:
  /// **'Installing the update…'**
  String get updateInstalling;

  /// No description provided for @updateNow.
  ///
  /// In en, this message translates to:
  /// **'Update now'**
  String get updateNow;

  /// No description provided for @updateReadyToInstall.
  ///
  /// In en, this message translates to:
  /// **'The update is downloaded. Restart to finish.'**
  String get updateReadyToInstall;

  /// No description provided for @updateRestartToFinish.
  ///
  /// In en, this message translates to:
  /// **'Restart to finish'**
  String get updateRestartToFinish;

  /// No description provided for @updateScreenTitle.
  ///
  /// In en, this message translates to:
  /// **'App updates'**
  String get updateScreenTitle;

  /// No description provided for @updateStatus.
  ///
  /// In en, this message translates to:
  /// **'Update status'**
  String get updateStatus;

  /// No description provided for @updateUnsupported.
  ///
  /// In en, this message translates to:
  /// **'In-app updates are only available in the Google Play version of the Android app.'**
  String get updateUnsupported;

  /// No description provided for @updateUpToDate.
  ///
  /// In en, this message translates to:
  /// **'You\'re on the latest version.'**
  String get updateUpToDate;

  /// No description provided for @uploadExcel.
  ///
  /// In en, this message translates to:
  /// **'Upload Excel'**
  String get uploadExcel;

  /// No description provided for @uploadLogo.
  ///
  /// In en, this message translates to:
  /// **'Upload Logo'**
  String get uploadLogo;

  /// No description provided for @urdu.
  ///
  /// In en, this message translates to:
  /// **'اردو'**
  String get urdu;

  /// No description provided for @version.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get version;

  /// No description provided for @viewMonthlyStatement.
  ///
  /// In en, this message translates to:
  /// **'View monthly statement'**
  String get viewMonthlyStatement;

  /// No description provided for @whatsApp.
  ///
  /// In en, this message translates to:
  /// **'WhatsApp'**
  String get whatsApp;

  /// No description provided for @whatsNewContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get whatsNewContinue;

  /// No description provided for @whatsNewLatest.
  ///
  /// In en, this message translates to:
  /// **'Latest'**
  String get whatsNewLatest;

  /// No description provided for @whatsNewTitle.
  ///
  /// In en, this message translates to:
  /// **'What’s New'**
  String get whatsNewTitle;

  /// No description provided for @windowAc.
  ///
  /// In en, this message translates to:
  /// **'Window'**
  String get windowAc;

  /// No description provided for @windowAcLabel.
  ///
  /// In en, this message translates to:
  /// **'Window AC'**
  String get windowAcLabel;

  /// No description provided for @workExpenses.
  ///
  /// In en, this message translates to:
  /// **'Work Expenses'**
  String get workExpenses;

  /// No description provided for @yourShare.
  ///
  /// In en, this message translates to:
  /// **'Your Share'**
  String get yourShare;

  /// No description provided for @shellCompanyPayments.
  ///
  /// In en, this message translates to:
  /// **'Company Payments'**
  String get shellCompanyPayments;

  /// No description provided for @shellCustomerInvoices.
  ///
  /// In en, this message translates to:
  /// **'Customer Invoices'**
  String get shellCustomerInvoices;

  /// No description provided for @shellCustomerInvoicesTab.
  ///
  /// In en, this message translates to:
  /// **'Invoices'**
  String get shellCustomerInvoicesTab;

  /// No description provided for @companyPaymentsAmbiguous.
  ///
  /// In en, this message translates to:
  /// **'Multiple matching jobs — rejected'**
  String get companyPaymentsAmbiguous;

  /// No description provided for @companyPaymentsCompany.
  ///
  /// In en, this message translates to:
  /// **'Company'**
  String get companyPaymentsCompany;

  /// No description provided for @companyPaymentsConfirmReceipt.
  ///
  /// In en, this message translates to:
  /// **'Confirm company receipts'**
  String get companyPaymentsConfirmReceipt;

  /// No description provided for @companyPaymentsDuplicate.
  ///
  /// In en, this message translates to:
  /// **'Duplicate spreadsheet invoice — rejected'**
  String get companyPaymentsDuplicate;

  /// No description provided for @companyPaymentsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No jobs on this page.'**
  String get companyPaymentsEmpty;

  /// No description provided for @companyPaymentsFirstPage.
  ///
  /// In en, this message translates to:
  /// **'Back to first page'**
  String get companyPaymentsFirstPage;

  /// No description provided for @companyPaymentsHeader.
  ///
  /// In en, this message translates to:
  /// **'Header row'**
  String get companyPaymentsHeader;

  /// No description provided for @companyPaymentsLegacy.
  ///
  /// In en, this message translates to:
  /// **'Legacy paid status applies to the technicians currently assigned when first migrated. Older individual payouts cannot be reconstructed. This is not proof of a company receipt.'**
  String get companyPaymentsLegacy;

  /// No description provided for @companyPaymentsLoadError.
  ///
  /// In en, this message translates to:
  /// **'Could not load company payments.'**
  String get companyPaymentsLoadError;

  /// No description provided for @companyPaymentsLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading company jobs…'**
  String get companyPaymentsLoading;

  /// No description provided for @companyPaymentsManualReceipt.
  ///
  /// In en, this message translates to:
  /// **'Preview this receipt'**
  String get companyPaymentsManualReceipt;

  /// No description provided for @companyPaymentsMatched.
  ///
  /// In en, this message translates to:
  /// **'Matched — ready to confirm'**
  String get companyPaymentsMatched;

  /// No description provided for @companyPaymentsNextPage.
  ///
  /// In en, this message translates to:
  /// **'Load next 10 jobs'**
  String get companyPaymentsNextPage;

  /// No description provided for @companyPaymentsNoCompanies.
  ///
  /// In en, this message translates to:
  /// **'Add a company before reconciling receipts.'**
  String get companyPaymentsNoCompanies;

  /// No description provided for @companyPaymentsNoTechnicians.
  ///
  /// In en, this message translates to:
  /// **'No assigned technicians.'**
  String get companyPaymentsNoTechnicians;

  /// No description provided for @companyPaymentsNotReceived.
  ///
  /// In en, this message translates to:
  /// **'Company receipt not confirmed'**
  String get companyPaymentsNotReceived;

  /// No description provided for @companyPaymentsPageScope.
  ///
  /// In en, this message translates to:
  /// **'Receipt matching uses this company\'s invoice claims across all months and pages. Browsing below is month-scoped. Missing or inconsistent claims cannot be confirmed.'**
  String get companyPaymentsPageScope;

  /// No description provided for @companyPaymentsPayoutHelp.
  ///
  /// In en, this message translates to:
  /// **'Mark each assigned technician paid separately. The job is paid out only when every assigned technician is paid. This does not change lifecycle or company receipt.'**
  String get companyPaymentsPayoutHelp;

  /// No description provided for @companyPaymentsPayouts.
  ///
  /// In en, this message translates to:
  /// **'Technician payouts'**
  String get companyPaymentsPayouts;

  /// No description provided for @companyPaymentsPreview.
  ///
  /// In en, this message translates to:
  /// **'Preview matches'**
  String get companyPaymentsPreview;

  /// No description provided for @companyPaymentsPreviewHelp.
  ///
  /// In en, this message translates to:
  /// **'Select up to 5 matched receipts, then confirm. Duplicate, ambiguous and unfinished rows cannot be selected.'**
  String get companyPaymentsPreviewHelp;

  /// No description provided for @companyPaymentsReceiptOnly.
  ///
  /// In en, this message translates to:
  /// **'Company receipts and technician payouts are separate. Confirming a receipt never pays a technician.'**
  String get companyPaymentsReceiptOnly;

  /// No description provided for @companyPaymentsReceived.
  ///
  /// In en, this message translates to:
  /// **'Company receipt confirmed'**
  String get companyPaymentsReceived;

  /// No description provided for @companyPaymentsReference.
  ///
  /// In en, this message translates to:
  /// **'Company receipt reference (optional)'**
  String get companyPaymentsReference;

  /// No description provided for @companyPaymentsRetry.
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get companyPaymentsRetry;

  /// No description provided for @companyPaymentsSaving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get companyPaymentsSaving;

  /// No description provided for @companyPaymentsSheet.
  ///
  /// In en, this message translates to:
  /// **'Sheet'**
  String get companyPaymentsSheet;

  /// No description provided for @companyPaymentsTechPaid.
  ///
  /// In en, this message translates to:
  /// **'Technician paid'**
  String get companyPaymentsTechPaid;

  /// No description provided for @companyPaymentsTechUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Technician unpaid'**
  String get companyPaymentsTechUnpaid;

  /// No description provided for @companyPaymentsTitle.
  ///
  /// In en, this message translates to:
  /// **'Company Payments'**
  String get companyPaymentsTitle;

  /// No description provided for @companyPaymentsUnfinished.
  ///
  /// In en, this message translates to:
  /// **'Not a completed installation — rejected'**
  String get companyPaymentsUnfinished;

  /// No description provided for @companyPaymentsUnmatched.
  ///
  /// In en, this message translates to:
  /// **'No live job found through this company\'s invoice claim'**
  String get companyPaymentsUnmatched;

  /// No description provided for @companyPaymentsUpload.
  ///
  /// In en, this message translates to:
  /// **'Upload received-payment Excel (.xlsx)'**
  String get companyPaymentsUpload;

  /// No description provided for @companyPaymentsWorkbook.
  ///
  /// In en, this message translates to:
  /// **'Received-payment workbook'**
  String get companyPaymentsWorkbook;

  /// No description provided for @companyPaymentsWorkbookHelp.
  ///
  /// In en, this message translates to:
  /// **'Choose the sheet, header row and invoice column. Only invoice numbers are imported; amounts and payout columns are ignored. Maximum 2,000 non-empty data rows and 5 MB; larger files are rejected, never truncated. Match and confirm 5 reference rows at a time.'**
  String get companyPaymentsWorkbookHelp;

  /// No description provided for @customerInvoiceBankName.
  ///
  /// In en, this message translates to:
  /// **'Bank name'**
  String get customerInvoiceBankName;

  /// No description provided for @customerInvoiceAddress.
  ///
  /// In en, this message translates to:
  /// **'Customer address'**
  String get customerInvoiceAddress;

  /// No description provided for @customerInvoiceBuyerVatOptional.
  ///
  /// In en, this message translates to:
  /// **'Customer VAT number (optional)'**
  String get customerInvoiceBuyerVatOptional;

  /// No description provided for @customerInvoiceCountryCode.
  ///
  /// In en, this message translates to:
  /// **'Country code (2 letters)'**
  String get customerInvoiceCountryCode;

  /// No description provided for @customerInvoiceCreate.
  ///
  /// In en, this message translates to:
  /// **'Create invoice'**
  String get customerInvoiceCreate;

  /// No description provided for @customerInvoiceDesign.
  ///
  /// In en, this message translates to:
  /// **'Design invoice'**
  String get customerInvoiceDesign;

  /// No description provided for @customerInvoiceCustomerArabic.
  ///
  /// In en, this message translates to:
  /// **'Customer name (Arabic)'**
  String get customerInvoiceCustomerArabic;

  /// No description provided for @customerInvoiceDescriptionArabic.
  ///
  /// In en, this message translates to:
  /// **'Description (Arabic)'**
  String get customerInvoiceDescriptionArabic;

  /// No description provided for @customerInvoiceEditDraft.
  ///
  /// In en, this message translates to:
  /// **'Edit draft'**
  String get customerInvoiceEditDraft;

  /// No description provided for @customerInvoiceExtraServices.
  ///
  /// In en, this message translates to:
  /// **'Extra services'**
  String get customerInvoiceExtraServices;

  /// No description provided for @customerInvoiceExtraServicesHint.
  ///
  /// In en, this message translates to:
  /// **'Invoice customer extras such as brackets, extra pipes, tape and labour. Enter customer details or optionally select an existing job to prefill and link it; company installation payments are not included. Every PDF includes English and Arabic together.'**
  String get customerInvoiceExtraServicesHint;

  /// No description provided for @customerInvoiceIban.
  ///
  /// In en, this message translates to:
  /// **'IBAN'**
  String get customerInvoiceIban;

  /// No description provided for @customerInvoiceJobOptionalHint.
  ///
  /// In en, this message translates to:
  /// **'Enter customer details below, or select an existing job to prefill and link this invoice.'**
  String get customerInvoiceJobOptionalHint;

  /// No description provided for @customerInvoiceLabour.
  ///
  /// In en, this message translates to:
  /// **'Labour'**
  String get customerInvoiceLabour;

  /// No description provided for @customerInvoiceSelectJob.
  ///
  /// In en, this message translates to:
  /// **'Select existing job / customer'**
  String get customerInvoiceSelectJob;

  /// No description provided for @customerInvoiceTermsArabic.
  ///
  /// In en, this message translates to:
  /// **'Terms (Arabic)'**
  String get customerInvoiceTermsArabic;

  /// No description provided for @customerInvoiceTermsEnglish.
  ///
  /// In en, this message translates to:
  /// **'Terms (English)'**
  String get customerInvoiceTermsEnglish;

  /// No description provided for @customerInvoiceUnit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get customerInvoiceUnit;

  /// No description provided for @customerInvoicesTitle.
  ///
  /// In en, this message translates to:
  /// **'Customer Invoices'**
  String get customerInvoicesTitle;

  /// No description provided for @sharedInstallSplitEvenly.
  ///
  /// In en, this message translates to:
  /// **'Split whole units evenly'**
  String get sharedInstallSplitEvenly;

  /// No description provided for @sharedInstallWholeUnitsHint.
  ///
  /// In en, this message translates to:
  /// **'Choose each AC type and allocate whole units. An even split leaves any remainder for you to assign by agreement; no fractions or points.'**
  String get sharedInstallWholeUnitsHint;

  /// No description provided for @companyPaymentsFirstCompanies.
  ///
  /// In en, this message translates to:
  /// **'Back to first companies'**
  String get companyPaymentsFirstCompanies;

  /// No description provided for @companyPaymentsNextCompanies.
  ///
  /// In en, this message translates to:
  /// **'Next 10 companies'**
  String get companyPaymentsNextCompanies;

  /// No description provided for @companyPaymentsRecordedPayouts.
  ///
  /// In en, this message translates to:
  /// **'Recorded payouts (latest timestamp per technician; not current paid state)'**
  String get companyPaymentsRecordedPayouts;

  /// No description provided for @companyPaymentsArchivedPayouts.
  ///
  /// In en, this message translates to:
  /// **'Archived payout records'**
  String get companyPaymentsArchivedPayouts;

  /// No description provided for @companyPaymentsNoArchivedPayouts.
  ///
  /// In en, this message translates to:
  /// **'No archived payout records.'**
  String get companyPaymentsNoArchivedPayouts;

  /// No description provided for @companyPaymentsLoadingPayoutHistory.
  ///
  /// In en, this message translates to:
  /// **'Loading payout history…'**
  String get companyPaymentsLoadingPayoutHistory;

  /// No description provided for @companyPaymentsLoadMorePayoutHistory.
  ///
  /// In en, this message translates to:
  /// **'Load more payout history'**
  String get companyPaymentsLoadMorePayoutHistory;

  /// No description provided for @companyPaymentsBatchRows.
  ///
  /// In en, this message translates to:
  /// **'Workbook reference rows'**
  String get companyPaymentsBatchRows;

  /// No description provided for @companyPaymentsNextBatch.
  ///
  /// In en, this message translates to:
  /// **'Match next 5 reference rows'**
  String get companyPaymentsNextBatch;

  /// No description provided for @companyPaymentsPreviousBatch.
  ///
  /// In en, this message translates to:
  /// **'Match previous 5 reference rows'**
  String get companyPaymentsPreviousBatch;

  /// No description provided for @importPaymentSeparate.
  ///
  /// In en, this message translates to:
  /// **'Job import does not confirm company receipts or technician payouts. Any source payment columns are kept as reference only. Reconcile receipts and record each technician\'s payout in Company Payments.'**
  String get importPaymentSeparate;

  /// No description provided for @ingestHistoricalHint.
  ///
  /// In en, this message translates to:
  /// **'Add past installation or maintenance jobs manually with their original date, or upload Excel using its mapped dates.'**
  String get ingestHistoricalHint;

  /// No description provided for @ingestHistoricalMode.
  ///
  /// In en, this message translates to:
  /// **'Historical'**
  String get ingestHistoricalMode;

  /// No description provided for @ingestTodayHint.
  ///
  /// In en, this message translates to:
  /// **'Enter today\'s installation or maintenance job, or upload the company\'s Excel.'**
  String get ingestTodayHint;

  /// No description provided for @ingestTodayMode.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get ingestTodayMode;

  /// No description provided for @whatsNewHistory.
  ///
  /// In en, this message translates to:
  /// **'Release history'**
  String get whatsNewHistory;

  /// No description provided for @whatsNewLoadFailed.
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t open release notes. Try again from Settings.'**
  String get whatsNewLoadFailed;

  /// No description provided for @importStagedMissingClientContact.
  ///
  /// In en, this message translates to:
  /// **'Client contact is missing'**
  String get importStagedMissingClientContact;

  /// No description provided for @customerInvoiceActions.
  ///
  /// In en, this message translates to:
  /// **'Invoice actions'**
  String get customerInvoiceActions;

  /// No description provided for @customerInvoiceAmountReceived.
  ///
  /// In en, this message translates to:
  /// **'Total amount received to date'**
  String get customerInvoiceAmountReceived;

  /// No description provided for @customerInvoiceBadDebt.
  ///
  /// In en, this message translates to:
  /// **'Write off as bad debt'**
  String get customerInvoiceBadDebt;

  /// No description provided for @customerInvoiceBadDebtAmount.
  ///
  /// In en, this message translates to:
  /// **'Written-off amount: {amount}'**
  String customerInvoiceBadDebtAmount(String amount);

  /// No description provided for @customerInvoiceBadDebtDate.
  ///
  /// In en, this message translates to:
  /// **'Written off on {date}'**
  String customerInvoiceBadDebtDate(String date);

  /// No description provided for @customerInvoiceBadDebtReason.
  ///
  /// In en, this message translates to:
  /// **'Write-off reason'**
  String get customerInvoiceBadDebtReason;

  /// No description provided for @customerInvoiceBadDebtSaved.
  ///
  /// In en, this message translates to:
  /// **'Remaining balance written off.'**
  String get customerInvoiceBadDebtSaved;

  /// No description provided for @customerInvoiceInvalidPaymentAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid amount. A partial payment must be greater than 0 and less than the invoice total.'**
  String get customerInvoiceInvalidPaymentAmount;

  /// No description provided for @customerInvoiceIssuerRequired.
  ///
  /// In en, this message translates to:
  /// **'Select the roster technician who requested this invoice.'**
  String get customerInvoiceIssuerRequired;

  /// No description provided for @customerInvoiceIssuerTechnician.
  ///
  /// In en, this message translates to:
  /// **'Technician requesting this invoice'**
  String get customerInvoiceIssuerTechnician;

  /// No description provided for @customerInvoiceJobDate.
  ///
  /// In en, this message translates to:
  /// **'Job date: {date}'**
  String customerInvoiceJobDate(String date);

  /// No description provided for @customerInvoiceJobReference.
  ///
  /// In en, this message translates to:
  /// **'Job ref {reference}'**
  String customerInvoiceJobReference(String reference);

  /// No description provided for @customerInvoiceJobSourceInvoice.
  ///
  /// In en, this message translates to:
  /// **'Source company invoice: {invoiceNumber}'**
  String customerInvoiceJobSourceInvoice(String invoiceNumber);

  /// No description provided for @customerInvoiceJobTechnicians.
  ///
  /// In en, this message translates to:
  /// **'Assigned technicians: {names}'**
  String customerInvoiceJobTechnicians(String names);

  /// No description provided for @customerInvoiceMarkPaid.
  ///
  /// In en, this message translates to:
  /// **'Mark paid'**
  String get customerInvoiceMarkPaid;

  /// No description provided for @customerInvoiceMarkUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Mark unpaid'**
  String get customerInvoiceMarkUnpaid;

  /// No description provided for @customerInvoicePaymentBadDebt.
  ///
  /// In en, this message translates to:
  /// **'Bad debt'**
  String get customerInvoicePaymentBadDebt;

  /// No description provided for @customerInvoicePaymentNoHistory.
  ///
  /// In en, this message translates to:
  /// **'Changing payment status replaces the current total received. No payment history is stored, and invoice payments do not update Money.'**
  String get customerInvoicePaymentNoHistory;

  /// No description provided for @customerInvoicePaymentPaid.
  ///
  /// In en, this message translates to:
  /// **'Paid'**
  String get customerInvoicePaymentPaid;

  /// No description provided for @customerInvoicePaymentPartial.
  ///
  /// In en, this message translates to:
  /// **'Partially paid'**
  String get customerInvoicePaymentPartial;

  /// No description provided for @customerInvoicePaymentState.
  ///
  /// In en, this message translates to:
  /// **'Payment status'**
  String get customerInvoicePaymentState;

  /// No description provided for @customerInvoicePaymentUnpaid.
  ///
  /// In en, this message translates to:
  /// **'Unpaid'**
  String get customerInvoicePaymentUnpaid;

  /// No description provided for @customerInvoicePaymentUpdated.
  ///
  /// In en, this message translates to:
  /// **'Invoice payment status updated.'**
  String get customerInvoicePaymentUpdated;

  /// No description provided for @customerInvoiceSetPartial.
  ///
  /// In en, this message translates to:
  /// **'Set partial payment'**
  String get customerInvoiceSetPartial;

  /// No description provided for @customerInvoiceUnlinkJob.
  ///
  /// In en, this message translates to:
  /// **'Remove job link'**
  String get customerInvoiceUnlinkJob;

  /// No description provided for @importColumnExamples.
  ///
  /// In en, this message translates to:
  /// **'Examples from rows'**
  String get importColumnExamples;

  /// No description provided for @importColumnNoExamples.
  ///
  /// In en, this message translates to:
  /// **'No non-empty sample cells found in the preview rows.'**
  String get importColumnNoExamples;

  /// No description provided for @importMappingContinue.
  ///
  /// In en, this message translates to:
  /// **'Preview rows'**
  String get importMappingContinue;

  /// No description provided for @customerInvoiceBadDebtReasonRequired.
  ///
  /// In en, this message translates to:
  /// **'Enter a write-off reason.'**
  String get customerInvoiceBadDebtReasonRequired;

  /// No description provided for @customerInvoiceInvalidWriteOffAmount.
  ///
  /// In en, this message translates to:
  /// **'Enter an amount received of 0 or more and less than the invoice total.'**
  String get customerInvoiceInvalidWriteOffAmount;

  /// No description provided for @customerInvoiceLinkJob.
  ///
  /// In en, this message translates to:
  /// **'Link or change linked job'**
  String get customerInvoiceLinkJob;

  /// No description provided for @importRowIssueFormulaReview.
  ///
  /// In en, this message translates to:
  /// **'Mapped value is a formula or spreadsheet error. Replace it with a reviewed fixed value before import.'**
  String get importRowIssueFormulaReview;

  /// No description provided for @importRowIssueRepeatedHeader.
  ///
  /// In en, this message translates to:
  /// **'This row repeats the detected column headers and is blocked from import.'**
  String get importRowIssueRepeatedHeader;

  /// No description provided for @importScanEmptySheets.
  ///
  /// In en, this message translates to:
  /// **'{count} empty worksheet(s) found; no records will be imported from them.'**
  String importScanEmptySheets(int count);

  /// No description provided for @importScanFormulaCells.
  ///
  /// In en, this message translates to:
  /// **'{count} formula/error cell(s) found in this worksheet. Mapped formula cells are blocked for review.'**
  String importScanFormulaCells(int count);

  /// No description provided for @importScanNoHeaderSheets.
  ///
  /// In en, this message translates to:
  /// **'{count} worksheet(s) with content have no detected header and are excluded from import. Review them in the source workbook.'**
  String importScanNoHeaderSheets(int count);

  /// No description provided for @importScanRepeatedHeaders.
  ///
  /// In en, this message translates to:
  /// **'{count} repeated header row(s) detected and blocked for review.'**
  String importScanRepeatedHeaders(int count);

  /// No description provided for @importScanVisibilityUnavailable.
  ///
  /// In en, this message translates to:
  /// **'This reader cannot identify hidden sheets, rows, or columns. Check the original workbook before importing.'**
  String get importScanVisibilityUnavailable;

  /// No description provided for @importRowIssueUnmappedExtraValues.
  ///
  /// In en, this message translates to:
  /// **'This row has values outside the detected headers. Review its column alignment before import.'**
  String get importRowIssueUnmappedExtraValues;

  /// No description provided for @importScanEmptySheetNames.
  ///
  /// In en, this message translates to:
  /// **'Empty sheets: {names}'**
  String importScanEmptySheetNames(String names);

  /// No description provided for @importScanExtraValues.
  ///
  /// In en, this message translates to:
  /// **'{count} row(s) have values beyond the detected headers and are blocked for review.'**
  String importScanExtraValues(int count);

  /// No description provided for @importScanNoHeaderSheetNames.
  ///
  /// In en, this message translates to:
  /// **'Sheets needing header review: {names}'**
  String importScanNoHeaderSheetNames(String names);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'en', 'ur'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'en':
      return AppLocalizationsEn();
    case 'ur':
      return AppLocalizationsUr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
