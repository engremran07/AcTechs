# AC Techs — Error And Feedback Catalog

This document summarizes the app's error and feedback strategy at a product level for the solo model ([D-008](governance/DECISION_REGISTER.md)). The goal is operational clarity, not just string listing. The source of truth for codes and message text is `lib/core/models/app_exception.dart`; this catalog follows it and must be updated when the solo migration of that file lands.

## Principles

- User-facing errors must be human-readable.
- Firebase exception codes must not leak directly into the UI.
- All operational errors are localized in English, Urdu, and Arabic.
- Repositories convert backend failures into `AppException` types; failures are never turned into a silent `null` or empty result.
- UI surfaces those errors through centralized feedback patterns.
- No message refers to an admin, approval, workspace, or settlement; the user is the owner and there is no one else to contact in the app.

## Current implementation boundary

- `AppFeedback` in `lib/core/widgets/snackbars.dart` centralizes success, error, info, warning, and undo snackbars. `ErrorCard` is the reusable inline error surface.
- `AppException` owns typed error codes and English/Urdu/Arabic message selection.
- On non-web release builds, `main.dart` enables Firebase Crashlytics and forwards uncaught Flutter/platform fatal errors. Crashlytics collection is disabled in debug builds.
- This is not a user-submitted support workflow, and caught operation errors are not automatically captured as nonfatal Crashlytics events. Do not add either without the privacy/consent and redaction task in `docs/governance/WORK_QUEUE.json`.

## Exception Families

### Authentication

Used for registration, sign-in, email verification, reset, and account deletion.

| Code | English |
| --- | --- |
| `auth_wrong_credentials` | Wrong username or password. Please check and try again. |
| `auth_too_many_attempts` | Too many failed attempts. Please wait a few minutes. |
| `auth_session_expired` | Your session has expired. Please sign in again. |
| `auth_update_failed` | Could not update your profile. Please try again. |
| `auth_invalid_email` | Please enter a valid email address. |
| `auth_email_in_use` | This email is already in use by another account. |
| `auth_weak_password` | Password is too weak. Use at least 6 characters. |
| `auth_recent_login_required` | Please sign in again before changing sensitive account details. |
| `auth_reset_network` | No internet connection. Please connect and try again. |
| `auth_reset_rate_limit` | Too many reset requests. Please wait a few minutes and try again. |
| `auth_reset_failed` | Could not send reset email. Check the address and try again. |
| `auth_unknown` | Something went wrong. Please try again. |

Spark rate limits surface here: password reset is capped at 150 per day for the whole project, verification email at 1,000 per day, and sign-up at 100 per hour per IP (see [Spark limits](governance/FIREBASE_SPARK_SAAS_LIMITS.md)). Reset and verification failures must say "try later", not "wrong address".

### Network

Used when local work is valid but backend sync is blocked or delayed.

| Code | English |
| --- | --- |
| `network_offline` | You're offline. Your work is saved and will sync automatically when connected. |
| `network_sync_failed` | Couldn't sync your data. We'll retry automatically. |

### Jobs

Used by job entry, daily invoice ingestion, reassignment, payment marking, and repository validation.

| Code | English |
| --- | --- |
| `job_no_invoice` | Please enter an invoice number. |
| `job_no_units` | Add at least one AC unit before submitting. |
| `job_save_failed` | Couldn't save your job. We'll retry in a moment. |
| `job_duplicate_invoice` | A job with this invoice number already exists. |
| `job_permission_denied` | Permission denied. Sign out and in again, then retry. |

Under D-008 `job_permission_denied` is reworded because there is no admin to contact. Most causes are an unverified email, an expired session, or a client older than the deployed rules.

### Technician Roster

New exception family `TechnicianException` (names defined in the solo contract):

- `duplicatePhone` — another roster profile already has this number. This is a warning the owner can override; profiles are never merged silently.
- `notFound` — the selected technician no longer exists or was archived.
- `limitReached` — the roster holds the maximum of 200 profiles, or a profile has the maximum of 5 phone numbers.

### Account

New families `NoOwnerSession` (an owner-scoped repository was used while signed out) and `AccountWipeException` (account deletion was interrupted or a batch failed). A failed wipe is shown explicitly and resumes at the next sign-in; it is never reported as success.

### Data Reset

`flush` and reset-my-data failures use the existing `admin_flush_failed` and `admin_flush_requires_internet` semantics, reworded for the owner. `admin_wrong_password` becomes the re-authentication prompt.

### Expenses And Earnings

Used for daily IN/OUT records and edit/archive flows.

| Code | English |
| --- | --- |
| `expense_save_failed` | Couldn't save your entry. Please check your connection and try again. |
| `expense_delete_failed` | Couldn't delete the entry. Please try again. |
| `user_save_failed` | Couldn't save changes. Please try again. |
| `earning_save_failed` | Couldn't save your earning. Please check your connection and try again. |
| `earning_delete_failed` | Couldn't delete the earning. Please try again. |
| `earning_update_failed` | Couldn't save changes to the earning. Please try again. |

### AC Install Records

| Code | English |
| --- | --- |
| `ac_install_save_failed` | Couldn't save the installation record. Please check your connection and try again. |
| `ac_install_delete_failed` | Couldn't delete the installation record. Please try again. |
| `ac_install_update_failed` | Couldn't update the installation record. Please try again. |

## Retired Codes

These belong to retired domains (see the [ADR supersession index](ADR.md#supersession-index)) and are removed from `app_exception.dart` during the solo migration. They are listed so old logs can be interpreted.

- Shared install: `job_shared_units_exceeded`, `job_shared_type_units_exceeded`, `job_shared_delivery_split_invalid`, `job_shared_group_mismatch`, `job_shared_unsupported_unit_type`, `job_shared_unit_reduction_forbidden`, `job_not_team_member`. The owner-entered technician shares use the job units checksum instead.
- Settlement: every `job_settlement_*` code, `admin_active_settlements_prevent_flush`.
- Approval and locking: `job_approved_record_locked`, `job_not_editable`, `expense_approved_record_locked`, `earning_approved_record_locked`, `ac_install_approved_record_locked`, `admin_reject_no_reason`.
- Roles and workspaces: `admin_no_permission`, `admin_user_save_failed`, `auth_account_disabled`, `auth_account_not_provisioned`, `auth_workspace_registration_failed`, `auth_workspace_registration_needs_support`.

## Success Feedback Patterns

With no approvals, a saved job is written directly.

- `jobSaved` — a job was saved.
- `entriesSaved` — daily entries were saved.
- `entryUpdated` — an earning or expense was updated.
- `entryDeleted` — an earning or expense was archived (with the undo window).

Payment marking, reassignment, and status changes use the same snackbar patterns; bulk payment shows the number of jobs updated.

## Operational Notes

### If "Permission Denied" Appears

Check, in order:

1. the email is verified
2. the session is current (sign out and in)
3. Firestore rules are current and deployed
4. the client build is current (Play In-App Update, or the latest web deploy)

### If Everything Stops Working For All Users

The project-wide Spark daily quota may be exhausted (50,000 reads or 20,000 writes). Reads and writes fail until the daily reset around midnight Pacific time. This is a platform limit, not a data problem; check the Firebase usage dashboard.

### If A Saved Job Shows No Technician

Technician name and phone are snapshots taken at assignment. A job saved without one is unassigned; assign or reassign it from the job card.

## Maintenance Guidance

When changing error handling:

1. update `app_exception.dart` first
2. update the relevant repository mapping from Firebase exceptions
3. update l10n strings if the message is shown directly in UI feedback
4. update this document if the change affects operational support or user troubleshooting
