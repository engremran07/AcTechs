# Play Store Metadata Checklist

## Listing Content (PLAY-003)

- Developer / publisher name: **Aeonis Labs**
- App name: AC Techs
- Short description: Private AC installation job, technician, and invoice tracker
- Full description: Explain private self-registered accounts, daily job and invoice capture, a technician roster with reassignment, payment tracking, in/out tracking, and PDF/Excel reporting
- App icon: 512x512 PNG
- Feature graphic: 1024x500 PNG
- Phone screenshots: at least 2 each for the Today/Jobs flow and the technician roster/reports flow

## Policy and Privacy (PLAY-001)

- Privacy policy URL: `https://actechs-d415e.web.app/privacy-policy.html`
- About Us URL: `https://actechs-d415e.web.app/about-us.html`
- Ensure policy URL is publicly accessible without authentication
- Keep policy content aligned with actual data usage and Crashlytics collection
- Account deletion: the app provides in-app account and data deletion
  (Settings), which satisfies the Play account-deletion requirement; also
  declare the web deletion path in the Data safety form once a public web
  resource exists

## Data Safety Form (PLAY-003)

- Data collected:
  - Personal info: name, email, optional phone; technician roster names and
    phone numbers entered by the account owner
  - App activity / operational records: jobs, invoices, payments, earnings, expenses
  - Diagnostics: crash logs (Crashlytics)
- Data sharing: No
- Data encrypted in transit: Yes
- Data deletion process: in-app "delete account", which removes the account and
  all of its data; no administrator involved

## Distribution (D-008)

- Deliver a signed Android App Bundle; keep versionCode monotonic. The latest
  owner-approved installed arm64 size baseline is 3.0.9+6142 (manifest
  versionCode 8142, 47,085,043 bytes; SHA-256
  `bc9b96cc6b0923f6819ebf4f4f3362cf27c13882870fbe435573375e631f218d`).
  Local sideload verification does not imply a Play upload.
- Updates use Play In-App Updates (flexible by default, immediate for critical releases)
- A new personal developer account may require a closed test (12 testers for
  14 days) before production access; confirm at release

## Crash Reporting (PLAY-002)

- Dependency present: `firebase_crashlytics`
- Runtime wiring present in `main.dart`
- ProGuard mapping uploaded in release workflow artifacts

## Pre-Submission Gate

1. Run `flutter analyze --no-pub`
2. Run `flutter test --coverage`
3. Run `flutter build appbundle --release`
4. Verify privacy policy URL resolves in browser
5. Verify `mapping.txt` artifact generated for the release
