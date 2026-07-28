# Project Atlas follow-up matrix

Status date: 2026-07-28
Authority: canonical live follow-up ledger for the 2026-07-21 second-pass audit  
Source: [preserved audit artifact](audits/PROJECT_ATLAS_SECOND_PASS_AUDIT_2026-07-21.txt)

This matrix is the only live status authority for these findings. The source
audit remains immutable evidence, and the parent-folder July 20 assessment
matrix is historical. Finding IDs are prefixed with `SPA-20260721` to prevent
collisions with earlier `A01`-style assessment IDs.

The audit narrative reports 49 findings, but the matrices contain 51. All 51
are represented below. `Accepted` means the finding was spot-checked against
current `main`; `Needs verification` means it still requires repository-level
reproduction or design disposition before implementation.

## Immediate operating constraints

- D-02 has an owner decision recorded as Accepted with follow-ups. Do not
  represent the isolated copied-database manual UI checklist as complete until
  `WP6-FU-01` is recorded.

## Work packages and order

| Order | Package | Scope | Exit condition |
|---:|---|---|---|
| 1 | WP1 — replacement atomicity | R-01–R-05 | Fault injection covers every destructive step, rollback removes partial targets, the final live target is revalidated, and the one-time child handoff is bounded and acknowledged. |
| 2 | WP2 — backup and bundle integrity | R-06–R-14 | A point-in-time owned-file contract, exact manifests, bounded archive/extraction behavior, and incomplete-artifact handling are verified. |
| 3 | WP3 — queue lease safety | A-01–A-02, A-05, A-11 | Claims and terminal transitions use lease-owner CAS rules; retries are idempotent; invalid queue states are rejected. |
| 4 | WP4 — proposal acceptance safety | A-03–A-04, A-06–A-10 | Proposal application is crash-idempotent, stale changes fail closed, and truth/tag transactions have explicit concurrency contracts. |
| 5 | WP5 — workload semantics | A-12–A-15 | Invalid and stale planning data fail closed and recommendations preserve identity, actor, gate, verification, and WIP rationale. |
| 6 | WP6 — truth and documentation closure | D-01–D-03 | Schema documentation and migration proof agree with runtime; formal Phase 1 decision is recorded. |
| 7 | WP7 — runtime process safety | O-01–O-04, O-08–O-09 | Child processes, logs, readiness, refresh outcomes, and UI-isolate work are bounded and observable. |
| 8 | WP8 — local security and MCP | O-05–O-07, O-10 | Temporary command data and secret storage are hardened; autostart and local JSON-RPC contracts are truthful and bounded. |
| 9 | WP9 — Workboard Agency v1 | U-01–U-05 | Workboard is a responsive Capsule-derived projection with revision refresh and plain-language presentation. |
| 10 | WP10 — usefulness measurement | U-06 | A local benchmark records resume and delegation outcomes without outbound telemetry. |
| 11 | WP11 — CI and maintainability | D-04–D-06 | Reproducibility gates and bounded extract-as-you-touch cleanup are delivered. |

WP3 findings A-01, A-02, and A-05 closed after PR #33 merged as `8a90d6e`.
A-03 and A-04 closed after PR #35 merged as `a3c88f6` and post-merge proof
passed on current `main`. The attended single-worker constraint is therefore
retired. A-11 closed after PR #39 merged as `9d753cb` and exact-main proof
passed, so WP3 is closed. A-06, A-07, and A-10 closed after PR #41 merged as
`393ab6b` and exact-main proof passed. A-08 and A-09 closed after PR #43 merged
as `13ff42e`, PR #44 merged the residual duplicate-ingress correction as
`f73c081`, and hosted plus exact-main proof passed. PR #45 merged the canonical
closure evidence as `ff03b34`, so WP4 is closed and its package-specific
attended single-worker constraint is retired.

R-07 through R-10 closed after PR #37 merged as `9d0e792` and exact-main
post-merge proof passed. They provide exact full-backup directory inventory
and bounded, checksummed, Windows-safe project-bundle v2 recovery. R-11 closed
after PR #46 merged as `fce3769`, hosted PR CI run 144 and exact-main push run
145 passed, and local exact-main proof passed. PR #47 merged the canonical
closure evidence as `f228b62`, and exact-closure-main push run 147 passed all
jobs. R-12 closed after PR #50 merged as `6f59203`, its hosted PR check passed
on unchanged retry, and exact-main push run `30056513672` passed. R-13 closed
after PR #52 merged as `b541724`, hosted PR run `30064193299` passed, and
exact-main push run `30064872862` passed. PR #55 then merged R-14 as
`a3c66ff`; hosted PR run `30095509920`
and exact-main push run `30096364363` passed. WP2 is closed and its attended
single-worker constraint is retired. PR #57 merged A-12 through A-15 as
`512e1f8`; hosted PR run `30126351050` and exact-main push run `30127230261`
passed all jobs. WP5 is closed. PR #59 merged the WP6 schema-documentation and
migration proof as `14ba7b2`; hosted PR run `30137315260` and exact-main push
run `30137758036` passed. D-01 and D-03 are closed. The ledger contains
31 Closed, 20 In progress, and 0 Open findings.

## Finding ledger

| ID | Pri | Disposition | Status | Package | Finding | Owner | Target PR | Required proof / closure evidence |
|---|---:|---|---|---|---|---|---|---|
| SPA-20260721-R-01 | P0 | Accepted | Closed | WP1 | Destructive recovery moves precede the rollback guard. | Codex | PR #30 | Guarded move/copy/verify transaction and every-move fault proof merged as `1e18ebd`; post-merge focused suite passed 18/18. |
| SPA-20260721-R-02 | P0 | Accepted | Closed | WP1 | Rollback retains a partial new target when no original existed. | Codex | PR #30 | Original-presence tracking and missing-original rollback proof merged as `1e18ebd`; post-merge focused suite passed 18/18. |
| SPA-20260721-R-03 | P1 | Accepted | Closed | WP1 | The replaced live target is not revalidated before completion. | Codex | PR #30 | Exact inventory/length/SHA-256 verification and corruption rollback proof merged as `1e18ebd`; post-merge focused suite passed 18/18. |
| SPA-20260721-R-04 | P1 | Accepted | Closed | WP1 | Parent exits without child plan-acceptance acknowledgement. | Codex | PR #30 | Validated child acknowledgement and early-exit handling merged as `1e18ebd`; post-merge focused suite passed 18/18. |
| SPA-20260721-R-05 | P1 | Accepted | Closed | WP1 | Mutable recovery plan carries arbitrary paths and executable path. | Codex | PR #30 | Owned-root atomic v2 plan, strict schema/checksum/identity/path validation, and threat model merged as `1e18ebd`; post-merge focused suite passed 18/18. |
| SPA-20260721-R-06 | P0 | Accepted | Closed | WP2 | Full backup may mix database and file states during concurrent mutation. | Codex | PR #31 | Exclusive backup/mutation coordination, fixed owned-root inventory, source length/SHA-256 recheck, and concurrent document/media proof merged as `31f966c`; post-merge focused suite passed 10/10. Contract: `docs/FULL_BACKUP_SNAPSHOT_CONTRACT.md`. |
| SPA-20260721-R-07 | P1 | Accepted | Closed | WP2 | Full-backup manifest inventory is not exact. | Codex | PR #37 | Strict v1 descriptors, one matching SQLite snapshot, and exact case-folded regular-file inventory reject missing, duplicate, aliased, malformed, linked, and undeclared content. Merged as `9d0e792`; exact-main post-merge proof passed. |
| SPA-20260721-R-08 | P1 | Accepted | Closed | WP2 | Project recovery decodes unbounded ZIP content in memory. | Codex | PR #37 | File-backed two-pass recovery enforces pre-decode source/directory/entry limits plus actual compressed, per-entry, metadata, and aggregate expansion bounds with forged-header proof. Merged as `9d0e792`; exact-main post-merge proof passed. |
| SPA-20260721-R-09 | P1 | Accepted | Closed | WP2 | Project bundle integrity lacks per-file cryptographic proof. | Codex | PR #37 | Manifest v2 exact path/kind/bytes/SHA-256 inventory and second-pass rebinding reject missing, extra, modified, malformed, wrong-kind, and source-swapped payloads. Merged as `9d0e792`; exact-main post-merge proof passed. |
| SPA-20260721-R-10 | P1 | Accepted | Closed | WP2 | Archive path validation is not canonical Windows containment validation. | Codex | PR #37 | Platform-independent Windows path, alias, ancestor, and containment checks reject traversal, drive, ADS, device, control, invalid-character, trailing-dot/space, and preexisting-stage inputs. Merged as `9d0e792`; exact-main post-merge proof passed. |
| SPA-20260721-R-11 | P2 | Accepted | Closed | WP2 | Failed backup/staging operations retain ambiguous partial artifacts. | Codex | PR #46/#47 | Typed incomplete/failed sibling paths, operation-owned no-follow markers, serialized terminal promotion/failure, bounded persisted cleanup, Windows reparse/8.3 validation, and active-operation race handling merged as `fce3769`; hosted PR CI run 144, exact-implementation-main push run 145, local exact-main proof, canonical closure PR #47 at `f228b62`, and exact-closure-main push run 147 passed. |
| SPA-20260721-R-12 | P2 | Accepted | Closed | WP2 | Recovery artifacts have no retention policy. | Codex | PR #50/#51 | Two-phase bounded age/size retention, exact snapshot revalidation, newest valid safety-backup exclusion, active-plan preservation, operator preview, local audit, and recovery-mutation locking merged as `6f59203`; hosted PR CI run `30052185036` passed on unchanged retry and exact-main push run `30056513672` passed. PR #51 records canonical closure evidence. Contract: `docs/RECOVERY_ARTIFACT_RETENTION_CONTRACT.md`. |
| SPA-20260721-R-13 | P2 | Accepted | Closed | WP2 | Portable export builds the full archive in memory. | Codex | PR #52/#53 | Dedicated-isolate store-mode ZIP writing, incremental bounded manifest emission, source/entry/aggregate/path/record limits, exact source revalidation, progress, cancellation, typed partial cleanup, structured per-file errors, and compatibility proof merged as `b541724`; hosted PR run `30064193299` and exact-main push run `30064872862` passed. PR #53 records canonical closure evidence. Contract: `docs/PORTABLE_EXPORT_CONTRACT.md`. |
| SPA-20260721-R-14 | P2 | Accepted | Closed | WP2 | DOCX/HTML extraction uses synchronous unbounded reads. | Codex | PR #55/#56 | Dedicated-isolate extraction, bounded DOCX ZIP preflight and actual expansion, single-read bounded HTML, source revalidation, structured non-fatal warnings, bounded preview/evidence fallbacks, and compatibility proof merged as `a3c66ff`; hosted PR run `30095509920` and exact-main push run `30096364363` passed. PR #56 records canonical closure evidence. Contract: `docs/DOCUMENT_EXTRACTION_CONTRACT.md`. |
| SPA-20260721-A-01 | P0 | Accepted | Closed | WP3 | LLM claim is a select-then-unconditional-update race. | Codex | PR #33 | Atomic specific-task and claim-next CAS merged as `8a90d6e`; two-connection contention proof passed on merged `main`. |
| SPA-20260721-A-02 | P0 | Accepted | Closed | WP3 | Complete/fail does not enforce lease owner or expiry. | Codex | PR #33 | Worker-plus-attempt CAS with strict expiry and typed conflicts merged as `8a90d6e`; wrong-owner, exact-expiry, and same-worker ABA proof passed on merged `main`. |
| SPA-20260721-A-03 | P0 | Accepted | Closed | WP4 | Proposal side effect and review approval are not atomic/idempotent. | Codex | PR #35 | One transaction claims pending review state, applies every proposal kind, and records stable review/entity/audit results. Merged as `a3c88f6`; post-merge write-boundary rollback, two-connection contention, rejection-race, and replay proof passed. |
| SPA-20260721-A-04 | P0 | Accepted | Closed | WP4 | Task proposals lack a base revision/hash. | Codex | PR #35 | Server-captured canonical task and exact-tag hashes are rechecked before any write. Merged as `a3c88f6`; post-merge missing, stale, moved, malformed, and same-base contention proof passed with typed conflicts and no partial effects. |
| SPA-20260721-A-05 | P0 | Accepted | Closed | WP3 | Completion can create an orphan/duplicate handoff draft. | Codex | PR #33 | Transactional deterministic draft completion merged as `8a90d6e`; post-insert rollback, concurrent/retry deduplication, and service replay proof passed on merged `main`. |
| SPA-20260721-A-06 | P1 | Accepted | Closed | WP4 | Accepted-truth service may mutate non-truth fields. | Codex | PR #41 | Canonical truth keys fail closed; `lessonsLearned` uses a narrow supplemental boundary; mixed AppState/enrichment writes and audits are atomic. Merged as `393ab6b`; exact-main proof passed. Contract: `docs/ACCEPTED_TRUTH_INTEGRITY_CONTRACT.md`. |
| SPA-20260721-A-07 | P1 | Accepted | Closed | WP4 | Source revision lookup bypasses complete ledger verification. | Codex | PR #41 | Source evidence is selected only from a fully verified hash/parent/number/diff chain; corrupt matching or unrelated history fails closed. Merged as `393ab6b`; exact-main proof passed. Contract: `docs/ACCEPTED_TRUTH_INTEGRITY_CONTRACT.md`. |
| SPA-20260721-A-08 | P2 | Accepted | Closed | WP4 | Repeated history reads verify the entire chain. | Codex | PR #43 | Schema-v27 clean checkpoints, atomic checkpoint advancement, bounded head/page reads, explicit full audit, and hostile migration/corruption/rollback/read-count proof merged as `13ff42e`; exact-main proof passed at `f73c081`. Contract: `docs/ACCEPTED_TRUTH_INTEGRITY_CONTRACT.md`. |
| SPA-20260721-A-09 | P2 | Accepted | Closed | WP4 | Explicit empty tags cannot clear a task's tags. | Codex | PR #43/#44 | Explicit task-tag intent distinguishes absent, empty, and non-empty values; strict current/legacy validation, MCP no-draft rejection, rollback/retry proof, and the residual case-insensitive duplicate-ingress correction merged as `13ff42e` and `f73c081`; exact-main proof passed. Contract: `docs/PROPOSAL_ACCEPTANCE_INTEGRITY_CONTRACT.md`. |
| SPA-20260721-A-10 | P1 | Accepted | Closed | WP4 | Manifest truth and tags are accepted separately. | Codex | PR #41 | Server-owned composite truth/project-tag snapshot is revalidated before atomic truth, supplemental, tag, review, and audit writes; unverifiable replay fails closed. Merged as `393ab6b`; exact-main proof passed. Contract: `docs/ACCEPTED_TRUTH_INTEGRITY_CONTRACT.md`. |
| SPA-20260721-A-11 | P1 | Accepted | Closed | WP3 | Raw queue table lacks foreign-key and state constraints. | Codex | PR #39 | Schema v26 fail-closed rebuild, foreign keys, ownership triggers, exact scalar/enum/JSON/state/chronology constraints, valid legacy-state preservation, invalid migration rollback, and `foreign_key_check` proof merged as `9d753cb`; exact-main post-merge proof passed. Contract: `docs/QUEUE_SCHEMA_INTEGRITY_CONTRACT.md`. |
| SPA-20260721-A-12 | P1 | Accepted | Closed | WP5 | Malformed planning values fail open to executable defaults. | Codex | PR #57/#58 | Strict write boundaries reject unknown values; corrupted persisted fields project into structured manual review, the editor cannot silently repair them to executable defaults, and bulk planning preflight plus writes are atomic. Merged as `512e1f8`; hosted PR run `30126351050` and exact-main push run `30127230261` passed. Contract: `docs/WORKLOAD_SEMANTICS_CONTRACT.md`. |
| SPA-20260721-A-13 | P1 | Accepted | Closed | WP5 | Stale work is promoted in execution ranking. | Codex | PR #57/#58 | Missing or older-than-14-day review evidence enters an explicit revalidation lane, is excluded from execution, and receives a positive ranking penalty; exact-boundary and post-review fixtures pass. Merged as `512e1f8`; hosted and exact-main proof passed. Contract: `docs/WORKLOAD_SEMANTICS_CONTRACT.md`. |
| SPA-20260721-A-14 | P2 | Accepted | Closed | WP5 | Invalid workload filters silently normalize to valid filters. | Codex | PR #57/#58 | Bounded schemas plus runtime key, type, enum, project-scope, and limit validation return structured `invalid_argument` diagnostics without fallback or scope widening. Merged as `512e1f8`; hosted and exact-main proof passed. Contract: `docs/WORKLOAD_SEMANTICS_CONTRACT.md`. |
| SPA-20260721-A-15 | P2 | Accepted | Closed | WP5 | Recommendation semantics do not represent shared agency/WIP. | Codex | PR #57/#58 | Additive `atlas.project_recommendation.v2` preserves subject identity, accountable owner, next actor, structured gate, proof, deterministic selection rationale, WIP count, and explicit decision/risk ordering; WIP and ready/blocker precedence fixtures pass. Merged as `512e1f8`; hosted and exact-main proof passed. Contract: `docs/WORKLOAD_SEMANTICS_CONTRACT.md`. |
| SPA-20260721-O-01 | P1 | Needs verification | In progress | WP7 | Runtime timeout does not reliably terminate the process tree. | Codex | PR #61 | Local implementation replaces `Process.run(...).timeout(...)` for runtime test commands with a bounded streaming runner that uses `taskkill /T /F` on Windows. Focused Windows parent-and-child timeout proof passed; review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-02 | P1 | Needs verification | In progress | WP7 | Runtime stdout/stderr collection is unbounded. | Codex | PR #61 | Local implementation retains a fixed-size output tail per stream, marks truncation, and redacts common credential forms. Focused truncation/redaction proof passed; review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-03 | P2 | Needs verification | In progress | WP7 | Health URLs suppress port checks and accept overly broad statuses. | Codex | PR #61 | Local implementation evaluates every configured health URL and port under an explicit all/any policy, defaulting to all; default HTTP readiness is now 200-399 and an injectable accepted-status set supports configuration. Per-profile persistence, review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-04 | P2 | Needs verification | In progress | WP7 | Modeled stop/autostart commands had no runtime action. | Codex | PR #61 | Local implementation adds the visible audited stop action and starts only enabled autostart profiles with launch commands during app startup. Focused stop-run and profile-selection proof, static analysis, and the Windows x64 release build passed; review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-05 | P1 | Needs verification | In progress | WP8 | Persistent temp PowerShell wrappers expose inline command data. | Codex | PR #61 | Local implementation keeps command and working-directory values in inherited one-use environment references instead of wrapper files, clears those references before execution, restricts wrapper directory/file ACLs to the current Windows user, and removes owned wrappers older than 24 hours. Focused no-inline-secret proof passed; review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-06 | P2 | Needs verification | In progress | WP8 | MCP autostart log files are not wired and result is ignored. | Codex | PR #61 | Local implementation passes real `RedirectStandardOutput`/`RedirectStandardError` paths to `Start-Process`, requires a returned PID, retains the durable JSONL startup record, and exposes the current result in Settings. Focused launch-script and autostart health proof passed; review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-07 | P1 | Needs verification | In progress | WP8 | DPAPI store writes are non-atomic and corruption fails open to empty. | Codex | PR #61 | Local implementation writes through a flushed sibling temp file, rotates the previous primary to a backup, restores on promotion failure, caps the store at 1 MiB, quarantines corrupt primary data, recovers a valid backup, and throws an explicit corruption exception otherwise. Focused atomicity/recovery/fail-closed proof passed 3/3; review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-08 | P1 | Needs verification | In progress | WP7 | Capsule identity inspection performs synchronous filesystem work on UI isolate. | Codex | PR #61 | Local implementation moves inspection to an owned worker isolate, kills it on a five-second default timeout, caps metadata at 1 MiB and directory enumeration at 1,000 entries, and caches up to 128 results by project/path/source revision. Focused resolver proof passed 7/7, static analysis passed, and the Windows x64 release build succeeded; review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-09 | P2 | Needs verification | In progress | WP7 | Refresh partial failures and scheduled errors are inconsistent. | Codex | PR #61 | Local implementation returns explicit succeeded/partial/failed/already-running outcomes, replaces the unobserved periodic future with an owned one-shot scheduler, catches top-level failures, applies capped exponential retry backoff, persists the latest run, and shows it in Sources & Health. Valid linked-local refreshes now persist the scan observation required by Capsule freshness. Focused success, observation, and scheduled-failure proof plus direct Windows UI proof passed; review, merge, and post-merge evidence remain required. |
| SPA-20260721-O-10 | P2 | Needs verification | In progress | WP8 | Trusted-local MCP schemas and JSON-RPC validation are permissive. | Codex | PR #61 | Local implementation advertises closed top-level tool schemas, rejects unknown/missing/wrong-type arguments with typed diagnostics while preserving richer workload errors, requires an exact JSON-RPC 2.0 envelope, suppresses notification responses, sanitizes internal errors, and rejects requests over 1 MiB. Focused adapter/stdio proof passed 25/25; review, merge, and post-merge evidence remain required. |
| SPA-20260721-U-01 | P1 | Needs verification | In progress | WP9 | Workboard is not a Capsule-derived agency/acceptance projection. | Codex | PR #61 | Local implementation declares accepted Capsule truth plus operational records as the projection authority and carries per-project Capsule revision identity without creating a second write authority. Focused projection proof passed; review, merge, and post-merge evidence remain required. |
| SPA-20260721-U-02 | P1 | Needs verification | In progress | WP9 | Capsule and Workboard snapshots do not react to newer revisions. | Codex | PR #61 | Local implementation increments an AppState project-data revision on accepted project/workload changes; Capsule and Workboard retain their loaded revision and show an explicit refresh banner when newer state exists. Review, merge, and post-merge evidence remain required. |
| SPA-20260721-U-03 | P2 | Needs verification | In progress | WP9 | Workboard is horizontally clipped and top-heavy. | Codex | PR #61 | Local implementation collapses overview content by default and switches narrow layouts to a stable tabbed board instead of clipped horizontal lanes. Focused 700x900 compact-layout proof passed without framework exceptions; visual review and post-merge evidence remain required. |
| SPA-20260721-U-04 | P2 | Needs verification | In progress | WP9 | Capsule flagship presentation leads with identifiers/failure state. | Codex | PR #61 | Local implementation leads with plain-language owner/next/gate/check guidance and moves revision, hash, confidence, and protocol detail into Audit. Healthy Act/Understand/Audit fixture proof passed, and the public synthetic capture now shows the normal freshness-preflight workflow instead of a missing-path failure; review and post-merge evidence remain required. |
| SPA-20260721-U-05 | P2 | Needs verification | In progress | WP9 | Operations and Library expose internal terminology/empty states. | Codex | PR #61 | Local implementation presents Operations as Sources & Health in both route chrome and content, uses plain-language tabs, auto-selects the first visible Library item, and provides useful empty/right-pane states. Capsule freshness recovery now deep-links to the selected project's Linked sources rows with a removable scope and a direct refresh command. Current synthetic visual proof and direct isolated Windows UI proof passed; review, merge, and post-merge evidence remain required. |
| SPA-20260721-U-06 | P2 | Needs verification | In progress | WP10 | The central productivity claim is unmeasured. | Codex | PR #61 | Local implementation records bounded content-free sessions for resume time, recommendation choice, context lookups, delegation outcome, acceptance time, and rework; aggregate medians/counts are visible in Settings and persistence declares local-metrics-only privacy. Focused persistence, duplicate-session, privacy, and fail-closed tests passed 3/3; real dormant-project runs, review, merge, and post-merge evidence remain required. |
| SPA-20260721-D-01 | P1 | Accepted | Closed | WP6 | Current-schema documentation can drift from the runtime schema. | Codex | PR #59/#60 | Canonical marker and reader-facing prose are checked against `AppDb.schemaVersion` and fresh `PRAGMA user_version`; mismatch/missing/duplicate fixtures pass. Merged as `14ba7b2`; hosted PR run `30137315260`, local exact-main 5/5 drift proof, and exact-main push run `30137758036` passed. |
| SPA-20260721-D-02 | P1 | Accepted | In progress | WP6 | Capsule Edit Truth v1 lacked a recorded formal acceptance decision. | Owner + Codex | PR #59/#60 + decision closure PR #61 | Owner accepted with follow-ups on 2026-07-27. Exact merged baseline, automated acceptance suites, isolated copied-database launch, post-launch integrity checks, and 75/75 full-ledger audits passed. `WP6-FU-01` retains the unrun isolated-fixture manual UI checklist; merge and post-merge evidence are still required for closure. |
| SPA-20260721-D-03 | P1 | Accepted | Closed | WP6 | Real migration coverage is stale, inconsistent, and normally skipped. | Codex | PR #59/#60 | Private skipped test replaced by a SHA-pinned, reviewable schema-v19 SQL fixture generated at historical commit `7c7d0eb`; v19/v23/v25/v26 preservation, Capsule/queue guards, and hostile rollback suites pass. Merged as `14ba7b2`; hosted PR run `30137315260`, local exact-main 16/16 migration proof, and exact-main push run `30137758036` passed. |
| SPA-20260721-D-04 | P2 | Needs verification | In progress | WP11 | CI is broad but incompletely pinned and self-auditing. | Codex | PR #61 | Local CI pins Windows 2022, Flutter 3.44.1, Python 3.12.10, and direct Python dependencies; it enforces Dart format, package-metadata and Drift generation diff, offline freshness, repository privacy/capture audit, and built-release scanning. Local equivalents passed; hosted review, merge, and post-merge evidence remain required. |
| SPA-20260721-D-05 | P2 | Needs verification | In progress | WP11 | Large architectural concentrations remain regression risks. | Codex | PR #61 | Extract-as-you-touch work keeps Capsule identity inspection, bounded process execution, secret-store recovery, and usefulness benchmark persistence/aggregation in dedicated services with typed failures and focused tests instead of adding those concerns to screens or AppState. Review, merge, and continued hotspot reduction remain required. |
| SPA-20260721-D-06 | P3 | Needs verification | In progress | WP11 | Public metadata, captures, reported version, and database opener have stale residue. | Codex | PR #61 | Local implementation updates the package and GitHub descriptions, generates Settings and MCP versions from pubspec metadata, renames the plaintext SQLite opener, removes five obsolete JPG captures, fully refreshes the README and variable matrix, and binds six current synthetic PNG captures to exact version/schema/fixture/size/SHA-256 evidence. Review, merge, and post-merge evidence remain required. |

## Progress evidence

### WP6 implementation and technical acceptance evidence — 2026-07-24

- The canonical current-schema marker and reader-facing statement agree with
  runtime schema 27 and fresh-database `user_version`; missing, duplicate, and
  mismatched documentation fails closed.
- The private, normally skipped schema-19 migration test and its stale
  variables are removed. A public-data-only SQL fixture generated by the actual
  schema-19 application at `7c7d0eb` is reviewable and SHA-pinned.
- PR #59 merged as `14ba7b2`. Hosted PR run `30137315260` and exact-main push
  run `30137758036` passed all jobs. Local exact-main drift and migration proof
  passed 21/21, static analysis passed, the Python policy suite passed 30/30,
  and the exact merged tree is identical to the branch tree whose full serial
  Flutter suite passed 652/652.
- Capsule Edit Truth v1 has an owner Accepted-with-follow-ups record with
  immutable pre-review copy evidence. The isolated exact-main review build
  launched successfully; post-launch schema, counts, quick/FK checks,
  checkpoints, and 75/75 full-ledger audits passed without changing the
  retained safety copy. `WP6-FU-01` retains the unrun isolated-fixture manual
  UI checklist; D-02 still requires merge and post-merge evidence for closure.

### WP7 runtime process-safety evidence — 2026-07-27

- Runtime test commands now stream stdout and stderr into independent 16 KiB
  tail buffers instead of allowing `Process.run` to accumulate unbounded output.
  Retained output is marked when truncated and redacts common token, secret,
  password, authorization, and URL-credential forms before persistence.
- On timeout, the Windows runner calls `taskkill /PID <pid> /T /F`, waits for
  process completion, and persists whether termination succeeded in the runtime
  run metadata. The focused test starts a nested PowerShell child, records its
  PID, and proves that neither parent nor child survives the timeout.
- Focused runtime tests passed 13/13, static analysis passed, and the Windows
  x64 release build completed successfully. O-01 and O-02 remain In progress
  until review, merge, and post-merge evidence are recorded.
- O-03 now evaluates both configured signal types instead of allowing health
  URLs to suppress port validation. The default all policy requires every
  configured check to pass; the injectable any policy and explicit accepted
  HTTP-status set support configuration, while the default accepts only
  200-399. Focused runtime tests passed 15/15, static analysis passed, and the
  Windows x64 release build completed successfully. Per-profile settings,
  review, merge, and post-merge evidence remain required.
- O-04 now exposes an audited stop action, selects only enabled autostart
  profiles that have launch commands, and starts those profiles during app
  startup. Focused runtime proof passed 17/17, static analysis passed, and the
  Windows x64 release build completed successfully.
- O-08 now performs Capsule identity inspection in an owned worker isolate.
  The caller terminates that isolate on the five-second default timeout,
  metadata reads stop at 1 MiB, directory enumeration stops at 1,000 entries,
  and the in-memory cache retains at most 128 results keyed by project, local
  path, and source revision. Focused resolver proof passed 7/7, including
  timeout, revision refresh, and oversized-metadata cases; static analysis
  passed and the Windows x64 release build completed successfully. Review,
  merge, and post-merge evidence remain required.
- O-09 now returns typed refresh outcomes and records trigger, start/finish
  timestamps, counts, failure streak, and next attempt in durable app metadata.
  The scheduler uses an owned one-shot timer, catches all refresh failures, and
  retries with bounded exponential backoff before returning to the 12-hour
  cadence. Operations shows the latest result and next scheduled attempt.
  Focused durable-success and scheduled-partial-failure/backoff tests passed;
  review, merge, and post-merge evidence remain required.

### WP8 local security and MCP evidence — 2026-07-27

- O-05 runtime launch wrappers contain only a fixed decoder. Launch commands
  and working directories arrive as inherited base64 environment references,
  are removed before execution, and never appear in the retained script.
  Windows ACL application is mandatory and owned wrappers age out after 24
  hours.
- O-06 child startup now uses real PowerShell stdout/stderr redirection and
  requires a verifiable PID. The append-only local startup result remains
  durable, while the same current result is visible in Settings.
- O-07 secret writes use flushed temp, backup rotation, promotion, and rollback.
  Invalid or oversized primary data is quarantined; a valid backup is restored,
  while missing or invalid backup data raises an explicit corruption exception.
  Focused atomic write, recovery, and fail-closed tests passed 3/3.
- O-10 advertises closed top-level tool schemas and validates tool argument
  shape before dispatch. JSON-RPC requires an exact 2.0 envelope, handles
  notifications without responses, sanitizes internal errors, and caps each
  request at 1 MiB. Focused adapter/stdio tests passed 25/25.
- Static analysis and the combined WP8 security/MCP regression suite passed.
  The final Windows release build and release-artifact scan also passed.
  Review, merge, and post-merge proof remain required.

### WP11 CI and maintainability evidence - 2026-07-28

- CI now pins Windows 2022, Flutter 3.44.1, Python 3.12.10, PyJWT 2.10.1,
  PyYAML 6.0.2, and cryptography 45.0.6.
- CI enforces canonical Dart formatting, regenerates package build metadata
  from `pubspec.yaml`, regenerates Drift, and fails on any generated diff.
  Offline public-doc/capture freshness, repository privacy/capture audit, and
  built Windows release scanning are mandatory gates.
- The new self-audit verifies an exact screenshot inventory and hashes, package
  and schema versions, synthetic fixture hash, absence of stale JPG captures,
  generated version metadata, and prohibited private artifact types. The
  Windows release scan also checks bounded file/byte totals and common secret
  markers.
- New usefulness measurement logic is isolated in a bounded service rather
  than added to Settings state. Existing functional work likewise retains
  process, identity-inspection, and secret-recovery logic in dedicated
  services with typed failures and focused proof.
- Public package metadata now describes the governed human-agent command
  center. Settings and MCP report generated `1.4.2` metadata, the database
  opener is truthfully named `openPlaintextExecutor`, and five obsolete JPG
  captures were removed in favor of six hash-bound PNG captures.
- The capture fixture now seeds the v27 Capsule ledger checkpoint and creates
  disposable local source folders beside the isolated database. All six README
  images were regenerated from that fixture; Capsule shows a normal freshness
  preflight, Sources & Health uses the current route label, and Library opens
  with a useful selected document. The GitHub description and topics were
  reconciled with the current product positioning.
- Verification passed: format gate; unchanged Drift output hash; static
  analysis; Python policy/self-audit suite 33/33; offline freshness; focused
  WP7-WP11 Flutter suite 151/151; full serialized Flutter suite 683/683;
  Windows x64 release build; repository and release-artifact scans. Hosted CI
  run `30370439502` passed all gates for implementation commit `3b8e7af`.
  Review, merge, and post-merge evidence remain required.

### WP10 local usefulness measurement evidence - 2026-07-27

- Settings now provides a local benchmark session control and aggregate view
  for resume choice, context lookups, delegation outcome, acceptance time, and
  rework.
- Persistence is capped at 200 sessions and 256 KiB, contains no project ID,
  title, or project content, and declares `local_metrics_only` privacy.
  Malformed, oversized, and duplicate-active-session cases fail closed.
- Focused benchmark tests passed 3/3 and static analysis was clean. The first
  real dormant-project benchmark cohort, review, merge, and post-merge proof
  remain required.
- A direct Windows UI walkthrough on 2026-07-28 completed one synthetic
  benchmark session and verified persistence after restart: median resume 17s,
  median acceptance 18s, one accepted choice, one completed delegation, one
  context lookup, and zero rework. The session also exercised Today, Projects,
  Capsule, Sources & Health, Workboard, and Library. See
  [the dated UI usefulness evaluation](UI_USEFULNESS_EVALUATION_2026-07-28.md).
  This is synthetic workflow proof and does not replace the dormant-project
  cohort required for closure.
- A follow-up isolated Windows UI pass resolved the high-priority freshness
  recovery finding. Capsule now exposes the required local refresh directly,
  Source details opens the selected project's Linked sources rows, row and
  Capsule refreshes update the visible last-run status, and the direct refresh
  persists a new local observation. Capsule advanced from the local-observation
  gate to the next independent GitHub metadata gate. The full Flutter suite
  passed 683/683 and static analysis was clean.

### WP9 Workboard Agency v1 evidence - 2026-07-27

- Workload snapshots declare accepted Capsule truth and operational records as
  projection authority, include per-project truth revisions, and disclose
  unrecorded current truth without becoming a new write authority.
- Capsule and Workboard retain their loaded AppState data revision and show a
  refresh action when accepted project or workload state advances.
- The Workboard overview is collapsed by default. Narrow viewports use a
  stable tabbed board; the 700x900 widget fixture passed without overflow or
  framework exceptions.
- Capsule Act uses owner, next actor, gate, and check language. Revision,
  content hash, confidence, and protocol metadata are grouped under Audit.
  Operations is presented as Sources & Health in route chrome and content, and
  Library selects its first useful visible item instead of opening to an inert
  detail pane. Current synthetic captures provide visual proof for Capsule,
  compact Workboard, Sources & Health, and Library.
- The focused workload, compact Workboard, and Capsule suite passed 21/21.
  Static analysis was clean. Review, merge, visual acceptance, and post-merge
  proof remain required.

### WP2 R-14 closure — 2026-07-24

- DOCX/HTML extraction now runs in a dedicated isolate with bounded source,
  archive-directory, entry, compressed, actual-expanded, and extracted-text
  limits; HTML is read once through a capped stream.
- Hostile, malformed, changed, or oversized sources retain the successful
  owned-file import and record a sanitized non-fatal extraction warning.
  Preview and project-summary fallbacks cannot bypass that warning or the
  source-byte cap.
- The legacy byte helper now preflights ZIP entry and central-directory bounds
  before generic decoding. Post-commit audit failure cannot convert a
  successful import into a reported failure.
- Verification-loop repair also made R-13 cancellation cooperative before its
  bounded forced-stop fallback, shortened manifest lifetime, added a bounded
  Windows handle-release cleanup barrier, and separated publication commit
  from prior-artifact cleanup.
- Focused extractor suite: 27/27; combined extraction/import/preview/operation/
  summary/export suite: 106/106; portable-export suite: 7/7 plus three repeated
  cancellation passes.
- Full serialized Flutter suite: 635 passed with 1 intentional skip. Static
  analysis was clean; Python policy/maintenance suite passed 30/30; Drift
  regeneration produced no tracked diff; Windows release build succeeded.
- Three-agent audit/implementation/review loop found no remaining Critical or
  High issue.
- PR #55 merged as `a3c66ff`. Hosted PR run `30095509920` and exact-main push
  run `30096364363` passed generation, policy, analysis, MCP adapter, all tests,
  Windows release, seeded fixture, and gateway smoke.
- PR #56 records the canonical R-14 and WP2 closure evidence.
- R-14 and WP2 are closed. The WP2 attended single-worker constraint is
  retired.

### WP2 R-13 closure — 2026-07-24

PR #52 merged as `b541724`. R-13 is closed after hosted CI and exact-main
post-merge proof passed.

- Portable export writes a ZIP in store mode from a dedicated isolate, streams
  source bytes, and emits its manifest incrementally without retaining the
  complete payload, manifest, or archive in memory.
- Default and hard entry, per-file, aggregate, manifest, metadata-record, and
  path-length limits reject oversized work before promotion.
- Normalized relative POSIX paths, case-folded duplicate rejection, no-follow
  regular-file checks, and pre/post length and SHA-256 validation bind each
  worker read to the parent-preflight source.
- Progress covers preparation, writing, and promotion. Cancellation requests
  cooperative handle release before a bounded forced-stop fallback, removes
  typed partials, and preserves an existing destination.
- Focused portable-export and document-import suite: 41/41.
- Broader portable-export/document-import/operation-status/registry selection:
  103/103.
- Full Flutter suite: 622 passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30/30.
- Generated-code verification: clean.
- Windows release build: passed.
- Hosted PR run `30064193299` passed all gates, and exact-main push run
  `30064872862` repeated generation, policy, analysis, MCP adapter, all tests,
  Windows release, seeded fixture, and gateway smoke on `b541724`.
- PR #53 records the canonical closure evidence.
- R-14 subsequently closed; WP2 is closed and its attended single-worker
  constraint is retired.

### WP2 R-12 closure — 2026-07-24

PR #50 merged as `6f59203`. R-12 is closed after hosted CI and exact-main
post-merge proof passed.

- Retention is an explicit operator-driven preview/apply flow with no startup
  or scheduled deletion.
- Age and aggregate-size selection are bounded by hard scan, candidate, entry,
  byte, and metadata-read limits. Scan exhaustion, malformed metadata, links,
  unmanaged children, and invalid safety backups fail closed.
- Candidate IDs bind artifact kind, path, and a bounded content fingerprint.
  Apply repeats discovery under the shared recovery-artifact lock and deletes
  only exact, unchanged preview selections.
- Every registered active plan and its rollback/staging state are retained.
  The newest valid safety backup per root is retained regardless of age or
  aggregate pressure.
- Focused recovery retention, locking, and live-plan suite: 35/35.
- Broader recovery/export/import integration selection: 130/130.
- Full Flutter suite: 615 passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30/30.
- Windows release build: passed.
- Hosted PR run `30052185036` first hit a fixed 30-second timeout in an
  existing schema-migration test after every R-12 test passed. Its unchanged
  retry passed all gates, and exact-main push run `30056513672` repeated the
  complete proof on `6f59203`.
- R-13 and R-14 subsequently closed; WP2 is closed and its attended
  single-worker constraint is retired.

### WP2 R-11 closure — 2026-07-23

PR #46 merged as `fce3769`, and PR #47 merged the canonical closure evidence
as `f228b62`. R-11 is closed after hosted CI and exact-main proof passed.

- Full backups, full-backup staging restores, and project-bundle staging use
  typed `.atlas-incomplete-<operationId>` working paths and promote only after
  ordinary completion evidence and validation succeed.
- Failure is terminal and serialized. Owned failures are quarantined under
  typed failed paths; ownership/publication collisions retain the typed
  incomplete path and never overwrite evidence.
- Persisted cleanup is bounded by direct-child scan, candidate, entry, byte,
  and minimum-age limits; links, malformed ownership, over-budget trees, and
  mutations between validation and deletion are refused.
- Windows directory validation rejects reparse points without misclassifying
  safe 8.3 aliases; markers are no-follow regular files; active operation IDs
  are registered before publication and released on every begin failure.
- Hosted run 143 exposed the Windows 8.3 alias regression. Commit `6849a2d`
  corrected it, hosted PR CI run 144 passed all jobs, and exact-main push run
  145 repeated the hosted proof on `fce3769`.
- Closure PR CI run 146 passed on retry after an isolated local 13/13
  queue-lease run confirmed the first attempt's hosted parallel SQLite
  contention was transient; no production change was required.
- Exact-closure-main push run 147 passed generation, policy, analysis, MCP
  adapter, full tests, Windows release, seeded fixture, and gateway smoke on
  `f228b62`.
- Exact-main focused lifecycle/full-backup/project-recovery suite: 63/63.
- Exact-main full Flutter suite: 598 passed with 1 intentional skip.
- Exact-main static analysis: clean.
- Exact-main Python policy/maintenance suite: 30/30.
- Exact-main Windows release build: passed.
- R-13 and R-14 subsequently closed; WP2 is closed and its attended
  single-worker constraint is retired.

### WP4 A-08/A-09 closure — 2026-07-22

PR #43 merged as `13ff42e`; PR #44 merged the residual A-09
duplicate-ingress correction as `f73c081`. A-08 and A-09 are closed after
hosted and exact-main post-merge proof passed on clean `main` at `f73c081`.
PR #45 merged the canonical closure evidence as `ff03b34`.

- Schema v27 creates verified project-scoped ledger checkpoints only after a
  complete legacy-chain audit. Accepted writes append and advance the
  checkpoint atomically; dirty, missing, forged, corrupt, or contended state
  fails closed without partial project or revision changes.
- Ordinary truth loads read the indexed head, history pages read at most
  `limit + 1` rows with page-boundary verification, and explicit full audits
  remain available without repairing or blessing invalid state.
- Task proposals distinguish omitted, explicitly empty, and non-empty tag
  intent. Current and legacy malformed envelopes fail pending before writes;
  MCP rejects null, scalar, mixed, blank, exact-duplicate, and trimmed
  case-insensitive duplicate arrays without creating a draft.
- Exact-main full Flutter suite: 563 passed with 1 intentional skip.
- Exact-main static analysis: clean.
- Exact-main Python policy/maintenance suite: 30/30.
- Exact-main Windows release build: passed.
- Hosted PR #43 and PR #44 checks passed, including the required build gate.
- WP4 is closed.

### WP4 A-06/A-07/A-10 closure — 2026-07-22

PR #41 merged as `393ab6b`; PR #42 records the canonical closure. A-06, A-07,
and A-10 are closed after focused and full post-merge proof passed on exact
clean `main`.

- Canonical accepted-truth routing rejects unknown and supplemental keys;
  mixed truth, supplemental metadata, derived tags, and audits are atomic.
- Source evidence is selected only from a completely verified immutable
  revision chain; corrupt matching or unrelated ancestors fail closed.
- Manifest proposals bind verified truth and exact raw project-tag state in a
  server-owned composite snapshot revalidated before every domain write.
- Hostile proof covers stale cross-domain races, absent versus empty tags,
  malformed/legacy snapshots, dangling assignments, ambiguous tag names,
  partial replay, deleted projects, rollback, replay, and contention.
- Focused truth, metadata, proposal, agent, MCP, and enrichment suite: 159/159.
- Full Flutter suite: 545 passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30/30.
- Generated-code build: passed with no tracked generated diff.
- Windows release build: passed.
- Hosted PR #41 CI passed, including generation, policy, analysis, full tests,
  Windows release, seeded MCP fixture, and gateway smoke.
- PR #42 scopes a two-minute test bound to the four intentional
  two-connection proposal contention proofs whose SQLite busy wait is 30
  seconds; production behavior and assertions are unchanged.
- A-08 and A-09 subsequently closed under the evidence above. PR #45 merged
  their canonical closure, so WP4 is closed and its package-specific attended
  single-worker constraint is retired.

### WP3 A-11 closure — 2026-07-22

PR #39 merged as `9d753cb`. A-11 is closed after focused, hostile migration,
full-suite, policy, analysis, and Windows release proof passed on exact clean
`main`.

- Queue schema, lease, and stream suite: 26/26 passed.
- Independent hostile and migration selection: 15 passed with 1 intentional
  external-fixture skip.
- Full Flutter suite: 521 passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30/30.
- Windows release build: passed.
- Hosted PR #39 CI passed, including generation, policy, analysis, full tests,
  Windows release, seeded MCP fixture, and gateway smoke.
- WP3 is closed. The then-next A-06/A-07/A-10 package subsequently closed
  under the exact-main evidence recorded above.

### WP2 R-07/R-10 closure — 2026-07-22

PR #37 merged as `9d0e792`. R-07 through R-10 are closed after focused and
full post-merge proof passed on exact current `main`.

- Full-backup v1 validation requires strict descriptors and exact regular-file
  inventory, including one matching SQLite snapshot.
- Project recovery performs bounded pre-decode ZIP structure validation and
  enforces actual compressed and expanded byte limits while streaming.
- Project-manifest v2 binds every payload path, kind, byte length, and SHA-256;
  extraction repeats preflight and rebinds the exact validated descriptors.
- Platform-independent Windows rules reject traversal, aliases, device names,
  invalid characters, ancestor collisions, and unsafe or reused stage roots.
- Focused full-backup and hostile project-recovery suite: 28 tests passed.
- Production project-export suite, including export-to-staging recovery: 5
  tests passed.
- Full Flutter suite: 511 tests passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30 tests passed.
- Windows release build: passed.
- Hosted PR #37 CI passed, including generated-code verification, analysis,
  full tests, Windows release build, seeded MCP fixture, and gateway smoke.
- R-12 through R-14 subsequently closed under the evidence above, so WP2 is
  closed and its attended single-worker constraint is retired.

### WP4 A-03/A-04 closure — 2026-07-21

PR #35 merged as `a3c88f6`. A-03 and A-04 are closed after focused and full
post-merge proof passed on current `main`.

- Proposal-integrity suite: 18 tests passed.
- Focused proposal, service, and MCP suite: 54 tests passed.
- Every proposal kind shares the pending-draft claim, domain side effects,
  stable review result, and audit event transaction; injected failures at each
  write boundary roll back without partial effects.
- Two independent SQLite connections prove one terminal approve/reject winner,
  stable approved replay, and one winner for same-base task proposals.
- Canonical server-captured task and exact-tag hashes reject missing, stale,
  moved, malformed, or changed-tag proposals before tag creation or mutation.
- Full Flutter suite: 495 tests passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30 tests passed.
- Windows release build: passed.
- Hosted PR #35 CI passed, including generated-code verification, analysis,
  full tests, Windows release build, seeded MCP fixture, and gateway smoke.
- The attended single-worker constraint was retired only after this post-merge
  evidence passed. A-06 through A-10 subsequently closed under the evidence
  above, so WP4 is closed.

### WP3 A-01/A-02/A-05 closure — 2026-07-21

PR #33 merged as `8a90d6e`. A-01, A-02, and A-05 are closed after the focused
and full post-merge proof passed on current `main`.

- Focused queue, service, MCP, and stream suite: 52 tests passed.
- Two independent SQLite connections prove exactly one winner for both a
  specific-task claim and claim-next selection.
- Worker ID, lease attempt, status, and strict lease expiry are enforced in the
  terminal CAS; wrong-owner, expired, stale-attempt, invalid-state, and
  idempotency conflicts are typed.
- Completion and deterministic handoff-draft insertion share one transaction;
  post-insert fault injection rolls both back, concurrent/retried completion
  creates one draft, and replay survives mutable project-title changes.
- Full Flutter suite: 477 tests passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30 tests passed.
- Windows release build: passed.
- Hosted PR #33 CI passed, including generated-code verification, analysis,
  full tests, Windows release build, seeded MCP fixture, and gateway smoke.
- Post-merge full Flutter suite: 477 tests passed with 1 intentional skip.
- Post-merge static analysis: clean.
- Post-merge Python policy/maintenance suite: 30 tests passed.

### WP2 R-06 local slice — 2026-07-21

R-06 closed after PR #31 merged as `31f966c` and the focused full-backup
suite passed 10/10 on current `main`.

- Focused full-backup suite: 10 tests passed.
- Concurrent database/document/media mutation waits behind the snapshot and
  changes live state only after the captured database and files are complete.
- A snapshot waits for an already-running owned-file mutation and captures its
  completed database-plus-file state.
- Out-of-band source-byte changes during copy fail closed; source inventory is
  rechecked before bundle certification.
- Full Flutter suite: 460 tests passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30 tests passed.
- Windows release build: passed.
- Hosted PR #31 CI passed on 2026-07-21, including the seeded isolated MCP
  gateway smoke.

### WP1 local slice — 2026-07-21

WP1 closed after PR #30 merged as `1e18ebd` and the focused recovery suite
passed 18/18 on current `main`.

- Focused recovery suite: 18 tests passed, covering the success path, every
  database/documents/media/WAL/SHM move boundary, failures during each copy,
  missing-original partial-target rollback, post-copy corruption, valid child
  acknowledgement, worker exit before acknowledgement, owned-root enforcement,
  payload tampering, filename/identity binding, atomic serialization,
  executable-path exclusion, and source/safety path separation.
- Full Flutter suite: 457 tests passed with 1 intentional skip.
- Static analysis: clean.
- Python policy/maintenance suite: 30 tests passed.
- Windows release build: passed and produced
  `build/windows/x64/runner/Release/project_atlas.exe`.
- MCP smoke: not verified in this local slice. A second isolated database-path
  rebuild was terminated after roughly four silent minutes without producing
  a smoke result; no live Atlas database was used.
- Hosted PR #30 CI passed on 2026-07-21, including the seeded isolated MCP
  gateway smoke.
- `R-01` through `R-05` are closed. The guarded-replacement experimental
  constraint has been removed; ordinary recovery still requires the existing
  validation, safety-backup, typed-confirmation, and acceptance safeguards.

## Update protocol

1. Change `Disposition` only after reproducing the finding or recording a
   reasoned duplicate/rejection decision.
2. Move a row to `In progress` only when an owner and target branch/PR exist.
3. Move a row to `Verified` only when its required proof passes on current
   `main`; record the commit or PR in the evidence cell.
4. Move a row to `Closed` only after merge and a post-merge evidence check.
5. Update the status date and package summary whenever rows change.
