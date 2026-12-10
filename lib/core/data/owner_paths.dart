import 'package:cloud_firestore/cloud_firestore.dart';

import '../constants/app_constants.dart';

/// Single source of Firestore references for the signed-in owner's subtree
/// (`users/{uid}/…`). Repositories take an [OwnerPaths] instead of building
/// collection paths themselves.
class OwnerPaths {
  const OwnerPaths(this.firestore, this.uid);

  final FirebaseFirestore firestore;
  final String uid;

  DocumentReference<Map<String, dynamic>> get userDoc =>
      firestore.collection(AppConstants.usersCollection).doc(uid);

  CollectionReference<Map<String, dynamic>> _sub(String name) =>
      userDoc.collection(name);

  CollectionReference<Map<String, dynamic>> get jobs =>
      _sub(AppConstants.jobsCollection);

  CollectionReference<Map<String, dynamic>> get technicianPayoutHistory =>
      _sub(AppConstants.technicianPayoutHistoryCollection);

  DocumentReference<Map<String, dynamic>> technicianPayoutHistoryDoc(
    String jobId,
    String technicianId,
  ) => technicianPayoutHistory.doc(Uri.encodeComponent('$jobId/$technicianId'));

  CollectionReference<Map<String, dynamic>> get technicians =>
      _sub(AppConstants.techniciansCollection);

  CollectionReference<Map<String, dynamic>> get companies =>
      _sub(AppConstants.companiesCollection);

  CollectionReference<Map<String, dynamic>> get invoiceClaims =>
      _sub(AppConstants.invoiceClaimsCollection);

  CollectionReference<Map<String, dynamic>> get dailyInvoices =>
      _sub(AppConstants.dailyInvoicesCollection);

  CollectionReference<Map<String, dynamic>> get acInstalls =>
      _sub(AppConstants.acInstallsCollection);

  CollectionReference<Map<String, dynamic>> get expenses =>
      _sub(AppConstants.expensesCollection);

  CollectionReference<Map<String, dynamic>> get earnings =>
      _sub(AppConstants.earningsCollection);

  CollectionReference<Map<String, dynamic>> get invoices =>
      _sub(AppConstants.invoicesCollection);

  CollectionReference<Map<String, dynamic>> get importPresets =>
      _sub(AppConstants.importPresetsCollection);

  CollectionReference<Map<String, dynamic>> get importBatches =>
      _sub(AppConstants.importBatchesCollection);

  /// `users/{uid}/settings/branding`.
  DocumentReference<Map<String, dynamic>> get brandingDoc =>
      _sub(AppConstants.settingsCollection).doc(AppConstants.brandingDocId);

  /// `users/{uid}/settings/invoice_profile`.
  DocumentReference<Map<String, dynamic>> get invoiceProfileDoc => _sub(
    AppConstants.settingsCollection,
  ).doc(AppConstants.invoiceProfileDocId);

  /// `users/{uid}/settings/invoice_sequence`.
  DocumentReference<Map<String, dynamic>> get invoiceSequenceDoc => _sub(
    AppConstants.settingsCollection,
  ).doc(AppConstants.invoiceSequenceDocId);

  /// `users/{uid}/settings/phone_country_preference`.
  DocumentReference<Map<String, dynamic>> get phoneCountryPreferenceDoc => _sub(
    AppConstants.settingsCollection,
  ).doc(AppConstants.phoneCountryPreferenceDocId);
}
