---
description: "Use when: user asks to build, deploy, release, sync web and APK, or when user-visible Flutter changes must ship consistently across Hosting and Android."
applyTo: "lib/**,web/**,android/**,firebase.json,firestore.rules,firestore.indexes.json,pubspec.yaml,README.md,.github/workflows/**"
---

# Release Surface Sync

Treat web and Android as one release surface. Gates and order of operations are
canonical in [zero-tolerance sign-off](../../docs/governance/ZERO_TOLERANCE_SIGNOFF.md);
release and wipe sequencing is plan
[section 10](../../docs/governance/SOLO_MODEL_PLAN.md). Never deploy, wipe,
upload, or install without explicit authorization and passed gates.

- If user-visible behavior, branding, navigation, auth flow, localization, or
  reports changed, earlier build artifacts are stale.
- Never claim Hosting and the app bundle are in sync unless both came from the
  same current source tree.

## Required order

0. Bump `pubspec.yaml` `versionName` and `versionCode` (the `+N` integer; it
   must always increase and is never reused). Update the What's New map in
   three languages, `MASTER_BLUEPRINT.md`, and `CHANGELOG.md`.
1. `flutter analyze --no-pub --fatal-infos` (zero issues) and task tests.
2. `git status --short` so the release surface is explicit.
3. **Blocking — rules and indexes before any client:** when `firestore.rules`
   or `firestore.indexes.json` changed, run `npm run lint:firestore-rules` and
   the emulator suite in `scripts/`, then deploy to project `actechs-d415e`
   (`--only firestore:rules`, `--only firestore:indexes`, or `--only firestore`)
   before building or installing. Clients on stale rules fail with
   `PERMISSION_DENIED` or empty results.
4. Build web and deploy Hosting only when web is in scope.
5. Build the release artifact for Android: an App Bundle for Play delivery
   (`flutter build appbundle --release`) or split-ABI APKs for sideloading.
   Never claim a build exists without its output path and size.
6. For an authorized sideload update, inspect the candidate application ID and
   versionCode with `apkanalyzer`, then compare its certificate digest from
   `apksigner verify --print-certs <apk>` with the installed package. If needed,
   get the installed APK path from `adb shell pm path <package>` and pull that
   APK for the same certificate check. If the application ID matches, the
   signer matches, and the candidate versionCode is higher, update in place
   with `adb install -r <apk>`; this preserves local app data. If no app is
   installed, use `adb install <apk>`. If the signing certificate differs or
   the APK would downgrade the package, stop and report the blocker. Never
   uninstall by default: that clears the app's local data. Only uninstall after
   separate explicit owner consent to that data loss.
7. Commit or push only after validation and every build/deploy step succeed.

## Solo release checks

- **Play In-App Update:** the `in_app_update` flow is wired (flexible by
  default, immediate when a release is critical), versionCode is monotonic,
  and Play delivers the bundle. Verify on a device with an older installed
  version; do not assume. See plan section 3.
- **Owner isolation** emulator suite passes against the rules being deployed.
- **App Check** clients are registered before enforcement is enabled; old
  builds are expected to fail after a rules cutover, so the update path must
  exist first.
- Confirm Settings/About version and build match the built source.
- If web looks older than the app, inspect Hosting cache and the service
  worker before assuming source drift.

## Pre-commit technical-debt gate

1. Every new provider has a `ref.watch/read/listen` consumer outside its
   definition; every new `core/widgets` class is used by a feature screen.
2. Zero literal collection or document names in `lib/`: all use
   `AppConstants.*` or `OwnerPaths`.
3. Zero unused imports; every `pubspec.yaml` dependency is imported in `lib/`.
4. No removed concept reappears: search for `workspace`, `UserRole`,
   `approval`, `settlement`, `sharedInstall`, `ZoomDrawer`, `TechShell`,
   `AdminShell` in `lib/` and `test/`.
5. No user-visible literal strings; all keys exist in en, ur, and ar.
