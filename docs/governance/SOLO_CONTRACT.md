# Solo Model — Cross-Agent Implementation Contract

Binding for every implementation agent. Source plan:
[SOLO_MODEL_PLAN.md](SOLO_MODEL_PLAN.md). Decision: D-008. Pre-pivot backup of
the whole tree (read-only reference for old code): `D:\AcTechs_pre_solo_backup`.

## 0. Working rules (all agents)

1. Edit **only the files you own** (your task lists them). Never touch another
   agent's files. If you need something from another area, read its file; if it
   does not exist yet, code against this contract and note the assumption in
   your final report.
2. **Do not run** `flutter pub get/upgrade`, `dart run build_runner`,
   `flutter gen-l10n`, `flutter test` (whole suite), `flutter build`, or any
   deploy/firebase command unless your task says you own it. Verify with
   `dart analyze <your files>` (scoped paths only) and, for your own tests,
   `flutter test <your test files>`. Errors in files you do not own are
   expected until integration — ignore them, fix only your own.
3. Models are **only** created/changed in Wave 1 (freezed generation). In later
   waves use plain Dart classes in your own file if you need a new type.
4. Never commit, push, deploy, or modify production data.
5. Use `AppConstants.*` for every collection/doc name, `context.l10n.*` for all
   user text, theme tokens (`AppColors`, `DesignTokens`, `Theme.of(context)`),
   `AppFormatters.*`, `NumeralNormalizer` (Western digits everywhere), const
   constructors, trailing commas. No inline `Color(0x…)` / `TextStyle(…)`.
6. **Localization:** do NOT edit `lib/l10n/*.arb`. Put every new string your
   code needs in `lib/l10n/pending/<your-task-id>.json` as
   `{"en": {"key": "text"}, "ur": {...}, "ar": {...}}` (all three languages,
   accurate Urdu/Arabic). Use camelCase keys prefixed by your area. Reference
   them as `context.l10n.<key>`; they are merged into the ARBs at integration.
   Reuse existing keys (grep the en ARB in the backup/current tree) before
   inventing new ones.
7. No role language anywhere (admin, supervisor, technician *account*,
   approval, workspace, tenant, superadmin). A *technician* is only a roster
   profile (name + phones). The user is the **owner**.
8. Errors: repositories wrap Firestore calls and throw `AppException`
   subclasses (see `core/models/app_exception.dart`); never leak raw Firebase
   errors to UI; never convert failures into silent `null`/empty.
9. Data budget (Spark): ≤40 reads and ≤15 writes per active user per day.
   Every query has `limit()`; no per-day listeners (derive from monthly);
   one-shot `get()` + cache for roster/companies; no whole-collection reads;
   batches ≤400 operations.
10. Keep files < 800 lines where practical; split widgets into
    private/extracted files in your own folder.
11. Behavior tests: each task adds focused tests in `test/` for behavior it
    introduces (own files only), using `fake_cloud_firestore` or widget tests.
12. Your final message: files created/edited/deleted, public API you exposed
    (signatures), assumptions, pending-l10n file, known gaps. Be concise.

## 1. Paths and constants

All data under `users/{uid}/…` (owner subtree). `lib/core/constants/app_constants.dart`
exposes (foundation task defines exactly these, removes the old role/workspace/
settlement/shared-install/approval constants, keeps unit types, categories,
language codes, URLs, prefs keys):

```text
usersCollection='users'           settingsCollection='settings'
jobsCollection='jobs'             techniciansCollection='technicians'
companiesCollection='companies'   invoiceClaimsCollection='invoice_claims'
dailyInvoicesCollection='daily_invoices'
acInstallsCollection='ac_installs'
expensesCollection='expenses'     earningsCollection='earnings'
brandingDocId='branding'
maxBatchOperations=400  maxVisitsPerJob=50  maxAssignmentLogPerJob=50
maxTechniciansPerOwner=200  maxTechnicianPhones=4  maxListQueryLimit=500
playIntegrityEnabled etc. unchanged
```

`lib/core/data/owner_paths.dart`:

```dart
class OwnerPaths {
  const OwnerPaths(this.firestore, this.uid);
  final FirebaseFirestore firestore; final String uid;
  DocumentReference<Map<String, dynamic>> get userDoc;
  CollectionReference<Map<String, dynamic>> get jobs;
  CollectionReference<Map<String, dynamic>> get technicians;
  CollectionReference<Map<String, dynamic>> get companies;
  CollectionReference<Map<String, dynamic>> get invoiceClaims;
  CollectionReference<Map<String, dynamic>> get dailyInvoices;
  CollectionReference<Map<String, dynamic>> get acInstalls;
  CollectionReference<Map<String, dynamic>> get expenses;
  CollectionReference<Map<String, dynamic>> get earnings;
  DocumentReference<Map<String, dynamic>> get brandingDoc; // settings/branding
}
```

Auth providers (in `features/auth/providers/auth_providers.dart`, written by the
auth task): `authStateProvider` (`StreamProvider<User?>`),
`currentUserProvider` (`StreamProvider<UserModel?>`), `ownerUidProvider`
(`Provider<String?>`), `ownerPathsProvider` (`Provider<OwnerPaths>`; throws
`AppException` `NoOwnerSession` when signed out — stream providers must check
`ownerUidProvider` first and return an empty stream/list when null). Every
repository provider is `Provider<XRepository>` built from `ownerPathsProvider`
and is invalidated on sign-out.

## 2. Models (freezed + json_serializable, `lib/core/models/`, barrel `models.dart`)

Timestamps use the existing `_timestampFromJson/_timestampToJson` helper
pattern. All new fields have `@Default` so partial docs deserialize.
`fromFirestore(DocumentSnapshot)` + `toFirestore()` (omit `id`) on every model.

**UserModel** `{uid, name, email, language='en', themeMode='dark', phone='',
deletionState='' ('' | 'wiping'), createdAt}`. No role/workspace/isActive.
Delete `workspace_model.dart`.

**TechnicianPhone** `{e164, country (ISO 3166-1 alpha-2), isPrimary=false}`.
**TechnicianProfile** `{id, name, phones: List<TechnicianPhone>, note='',
archived=false, createdAt, updatedAt}`; extension: `primaryPhone` (primary or
first or ''), `displayName`, `hasPhone`. Names may repeat; `id` unique.

**JobStatus** `{open, completed, partial, postponed, cancelled}` stored as
`name`. **JobPaymentStatus** `{unpaid, paid}` stored as `name`.
**AcUnit**, **InvoiceCharges** — keep as in the existing job model file.
**JobVisit** `{at, technicianId, technicianName, kind ('install'|'maintenance'|'followup'), unitsDone=0, note=''}`.
**TechnicianAssignmentEntry** `{at, fromTechnicianId, fromTechnicianName, toTechnicianId, toTechnicianName}`.
**TechnicianShare** `{technicianId, technicianName, technicianPhone, units: List<AcUnit>, bracketCount=0}`.

**JobModel** `{id, companyId='', companyName='', invoiceNumber (required),
clientName (required string; may be empty only for imported jobs with a
nonblank contact), clientContact='', customerCity='', customerArea='',
jobType=installation (installation|maintenance), acUnits: List<AcUnit>, charges:
InvoiceCharges?, date, technicianId='', technicianName='', technicianPhone='',
status=open, paymentStatus=unpaid, paidAt, companyReceivedAt,
companyReceiptReference='', technicianPayouts: Map<String,dynamic> (legacy),
activeTechnicianPayouts: Map<String,dynamic>, payoutsVersioned=false,
paidTechnicianIds: List<String>,
unitsPending=0, pendingReason='',
visits: List<JobVisit>, assignmentLog: List<TechnicianAssignmentEntry>,
technicianShares: List<TechnicianShare>, expenses=0.0, expenseNote='', note='',
sourceDailyInvoiceId='', importMeta: Map<String,dynamic>, createdAt, updatedAt,
isDeleted=false, deletedAt}`. Extensions: `isPaid`, `totalUnits`,
`hasTechnician`, `unitsByType`, `sharesMatchUnits` (checksum: sum of share
units per type == acUnits per type, true when no shares). The technician
name/phone on the job are **snapshots**; reports default to the job's current
technician. Maintenance accepts no units and no shared allotment. Manual
ingestion uses `createJob(recordIntake: true)` to atomically create the
converted daily invoice, claim and job. The same canonical form serves
ingestion and editing. Every imported job must have a nonblank contact, whether
or not its client name is present. See [operations flow](OPERATIONS_FLOW.md).

Under [D-009](DECISION_REGISTER.md), company receipt is independent of payout
and must already be persisted before recording a new payout.
`activeTechnicianPayouts` retains timestamps only for current assignees
(maximum 10); `paidTechnicianIds` contains only currently paid assignees.
Departed-technician history is stored in
`users/{uid}/technician_payout_history/` and remains owner-scoped. The old
`technicianPayouts` map is read-only compatibility data and must not be erased
or rewritten during ordinary updates. Aggregate `paymentStatus` becomes `paid`
only when every current assignee is paid, with `paidAt` null while unpaid.
Reassignment archives departing active payout timestamps and never auto-pays
incoming or returning technicians. Production backfill is a separate gated
operation; this client/schema change does not perform it.
`payoutsVersioned` distinguishes explicit state from readable legacy aggregate
paid records; legacy paid never implies company receipt. New/imported jobs
start unpaid. Imported payment columns remain source metadata only.

**AcInstallModel / ExpenseModel / EarningModel**: keep every existing field
except approval/review/status/reviewedBy/adminNote/techId/techName; add
`technicianId=''`, `technicianName=''` (optional attribution; '' = owner),
`isDeleted`, `deletedAt`, `createdAt`, `updatedAt` where missing. Keep
`PaymentType` only if still used by an owner ledger field; remove
`settlement`.

**CompanyModel**: keep (no supervisor linkage). **InvoiceClaimModel**: keep
fields; drop techId → `jobId` + `technicianId`.
**DailyInvoiceModel** (replaces DailyInvoiceAssignmentModel) `{id, companyId,
companyName, invoiceNumber, clientName='', clientContact='', customerCity='',
customerArea='', jobType (installation|maintenance; default installation),
acUnits=[], unitsExpected=0,
date, technicianId='', technicianName='', technicianPhone='', status
(DailyInvoiceStatus: pending|converted|dismissed), jobId='', source
('manual'|'excel'|'ocr'), note='', createdAt, updatedAt}`.
**AppBrandingConfig**: keep. Delete: `approval_config`, `approval_history_entry`,
`month_closure_event`, `shared_install_aggregate`, `admin_job_summary`,
`daily_invoice_assignment_model`, `workspace_model`, `country_dial_code`
stays for the worldwide phone picker (default PK).
`app_exception.dart`: keep, remove role/approval/settlement/period-lock
variants, add `TechnicianException` (duplicatePhone, notFound, limitReached),
`NoOwnerSession`, `AccountWipeException`.

`InvoiceUtils.normalize*` is **FROZEN** — do not edit.

## 3. Firestore rules contract (owner subtree)

`match /users/{uid}` : read/create/update only if `request.auth.uid == uid`;
create requires `email_verified`; delete only by owner. Every subcollection
under `users/{uid}/…` follows the same owner check, writes additionally require
`request.auth.token.email_verified == true`, a key allow-list matching the
models above (unknown keys denied), type/size validators (strings ≤ field cap,
arrays ≤ caps above, numbers finite and bounded), immutable `createdAt`, no
`get()`/`exists()` calls, no ternary-get. Delete allowed for the owner on all
subcollections (needed for account wipe). Default deny elsewhere.

## 5. Screen contract (class → file; the router imports exactly these)

The standard D-009 drawer groups `/profile` and `/settings` under the account
identity, using profile values with Auth identity fallback. Business destinations
remain separate from the account group.

`AcTechsApp` mounts `AppUpdateBoundary` above routed content so the launch check
survives route changes and does not block authentication. `/update` is available
through auth/recovery redirects; this exception grants no owner-data access.
The global boundary supplies an explicit router callback because it is above
the router's inherited context. Only Play-installed Android builds check Play;
errors are visible and explicitly retryable, not automatically polled.

After its first frame, the signed-in shell invokes `WhatsNewChecker`; the
installed build is marked seen only after dismissal. Notes/history support
en/ur/ar. The startup update notice is not a competing modal.

| Route | Class (ctor) | File |
| --- | --- | --- |
| `/splash` | `SplashScreen()` | `features/auth/presentation/splash_screen.dart` |
| `/login` | `LoginScreen()` | `features/auth/presentation/login_screen.dart` |
| `/register` | `RegisterScreen()` | `features/auth/presentation/register_screen.dart` |
| `/verify-email` | `VerifyEmailScreen()` | `features/auth/presentation/verify_email_screen.dart` |
| `/forgot-password` | `ForgotPasswordScreen()` | `features/auth/presentation/forgot_password_screen.dart` |
| shell | `AppShell({required StatefulNavigationShell navigationShell})` | `features/shell/presentation/app_shell.dart` |
| `/today` | `TodayScreen()` | `features/home/presentation/today_screen.dart` |
| `/jobs` | `JobsScreen({String? initialTechnicianId, String? initialCompanyId, String? initialPayment})` | `features/jobs/presentation/jobs_screen.dart` |
| `/jobs/:id/edit` | `SubmitJobScreen({String? jobId, String? fromDailyInvoiceId})` | `features/jobs/presentation/submit_job_screen.dart` |
| `/jobs/new` | Compatibility redirect to `/invoices`, preserving source query | `routing/app_router.dart` |
| `/jobs/:id` | `JobDetailsScreen({required String jobId})` | `features/jobs/presentation/job_details_screen.dart` |
| `/invoices` | `InvoicesScreen({String? fromDailyInvoiceId})` (canonical ingestion form) | `features/invoices/presentation/invoices_screen.dart` |
| `/money` | `DailyInOutScreen({DateTime? selectedDate})` | `features/money/presentation/daily_in_out_screen.dart` |
| `/installs` | `AcInstallationsScreen()` | `features/money/presentation/ac_installations_screen.dart` |
| `/summary` | `MonthlySummaryScreen()` | `features/money/presentation/monthly_summary_screen.dart` |
| `/billing` | `BillingScreen()` (Customer Invoices tab) | `features/invoices/presentation/billing/billing_screen.dart` |
| `/billing/new` | `InvoiceEditorScreen(...)` | `features/invoices/presentation/billing/invoice_editor_screen.dart` |
| `/billing/setup` | `InvoiceProfileScreen()` | `features/invoices/presentation/billing/invoice_profile_screen.dart` |
| `/billing/:id` | `InvoiceViewScreen({required String invoiceId})` | `features/invoices/presentation/billing/invoice_view_screen.dart` |
| `/invoice-profile` | Compatibility route to `InvoiceProfileScreen()` | `routing/app_router.dart` |
| `/about` | `AboutScreen()` | `features/settings/presentation/legal/about_screen.dart` |
| `/privacy-policy` | `PrivacyPolicyScreen()` | `features/settings/presentation/legal/privacy_policy_screen.dart` |
| `/account-deletion` | `AccountDeletionInfoScreen()` | `features/settings/presentation/legal/account_deletion_info_screen.dart` |
| `/technicians` | `TechniciansScreen()` | `features/technicians/presentation/technicians_screen.dart` |
| `/technicians/:id` | `TechnicianDetailScreen({required String technicianId})` | `features/technicians/presentation/technician_detail_screen.dart` |
| `/companies` | `CompaniesScreen()` | `features/companies/presentation/companies_screen.dart` |
| `/payments` | `PaymentsScreen()` | `features/payments/presentation/payments_screen.dart` |
| `/reports` | `ReportsHubScreen()` | `features/reports/presentation/reports_hub_screen.dart` |
| `/statement` | `MonthlyStatementScreen({required MonthlyStatementArgs args})` (`MonthlyStatementArgs{DateTime month, String? technicianId, String? companyId}` defined in the same file) | `features/reports/presentation/monthly_statement_screen.dart` |
| `/invoices/import` | `HistoricalImportScreen({bool todayOnly = false, JobType initialJobType = JobType.installation})`; queries `today=1` or `0`, `type=installation` or `maintenance` from Ingest mode | `features/import/presentation/historical_import_screen.dart` |
| `/import` | Compatibility redirect to `/invoices/import`, preserving query | `routing/app_router.dart` |
| `/settings` | `SettingsScreen()` | `features/settings/presentation/settings_screen.dart` |
| `/profile` | `ProfileScreen()` | `features/settings/presentation/profile_screen.dart` |
| `/reset-data` | `ResetDataScreen()` | `features/settings/presentation/reset_data_screen.dart` |
| `/update` | `UpdateScreen()` | `features/update/presentation/update_screen.dart` |

Shared widgets (names fixed): `core/widgets/floating_nav_bar.dart`
(`FloatingNavBar`, `FloatingNavDestination`), `core/widgets/shell_insets.dart`
(`ShellInsets` InheritedWidget exposing `bottomInset` and `ShellInsets.of`),
`core/widgets/app_scaffold_body.dart` (`AppScaffoldBody` applies the inset to
scrollables/forms; `ShellFabLocation` helper), `core/widgets/technician_picker.dart`
(`TechnicianPicker`, `showTechnicianPickerSheet`), `core/widgets/technician_contact_row.dart`
(`TechnicianContactRow` — name + phone with call and WhatsApp-icon buttons),
`core/utils/phone_normalizer.dart` (`PhoneNormalizer.normalize(String raw,
{String defaultCountry = 'PK'}) → TechnicianPhone?`), `core/utils/whatsapp_launcher.dart`.

## 7. Invoicing, ZATCA, and import-mapping contract (added 2026-12-08)

Collections added to `AppConstants`/`OwnerPaths` (names fixed):
`invoicesCollection='invoices'`,
`importPresetsCollection='import_presets'`, `importBatchesCollection=
'import_batches'`, settings docs `invoiceProfileDocId='invoice_profile'`,
`invoiceSequenceDocId='invoice_sequence'` (under `settings`). `OwnerPaths`
getters: `invoices`, `importPresets`, `importBatches`,
`invoiceProfileDoc`, `invoiceSequenceDoc`.

**InvoiceProfile** (`settings/invoice_profile`; plain freezed model
`InvoiceProfile`): `sellerNameEn, sellerNameAr, vatNumber ('' or 15 digits
starting and ending with 3), vatRegistered(bool), crNumber, streetEn/Ar,
buildingNumber(4 digits), districtEn/Ar, cityEn/Ar, postalCode(5 digits),
country='SA', phone, email, bankName, iban, termsEn, termsAr, footerEn,
footerAr, defaultVatRate=15.0, invoicePrefix='INV', receiptPrefix='RCT',
creditPrefix='CN', debitPrefix='DN', defaultLanguage ('ar'|'ur'), zatcaPhase2
Enabled=false (reserved), updatedAt`. Logo reuses `settings/branding`.
**InvoiceSequence** (`settings/invoice_sequence`): `invoiceNext, receiptNext,
creditNext, debitNext (ints ≥1), icv (last invoice counter), lastHash
(base64 SHA-256, '' before the first), year, updatedAt`.
**InvoiceKind** {taxInvoice, simplifiedInvoice, nonVatInvoice, creditNote,
debitNote, cashReceipt}; **InvoiceStatus** {draft, issued, cancelled};
**ZatcaStatus** {notApplicable, ready, pendingClearance, cleared, reported,
rejected}. **InvoiceLine** `{description, descriptionAr, quantity (num>0),
unit='unit', unitPrice, discount=0, vatRate=15.0, vatCategory ('S'|'Z'|'E'|'O'),
exemptionReason=''}`. **InvoiceModel** (`invoices/{id}`): `id, number, kind,
status, vatMode ('vat'|'nonVat'), issueDate, supplyDate, dueDate?,
customerName, customerNameAr, customerVat, customerPhone, customerAddress,
linkedJobId='', linkedCompanyInvoiceNumber='', referenceInvoiceId='' (notes),
referenceReason='', lines (≤200), subtotal, discountTotal, taxableAmount,
vatAmount, total, amountPaid, paymentMethod ('cash'|'bank'|'card'|'other'),
language ('ar'|'ur'), uuid, icv, previousHash, invoiceHash, qrBase64,
zatcaStatus, note, createdAt, updatedAt, isDeleted, deletedAt`. Money uses
`double` rounded half-up to 2 dp by a single `InvoiceMath` (never re-rounded
per UI). **Issued invoices are immutable** in rules except
`status→cancelled`, `amountPaid`, `zatcaStatus`, `note`, `updatedAt`,
`isDeleted`, `deletedAt`; corrections use credit/debit notes. Numbers:
`{prefix}-{year}-{6-digit seq}`, allocated in the same transaction that writes
the invoice and advances `invoice_sequence` (gap-free). ICV increments and
`previousHash` chain for every issued VAT document (kinds other than
`nonVatInvoice` and `cashReceipt`).

**ImportPreset** (`import_presets/{id}`, plain class with toMap/fromMap):
`id, companyId, companyName, name, sheetName, headerRow (int ≥0),
fingerprint (string), mappings (map internalField → source header string, ≤40),
defaults (map internalField → string, ≤40), dateFormat='auto', hasTotalsRow=
false, createdAt, updatedAt, lastUsedAt`. Internal import fields (fixed list in
`ImportField` enum): `date, invoiceNumber, clientName, clientContact,
customerCity, customerArea, address,
technicianName, technicianPhone, companyName, splitUnits, windowUnits,
freestandingUnits, ductUnits, cassetteUnits, uninstallUnits, totalUnits, bracketCount,
deliveryAmount, expenses, status, paymentStatus, paidAt, note`. **ImportBatch**
(`import_batches/{id}`): `id, companyId, companyName, fileName, presetId,
rowCount, importedCount, skippedCount, jobIds (≤2000), rolledBack=false,
createdAt, rolledBackAt?`. Import commits write jobs through
`JobRepository.createJob`-compatible claim logic in chunks of ≤200 per
transaction group and record the batch so a rollback deletes exactly those jobs
and releases their claims.

Historical-import mappings must include a client-contact source column, and
each imported row must contain a nonblank contact. Client name is optional;
leave it empty rather than fabricating a placeholder. Contact-only jobs remain
eligible to seed a customer-invoice draft, where the owner supplies a name
before issuing the invoice.

### 7.1 ZATCA compliance posture (verified against zatca.gov.sa, 2026-12-08)

- Implemented now (Phase 1 level, labelled as such): gap-free sequential
  numbering, immutable issued documents (cancel = credit note), VAT math with
  half-up rounding to 2 dp (15% default), TLV QR tags 1-5 Base64 with a UTF-8
  byte-length guard (255 bytes per value), bilingual layout with Arabic always
  present (Arabic or Western digits; this app uses Western digits), UBL 2.1 XML
  generation with UUID, ICV and the PIH hash chain (first invoice seed
  `NWZlY2ViNjZmZmM4NmYzOGQ5NTI3ODZjNmQ2OTZjNzljMmRiYzIzOWRkNGU5MWI0NjcyOWQ3M2EyN2ZiNTdlOQ==`).
- XML type codes: 388 invoice, 381 credit, 383 debit; `name` sub-type
  `0100000` standard (B2B tax invoice), `0200000` simplified (B2C). Cash
  receipts are payment records, not tax documents. Non-VAT invoices show no VAT
  number and no VAT lines.
- NOT implemented, behind a disabled labelled `ZatcaPhase2Adapter`: XAdES
  signing, QR tags 6-9, CSR/OTP/CSID onboarding, clearance and reporting calls.
  Reasons: needs onboarded credentials, no mature Dart C14N11, web CORS
  unverified, key custody. The UI must never show "cleared" or "reported".
- Every generated PDF and export carries the disclaimer that the app is not a
  ZATCA-certified solution and output is Phase 1 level; the owner is responsible
  for VAT registration status and rates.
- Archive/export naming: `{vatNumber}_{yyyyMMddTHHmmss}_{invoiceNumber}`.

## 6. Repository and provider API (Wave 2 implements, Wave 3 consumes)

All repositories take `OwnerPaths` (constructor `XRepository(this.paths)`) and
define their own provider in their file: `final xRepositoryProvider =
Provider<XRepository>((ref) => XRepository(ref.watch(ownerPathsProvider)));`.
Stream/future providers read `ownerUidProvider` first and return empty when
null. Errors are `AppException` subclasses (wrap `FirebaseException`).
`users/{uid}` creation requires a **verified** email (rules), so onboarding
creates the profile only after `reload()` + `getIdToken(true)` shows verified.

**Auth** (`features/auth/data/auth_repository.dart`, `providers/auth_providers.dart`):
`AuthRepository`: `Stream<User?> authStateChanges`, `Stream<UserModel?> userStream(uid)`,
`Future<void> registerOwner({name,email,password})` (creates Auth user, sets
displayName, sends verification, does NOT write Firestore),
`Future<UserModel> signIn(email,password)`, `Future<void> signOut()`,
`Future<void> sendVerificationEmail()`, `Future<bool> refreshEmailVerified()`
(reload + force token refresh), `Future<UserModel> ensureProfile()` (idempotent
create of `users/{uid}` after verification: name from displayName, language,
themeMode; never overwrites an existing profile), `Future<void>
sendPasswordReset(email)`, `Future<void> updateLanguage(String)`,
`updateThemeMode(String)`, `updateName(String)`, `Future<void>
reauthenticate(String password)`. Providers: `authRepositoryProvider`,
`authStateProvider`, `currentUserProvider`, `ownerUidProvider`,
`ownerPathsProvider`, `emailVerifiedProvider` (`StreamProvider<bool>`),
`signInProvider`/`registerProvider` (AsyncNotifiers), `authSessionResetProvider`
(call on sign-out invalidates every owner-scoped provider; each feature
registers its providers by being `autoDispose` or by watching `ownerUidProvider`).

**Technicians** (`features/technicians/data/technician_repository.dart`,
`providers/technician_providers.dart`):
`Stream<List<TechnicianProfile>> watchAll()` (limit `maxTechniciansPerOwner`,
ordered by name), `Future<TechnicianProfile> save(TechnicianProfile p,
{bool allowDuplicatePhone = false})` (assigns id on create; normalizes phones;
throws `TechnicianException.duplicatePhone()` if any e164 equals another
non-archived profile's number unless allowed; `limitReached`),
`Future<void> setArchived(String id, bool archived)`,
`Future<TechnicianProfile?> getById(String id)`. Providers:
`technicianRepositoryProvider`, `techniciansProvider`
(`StreamProvider<List<TechnicianProfile>>`, all incl. archived),
`activeTechniciansProvider` (`Provider<AsyncValue<List<TechnicianProfile>>>`),
`technicianByIdProvider` (Provider.family<TechnicianProfile?, String>),
`technicianJobCountsProvider` is NOT provided (compute in screens).
Utilities (`core/utils/phone_normalizer.dart`): `PhoneNormalizer.normalize(raw,
{defaultCountry='PK'})` → `TechnicianPhone?` (accepts 03xx.., +92.., 92..,
05xx.., +966.., 966.., Arabic/Urdu digits via NumeralNormalizer; PK mobile =
`+923XXXXXXXXX`, SA mobile = `+9665XXXXXXXX`), `PhoneNormalizer.format(
TechnicianPhone)` (grouped, Western digits), `PhoneNormalizer.isValid`.
`core/utils/whatsapp_launcher.dart`: `WhatsAppLauncher.open(String e164,
{String? message})` (wa.me, digits only), `WhatsAppLauncher.call(String e164)`.

**Companies** (`features/companies/data/company_repository.dart`,
`providers/company_providers.dart`): `Stream<List<CompanyModel>> watchAll()`
(limit 200, by name), `Future<CompanyModel> save(CompanyModel c)`,
`Future<void> setActive(String id, bool active)`. Providers:
`companyRepositoryProvider`, `companiesProvider`, `activeCompaniesProvider`
(derived, sorted), `companyByIdProvider` (family).

**Jobs writes** (`features/jobs/data/job_repository.dart`): `Future<String>
createJob(JobModel job, {String? dailyInvoiceId, bool recordIntake = false})` —
one transaction: reserve
`invoice_claims/{companyId-normalized}` (frozen `InvoiceUtils`), write the job
(`createdAt/updatedAt`, snapshot technician name/phone, validate
`sharesMatchUnits` else `JobException.sharesMismatch()`), mark the daily
invoice converted when given, or create a converted intake when `recordIntake`
is true and no source ID is provided; duplicate invoice (claim conflict) →
`JobException.duplicateInvoice()`. `Future<void> updateJob(JobModel job)`
(re-reserve claim if invoice/company changed, same transaction),
`Future<void> reassignTechnician({required String jobId, TechnicianProfile?
to})` (transaction: appends `TechnicianAssignmentEntry`, trims log to
`maxAssignmentLogPerJob`, updates technicianId/Name/Phone snapshot, `updatedAt`;
`null` = unassign), `Future<void> setStatus(String jobId, JobStatus status,
{int? unitsPending, String? pendingReason})`, `Future<void> addVisit(String
jobId, JobVisit v)` (max `maxVisitsPerJob` else `tooManyVisits`),
`Future<void> archiveJob(String id)`, `Future<void> restoreJob(String id)`
(re-reserves claim, may throw duplicateInvoice), `Future<void>
deleteJobPermanently(String id)` (releases exactly one claim reservation),
`Future<JobModel?> getJob(String id)`, `Stream<JobModel?> watchJob(String id)`.
Provider: `jobRepositoryProvider`.

**Jobs reads** (`features/jobs/data/job_query_repository.dart`,
`providers/job_providers.dart`): `JobQuery {DateTime? from; DateTime? to; String?
technicianId; String? companyId; JobStatus? status; JobPaymentStatus? payment;
String search = ''; bool includeArchived = false;}` (value class with `==`/
`hashCode`/`copyWith`). `JobPage {List<JobModel> jobs; Object? cursor; bool
hasMore;}`. `JobQueryRepository`: `Stream<List<JobModel>> watchDay(DateTime
day, {int limit = 200})`, `Future<JobPage> fetchPage(JobQuery q, {Object?
cursor, int pageSize = 30})`, `Future<List<JobModel>> fetchRange(JobQuery q,
{int limit = 500})` (used by reports/month totals; ordered by date desc),
`Future<List<JobModel>> findByInvoice(String invoiceNumber, {String?
companyId})`. Server side: date range + AT MOST ONE equality filter (priority
technicianId > companyId > payment > status); the rest, `search`, and
`isDeleted` are filtered client-side. Providers: `jobQueryRepositoryProvider`,
`todayJobsProvider` (`autoDispose StreamProvider<List<JobModel>>`),
`selectedDayProvider` (`StateProvider<DateTime>`), `dayJobsProvider`
(`autoDispose.family<DateTime>`), `jobDetailProvider` (`autoDispose.family<String>`),
`jobRangeProvider` (`autoDispose FutureProvider.family<List<JobModel>, JobQuery>`).
Pure helpers (`features/jobs/utils/job_stats.dart`): `JobStats.from(List<JobModel>)`
→ counts by status, paid/unpaid counts and amounts, unit totals by type.

**Payments** (`features/payments/data/payment_repository.dart`,
`providers/payment_providers.dart`): [D-009](DECISION_REGISTER.md) replaces
blanket month-wide payout commands with company receipt confirmation and
explicit per-technician payouts. Workbook references resolve through
company-scoped invoice claims across dates/pages, not just the visible jobs.
Review unmatched, ambiguous and duplicate references before writes.
Company receipt must already be persisted before payout; receipt and first
payout cannot be combined. Shared aggregate status derives from all current
assignees, with payout evidence retained on reassignment. Field defaults and
legacy interpretation are defined in section 2; historical import payment
columns never confirm receipt or payout. Matching/confirmation use explicit
bounded batches and show limits rather than silently truncating.

**Owner ledger** (`features/money/data/{expense,earning,ac_install}_repository.dart`,
`providers/ledger_providers.dart`): each repository: `Stream<List<T>>
watchDay(DateTime day)`, `Future<List<T>> fetchMonth(DateTime month, {int
limit = 500})`, `Future<String> add(T)`, `Future<void> update(T)`,
`Future<void> archive(String id)`, `Future<void> restore(String id)`,
`Future<void> deletePermanently(String id)`. Providers:
`expenseRepositoryProvider`, `earningRepositoryProvider`,
`acInstallRepositoryProvider`, `ledgerDateProvider` (`StateProvider<DateTime>`),
`dayExpensesProvider`/`dayEarningsProvider`/`dayInstallsProvider`
(`autoDispose StreamProvider.family<DateTime>`), `monthExpensesProvider`/
`monthEarningsProvider`/`monthInstallsProvider` (autoDispose
`FutureProvider.family<DateTime>`). `features/money/utils/ledger_summary.dart`:
`LedgerSummary.from(expenses, earnings)` (totals, net, by category; single
accumulator replacing the old per-technician summary classes).

**Intake source invoices** are written through
`features/jobs/data/job_repository.dart`: `createJob(..., recordIntake: true)`
creates the job, its invoice claim and linked `DailyInvoiceModel` atomically.
The source record retains the company/customer details, AC breakdown and job
link; lifecycle and reassignment changes keep that link synchronized. Existing
pending source records can still be converted with `dailyInvoiceId:`.
There is no independent pending-queue repository, provider or screen. Daily
invoice paths, models and authorization remain because the central intake
transaction and account deletion still use them; no pending-queue composite
index is required by the shipped client.

**Settings / account** (`features/settings/data/`): `BrandingRepository`
(`Future<AppBrandingConfig> load()`, `Future<void> save(AppBrandingConfig)`),
provider `appBrandingProvider` (autoDispose FutureProvider). `AccountWipeService`
(`AccountWipeService(OwnerPaths paths, FirebaseAuth auth)`): `Future<void>
resetData({required String password, void Function(WipeProgress)? onProgress})`
(reauthenticate; set `deletionState='wiping'`; delete every subcollection in
batches ≤400 with `limit`; resumable — on restart continues while state is
`wiping`; clears `deletionState`), `Future<void> deleteAccount({required String
password, onProgress})` (resetData + delete profile doc + `user.delete()` last),
`Future<void> resumeIfNeeded()`. `WipeProgress{collection, deleted, done}`.
Providers: `accountWipeServiceProvider`.

**Update** (`features/update/data/play_update_service.dart`): `PlayUpdateService`
(wrapper over `in_app_update`; no-ops with `UpdateStatus.unsupported` on web/iOS/
debug): `Future<PlayUpdateInfo> check()`, `Future<bool> startFlexible()`,
`Future<void> completeFlexible()`, `Future<bool> performImmediate()`. Providers:
`playUpdateServiceProvider`, `updateInfoProvider` (autoDispose FutureProvider).

**Shell/core widgets** (`core/widgets/`): `ShellInsets.of(context).bottomInset`
(double), `ShellInsets.maybeOf`; `FloatingNavBar({required List<
FloatingNavDestination> destinations, required int currentIndex, required
ValueChanged<int> onSelected, required bool visible})`;
`FloatingNavDestination{IconData icon, IconData selectedIcon, String label,
int badge = 0}`; `AppScaffoldBody({required Widget child, bool
includeBottomInset = true, EdgeInsets padding = EdgeInsets.zero})`;
`ShellFabLocation` (a `FloatingActionButtonLocation` lifting FABs above the bar,
end/float aware, RTL-safe); `ShellScrollController` / `ShellBarVisibility`
(`ValueNotifier<bool>`) fed by a `NotificationListener<UserScrollNotification>`
inside `AppShell`. `TechnicianPicker({required String? selectedId, required
ValueChanged<TechnicianProfile?> onChanged, bool allowNone = true, bool
allowArchived = false})` (searchable bottom sheet, inline "add technician"
shortcut), `showTechnicianPickerSheet(...)`, `TechnicianContactRow({required
String name, required String phoneE164, bool compact = false})`.

Dart `part`/barrel rules: each feature exposes only its own files; do not
create cross-feature barrels. Import via `package:ac_techs/...`.

## 4. Routing contract (single shell; written by the router task)

Shell tabs (StatefulShellRoute, in order): `/today`, `/jobs`, `/invoices`,
`/money`, `/billing` (D-009). A standard side drawer replaces More.
Pushed routes: `/jobs/new`, `/jobs/:id`, `/jobs/:id/edit`,
`/technicians`, `/technicians/:id`, `/companies`, `/payments`, `/reports`,
`/statement` (extra: `MonthlyStatementArgs`), `/invoices/import`,
`/installs`, `/summary`, `/settings`, `/reset-data`, `/profile`, `/update`,
`/billing/new`, `/billing/setup`, `/billing/:id`, `/invoice-profile`,
`/about`, `/privacy-policy`, `/account-deletion`; `/import` is a compatibility
redirect to `/invoices/import`. Auth: `/splash`, `/login`, `/register`,
`/verify-email`, `/forgot-password`. Detail/edit routes use `context.push`;
only tab changes and auth redirects use `context.go`. Redirects: signed out → `/login`;
signed in but email unverified → `/verify-email`; `deletionState == 'wiping'`
→ `/reset-data`; otherwise `/today`. The Money tab is `DailyInOutScreen`.

## Amendments (Wave 1 foundation, implemented)

- `toFirestore()` omits only `id` (`uid` for UserModel); `isDeleted`/`deletedAt`
  ARE written (rules allow-list must include them for jobs, expenses, earnings,
  ac_installs). Archive = update `isDeleted:true, deletedAt, updatedAt`.
- Shared converters: `lib/core/models/model_json.dart`
  (`timestampFromJson/ToJson`, `withStringDefaults`).
- `PaymentType` removed (only served settlement). `AcInstallStatus`,
  `ExpenseApprovalStatus`, `EarningApprovalStatus` removed.
- `JobStatus`/`JobPaymentStatus`/`DailyInvoiceStatus` decode unknown values to
  `open`/`unpaid`/`pending`. `JobModel` also exposes `isOpen/isCompleted/
  isPartial/isPostponed/isCancelled`, `unitsForType`, `totalCharges`,
  `effectiveBracketCount`, `hasInvoiceConflict`, `invoiceConflictCompanies`.
- `InvoiceClaimModel` keeps `reuseMode`, `activeJobCount`, `createdBy` and
  adds `jobId`, `technicianId` (plain class, not freezed). `AppBrandingConfig`
  unchanged (plain class: `fromMap/toMap`).
- `UserModel` adds `isWiping`; `TechnicianProfile` fields
  `{id,name,phones,note,archived,createdAt,updatedAt}`; `TechnicianPhone.country`
  defaults to `'SA'`.
- `AppConstants` also adds `technicianPhoneCountries = ['PK','SA']`; removed
  `noCompanyKey`, `appSettingsCollection`, `historySubCollection`,
  `approvalConfigDocId`, `companyBrandingDocId`, `monthClosuresDocId`, role and
  shared-install constants.
- `app_exception.dart` classes: `AuthException` (adds `registrationFailed`,
  `emailNotVerified`, `verificationSendFailed`; removes workspace variants),
  `NoOwnerSession` (const, no factory), `NetworkException`, `JobException`
  (`noInvoice,noUnits,saveFailed,loadFailed,notFound,duplicateInvoice,
  permissionDenied,sharesMismatch,tooManyVisits(max:)`), `TechnicianException`
  (`duplicatePhone,notFound,limitReached(max:),saveFailed,loadFailed`),
  `AccountWipeException` (`failed,requiresInternet,wrongPassword,incomplete`),
  `ExpenseException`, `EarningException`, `AcInstallException`,
  `DailyInvoiceException` (`saveFailed,loadFailed,updateFailed,alreadyConverted`).
  `AdminException` and `PeriodException` are gone.
- Dependency pins that could not move: see pubspec.yaml comments
  (cross_file/desktop_drop/pdf/printing/image). `in_app_update ^5.0.0` added.

## Amendments (Section 7 invoicing models, implemented)

- `ImportPreset` and `ImportBatch` are freezed (not plain classes). `ImportPreset`
  also exposes `fromMap(map, {id})`/`toMap()` (omits `id`) as the contract names;
  `toFirestore()` equals `toMap()`. `mappings`/`defaults` are `Map<String,String>`
  decoded tolerantly (non-string values stringified, nulls dropped).
- `InvoiceLine.quantity` is `double` (>0). `InvoiceProfile`, `InvoiceSequence`
  `toFirestore()` return the full JSON (no `id` field exists); `InvoiceProfile`
  `fromFirestore` does not take an id. `InvoiceSequence.year` defaults to 0.
- `InvoiceModelX.isVat` = `vatMode == 'vat'` and kind is not `nonVatInvoice`/
  `cashReceipt` (i.e. joins the ICV/hash chain). `isPaid` = `balanceDue < 0.005`.
- `ImportField.labelKey` is the PascalCase suffix of the l10n key
  `importField<LabelKey>`; `ImportField.fromKey(String?)` returns null for stale keys.
- `isValidSaudiVatNumber(String)` (top-level, in `invoice_profile.dart`) and
  `InvoiceProfileX.hasValidVatNumber`. Extra `AppConstants`: `maxInvoiceLines=200`,
  `maxImportMappings=40`, `maxImportBatchJobIds=2000`, `maxImportCommitChunk=200`,
  `invoiceNumberSequenceDigits=6`.

## Amendments (Wave 3 screens and routes, 2026-12-08)

- Billing (Section 7 sales documents) routes: `/billing` is a shell tab →
  `BillingScreen()`; `/billing/new?job=&draft=` →
  `InvoiceEditorScreen({InvoiceKind? kind, String? jobId,
  String? referenceInvoiceId, String? draftId})`; `jobId`, `kind` and `ref`
  query aliases remain compatibility inputs, not new note-creation workflows.
  `/billing/:id` →
  `InvoiceViewScreen({required String invoiceId})`;
  `/billing/setup` → `InvoiceProfileScreen()`, opened from Settings; `/invoice-profile`
  remains an alternate compatibility route. Files:
  `features/invoices/presentation/billing/{billing,invoice_editor,invoice_view,invoice_profile}_screen.dart`.
- `/jobs` query params `tech`, `company`, `payment` map to the `JobsScreen`
  constructor; `/jobs/new?fromInvoice=<dailyInvoiceId>` maps to
  `SubmitJobScreen.fromDailyInvoiceId`; `/money?date=yyyy-MM-dd` maps to
  `DailyInOutScreen.selectedDate`.
- The column-mapping import wizard lives inside `HistoricalImportScreen`
  (`/invoices/import`), reached through Ingest. `/import` is a compatibility
  redirect preserving the period/type query.
- The standard side drawer (D-009) lists Technicians, Companies, Customer
  Invoices, Company Payments, Reports, AC installs, Monthly summary
  and Settings. Profile, update, invoice profile, and reset-data are reached
  from Settings. Customer Invoices owns invoice documents; its existing
  header/footer profile is configured from Settings. Separate reconciliation,
  received-invoice and More destinations are removed.
- Shared widget-test harness: `test/helpers/pump_app.dart` (`pumpApp`).
- Wave 3 widget tests live under `test/widget/<feature>/`.

## Amendments (global wave, 2026-12-08)

- **Customers feature removed (zero traces).** No `customers` collection,
  `CustomerModel`, `/customers` route, or `customerId` field anywhere.
  Sales documents carry inline customer fields (`customerName`,
  `customerNameAr`, `customerVat`, `customerPhone`, `customerAddress`);
  the invoice editor accepts them manually and can optionally prefill/link an
  existing ingested job.
- **Daily intake ↔ jobs interconnect** (see `docs/governance/OPERATIONS_FLOW.md`):
  `DailyInvoiceModel` adds `customerCity`, `customerArea` and a per-type
  `acUnits` breakdown (`totalUnits` derives from it). The canonical Ingest tab
  uses `SubmitJobScreen` for Today or Historical manual entry; Excel upload at
  `/invoices/import` receives `today=1` or `0` and the selected job type.
  Saving atomically writes converted intake, claim and job
  (`JobRepository.createJob(recordIntake: true)`) with solo or shared allotment
  chosen for installations. Maintenance requires no installation units.
  Shares stay editable later from the job details sheet
  (`JobRepository.updateShares`, max 10 shares).
- **Global phones.** `PhoneNormalizer`/`PhoneInputField` support all
  `CountryDialCode.all` countries (PK/SA keep strict shapes); rules accept any
  `^[A-Z]{2}$` phone country code.
- **Legal/compliance routes** (pushed): `/about` → `AboutScreen()`,
  `/privacy-policy` → `PrivacyPolicyScreen()`, `/account-deletion` →
  `AccountDeletionInfoScreen()`; files under
  `features/settings/presentation/legal/`.
- **Unit types** include Duct and Cassette installs and uninstalls
  (`AppConstants.acUnitTypes`, 11 entries).
- **What's New** shows once per installed build (`whats_new_dialog.dart`,
  `WhatsNewEntry{icon,en,ur,ar}`); branding supports an intelligent base64
  logo upload (`branding_logo_processor.dart`, ≤ 200k chars).
