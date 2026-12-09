# Firestore Rules Guide

## Purpose

The Firestore rules layer is the final authority for owner isolation, write
validation, and archive behavior. Under the solo model
([D-008](governance/DECISION_REGISTER.md)) there are no roles, approval
transitions, or workspaces; the contract is in
[SOLO_CONTRACT.md](governance/SOLO_CONTRACT.md#3-firestore-rules-contract-owner-subtree).

## Access model

| Path | Access |
| --- | --- |
| `users/{uid}` | Owner only; create needs `email_verified`; delete by owner |
| `users/{uid}/settings/*` | Owner only: `branding`, `preferences` |
| `users/{uid}/technicians` | Roster profiles: name, up to 5 phones (Pakistan or Saudi Arabia), note, archived |
| `users/{uid}/companies` | Client companies with optional billing periods |
| `users/{uid}/jobs` | Job record with status, payment status, technician snapshot, capped `visits` and `assignmentLog` |
| `users/{uid}/invoice_claims` | Duplicate-invoice guard; ids `companyId-normalized` (frozen normalization) |
| `users/{uid}/daily_invoices` | Ingested invoice queue |
| `users/{uid}/ac_installs`, `expenses`, `earnings` | Owner's own records with soft delete |
| everything else | Denied |

## Rules discipline

- Fail closed by default; the only grant is `request.auth.uid == uid`.
- Writes also require `request.auth.token.email_verified == true`.
- Every collection has a key allow-list; unknown keys are denied.
- Validate types, string length, array caps, and finite bounded numbers; `createdAt` is immutable.
- No `get()` or `exists()` calls and no ternary-get helpers; short-circuit `&&` only. Owner paths make them unnecessary and keep the 10-read evaluation budget unused.
- One `allow` per verb per `match` block; no duplicates.
- Soft delete is the normal path. Owner delete is allowed on every subcollection solely for the account wipe.
- Do not call `isAdmin()`-style helpers; no role fields exist.

## Retired rule areas

Role helpers, `isActiveUser()` reads, approval and settlement transition
validators, `shared_install_aggregates` team checks, `app_settings/*`,
`workspaces`, and technician-mutable job updates are removed. Their history is
in the [ADRs](ADR.md#supersession-index).

## Validation workflow

1. `npm run lint:firestore-rules`
2. `npm test` (Firestore emulator)

Emulator coverage must include, for each collection: owner allow; anonymous,
wrong-UID, and unverified-email deny; forged owner field, oversize, and wrong
type deny; and a cross-owner read and query deny.

Do not treat rules work as done until both commands pass without evaluator
warnings. Deploy rules and indexes before installing any build that needs
them, and only with explicit authorization.
