# Capsule Edit Truth v1 acceptance record

Status: **Accepted with follow-ups**

Finding: `SPA-20260721-D-02`

Work package: `WP6 — truth and documentation closure`

This record is the acceptance scaffold for Capsule Edit Truth v1. Repository
evidence cited below is not, by itself, a formal product acceptance decision.
Do not mark a final decision until the current-build checks, copied-database
review, and manual UI checklist have been completed and the WP6 blocking
follow-ups have been resolved or explicitly dispositioned.

## Baseline under review

| Field | Recorded value |
|---|---|
| Git commit | `14ba7b2c3cda9bf0be8b79074ed9506b6e6c8171` (`14ba7b2`, PR #59) |
| Application version | `1.4.2+3` |
| Runtime database schema | `27` |
| Build type | Windows x64 release |
| Build artifact SHA-256 | Executable: `65671062af7d6dd2e3fb03a4f7ba0556e6f5b0a41f97929f30490c46793a4979`; normal `data/app.so`: `57f60f7a717881c23ac06ac3a4dabc42d88886875fb148c7e383436a27347c2d`; isolated-review `data/app.so`: `65ffb8b96dfbe4dbf7dbd0431dca646f7c868bb2131d8a1b288bc2e6618e4a65` |
| Review environment | Windows per-user deployment plus a separate exact-main build compiled for the disposable copied database |
| Review started at | `2026-07-24` |
| Review completed at | `2026-07-27T07:23:17-04:00` |
| Reviewer/operator | Codex technical verification; owner decision recorded |

Any code, schema, or acceptance-sensitive documentation change after the
recorded commit requires either a fresh review baseline or an explicit,
recorded determination that the change cannot affect this decision.

## Decision

Select exactly one final state after completing this record:

- [ ] **Pending** — no formal acceptance decision has been made.
- [ ] **Accepted**
- [x] **Accepted with follow-ups**
- [ ] **Rejected**

| Decision field | Recorded value |
|---|---|
| Final state | Accepted with follow-ups |
| Decided by | Owner |
| Decision timestamp | `2026-07-27T07:23:17-04:00` |
| Rationale | The owner accepted Capsule Edit Truth v1 after the recorded current-main technical proof. The isolated-fixture manual UI checklist was not rerun in this session and remains a tracked release follow-up. |
| Blocking exceptions accepted by | Owner; no data-loss, ledger-integrity, stale-write, migration, privacy, or acceptance-boundary defect was identified in the recorded proof. |

## Technical acceptance checklist

`Evidence available` means the repository contains an automated regression or
implementation record. Automated results below were rerun against the baseline
above; UI observations and the formal operator decision remain Pending.

| Acceptance criterion | Repository evidence | Current-baseline result | Evidence/output |
|---|---|---|---|
| Authored Capsule fields can be edited, reviewed as a field diff, and explicitly saved. | `test/capsule_screen_test.dart` — `reviews and saves accepted truth with immutable history` | Automated pass; manual Pending | Exact-main Capsule projection/UI suite passed 25/25. |
| Opening, editing, reviewing, and cancelling do not mutate accepted truth before save. | `docs/CAPSULE_EDIT_TRUTH_V1_WORK_ORDER.md` acceptance criteria; Capsule screen regression fixture | Partial automated pass; manual Pending | Exact-main Capsule projection/UI suite passed 25/25; cancellation remains a manual observation. |
| An accepted edit atomically updates current truth and appends one attributed immutable revision. | `test/project_capsule_truth_service_test.dart` — `accepted edit updates current truth and appends one revision` | Pass | Exact-main truth-service suite passed 32/32. |
| No-op saves do not create revisions. | `test/project_capsule_truth_service_test.dart` — `no-op accepted saves do not create revisions` | Pass | Exact-main truth-service suite passed 32/32. |
| Invalid, unknown, and mixed authored patches fail closed without partial mutation. | `test/project_capsule_truth_service_test.dart` — invalid-value and atomic patch rejection tests | Pass | Exact-main truth-service suite passed 32/32. |
| Stale edits cannot overwrite newer accepted truth, and typed UI input is preserved. | `test/project_capsule_truth_service_test.dart` and `test/capsule_screen_test.dart` stale-edit regressions | Automated pass; manual Pending | Exact-main truth-service and Capsule UI suites passed. |
| Accepted revision history is bounded, ordered, attributable, and distinguishes recorded head from unrecorded current truth. | Capsule truth-service history tests and Capsule screen history tests | Automated pass; manual Pending | Exact-main truth-service and Capsule UI suites passed. |
| Revision rows resist ordinary update/delete and reads reject content, parent, numbering, or diff corruption. | `test/project_capsule_truth_service_test.dart` ledger integrity regressions | Pass | Exact-main truth-service suite passed 32/32. |
| Accepted writes advance the durable ledger checkpoint atomically. | `test/project_capsule_truth_service_test.dart` — `accepted writes atomically advance the durable checkpoint` | Pass | Exact-main truth-service suite passed 32/32. |
| Agent-originated changes remain proposals until human review; approve/reject/replay behavior preserves the acceptance boundary. | `test/atlas_proposal_integrity_test.dart` and proposal acceptance integrity contract | Automated pass; manual Pending | Exact-main proposal-integrity suite passed 34/34. |
| Existing project metadata edits remain compatible with Capsule revision history and roll back on stale truth. | `test/project_capsule_truth_service_test.dart` AppState metadata boundary regressions | Pass | Exact-main truth-service suite passed 32/32. |
| Migration to schema 27 preserves projects and Capsule ledgers, creates valid checkpoints, and fails closed on corrupt ledgers. | Pinned historical v19 fixture in `test/schema27_sanitized_migration_test.dart`; v23/v26 Capsule cases in `test/schema24_capsule_revision_migration_test.dart`; v25 queue cases in `test/llm_task_queue_schema_integrity_test.dart` | Pass | Exact-main migration matrix passed 16/16; exact-main push run `30137758036` passed. |

## Copied-database review

Use a safety copy of a real Atlas database. Do not record private database
contents, source excerpts, secrets, or a user-specific filesystem path in this
file.

### Fixture identity

| Field | Recorded value |
|---|---|
| Redacted fixture ID | `wp6-acceptance-copy-20260724-a` |
| Copy created at | `2026-07-24T23:49:31Z` |
| Source application version | `1.4.2+3` |
| Source `PRAGMA user_version` | `27` |
| Source database SHA-256 | Not recorded; the live online source may change while Atlas is running |
| Copy database SHA-256 before review | `a0a09980699ed9afbbca70029e1b20595bd9ba7982fa9d6eb45c8a0c6a5b0e48` |
| Copy method / source state | Python `sqlite3.Connection.backup`; source remained online and was opened read-only |
| Review performed in an isolated data root | Yes; a second disposable copy is used for launch review |
| Safety copy retained until decision | Yes |

### Integrity and migration results

| Check | Before launch | After launch/migration | Evidence/output |
|---|---|---|---|
| `PRAGMA user_version;` | `27` | `27` | Read-only SQLite inspection after isolated launch |
| `PRAGMA quick_check;` | `ok` | `ok` | Read-only SQLite inspection after isolated launch |
| `PRAGMA foreign_key_check;` | No rows | No rows | Read-only SQLite inspection after isolated launch |
| Project count | `75` | `75` | Exact `COUNT(*)` |
| Work-item count | `111` | `111` | Exact `COUNT(*)` |
| Capsule revision count | `75` | `75` | Exact `COUNT(*)` |
| Projects with a Capsule baseline/head | `75`; zero projects missing a revision | `75`; zero projects missing a revision | Distinct-project and anti-join checks |
| Ledger checkpoint count | `75`; zero projects missing a checkpoint | `75`; zero projects missing a checkpoint | Distinct-project and anti-join checks |
| Checkpoint consistency | Zero count/head mismatches; zero dirty checkpoints | Zero count/head mismatches; zero dirty checkpoints | Correlated count/head and dirty-state checks |
| Full Capsule ledger audit | Pending | 75/75 projects and 75/75 revisions passed; zero errors | `ProjectCapsuleTruthService.auditLedger` against the disposable copy |
| Unexpected migration warning/error | Pending | None observed during automated launch; manual UI review Pending | Responding isolated process plus post-launch integrity inspection |

Record and explain every count change. A failed integrity check, lost project or
work item, missing eligible baseline, or ledger-audit error blocks acceptance.

## Manual UI review

Run these checks using the Windows release build and the isolated copied
database. Leave every item unchecked until directly observed.

- [ ] The application launches successfully and reports the expected project
      set after migration.
- [ ] Capsule opens for a healthy existing project without exposing raw local
      paths or secrets.
- [ ] Edit Truth shows the current authored identity, intent, lifecycle, scope,
      and outcome fields.
- [ ] Editing and returning/cancelling leaves accepted truth and revision count
      unchanged.
- [ ] Review shows every changed field with current and proposed values before
      save.
- [ ] Invalid or legacy enum values require explicit normalization and cannot
      be silently accepted.
- [ ] Explicit accepted save updates the project and appends one visible,
      attributed history revision.
- [ ] History shows the new head and preserves prior revisions.
- [ ] A stale editor cannot overwrite a newer accepted revision and preserves
      the operator's unsaved text for correction.
- [ ] A pending agent proposal remains separate from accepted truth.
- [ ] Rejecting a proposal leaves accepted truth unchanged and records the
      review outcome.
- [ ] Approving a current proposal applies once; replay does not duplicate the
      accepted revision or side effects.
- [ ] No unexpected error, truncation, privacy disclosure, or UI-blocking
      operation was observed.

Manual review notes: The live per-user installation was opened on 2026-07-27
only to confirm normal launch and workspace navigation. It was not used for
write scenarios and does not substitute for the isolated copied-database
checklist. The owner accepted the feature with the checklist retained as
`WP6-FU-01` below.

## Verification execution record

Record the exact command, timestamp, exit code, test count, skip count, and
durable output reference for each run. Dependency update notices are not test
failures, but unexpected generated-file or working-tree changes must be
explained.

| Verification | Exact command | Result | Counts/artifact | Executed at/by |
|---|---|---|---|---|
| Drift generation | `dart run build_runner build --delete-conflicting-outputs` | Pass | Generation completed; exact-main run `30137758036` | 2026-07-24 / hosted CI |
| Formatting | `dart format --output=none --set-exit-if-changed test\schema_documentation_drift_test.dart test\schema27_sanitized_migration_test.dart` | Pass | 2 files checked; 0 changed | 2026-07-24 / Codex |
| Static analysis | `flutter analyze` | Pass | No issues | 2026-07-24 / Codex and exact-main CI |
| Capsule truth service | `flutter test test\project_capsule_truth_service_test.dart --concurrency=1` | Pass | 32/32; 0 skipped | 2026-07-24 / Codex |
| Capsule projection and UI | `flutter test test\project_capsule_service_test.dart test\capsule_screen_test.dart --concurrency=1` | Pass | 25/25; 0 skipped | 2026-07-24 / Codex |
| Current migration coverage | `flutter test test\schema27_sanitized_migration_test.dart test\schema24_capsule_revision_migration_test.dart test\llm_task_queue_schema_integrity_test.dart --concurrency=1` | Pass | 16/16; 0 skipped | 2026-07-24 / Codex |
| Proposal acceptance integrity | `flutter test test\atlas_proposal_integrity_test.dart --concurrency=1` | Pass | 34/34; 0 skipped | 2026-07-24 / Codex |
| Full Flutter suite | `flutter test --concurrency=1` | Pass | 652/652 on the identical PR tree; exact-main run `30137758036` passed | 2026-07-24 / Codex and hosted CI |
| Python policy/maintenance suite | `python -m unittest discover -s tools -p "test_*.py"` | Pass | 30/30 | 2026-07-24 / Codex and exact-main CI |
| Windows release build | `flutter build windows --release` | Pass | Exact-main Windows x64 release built; launcher manifest matched 16/16 files | 2026-07-24 / Codex and exact-main CI |
| Isolated copied-database launch | Exact-main release compiled with `ATLAS_DATABASE_PATH=<disposable-copy>` and launched from a separate review directory | Pass; manual Pending | Responding PID recorded locally; post-launch counts and integrity checks passed | 2026-07-24 / Codex |
| Post-run working-tree check | `git status --short` | Pass before evidence update | Clean after temporary audit harness removal | 2026-07-24 / Codex |

## Follow-ups and blockers

| ID | Description | Blocking for final decision? | Owner | Status/evidence |
|---|---|---:|---|---|
| `SPA-20260721-D-01` | Current-schema documentation and runtime must agree and pass the drift check. | Yes | Codex | Closed by PR #59 and exact-main run `30137758036`. |
| `SPA-20260721-D-03` | Deterministic/current migration proof must demonstrate schema-27 preservation and integrity guards. | Yes | Codex | Closed by PR #59 and exact-main run `30137758036`. |
| `WP6-FU-01` | Complete and record the isolated copied-database manual UI checklist without exposing private data. | No; retained owner-approved release follow-up | Owner + Codex | Required before the next truth- or schema-affecting release; no blocking defect was identified in the current technical proof. |

For **Accepted with follow-ups**, each non-blocking follow-up must have a stable
ID, owner, target, rationale for non-blocking disposition, and verification
condition. Any unresolved data-loss, ledger-integrity, stale-write,
human-acceptance-boundary, migration, or privacy defect is blocking.

## Closure actions after a decision

The owner decision is recorded. Complete the retained follow-up before the
next truth- or schema-affecting release:

1. Complete and record `WP6-FU-01` against an isolated copied database.
2. Update stale schema references only with verified schema-27 evidence.
3. Record the owner, decision, commit/PR, and evidence in the follow-up matrix.
4. Mark `SPA-20260721-D-02` Verified only after proof passes on current `main`.
5. Mark it Closed only after merge and a post-merge evidence check.
