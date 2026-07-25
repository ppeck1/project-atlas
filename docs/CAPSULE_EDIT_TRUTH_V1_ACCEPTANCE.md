# Capsule Edit Truth v1 acceptance record

Status: **Pending operator decision**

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
| Git commit | `104acba2b12d15fda858501c94563384a4095939` (`104acba`) |
| Application version | `1.4.2+3` |
| Runtime database schema | `27` |
| Build type | Windows x64 release |
| Build artifact SHA-256 | Executable: `65671062af7d6dd2e3fb03a4f7ba0556e6f5b0a41f97929f30490c46793a4979`; `data/app.so`: `119948f72a5a73c81943cb3fe15bf8fa46b2a138e6230077a1c1e18b16e57a53` |
| Review environment | Windows per-user deployment; copied database kept outside the install root |
| Review started at | `2026-07-24` |
| Review completed at | Pending |
| Reviewer/operator | Codex technical verification; owner decision Pending |

Any code, schema, or acceptance-sensitive documentation change after the
recorded commit requires either a fresh review baseline or an explicit,
recorded determination that the change cannot affect this decision.

## Decision

Select exactly one final state after completing this record:

- [x] **Pending** — no formal acceptance decision has been made.
- [ ] **Accepted**
- [ ] **Accepted with follow-ups**
- [ ] **Rejected**

| Decision field | Recorded value |
|---|---|
| Final state | Pending |
| Decided by | Pending |
| Decision timestamp | Pending |
| Rationale | Pending |
| Blocking exceptions accepted by | Not applicable while Pending |

## Technical acceptance checklist

`Evidence available` means the repository contains an automated regression or
implementation record. The acceptance-run result remains Pending until it is
rerun and recorded against the baseline above.

| Acceptance criterion | Repository evidence | Current-baseline result | Evidence/output |
|---|---|---|---|
| Authored Capsule fields can be edited, reviewed as a field diff, and explicitly saved. | `test/capsule_screen_test.dart` — `reviews and saves accepted truth with immutable history` | Pending | Pending |
| Opening, editing, reviewing, and cancelling do not mutate accepted truth before save. | `docs/CAPSULE_EDIT_TRUTH_V1_WORK_ORDER.md` acceptance criteria; Capsule screen regression fixture | Pending | Pending |
| An accepted edit atomically updates current truth and appends one attributed immutable revision. | `test/project_capsule_truth_service_test.dart` — `accepted edit updates current truth and appends one revision` | Pending | Pending |
| No-op saves do not create revisions. | `test/project_capsule_truth_service_test.dart` — `no-op accepted saves do not create revisions` | Pending | Pending |
| Invalid, unknown, and mixed authored patches fail closed without partial mutation. | `test/project_capsule_truth_service_test.dart` — invalid-value and atomic patch rejection tests | Pending | Pending |
| Stale edits cannot overwrite newer accepted truth, and typed UI input is preserved. | `test/project_capsule_truth_service_test.dart` and `test/capsule_screen_test.dart` stale-edit regressions | Pending | Pending |
| Accepted revision history is bounded, ordered, attributable, and distinguishes recorded head from unrecorded current truth. | Capsule truth-service history tests and Capsule screen history tests | Pending | Pending |
| Revision rows resist ordinary update/delete and reads reject content, parent, numbering, or diff corruption. | `test/project_capsule_truth_service_test.dart` ledger integrity regressions | Pending | Pending |
| Accepted writes advance the durable ledger checkpoint atomically. | `test/project_capsule_truth_service_test.dart` — `accepted writes atomically advance the durable checkpoint` | Pending | Pending |
| Agent-originated changes remain proposals until human review; approve/reject/replay behavior preserves the acceptance boundary. | `test/atlas_proposal_integrity_test.dart` and proposal acceptance integrity contract | Pending | Pending |
| Existing project metadata edits remain compatible with Capsule revision history and roll back on stale truth. | `test/project_capsule_truth_service_test.dart` AppState metadata boundary regressions | Pending | Pending |
| Migration to schema 27 preserves projects and Capsule ledgers, creates valid checkpoints, and fails closed on corrupt ledgers. | Pinned historical v19 fixture in `test/schema27_sanitized_migration_test.dart`; v23/v26 Capsule cases in `test/schema24_capsule_revision_migration_test.dart`; v25 queue cases in `test/llm_task_queue_schema_integrity_test.dart` | Pending | Pending |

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
| `PRAGMA user_version;` | `27` | Expected: `27` | Read-only SQLite inspection |
| `PRAGMA quick_check;` | `ok` | Expected: `ok` | Read-only SQLite inspection |
| `PRAGMA foreign_key_check;` | No rows | Expected: no rows | Read-only SQLite inspection |
| Project count | `75` | Pending; must match | Exact `COUNT(*)` |
| Work-item count | `111` | Pending; must match | Exact `COUNT(*)` |
| Capsule revision count | `75` | Pending | Exact `COUNT(*)` |
| Projects with a Capsule baseline/head | `75`; zero projects missing a revision | Pending; expected all eligible projects | Distinct-project and anti-join checks |
| Ledger checkpoint count | `75`; zero projects missing a checkpoint | Pending | Distinct-project and anti-join checks |
| Checkpoint consistency | Zero count/head mismatches; zero dirty checkpoints | Pending | Correlated count/head and dirty-state checks |
| Full Capsule ledger audit | Pending | Expected: no integrity errors | Pending |
| Unexpected migration warning/error | Pending | Expected: none | Pending |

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

Manual review notes: Pending.

## Verification execution record

Record the exact command, timestamp, exit code, test count, skip count, and
durable output reference for each run. Dependency update notices are not test
failures, but unexpected generated-file or working-tree changes must be
explained.

| Verification | Exact command | Result | Counts/artifact | Executed at/by |
|---|---|---|---|---|
| Drift generation | `dart run build_runner build` | Pending | Pending | Pending |
| Formatting | `dart format --output=none --set-exit-if-changed <touched Dart files>` | Pending | Pending | Pending |
| Static analysis | `flutter analyze` | Pending | Pending | Pending |
| Capsule truth service | `flutter test test\project_capsule_truth_service_test.dart` | Pending | Pending | Pending |
| Capsule projection and UI | `flutter test test\project_capsule_service_test.dart test\capsule_screen_test.dart` | Pending | Pending | Pending |
| Current migration coverage | `flutter test test\schema27_sanitized_migration_test.dart test\schema24_capsule_revision_migration_test.dart test\llm_task_queue_schema_integrity_test.dart --concurrency=1` | Pending | Pending | Pending |
| Proposal acceptance integrity | `flutter test test\atlas_proposal_integrity_test.dart` | Pending | Pending | Pending |
| Full Flutter suite | `flutter test` | Pending | Pending | Pending |
| Python policy/maintenance suite | `python -m unittest discover -s tools -p "test_*.py"` | Pending | Pending | Pending |
| Windows release build | `flutter build windows --release` | Pending | Pending | Pending |
| Isolated copied-database launch | Record the exact launch command used | Pending | Pending | Pending |
| Post-run working-tree check | `git status --short` | Pending | Expected: clean | Pending |

## Follow-ups and blockers

| ID | Description | Blocking for final decision? | Owner | Status/evidence |
|---|---|---:|---|---|
| `SPA-20260721-D-01` | Current-schema documentation and runtime must agree and pass the drift check. | Yes | Pending | Open |
| `SPA-20260721-D-03` | Deterministic/current migration proof must demonstrate schema-27 preservation and integrity guards. | Yes | Pending | Open |
| Pending | Record any issue discovered during automated, copied-database, or manual review. | Pending | Pending | Pending |

For **Accepted with follow-ups**, each non-blocking follow-up must have a stable
ID, owner, target, rationale for non-blocking disposition, and verification
condition. Any unresolved data-loss, ledger-integrity, stale-write,
human-acceptance-boundary, migration, or privacy defect is blocking.

## Closure actions after a decision

These actions are intentionally deferred while the decision is Pending:

1. Replace the work-order and product-plan Pending references with the recorded
   final decision.
2. Update stale schema references only with verified schema-27 evidence.
3. Record the owner, decision, commit/PR, and evidence in the follow-up matrix.
4. Mark `SPA-20260721-D-02` Verified only after proof passes on current `main`.
5. Mark it Closed only after merge and a post-merge evidence check.
