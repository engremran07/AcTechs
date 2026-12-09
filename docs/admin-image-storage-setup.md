# Admin image storage setup — superseded

**Status:** Removed. Superseded by [D-008](governance/DECISION_REGISTER.md) on
2026-12-08. This note is kept so earlier links resolve and the history is
preserved.

## What this was

[D-005](governance/DECISION_REGISTER.md) approved a private Google Drive
library, using user-consented OAuth with the `drive.file` scope, for
admin-managed operational images. Small company and app logos stayed in the
Base64 branding fields. No credentials or tokens were stored in the APK or
Firebase.

## Why it is removed

- The solo model has no admin role and no shared media console.
- Cloud Storage for Firebase needs the Blaze plan, which D-008 does not adopt;
  Spark stays the target.
- The feature was implemented but never released.

## What remains

- Company and app logos continue through the Base64 fields in the owner's
  `settings/branding` document.
- No Google Cloud, Drive API, OAuth consent, or SHA-1 registration is needed
  for this feature. Any such configuration made for it can be removed.
- Operational photos are not supported. Adding them requires a new decision and
  a Blaze plan. See [ADR-017](ADR.md#adr-017-google-drive-admin-image-library-retired-d-008).
