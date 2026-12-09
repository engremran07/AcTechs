# AC Techs SaaS Transition Assessment

**Assessment date:** 2026-11-11
**Status:** Discovery complete; analyzer, Flutter tests, and Firestore emulator gates now pass, but scoped coverage and source-anchored migration design still block broad implementation
**Scope:** Both user-supplied requirements documents, repository architecture and governance, Firebase plan constraints, existing tests, and public product/repository references.

## Executive summary

The requested target is now Flutter + Firebase, Spark-only, with all P0 UX and reporting requirements delivered in gated phases. The first workspace is named `Aircon DOc`; the application should show the workspace role as **Admin**. The requested account set is four accounts: one platform superadmin, one workspace Admin, and the two named supervisors. This explicitly overrides the earlier “three users” and “exactly one supervisor” text.

This is not a feature-only update. The current repository describes a single-tenant app with technician logins, approvals, settlements, and global Firestore collections. The requested SaaS architecture changes identity, data ownership, security rules, provisioning, reports, and destructive data handling. Tenant isolation and authorization must be implemented and emulator-tested before the production database is reset.

No source files or Firebase resources were changed by this assessment. The working tree was already dirty, so all existing edits were preserved. The requested production reset was not performed.

## User decisions recorded

- Keep Flutter, Dart, Firebase Auth, Cloud Firestore, Firebase Hosting, App Check, Riverpod, GoRouter, Freezed, and English/Urdu/Arabic.
- Use the Spark plan; defer paid/server-side functions, scheduled reports, and monetization that cannot be implemented securely without a trusted backend.
- Treat all P0 UX and reporting requirements as committed, delivered in reviewable phases. The remaining feature catalog is not authorization to implement or delete every item at once.
- Use one platform superadmin, a workspace **Admin**, and both requested supervisor accounts. Technician records are directory entries, not Firebase Auth users; their email is contact data.
- Technician names may repeat. Use a generated, tenant-scoped technician ID and store normalized international phone numbers. No WhatsApp-account verification is promised by phone-number formatting/lookup alone.
- The user authorized resetting Firebase project `actechs-d415e`, retaining the four specified accounts and creating the workspace/account that is missing. Export and verify a backup before any deletion. This report does not execute that reset.

## Repository baseline and existing functionality

### Architecture and product mismatch

- [docs/PRD.md](../PRD.md#L1) still identifies the product as production/internal, single-tenant, with Admin and Technician roles.
- [docs/ADR.md](../ADR.md#L43) records the current Spark/no-Cloud-Functions operating assumptions.
- [MASTER_BLUEPRINT.md](../../MASTER_BLUEPRINT.md) records Firebase Auth, Firestore, Hosting, App Check, the separate Jobs/In-Out/AC Installs domains, and existing Admin/Supervisor operations.
- Authentication and role routing currently include technician sign-in and a technician shell ([login_screen.dart](../../lib/features/auth/presentation/login_screen.dart#L86), [app_router.dart](../../lib/routing/app_router.dart#L46), [user_model.dart](../../lib/core/models/user_model.dart#L8)).
- Existing Firestore data is organized in top-level collections. Some records already carry company or technician identifiers, but the inspected model/rule design does not establish a workspace boundary on every record and query.
- The supplied report specification mentions Django/PostgreSQL in one section, but the user's later explicit target and final decision are Flutter/Firebase. Django/PostgreSQL is therefore not the selected architecture.

### Product capabilities to preserve and map

- Jobs, shared installs, approvals, settlements, invoice claims, daily assignments, companies, and admin operations already exist.
- Expenses/earnings and AC installs are separate data domains; preserve that separation.
- Historical XLSX import, OCR parsing, Excel export, PDF generation, and RTL/language support already exist.
- The repository has an analytics screen and a separate technician reports hub. The new Report Center should consolidate their entry points and reuse calculations/export code; do not delete existing reports until each output and consumer has a verified replacement.
- Current feature code includes 62 files under `lib/features/`. The repository has 49 Dart test files and emulator-oriented rule tests under `scripts/tests/`; these are useful foundations, not proof that each target SaaS feature is covered.
- No feature should be removed merely because it is absent from the P0 subset. First prove it is not required, map all consumers and data, then provide a tested replacement or migration.

### Dependency and working-tree state

- Current `pubspec.yaml` specifies Dart `^3.11.0` and includes Flutter/Firebase/Riverpod/GoRouter/Freezed and the existing PDF/Excel/report dependencies.
- Installed tooling reports Flutter 3.47.8 and Dart 3.13.7. A “latest” dependency sweep is not a safe substitute for compatibility checks, lockfile review, platform builds, and staged upgrades.
- `flutter pub get --dry-run` made no file changes and reported 7 dependency resolution changes plus 125 newer versions excluded by current dependency constraints. Major updates therefore need separate compatibility work; do not silently claim the tree is on the latest versions.
- The `scripts/` npm scan found newer releases for `@firebase/rules-unit-testing`, `dotenv`, `firebase`, `firebase-admin`, and `firebase-tools`. No npm versions were changed: the required `npm ci` baseline fails because TypeScript 7.0.2 and its platform packages are missing from the lockfile, Node 25.5.0 is outside `superstatic`'s supported range (20/22/24), and the compile-baseline tool could not find `tsc.js`. Resume only after the lockfile/runtime baseline is repaired and validated.
- The current branch is `main` at `4f4000b`; the worktree contains pre-existing modifications in security rules, routing, models, UI, Firebase configuration, localization, dependencies, and tests. Do not fetch, reset, overwrite, or discard those edits as part of this transition.

## Baseline quality gates at assessment time

| Gate | Result | Evidence |
| --- | --- | --- |
| Firestore rules lint | Pass | `npm run lint:firestore-rules` completed successfully. |
| Firestore emulator suite | Pass | `npm test` reported governance and test-environment checks passed and `Strict Firestore rules runner passed: inner script reported success.` The emulator emits denied-write diagnostics for negative cases; the runner's authoritative inner script exit was 0. |
| VS Code Problems / `flutter analyze --no-pub` | Fail | Two existing warnings in `lib/core/utils/whatsapp_launcher.dart:244,261`: returning a Future inside a try block without `await`. |
| `flutter test --no-pub` | Blocked | Test compilation fails in the installed Flutter SDK sources because the `dot-shorthands` language feature is disabled. The run did not reach Dart test assertions and was stopped after repeated framework compile errors. |
| Web/APK build, deployment, production reset | Not run | No release build or deployment was requested or safe before resolving the baseline blockers. No production Firebase data was accessed or changed. |

The results above record the assessment-time baseline. A follow-up verification
on 2026-11-11 supersedes the analyzer and Flutter-test failures as shown below.
The coverage figures in the historical table refer to the former tiered
contract; decision D-007 now sets a repository-wide 85% handwritten application
Dart floor, and its baseline is being refreshed.

## Follow-up verification — 2026-11-11

| Gate | Result | Evidence |
| --- | --- | --- |
| Workspace Problems / `flutter analyze --no-pub --fatal-infos` | Pass | No diagnostics found. |
| Full Flutter suite | Pass | `flutter test --no-pub --coverage --concurrency=1`: 540 tests passed. Serial execution avoids worker-isolate out-of-memory failures seen in the parallel coverage run. |
| Firestore rules lint | Pass | `npm run lint:firestore-rules`: strict lint passed. |
| Firestore emulator suite | Pass | `npm test`: governance and environment checks passed; strict rules runner confirmed inner script success. Expected denials were exercised by negative cases. |
| Former tiered coverage contract (historical) | **Fail — release blocker at assessment time** | `npm run check:coverage`: domain/data/state 51.03%/100%, presentation 13.30%/85%, shared UI 18.00%/85%, overall 26.78%. Current contract is decision D-007: at least 85% aggregate handwritten application Dart coverage. |
| Hot restart / live OAuth | Not verified | Dart Tooling Daemon had no running Flutter app; Drive OAuth/device verification remains pending. |
| Web/APK build, deployment, production reset | Not run | Coverage and migration gates remain open. No production Firebase data was accessed or changed. |

## Firebase free-tier and deployment research

Official Firebase documentation reviewed on 2026-11-11:

- [Firebase pricing](https://firebase.google.com/pricing)
- [Cloud Firestore quotas](https://firebase.google.com/docs/firestore/quotas)
- [Firebase pricing plans](https://firebase.google.com/docs/projects/billing/firebase-pricing-plans)
- [Firebase Authentication limits](https://firebase.google.com/docs/auth/limits)
- [Firebase App Check](https://firebase.google.com/docs/app-check)
- [Cloud Functions for Firebase](https://firebase.google.com/docs/functions)
- [Firebase Hosting quotas and pricing](https://firebase.google.com/docs/hosting/usage-quotas-pricing)

Key constraints for this design:

1. Firestore's documented free quota is 1 GiB stored data, 50,000 document reads/day, 20,000 writes/day, 20,000 deletes/day, and 10 GiB outbound transfer/month. These limits apply at project level; they are not independent per-workspace allowances.
2. Cross-tenant reads, listeners, exports, and import batches consume the same project budget. Tenant-specific quotas and exact billing attribution cannot be inferred from aggregate project metrics alone.
3. Cloud Functions deployment requires Blaze. Phone-auth SMS is pay-as-you-go; Hosting has project-level no-cost limits (10 GB stored and 10 GB/month transfer) and reaches service limits on Spark. Budget alerts on Blaze notify but do not cap charges.
4. App Check is an abuse-control layer, not a substitute for Firebase Auth, tenant checks, or Firestore rules. Play Integrity's documented Standard API allowance is 10,000 calls/day.
5. Keep Spark-only reporting bounded and client-side for the initial phases: indexed filters, cursor pagination, no unbounded listeners, explicit maximum sizes, and visible partial-result states. Scheduled/background report jobs, secure purchase verification, and other trusted server workflows remain deferred.

## Security, data, and product decisions required by the design

- Add a canonical workspace identity and enforce it on every tenant-owned document, query, mutation, report, and export. Firestore rules must deny cross-workspace access even when a client supplies a forged workspace ID.
- Treat the superadmin as a separate platform-level authority. Never grant that role from a client-controlled field or add a bypass to app/rules checks. Bootstrap it through a documented, least-privilege operator procedure.
- Separate technician directory records from Firebase Auth users. Use a generated stable ID scoped to the workspace; names are not keys. Normalize phone numbers to E.164. Decide and test the uniqueness rule for phone numbers within a workspace before relying on them for deduplication.
- Preserve old approval/settlement fields for imported historical records and auditability. New flows may omit inter-user approvals only after the new workflow and historical views are tested.
- The reset must be a distinct, audited operation after a complete export is created and verified. Confirm the export contains all required collections and Auth account metadata; run the same reset first against the emulator or a nonproduction copy; then verify the exact project, protected accounts, and expected post-reset workspace before deletion.
- Spark-only client code cannot safely hold Twilio, payment-provider, or other privileged secrets. Twilio Lookup can validate/format numbers and provide phone-line/carrier/status intelligence; the reviewed API does not establish that a number is registered on WhatsApp. A real WhatsApp messaging/registration workflow requires a properly onboarded Business Platform integration and consent; it is not a free client-side check.

## Phased delivery and acceptance gates

### Phase 0 — Baseline and contract

- Analyzer and Flutter test-compilation issues are resolved; improve scoped coverage without lowering its contract.
- Freeze the workspace/role/data-migration contract, including generated technician ID and phone uniqueness.
- For each feature, map the canonical model, repository/provider, route, permission, localization strings, and output/report consumers.
- Gate: zero Problems, `flutter analyze`, Flutter tests, rules lint, and emulator tests pass on the same source tree.

### Phase 1 — Tenant security and bootstrap

- Add workspace membership and tenant-scoped rules/query contracts, platform superadmin authorization, workspace Admin/Supervisor provisioning, and emulator fixtures.
- Test authorized and denied reads/writes for each tenant-owned collection; test inactive users and malformed/missing tenant IDs.
- Gate: emulator positive and negative tests plus existing regression suite; do not reset live data yet.

### Phase 2 — Technician directory and core operations

- Implement tenant-scoped technician profiles with non-unique names, generated IDs, phone-country selection/E.164 normalization, optional contact email, archive/restore, and search.
- Move new job creation to Admin/Supervisor flows and validate shared job quantity/share checksum transactionally; retain pre-transition job history and map old technician UIDs safely.
- Add unit/model/provider/widget tests and emulator tests for tenancy, permissions, duplicates, validation, and lifecycle transitions.

### Phase 3 — Operations, history, and imports

- Deliver P0 Today's Jobs, partial fulfillment, multi-visit maintenance history, flexible import mapping/staging/preview, and clear sync/error states.
- Reuse XlsxReader, numeral normalization, repository patterns, and existing domain boundaries.
- Gate: representative company workbooks, partial/duplicate/invalid rows, date boundaries, offline/retry behavior, and emulator isolation.

### Phase 4 — Central Report Center and documents

- Inventory existing reports/exports first; create shared report definitions, filters, calculations, permissions, language settings, and output renderers.
- Migrate existing PDF/Excel reports before adding new P0 report types; reconcile totals across screen/PDF/XLSX/CSV and test RTL output.
- Keep large and scheduled reports deferred until a trusted backend and billing model are approved.

### Phase 5 — P0 UX, accessibility, and responsive surfaces

- Centralize navigation/actions/search/filters/forms/design tokens; implement responsive phone/tablet/web behavior and accessible alternatives for gestures.
- Add localization/accessibility, empty/loading/error/offline states, and route/back-stack behavior tests for every affected screen.

### Phase 6 — Controlled reset and cutover

- Create and verify a complete backup; perform a dry run against emulator/nonproduction; confirm account-to-role mapping and exact expected record counts.
- Only then execute the user-authorized reset of `actechs-d415e`, retain the four authorized accounts, create the missing workspace Admin if needed, seed the first workspace, and verify isolation with live smoke checks.
- Do not deploy changed Firestore rules/indexes or build/install an APK until the required rules/index deploy and release gates are complete.

## Product and open-source references

These are feature-comparison references only; no source code or assets were copied:

- [Jobber HVAC product page](https://www.getjobber.com/industries/hvac/) and [Google Play listing](https://play.google.com/store/apps/details?id=com.getjobber.jobber): dispatching, estimates, job/customer workflows.
- [Housecall Pro HVAC page](https://www.housecallpro.com/hvac/): scheduling, estimates, booking, and repeat-service workflows.
- [OCA Field Service](https://github.com/OCA/field-service): an Odoo field-service implementation, licensed AGPL-3.0.
- [Frappe ERPNext](https://github.com/frappe/erpnext): broad ERP feature reference, licensed GPL-3.0.
- [mattpocock/skills](https://github.com/mattpocock/skills): public agent-skill source with MIT metadata; review individual contents and compatibility before adoption.
- [Vercel agent-skills](https://github.com/vercel-labs/agent-skills): useful discovery reference, but GitHub repository metadata reports no license; do not copy until licensing is verified.

“All free skills from social platforms” is not a bounded or safe import policy. Adopt only specifically useful, license-verified material with attribution and compatibility review; prefer concise project-owned rules over bulk copying.

## Android app size and update behavior

- [Android App Bundles](https://developer.android.com/guide/app-bundle) let Google Play generate device-specific APK splits and reduce delivered download size.
- [Play Asset Delivery](https://developer.android.com/guide/playcore/asset-delivery) supports asset-pack delivery and patching, primarily for large assets/game-style use cases. It is not a general mechanism for downloading arbitrary Flutter code changes as partial APK updates.
- Use Play App Bundles, ABI/resource splits where applicable, tree-shaking, dependency/image/font audits, and the in-app update API. Let Google Play manage update delivery; do not build a self-updater or claim that arbitrary code changes will update as a few kilobytes.

## Current disposition

The read-only repository audit and Firebase research are complete. Session todos track the phased work. Implementation is blocked until the analyzer warnings and Flutter test compilation issue are resolved. Existing reports, user-owned changes, and production data remain untouched.
