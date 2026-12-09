// Behaviour contract for the solo-model exception surface: every factory must
// carry a stable code and real messages in all three supported locales, and
// message() must fall back to English for unknown locales.
import 'package:ac_techs/core/models/app_exception.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final factories = <String, AppException Function()>{
    'auth_wrong_credentials': AuthException.wrongCredentials,
    'auth_account_disabled': AuthException.accountDisabled,
    'auth_not_provisioned': AuthException.accountNotProvisioned,
    'auth_registration_failed': AuthException.registrationFailed,
    'auth_email_not_verified': AuthException.emailNotVerified,
    'auth_verification_send_failed': AuthException.verificationSendFailed,
    'auth_too_many_attempts': AuthException.tooManyAttempts,
    'auth_session_expired': AuthException.sessionExpired,
    'auth_update_failed': AuthException.updateFailed,
    'auth_invalid_email': AuthException.invalidEmail,
    'auth_email_in_use': AuthException.emailAlreadyInUse,
    'auth_weak_password': AuthException.weakPassword,
    'auth_recent_login_required': AuthException.recentLoginRequired,
    'auth_reset_network': AuthException.resetNetworkError,
    'auth_reset_rate_limit': AuthException.resetRateLimit,
    'auth_reset_failed': AuthException.resetFailed,
    'no_owner_session': NoOwnerSession.new,
    'network_offline': NetworkException.offline,
    'network_sync_failed': NetworkException.syncFailed,
    'job_no_invoice': JobException.noInvoice,
    'job_no_units': JobException.noUnits,
    'job_save_failed': JobException.saveFailed,
    'job_load_failed': JobException.loadFailed,
    'job_not_found': JobException.notFound,
    'job_duplicate_invoice': JobException.duplicateInvoice,
    'job_permission_denied': JobException.permissionDenied,
    'job_shares_mismatch': JobException.sharesMismatch,
    'job_too_many_visits': () => JobException.tooManyVisits(max: 3),
    'technician_duplicate_phone': TechnicianException.duplicatePhone,
    'technician_not_found': TechnicianException.notFound,
    'technician_limit_reached': () => TechnicianException.limitReached(max: 50),
    'technician_save_failed': TechnicianException.saveFailed,
    'technician_load_failed': TechnicianException.loadFailed,
    'wipe_failed': AccountWipeException.failed,
    'wipe_requires_internet': AccountWipeException.requiresInternet,
    'wipe_wrong_password': AccountWipeException.wrongPassword,
    'wipe_incomplete': AccountWipeException.incomplete,
    'expense_save_failed': ExpenseException.saveFailed,
    'expense_delete_failed': ExpenseException.deleteFailed,
    'expense_permission_denied': ExpenseException.permissionDenied,
    'earning_save_failed': EarningException.saveFailed,
    'earning_delete_failed': EarningException.deleteFailed,
    'earning_update_failed': EarningException.updateFailed,
    'earning_permission_denied': EarningException.permissionDenied,
    'ac_install_save_failed': AcInstallException.saveFailed,
    'ac_install_delete_failed': AcInstallException.deleteFailed,
    'ac_install_update_failed': AcInstallException.updateFailed,
    'daily_invoice_save_failed': DailyInvoiceException.saveFailed,
    'daily_invoice_load_failed': DailyInvoiceException.loadFailed,
    'daily_invoice_update_failed': DailyInvoiceException.updateFailed,
    'daily_invoice_already_converted': DailyInvoiceException.alreadyConverted,
    'invoice_save_failed': InvoiceException.saveFailed,
    'invoice_load_failed': InvoiceException.loadFailed,
    'invoice_not_found': InvoiceException.notFound,
    'invoice_invalid_vat_number': InvoiceException.invalidVatNumber,
    'invoice_empty_lines': InvoiceException.emptyLines,
    'invoice_already_issued': InvoiceException.alreadyIssued,
    'invoice_number_allocation_failed': InvoiceException.numberAllocationFailed,
    'invoice_export_failed': InvoiceException.exportFailed,
    'import_unreadable_file': ImportException.unreadableFile,
    'import_no_header_row': ImportException.noHeaderRow,
    'import_mapping_incomplete': ImportException.mappingIncomplete,
    'import_commit_failed': ImportException.commitFailed,
    'import_rollback_failed': ImportException.rollbackFailed,
  };

  test('every factory provides non-empty messages in en, ur and ar', () {
    for (final entry in factories.entries) {
      final e = entry.value();
      for (final locale in ['en', 'ur', 'ar']) {
        expect(
          e.message(locale),
          isNotEmpty,
          reason: '${entry.key} has an empty $locale message',
        );
      }
    }
  });

  test('message falls back to English for unknown locales', () {
    for (final factory in factories.values) {
      final e = factory();
      expect(e.message('fr'), e.message('en'));
    }
  });

  test('codes are unique and stable', () {
    final codes = factories.values.map((f) => f().code).toList();
    expect(codes.toSet().length, codes.length);
  });

  test('every exception is an AppException with a non-empty code', () {
    for (final factory in factories.values) {
      final e = factory();
      expect(e, isA<AppException>());
      expect(e.code, isNotEmpty);
    }
  });

  test('placeholder factories embed their arguments', () {
    expect(JobException.tooManyVisits(max: 7).message('en'), contains('7'));
    expect(
      TechnicianException.limitReached(max: 42).message('en'),
      contains('42'),
    );
  });

  test('AuthException.fromFirebase maps known codes and defaults safely', () {
    expect(
      AuthException.fromFirebase('wrong-password').code,
      AuthException.wrongCredentials().code,
    );
    expect(
      AuthException.fromFirebase('email-already-in-use').code,
      AuthException.emailAlreadyInUse().code,
    );
    final unknown = AuthException.fromFirebase('some-new-code');
    expect(unknown, isA<AuthException>());
    expect(unknown.message('en'), isNotEmpty);
  });
}
