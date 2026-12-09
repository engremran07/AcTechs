# Draft SaaS Tenant and Cutover Contract

**Status:** Superseded by [D-008](DECISION_REGISTER.md) on 2026-12-08; kept as history only
**Decisions:** D-001, D-002 (superseded), D-003, D-004, D-007
**Owner approval:** Not applicable; this contract is not implemented further

> **Superseded.** The workspace, role, supervisor, and superadmin model below
> was replaced by the solo model: one private account per user, all data under
> `users/{uid}/…`, technicians as roster profiles without accounts. Do not
> implement or extend anything in this document. Use the
> [solo model plan](SOLO_MODEL_PLAN.md) and
> [solo contract](SOLO_CONTRACT.md) instead. The cutover is now a full Auth and
> database flush with no migration, still behind the D-004 backup and
> sequencing gates. Current quota facts are in
> [Firebase Spark limits](FIREBASE_SPARK_SAAS_LIMITS.md).

The text below is the historical record of the earlier proposal.

This document records the proposed tenant contract and the first implemented
workspace-bootstrap slice. It does not authorize production account changes,
data deletion, rules deployment, or a release.

Read this draft alongside the current [Firebase Spark SaaS feasibility
research](FIREBASE_SPARK_SAAS_LIMITS.md), which records project-wide quota and
billing constraints relevant to backup, storage, scheduled reporting, and
account provisioning.

## Source evidence and current gap

- [UserModel](../../lib/core/models/user_model.dart) recognizes `admin`,
  `supervisor`, and `technician`; `workspaceId` is now optional so legacy
  profiles deserialize as unscoped. Unknown role values normalize to
  `technician`; a platform superadmin is not represented.
- [UserRepository](../../lib/features/admin/data/user_repository.dart) creates
  Firebase Auth users for technicians as well as admin and supervisor users.
  The new Auth repository path creates a workspace Admin profile plus its
  workspace document in one Firestore batch; existing Admin provisioning still
  uses the legacy path.
- [Firestore rules](../../firestore.rules) now support the bootstrap batch and
  same-workspace profile reads. Legacy `isAdmin()` and `isActiveUser()` guards
  explicitly reject profiles with a non-empty `workspaceId`, preventing newly
  scoped accounts from using legacy global operational rules. Workspace lists
  cannot be enumerated; workspace updates are owner/admin-scoped.
- No `platform_admins` or platform-superadmin contract exists in application
  code or rules.
- Current router and providers treat technicians as authenticated users. The
  SaaS target instead makes technicians workspace directory records, so the
  identity change crosses routing, job ownership, reports, imports, and rules.

The [transition assessment](../audits/saas_transition_assessment_2026-11-11.md)
records the first workspace display name as **Aircon DOc** and the target set
as one platform superadmin, one workspace Admin, and two supervisors. The
checked-in records reviewed for this proposal do not provide verified account
emails/UIDs or a complete role-to-identity mapping. Do not infer them.

The current prompt repeats a conflicting target: exactly two workspace roles
with exactly one Supervisor, while D-002 records one workspace Admin and both
requested Supervisors (plus the platform superadmin). D-002 remains authoritative
until the product owner approves a formal decision change. No account should be
created, demoted, promoted, or deleted based on the conflicting prompt alone.

## Implemented bootstrap slice

- `WorkspaceModel` stores a workspace ID, display name, owner UID, lifecycle
  status, and schema version.
- The first workspace Admin uses their Firebase Auth UID as the workspace ID;
  the client cannot select a different tenant identifier.
- Registration commits `workspaces/{uid}` and `users/{uid}` in one Firestore
  batch. Rules require the paired documents, authenticated email, Admin role,
  active status, server timestamp, and matching UID.
- The Admin profile's `workspaceId` is immutable through its self-update
  allowlist. Workspace-scoped identities cannot read legacy jobs, companies,
  settings, financial records, aggregates, or other legacy global collections.
- The app routes scoped users to a clearly labeled setup screen instead of
  exposing partially migrated legacy screens. This is intentionally a safe
  boundary, not a claim that operational modules are already tenant-ready.
- Unit, widget, route, and positive/negative Firestore emulator tests cover
  registration, backward-compatible legacy profile deserialization, role
  escalation, forged workspace IDs, cross-workspace profile reads, and
  denial of legacy operational data.

## Proposed data contract

The existing top-level business collections remain the initial migration
boundary to limit path churn. This is a proposal only; every row requires
owner/security review and emulator proof before it becomes implementation
scope.

| Document | Proposed fields and invariants |
| --- | --- |
| `workspaces/{workspaceId}` | Implemented bootstrap fields: `name`, `ownerUid`, `status`, `schemaVersion`, and `createdAt`. ID equals the first Admin's authenticated UID. Additional display/configuration contract remains subject to review. |
| `platform_admins/{uid}` | Operator-provisioned platform authority record. Client writes are denied. Firestore rules, not a profile role string, are the authorization source. No routine business-data bypass is implied. |
| `users/{uid}` | Firebase Auth users only: platform superadmin or workspace Admin/Supervisor. Workspace roles require one immutable `workspaceId`; platform superadmin scope is represented separately. |
| `technicians/{technicianId}` | Directory entries under a workspace; generated IDs are unique in that workspace. Names may repeat. Store normalized international phone and optional contact email. Do not assume phone uniqueness or WhatsApp registration. |
| Tenant-owned business records | Keep current collection domains, add required `workspaceId`, and use a directory `technicianId` for new technician ownership. Preserve old `techId` values as historical identity evidence until a verified mapping migration exists. |
| Workspace settings | Approval, branding, and other operational configuration must be workspace-scoped; global platform settings must be separated from workspace settings. |

For new operations, record the authenticated actor separately (for example,
`submittedByUid`) from the technician directory subject (`technicianId`).
Historical rows are not rewritten by a guess: each old technician Auth UID must
be mapped to an approved workspace directory record or explicitly retained as
an unmapped historical reference.

## Proposed role/resource matrix

| Resource/action | Platform superadmin | Workspace Admin | Supervisor | Technician |
| --- | --- | --- | --- | --- |
| Provision workspace | Allow, through controlled operator flow | Deny | Deny | Deny |
| Provision workspace Admin/Supervisor | Allow, through controlled operator flow | Within own workspace only, subject to owner approval of account lifecycle | Deny | Deny |
| Read/write workspace business data | No routine access; separate audited support access would need an approved requirement | Own workspace | Own workspace and existing assigned-company scope only | No Firebase Auth identity in target |
| Manage technician directory | Platform support only if explicitly granted | Own workspace | Scope remains unresolved; do not broaden existing supervisor permissions by assumption | No direct client access |
| Change tenant membership or `workspaceId` | Controlled migration/operator action | Deny through ordinary client updates | Deny | Deny |
| Access another workspace | Deny by default | Deny | Deny | Deny |

The current app already grants supervisors some company-scoped operational
capabilities. This draft preserves that boundary as a compatibility constraint;
it does not approve any new supervisor permissions. The exact ability to create
or manage technician directory entries must be confirmed against the target
requirements before implementation.

## Rules and query contract

1. Every tenant-owned document carries a non-empty `workspaceId`. Missing,
   malformed, or mismatched values deny access; there is no fallback to a
   global collection read.
2. Workspace roles are authorized from the authenticated UID's active
   `users/{uid}` profile. A caller-supplied workspace ID never establishes
   membership.
3. Every `get`, list query, stream, write, transaction, import, aggregation,
   export, and report is scoped to the caller's workspace. Collection list
   queries include `workspaceId == currentUser.workspaceId`; rules do not act
   as query filters.
4. On create, `workspaceId` must match the authenticated workspace profile.
   On update, the persisted `workspaceId` is immutable. Cross-workspace
   transfer is a separately reviewed migration, not an ordinary update.
5. Inactive users are denied. Platform authority is read only from the
   operator-managed platform-admin record; clients cannot self-promote through
   `users/{uid}.role`.
6. Nested history, claims, aggregates, import staging, daily assignments,
   companies, and workspace settings inherit and verify the same tenant
   boundary. Rules must be checked for read-budget limits before adoption.
7. Workspace identifiers are added to repository APIs and provider keys so a
   stale listener cannot leak one workspace's cached data into another
   session. Sign-out and workspace switching invalidate all tenant-scoped
   providers.

## Migration and rollback sequence

1. Confirm this contract, exact account identifiers, allowed supervisor
   capabilities, workspace settings ownership, and technician phone
   duplicate policy with the product/data owner.
2. Inventory every collection, nested collection, rule branch, index, provider,
   export/import path, and persisted technician UID. Produce expected counts
   and explicit old-UID-to-technician-ID mappings; unresolved records stop the
   migration.
3. Export Firestore data and Firebase Auth account metadata separately. Verify
   collection coverage, object counts, checksums where available, and restore
   into an isolated non-production project. Keep credentials outside the
   repository.
4. Implement tenant-aware models, repository queries, providers, navigation,
   and rules behind behavior-focused tests. For every tenant-owned collection,
   test same-workspace allow and cross-workspace deny for reads and writes,
   plus inactive, missing-ID, forged-ID, and role-denial cases in the emulator.
5. Run an idempotent migration dry run against the emulator/non-production
   copy. Verify tenant assignment, technician mapping, preserved history,
   aggregate consistency, invoice-claim uniqueness, and report totals. Verify
   rollback by restoring the pre-run backup.
6. Complete the 85% coverage gate, feature matrix release gate, strict
   analyzer, rules lint, emulator suite, and Android/web validation. Deploy
   reviewed rules/indexes before any client release, following the canonical
   zero-tolerance sign-off.
7. Only after every D-004 gate and explicit cutover authorization passes may a
   production operation be scheduled. Freeze writes, re-verify the backup and
   project ID, execute the approved mapping/reset, then verify the exact
   retained-account set, workspace, document counts, and cross-tenant denials.
   Keep the source backup available for the approved rollback window.

## Open decisions and blockers

- Exact account emails/UIDs, named supervisor identities, and whether the
  intended workspace Admin already exists are not verified in the reviewed
  repository records.
- Supervisor technician-directory permissions and phone-number duplicate
  policy are not specified.
- The target does not define whether a platform superadmin receives routine
  business-data visibility; this draft defaults to none.
- Existing technician Auth accounts and old job/finance ownership require an
  explicit mapping and retention plan. Account deletion must not erase the
  historical actor evidence.
- Tenant schema, role matrix, query/index changes, rules, emulator evidence,
  operational query migration, backup restore, and dry run are not complete.
  D-004 therefore continues to
  block production account creation, role changes, deletion, reset, and
  cutover.
- The raw pasted-text attachment snapshots received with the 2026-11-13 prompt
  contain zero bytes/lines. The prompt includes the UX catalogue and reporting
  specification inline; earlier recorded 888/973-line attachment counts cannot
  be independently verified against those empty snapshots.
