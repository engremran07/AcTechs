# AC Techs - Canonical Continuation Plan

Last updated: 2026-12-08
Planned version: 2.9.0+133 (not shipped; last shipped build is 2.8.5+132)
Repository: d:\AcTechs
Firebase project: actechs-d415e
Package: com.actechs.pk

This is the **one** continuation plan. It is a short index; the binding plan
lives in [`docs/governance/SOLO_MODEL_PLAN.md`](docs/governance/SOLO_MODEL_PLAN.md)
(decision [D-008](docs/governance/DECISION_REGISTER.md)) and the cross-agent
rules in [`docs/governance/SOLO_CONTRACT.md`](docs/governance/SOLO_CONTRACT.md).
Do not copy their content here; update them instead.
`IMPLEMENTATION_PLAN.md` is only a pointer to this file.

The pre-pivot plan (SaaS tenant model, roles, supervisors, settlements) is
superseded. It is preserved in git history and in the read-only backup
`D:\AcTechs_pre_solo_backup`; it must not be used to resume work.

## Session start

1. Read `SESSION_LOG.md` for the last completed and in-progress items.
2. Read [`MASTER_BLUEPRINT.md`](MASTER_BLUEPRINT.md) for the current model and version.
3. Read the plan sections below and the active todo list; resume from the exact
   point of interruption.
4. Check [`REGRESSION_REGISTRY.md`](REGRESSION_REGISTRY.md) (classification and
   solo guards) and the [decision register](docs/governance/DECISION_REGISTER.md).

## Status

IMPLEMENTATION IN PROGRESS - NOT RELEASE SIGNED OFF.

- Direction approved 2026-12-08. Owner answers Q1-Q5 are binding: no account
  is kept and the database is flushed at the cutover, payments are manual,
  Spark free plan with strict limits (G-1 open for Blaze), PK/KSA phones, free
  WhatsApp button.
- Blockers to release: aggregate coverage is 39.98% versus the D-007 floor of
  85%; the solo rules, models, shell, and flows are not implemented yet; the
  feature matrix is mostly `missing` for new rows
  ([`FEATURE_TEST_MATRIX.json`](docs/governance/FEATURE_TEST_MATRIX.json)).
- Nothing has been built, deployed, wiped, or installed for 2.9.0+133.

## Waves (from the solo plan, section 7)

| Wave | Scope | Exit gate |
| --- | --- | --- |
| W0 | Audits and plan | Done |
| W1 | Governance records, owner decisions | Records consistent; D-008 final |
| W2 | Models, rules, shell core, l10n keys, dependency batch 1 | build_runner, gen-l10n, strict analyze, rules suite green |
| W3 | Auth, jobs, roster, money, settings, import, reports | Feature tests plus emulator positives and negatives |
| W4 | Dead-code purge, tests, coverage | Consumer inventory per deletion; coverage at least 85% |
| W5 | Hardening: device, performance, a11y, security | Android and web runtime evidence; read-budget evidence |
| W6 | Transition (gated, plan section 10) | Verified backup, rehearsed wipe |
| W7 | Release | All gates pass; rules and indexes deployed before the APK |

## Carried-over open items

- Restore a reproducible npm/Node baseline (`npm ci` lockfile mismatch; Node 25
  is unsupported by `superstatic`), then pin Playwright for browser smoke tests.
- Design an opt-in, redacted Android diagnostic export; never upload logcat or
  user reports silently.
- Dependency batches 2 and 3 and resolver blockers follow D-006 (record, do not
  force).

## Gates that are never skipped

`flutter analyze --no-pub` clean, full `flutter test`, rules lint and emulator
suite, coverage gate at 85%, matrix check, governance sync check. No deploy,
production wipe, release build, store upload, commit, or push without an
explicit instruction (D-004, plan section 10).
