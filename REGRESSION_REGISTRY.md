# REGRESSION_REGISTRY

This file records previously fixed regressions that must not be reintroduced.

The table below is the immutable history of confirmed regressions (REG IDs are
never reused or renumbered). The solo pivot ([D-008](docs/governance/DECISION_REGISTER.md),
[plan](docs/governance/SOLO_MODEL_PLAN.md)) changes which guards still apply;
see [Solo-pivot classification](#solo-pivot-classification) for the keep /
retire / replaced-by decision on every entry and
[Solo-pivot guards](#solo-pivot-guards) for the new guards.

| ID | Area | Regression | Root cause | Current guard |
| --- | --- | --- | --- | --- |
| REG-001 | In/Out providers | Day-level providers opened extra Firestore listeners | Single-day views were implemented as standalone `StreamProvider`s | Derived day/today providers plus workflow gate in `audit.yml` |
| REG-002 | In/Out navigation | History cards opened `/tech/summary` instead of day detail | Day history and month summary were conflated | Route rules in `.claude` and provider-model instructions |
| REG-003 | Job submission | Company could be skipped even when active companies existed | Company selector allowed “no company” choice | Runtime guard plus workflow gate in `audit.yml` |
| REG-004 | Shared installs | Completed shared aggregates stayed visible forever | Pending aggregate list did not filter `isFullyConsumed` | Provider filter plus workflow gate |
| REG-005 | Auth state | Auth errors were swallowed and looked like sign-out | `Stream.value(null)` masked session and network failures | Current user provider must propagate errors |
| REG-006 | Navigation | Detail routes used `context.go()` and destroyed back stack | Shell-root and detail-route semantics were mixed | Route policy in docs plus weekly audit grep gate |
| REG-007 | Job archive model | Jobs lacked soft-delete fields while other technician records had them | `JobModel` and rules drifted from archive conventions | `JobModel` fields, archive rules, and repository methods |
| REG-008 | Daily In/Out FAB overlap | Floating button covered the last visible item | List bottom padding was too small | Extra bottom padding in `daily_in_out_screen.dart` |
| REG-009 | Dashboard FAB layout | Extended FAB collapsed into a circular shape and clipped label | Global FAB theme forced `CircleBorder()` for all FAB variants | Theme fix plus dashboard widget test |
| REG-010 | Dashboard affordance | Summary cards looked tappable but some did nothing | Visual affordance exceeded actual interaction wiring | Dashboard stat-card tap fixes and widget regression tests |
| REG-011 | Settlement flow | Techs could not respond to settlement requests for jobs in locked periods | `technicianSettlementUpdate()` included `dateIsUnlocked()` guard, blocking settlement responses after period lock | Removed `dateIsUnlocked` from settlement-response path; emulator regression test REG-011 added |
| REG-012 | Edit re-approval | Approved jobs could not re-enter the approval flow for correction | No Firestore rule branch existed for approved→pending status transition initiated by technician | Added 4th branch to `technicianApprovalFlowUpdate()` for re-approval; `editRequestedAt` timestamp enforced |
| REG-013 | WhatsApp chooser | Chooser appeared on single-variant devices and tapping the non-installed app did nothing | `canLaunchUrl()` with `intent://` URIs checks the URI scheme (whatsapp://) not the specific package; both `_isInstalled()` calls returned `true` regardless of which app was installed | `_isInstalled()` now uses `PackageManager.getPackageInfo()` via `MethodChannel`; `_openInPackage()` has `try/catch` fallback to `wa.me` |
| REG-014 | Bulk transfer performance | Bulk-transferring 50 jobs took 30+ seconds | `bulkTransferJobs()` and `bulkTransferJobsAsTech()` used serial `for` loops with `await` per job | Replaced with `Future.wait()` parallel execution |
| REG-015 | Settlement cap silent truncation | Settlement screen silently showed only 200 most-recent records; older unsettled jobs were invisible | `fetchSettlementCandidates()` hard-coded `.limit(200)` with no user-visible indicator | Added cap-hit banner in UI showing "Showing 200 most-recent records" when `jobs.length >= 200` |
| REG-016 | WhatsApp opens wrong variant on Samsung | Tapping "WhatsApp" in the chooser opened WhatsApp Business instead | Samsung One UI's modified ActivityManagerService ignores the `package=` parameter in `intent://` URIs and resolves to the system-default WhatsApp handler | `_openInPackage()` now uses `MethodChannel` → `Intent.setPackage()` in Kotlin; unit tests in `test/unit/core/utils/whatsapp_launcher_test.dart` verify NANP + KSA normalization paths |
| REG-017 | Version name collision | `2.2.10+99` and `2.3.0+99` shared the same versionCode (99); pre-commit hook produced a lower semantic version than the previous build | Pre-commit hook bumped PATCH from `2.3.0` incorrectly producing `2.2.10` instead of `2.3.1` | Fixed by manually setting `2.3.1+100`; add version monotonicity assertion to pre-commit hook |
| REG-018 | File corruption via large patches | `tech_dashboard_screen.dart` was structurally corrupted (orphaned widget fragments, ~500 cascade errors) by repeated large multi-hunk patches during AI-assisted editing | Large apply-patch operations on a 1000+ line widget file drifted against a shifting tree; partial hunks landed mid-class | Small-edit protocol in `.claude/rules/code-quality.md` (≤1 logical block per edit on >800-line files, `get_errors` after every edit); restore-from-HEAD playbook; per-edit error check is mandatory before the next edit |
| REG-019 | Sign-out state isolation | New providers added to session scope were not added to the sign-out invalidation list — `monthlyTechnicianStatsProvider`, `unreadMonthClosureProvider`, `monthClosuresProvider`, `latestMonthClosureProvider` all leaked state to next logged-in user | Sign-out list in `auth_providers.dart` was not updated when new session-scoped providers were added in the v14 session | Every new session-scoped provider MUST be added to `signOut()` invalidation list in `auth_providers.dart`; v15 audit gate checks provider count delta |
| REG-020 | Hardcoded Firestore document IDs | `month_closures` string literal used directly in `month_closure_repository.dart` instead of `AppConstants` | `AppConstants.monthClosuresDocId` was not created when the month-closure feature was added | `AppConstants.monthClosuresDocId = 'month_closures'` added; all doc ID strings must be constants in AppConstants; `audit.yml` hardcoded-string gate catches future violations |
| REG-021 | Settlement dialog use-after-free | After `await _confirmReceipt()` in settlement_inbox_screen.dart, `_confirmBatch()` was called without checking `mounted` — if the widget was disposed during the dialog, `context` was invalid | Missing `if (!mounted) return` guard between dialog await and follow-up action | `if (!mounted) return;` added immediately after `await _confirmReceipt()` in the button callback |
| REG-022 | Eastern-digit Excel parse-as-zero | Numeric/date cells containing Arabic-Indic, Urdu/Persian or full-width numerals were stripped to `''` by the non-numeric regex and silently parsed as `0` | The non-numeric strip ran BEFORE digit westernization | `NumeralNormalizer.normalizeForDisplay()` runs first in `_normalizeNumericText`/`_dateValue` and in both invoice-column parsers; rule in `.claude/rules/numerals-and-excel.md` |
| REG-023 | Merged-cell Excel data loss | Vertically-merged invoice cells dropped their value on every line-item row below the anchor, so those rows imported/reconciled with a blank invoice number | The `excel` package leaves non-anchor merged cells `null` and parsers read them directly | `XlsxReader.resolvedRows()` propagates the merged anchor value into spanned cells; used by reconcile + intake parsers; `xlsx_reader_test.dart` locks the behavior |
| REG-024 | Corrupt-workbook isolate crash | A corrupt, truncated or password-protected upload threw inside the `compute()` isolate, surfacing as an opaque failure rather than a clean "could not read file" message | `Excel.decodeBytes()` was called without a guard | `XlsxReader.tryDecode()` returns `null` on failure; all three parsers short-circuit to an empty result; `xlsx_reader_test.dart` covers garbage bytes |
| REG-025 | Expense/earning audit history | Active technicians could forge history under another technician's financial record; administrators could also attribute entries to another actor or create orphan history | History subcollection rules validated event shape and caller role but did not bind the parent record owner or `changedBy` to the authenticated actor | Expense/earning history create rules require an existing parent and `changedBy == request.auth.uid`; technician writes additionally require parent `techId` ownership; emulator cases cover owners, admins, cross-tech/actor denial, orphan denial, and transaction rollback |
| REG-026 | Monthly statement navigation | Opening a technician/admin statement from navigation without a payload caused a `MonthlyStatementArgs` cast failure | Shell and drawer links targeted statement routes that required arguments, while other entry points supplied them | In the solo model, missing or invalid arguments redirect to `/summary`; router tests cover missing, invalid, and valid payloads |
| REG-027 | Web OCR disposal | Closing the invoice OCR service on unsupported platforms invoked the native ML Kit channel and raised `MissingPluginException` | Disposal always called `TextRecognizer.close()` even when OCR was unavailable on web/desktop | Unsupported platforms skip native disposal; focused unit tests verify unsupported scan and safe disposal |
| REG-028 | Technician transfer selector | Transfer action incorrectly reported no active technicians when the selector provider had not emitted yet | The transfer callback read a lazily created `StreamProvider` value without owning a subscription | A scoped `Consumer` watches the active-technician stream while the eligible action is visible; widget tests cover request and direct-transfer selection |
| REG-029 | Admin transfer request hidden by empty state | A pending transfer request was hidden when no job, In/Out, AC-install, or shared-install approvals were present | The approvals empty-state predicate did not consider pending transfer requests | Empty state now also requires no pending transfer requests; `approvals_screen_test.dart` covers request-only display, approval, rejection, and approval failure |
| REG-030 | SaaS workspace bootstrap | A new workspace Admin could fall through legacy global admin/active-user Firestore rules | Shared role predicates treated every Admin as global and had no tenant identity distinction | Workspace bootstrap emulator tests require paired UID-bound documents and deny legacy operational reads, cross-workspace profile access, forged IDs, and role escalation |
| REG-031 | Floating-bar route return | The auto-hidden bar could remain hidden after returning from a pushed detail route | The shell restored visibility only when the selected tab changed | `AppShell` observes route-stack returns to shell roots; widget test covers hide → push job detail → Back |
| REG-032 | Phone navigation width | The 560dp desktop cap left the phone bar at nearly the full viewport width | The maximum-width token constrained large screens but not compact phones | Responsive 24dp side spacing and a phone-width widget test preserve ≥48dp destination targets |
| REG-033 | Android sideload update data loss | Installing a newer APK unnecessarily erased local app data | The release checklist prohibited `adb install -r` and required uninstalling first even when application ID and signer matched and versionCode increased | Release instructions and zero-tolerance gate require package/signer/version checks and prefer `adb install -r`; `scripts/tests/release_install_policy.test.js` prevents restoring uninstall-first guidance |
| REG-034 | Historical import required an optional client name | Rows with a usable client contact were blocked when the client-name cell was blank, despite the mapping warning describing the name as optional | Mapping diagnostics and row staging disagreed: the name warning was nonfatal, but staging rejected blank names | Client contact is required in mapping and per-row staging; blank names remain empty. Unit/widget and Firestore emulator tests cover contact-only jobs and owner isolation |
| REG-035 | Invoice PNG theme bleed and Arabic detail direction | Invoice image pages could show the themed app surface through transparent raster pixels, and Arabic-only seller/customer names inherited the app's text direction | Rasterized PDF pages were passed through without compositing transparency onto paper; Arabic fallback fields did not set `TextDirection.rtl` | Composite raster pages onto opaque white before preview/share and set explicit direction for Arabic-only names; `invoice_image_exporter_test.dart` and `billing_invoice_view_screen_test.dart` guard both behaviors |
| REG-036 | Historical workbook structure and formula loss | Uncalculated formula/error values could be treated as ordinary source text; repeated headers, values beyond inferred headers, and sheets without a detected header had no explicit review disposition | The reader flattened cells to strings and the scanner returned only worksheets with a detected header | Preserve formula coordinates, block mapped formula cells/repeated headers/unmapped extra values, report empty and unrecognized sheets, and disclose hidden-structure metadata limits; workbook safety unit/widget tests |

## Solo-pivot classification

Dispositions: **keep** (guard still applies, possibly with renamed paths),
**replaced-by** (the failure mode still exists but a new guard owns it), and
**retire** (the feature or code path is deleted by D-008, so the guard cannot
regress). Per D-003, a retired guard is removed from CI/tests only in the same
change that deletes its code, after a consumer inventory. Until then it stays
active. First column uses backticks so the REG IDs above remain unique.

| Regression | Disposition | Reason / successor |
| --- | --- | --- |
| `REG-001` | keep | Per-day views must derive from one monthly listener; the owner In/Out ledger and the Spark budget ([SOLO-G05](#solo-pivot-guards)) still require it. |
| `REG-002` | keep | Day cards open the day view with a date; month overview stays read-only. Routes are now `/inout` and `/summary` in the single shell. |
| `REG-003` | keep | Owner job entry still requires a company when active companies exist; an uncorrectable company-less job is still a data-quality risk. |
| `REG-004` | retire | Shared-install aggregates are deleted. Multi-technician jobs use owner-entered `technicianShares` validated by the `sharesMatchUnits` checksum (plan WP-051); that checksum needs its own tests (matrix row `multi-technician-shares`). |
| `REG-005` | keep | Auth errors must propagate; a missing profile is a typed state, never a silent sign-out (plan section 2.4). |
| `REG-006` | keep | `context.go` only for tab changes and auth redirects; `context.push` for detail and edit routes. |
| `REG-007` | keep | Jobs and all owner records keep `isDeleted` / `deletedAt`; hard delete exists only in the account-wipe path ([SOLO-G06](#solo-pivot-guards)). |
| `REG-008` | replaced-by | [SOLO-G02](#solo-pivot-guards): one `ShellInsets` clearance for every list, FAB, and sticky action, enforced by an overlap widget test. |
| `REG-009` | keep | The global FAB theme must not force `CircleBorder()` on extended FABs; move the widget test to the Today screen when the technician dashboard is deleted. |
| `REG-010` | keep | A visual tap affordance must have wired behavior; applies to the merged Today dashboard cards. |
| `REG-011` | retire | The settlement handshake and technician settlement response are removed (Q2: manual `paidAt` marking). Resolved 2026-12-08: the period lock was removed entirely, so nothing blocks marking jobs paid. |
| `REG-012` | retire | Approval and re-approval flows are removed; the owner edits jobs directly. |
| `REG-013` | keep | Variant-aware WhatsApp launching (PackageManager check, `wa.me` fallback) stays until WP-060 replaces the chooser; retire only with the MethodChannel code, after a consumer inventory. |
| `REG-014` | replaced-by | [SOLO-G05](#solo-pivot-guards) and [SOLO-G03](#solo-pivot-guards): bulk reassign and bulk mark-paid use batched writes (at most 400 operations), never serial awaited loops. |
| `REG-015` | replaced-by | [SOLO-G05](#solo-pivot-guards): a bounded query must never truncate silently; show the cap or paginate. The settlement screen itself is retired. |
| `REG-016` | keep | Samsung `package=` handling and NANP/KSA number normalization tests remain with the WhatsApp launcher; the picker is restricted to PK (+92) and KSA (+966). |
| `REG-017` | keep | The versionCode must increase monotonically; the planned release `2.9.0+133` is above `2.8.5+132`. |
| `REG-018` | keep | Large-file edit protocol applies to every file over 800 lines, including the files rewritten by the pivot. |
| `REG-019` | keep | Every session-scoped provider is invalidated on sign-out; owner-scoped repositories hang off `ownerPathsProvider`, which makes this more important, not less. |
| `REG-020` | keep | Doc IDs and collection names live in `AppConstants`; `monthClosuresDocId` is retired with month closures, `brandingDocId` is the new constant. |
| `REG-021` | retire | The settlement inbox screen is deleted. The `mounted` principle remains enforced by the `use_build_context_synchronously` analyzer rule. |
| `REG-022` | keep | Westernize digits before stripping non-numeric characters in every Excel parser. |
| `REG-023` | keep | Merged-cell recovery through `XlsxReader.resolvedRows()`. |
| `REG-024` | keep | Corrupt workbooks go through `XlsxReader.tryDecode()`. |
| `REG-025` | replaced-by | [SOLO-G01](#solo-pivot-guards): the owner subtree makes forging another actor's record impossible by path; the history-subcollection rules are deleted with the approval flow. |
| `REG-026` | keep | The statement route requires its payload; a missing payload redirects to the summary instead of throwing. |
| `REG-027` | keep | OCR disposal on unsupported platforms must not call the native channel. |
| `REG-028` | replaced-by | The central technician picker (WP-058). Its widget test must cover the not-yet-loaded roster state, which is the original failure. |
| `REG-029` | retire | Transfer requests and the approvals queue are removed. |
| `REG-030` | replaced-by | [SOLO-G01](#solo-pivot-guards): workspace bootstrap and role predicates are deleted; ownership is `request.auth.uid == uid` on the path. |
| `REG-031` | keep | [SOLO-G02](#solo-pivot-guards): the floating bar must reappear after pushed routes return to a shell root. |
| `REG-032` | keep | [SOLO-G02](#solo-pivot-guards): phone-width floating tabs stay compact while preserving touch targets. |
| `REG-033` | keep | A compatible sideload update must preserve local app data; use `adb install -r` only after confirming application ID, matching signer, and monotonic versionCode. |
| `REG-034` | keep | [SOLO-G09](#solo-pivot-guards): historical import requires source contact, not a client name; never synthesize missing customer identity data. |
| `REG-035` | keep | Opaque invoice image pages and Arabic-only RTL rendering remain guarded by exporter/widget tests. |
| `REG-036` | keep | [SOLO-G10](#solo-pivot-guards): workbook imports must block known unsafe mapped values and report worksheet omissions instead of implying a complete scan. |

## Solo-pivot guards

New guards for the solo model. A guard is **active** when its test exists and
runs in CI; until then it is **pending** and the matching row in
[`FEATURE_TEST_MATRIX.json`](docs/governance/FEATURE_TEST_MATRIX.json) stays
`missing`. Nothing below is claimed as verified yet.

| ID | Guard | Failure it prevents | Required evidence | State |
| --- | --- | --- | --- | --- |
| SOLO-G01 | Cross-user isolation | A second account reads or writes the first account's data, or a signed-out, unverified, or forged-owner client writes at all | Emulator suite with positive owner cases and negative cases: second UID, anonymous, unverified email, forged `technicianId`, unknown keys, oversize arrays, immutable `createdAt`; no `get()`/`exists()` in rules | Pending |
| SOLO-G02 | Floating-bar overlap and restoration | The bar covers the last list item, a FAB, or sticky action, or stays hidden after returning from a pushed route | All clearance through `ShellInsets` / `AppScaffoldBody`. Drawer geometry tests cover 3 screen sizes x 3 locales; floating-bar tests cover phone width and one-time safe-area clearance; `shell_app_shell_test.dart` covers hide → push detail → Back restoration | Active for drawer, bar geometry and route return; other interactive surfaces retain existing tests |
| SOLO-G03 | Reassignment history | Changing a job's technician rewrites history or loses who did the work | Reassign writes the field change and an append-only `assignmentLog` entry in one transaction; log capped at 50; reports state whether they use the current or at-work-time technician; roster to job to reassign flow test | Pending |
| SOLO-G04 | Frozen invoice normalization | A change to `InvoiceUtils.normalize*` invalidates existing claim IDs (`companyId-normalized`) | `invoice_utils_test.dart` locks current output; any change needs a migration plan (Breakage Chain 3) | Active (existing test) |
| SOLO-G05 | Spark budget | A runaway client or silent truncation exhausts the shared free quota or hides data | At most 40 reads and 15 writes per active user per day; `limit()` on every query; no per-day listeners; batches at most 400 operations; truncated lists show a cap notice or paginate; read-budget test per scenario | Pending |
| SOLO-G06 | Account wipe resumability | An interrupted account deletion leaves orphaned documents or a half-deleted account | Re-auth, `deletionState=wiping`, batched delete of every subcollection, profile delete, then `user.delete()` last; interrupted wipe resumes on next sign-in; emulator test ends with zero documents under `users/{uid}` | Pending |
| SOLO-G07 | Rules evaluation budget | Combining job schema and receipt/payout validation denies valid shared-job creates at Firestore's 1000-expression ceiling | `scripts/tests/company_payment_rules_cases.js` and maximal-schema cases in `firestore_rules_test.js`: real create/update fixtures, all supported AC types, payout-history boundaries, positive and negative checks; no diagnostic guard substitutions in final validation | Active; full Firestore emulator suite passes (1,069 cases), including maximal-schema create/update |
| SOLO-G08 | Startup feature integration | Release-note and Play-update helpers had isolated tests but no running-app caller; wiring a global tooltip above the Navigator also caused an Overlay exception | `test/widget/launch_update_test.dart` exercises the actual application root; `shell_app_shell_test.dart` covers real-shell once-per-build display and re-entry; public update-route and banner tests guard navigation above the router | Active in source; release gated |
| SOLO-G09 | Historical import contact/name contract | Contact-backed historical rows are rejected because a name is absent, or an imported job without a source contact is written or later updated | Mapping/staging tests require a mapped, nonblank contact while allowing an empty name; Firestore emulator tests allow named and contact-only imports with contact, deny imports without contact, and deny general/payment-only updates that preserve invalid legacy imports; customer-invoice draft test keeps contact-only jobs selectable for owner-entered naming | Active; full Firestore emulator suite passes (1,069 cases) |
| SOLO-G10 | Workbook source fidelity | Formula-derived values, repeated headers, or values outside detected headers are imported as facts, or sheets without a usable header disappear without notice | XlsxReader retains formula coordinates; parser marks mapped formulas, repeated headers and out-of-header values invalid; source step reports empty/unrecognized sheets and discloses hidden-structure metadata limits; tests in `xlsx_reader_test.dart`, `header_scanner_test.dart`, `row_parser_safety_test.dart`, and `historical_import_screen_test.dart` | Active; focused workbook tests pass |

Retirement of the legacy guards in the classification table follows plan wave
W4 (dead-code purge). The cutover wipe stays gated by plan section 10 and D-004.

## Use

- Update the guard column when a workflow gate, rule, or test is added.
- Move a SOLO guard from Pending to Active only when its named test exists and
  passes in CI.
- Cross-check this file before broad AI-assisted edits.
