---
description: Run the current AC Techs solo-model post-implementation checks without stale or unrelated gates.
agent: Governance Coordinator
---

# AC Techs Post-Implementation Verification

Before verification, follow the [prompt-intake workflow](../skills/prompt-intake/SKILL.md)
and confirm the implemented requirements are represented in
`docs/governance/WORK_QUEUE.json`.

Verify the actual changes in the current worktree. Read
`docs/testing-strategy.md`,
[modernization governance](../../docs/governance/MODERNIZATION_GOVERNANCE.md),
[zero-tolerance sign-off](../../docs/governance/ZERO_TOLERANCE_SIGNOFF.md), and
[solo contract](../../docs/governance/SOLO_CONTRACT.md) before selecting checks.

## Run applicable checks

1. Confirm the changed-file set and preserve unrelated worktree changes.
2. Run focused unit/widget tests for the changed behavior.
3. **Owner isolation:** if rules, authorization, schema, or queries changed,
   run `npm run lint:firestore-rules` and the emulator suite in `scripts/`.
   Required cases: owner allowed; a second account denied read, write, and
   query on every `users/{uid}/…` collection; anonymous, unverified-email,
   forged-key, oversize, and changed-`createdAt` denied; no `get()` in rules.
4. **Floating bar and insets:** if shell, routing, or any screen layout
   changed, run the bar widget tests (hide on scroll-down, show on scroll-up,
   top, tab change, keyboard, disabled animations, RTL) and the `ShellInsets`
   no-overlap test at three sizes × three locales (en, ur, ar).
5. **Roster → job → reassign flow:** if jobs, roster, invoices, or payments
   changed, run the flow test (create roster profile → submit job with claim →
   reassign in a completed state → `assignmentLog` appended → bulk mark paid)
   on `fake_cloud_firestore` or the emulator, and check bounded reads/writes
   against the Spark budget.
6. Run `flutter analyze --no-pub --fatal-infos` (zero issues) and the relevant
   Flutter tests; run the full suite and the 85% coverage gate when shared
   behavior changed.
7. If ARBs changed, run `flutter gen-l10n` and verify en/ur/ar key parity and
   Western digits. If model source changed, run code generation without
   deleting conflicting outputs unless inspected and intended.
8. If scripts, CI, or customization files changed, run
   `node scripts/tests/governance_sync_check.js` and the affected checks. If
   dependencies changed, verify the resolved graph and platform builds.
9. **Drift scan:** confirm no `workspace`, `UserRole`, `approval`,
   `settlement`, shared-install, `ZoomDrawer`, `TechShell`, or `AdminShell`
   reappeared in `lib/`, `test/`, or rules.
10. **Release scope only:** verify the Play In-App Update flow on a device with
    an older install (flexible by default, immediate for critical), a
    monotonic versionCode, and rules/indexes deployed before any client. Follow
    the sign-off for build and install order. Never deploy, wipe, upload, or
    install without explicit authorization.

Do not run unrelated or destructive gates to fill a checklist. If an
environment, credential, emulator, or device is unavailable, report the exact
blocker rather than weakening a check.

## Report

| Check | Required by this change? | Command / evidence | Result |
| --- | --- | --- | --- |

End with changed files, failures and fixes, remaining blockers, and whether all
applicable gates passed. Do not mark the task complete while a required check
is open.
