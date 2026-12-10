class AppConstants {
  AppConstants._();

  /// Shared-install group key token for jobs without a company (frozen
  /// InvoiceUtils contract; matches InvoiceClaimService.noCompanyToken).
  static const String noCompanyKey = 'no-company';

  static const String appName = 'AC Techs';
  static const String firebaseProject = 'actechs-d415e';

  // Collections — every collection except `users` lives under users/{uid}/.
  static const String usersCollection = 'users';
  static const String settingsCollection = 'settings';
  static const String jobsCollection = 'jobs';
  static const String technicianPayoutHistoryCollection =
      'technician_payout_history';
  static const String techniciansCollection = 'technicians';
  static const String companiesCollection = 'companies';
  static const String invoiceClaimsCollection = 'invoice_claims';
  static const String dailyInvoicesCollection = 'daily_invoices';
  static const String acInstallsCollection = 'ac_installs';
  static const String expensesCollection = 'expenses';
  static const String earningsCollection = 'earnings';
  static const String brandingDocId = 'branding';

  // Invoicing / ZATCA and import mapping.
  static const String invoicesCollection = 'invoices';
  static const String importPresetsCollection = 'import_presets';
  static const String importBatchesCollection = 'import_batches';
  static const String invoiceProfileDocId = 'invoice_profile';
  static const String invoiceSequenceDocId = 'invoice_sequence';
  static const String phoneCountryPreferenceDocId = 'phone_country_preference';

  // Data caps (mirrored in firestore.rules).
  static const int maxInvoiceLines = 200;
  static const int maxImportMappings = 40;
  static const int maxImportBatchJobIds = 2000;
  static const int maxImportCommitChunk = 200;
  static const int invoiceNumberSequenceDigits = 6;
  static const int maxBatchOperations = 400;
  static const int maxVisitsPerJob = 50;
  static const int maxAssignmentLogPerJob = 50;
  static const int maxTechniciansPerOwner = 200;
  static const int maxTechnicianPhones = 4;
  static const int maxListQueryLimit = 500;
  static const int payoutHistoryPageSize = 10;

  /// Technician phone countries supported by the phone picker: the full
  /// global list lives in `CountryDialCode.all` / `PhoneNormalizer.countries`.

  static const String expenseTypeWork = 'work';
  static const String expenseTypeHome = 'home';
  static const String unitTypeSplitAc = 'Split AC';
  static const String unitTypeWindowAc = 'Window AC';
  static const String unitTypeFreestandingAc = 'Freestanding AC';
  static const String unitTypeCassetteAc = 'Cassette AC';
  static const String unitTypeDuctAc = 'Duct AC';
  static const String unitTypeUninstallOld = 'Uninstallation (Old AC)';
  static const String unitTypeUninstallSplit = 'Uninstallation Split';
  static const String unitTypeUninstallWindow = 'Uninstallation Window';
  static const String unitTypeUninstallFreestanding =
      'Uninstallation Freestanding';
  static const String unitTypeUninstallCassette = 'Uninstallation Cassette';
  static const String unitTypeUninstallDuct = 'Uninstallation Duct';

  // AC Service Types — what the owner records per invoice
  static const List<String> acUnitTypes = [
    unitTypeSplitAc,
    unitTypeWindowAc,
    unitTypeFreestandingAc,
    unitTypeCassetteAc,
    unitTypeDuctAc,
    unitTypeUninstallOld,
    unitTypeUninstallSplit,
    unitTypeUninstallWindow,
    unitTypeUninstallFreestanding,
    unitTypeUninstallCassette,
    unitTypeUninstallDuct,
  ];

  // Expense Categories
  static const List<String> expenseCategories = [
    'Food',
    'Petrol',
    'Pipes',
    'Tools',
    'Tape',
    'Insulation',
    'Gas',
    'Other Consumables',
    'House Rent',
    'Other',
  ];

  // Earning Categories (IN — money earned from services / sales)
  static const List<String> earningCategories = [
    'Installed Bracket',
    'Installed Extra Pipe',
    'Old AC Removal',
    'Old AC Installation',
    'Sold Old AC',
    'Sold Scrap',
    'Other',
  ];

  // Home Chore Expense Categories (personal groceries etc.)
  static const List<String> homeChoreCategories = [
    'Bread/Roti',
    'Meat',
    'Chicken',
    'Tea',
    'Sugar',
    'Rice',
    'Vegetables',
    'Cooking Oil',
    'Milk',
    'Spices',
    'Other Groceries',
  ];

  // Language Codes
  static const String langEnglish = 'en';
  static const String langUrdu = 'ur';
  static const String langArabic = 'ar';

  // Free Tier Limits
  static const int maxFirestoreReadsPerDay = 50000;
  static const int maxFirestoreWritesPerDay = 20000;

  // SharedPreferences keys — canonical source. Use these instead of
  // private const duplicates in individual files (CQA-001, CQA-002).
  static const String clearFirestoreCacheOnLaunchKey =
      'clear_firestore_cache_on_launch';
  static const String rememberEmailKey = 'remember_email';
  static const String rememberMeKey = 'remember_me';
  static const String lastSeenVersionKey = 'last_seen_version';

  // Firebase / Android deployment constants (CQA-003)
  static const String webAppUrl = 'https://actechs-d415e.web.app';
  static const String aboutUsUrl =
      'https://actechs-d415e.web.app/about-us.html';
  static const String privacyPolicyUrl =
      'https://actechs-d415e.web.app/privacy-policy.html';
  static const String androidPackageName = 'com.actechs.pk';
  static const String androidMinimumVersion = '29';
}
