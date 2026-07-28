# Project Atlas UI usefulness evaluation

Date: 2026-07-28

## Test boundary

- Tested the Windows release UI directly at 1266x713.
- Used a disposable copy of the synthetic portfolio fixture; no personal Atlas
  data was opened or changed.
- Application version: 1.4.2+3.
- Database schema: 27.
- Test changes were limited to the disposable database.

## Outcome

The core loop is useful: Today supports fast execution, Capsule explains the
current recommendation, Workboard supports multi-item planning, Library makes
evidence easy to retrieve, and the local benchmark records and retains
content-free outcome metrics.

The initial session completed six of seven tested workflows without a crash or
framework error: three passed cleanly, three passed with material friction,
and the linked-source refresh workflow was only partially successful. A
same-day remediation retest then passed the linked-source workflow end to end.

## Workflow matrix

| Workflow | Result | UI evidence |
|---|---|---|
| Find today's actionable work | Pass | Today immediately showed Doing, Overdue, Blocked, and Total counts with tasks grouped by project. |
| Resume a project | Pass with friction | Capsule produced a plain-language next action, owner, gate, and completion condition. The named freshness recovery path required extra discovery. |
| Complete a task | Pass with friction | Checking a Today item updated counts and removed it immediately. No undo or completion confirmation was visible. |
| Review portfolio work | Pass with friction | Workboard selection and Reviewed action worked. At 1266px, later lanes required horizontal scrolling and the scroll affordance was initially subtle. |
| Refresh linked project evidence | Pass after remediation | Capsule exposed a direct Refresh local source command and a project-scoped Source details link. The link opened Linked sources with the target row visible; row and Capsule refreshes updated the last-run summary. The direct Capsule refresh persisted a local observation and advanced Capsule to the next independent freshness gate. |
| Retrieve project evidence | Pass | Library loaded four items, auto-selected the first item, and showed readable project attribution and content. |
| Record usefulness metrics | Pass | One complete session recorded resume, acceptance, choice, context lookup, delegation, and rework values. The aggregate persisted after restart. |

## Recorded benchmark

The built-in local usefulness benchmark recorded:

- Completed sessions: 1
- Median resume: 17 seconds
- Median acceptance: 18 seconds
- Recommendation choices: 1 accepted, 0 rejected
- Delegation outcomes: 1 completed, 0 failed
- Context lookups: 1
- Rework: 0

This is synthetic workflow proof, not a real dormant-project cohort. It does
not close WP10 U-06.

## Findings

### UXR-01 - Freshness recovery is not a direct path

Priority: High

Status: Resolved locally on 2026-07-28; review and merge remain required.

Capsule recommends refreshing local project observation and links to Sources &
Health. That route opens the Scans tab. The relevant local source is under
Linked sources and is hidden by the default Needs action filter. After the
source-level refresh reports success, the summary still says no refresh was
recorded and Capsule remains unchanged when the source has no `.project`
capsule directory.

Recommended change: deep-link Capsule freshness recovery to the relevant local
source, make the required preflight action explicit, and reconcile summary
state after a source-level refresh.

Implemented and retested:

- Capsule shows `Refresh local source` only when the local-observation
  freshness gate is active.
- `Source details` and the Audit source action open Linked sources with the
  selected project applied as a removable scope.
- Row refresh and Capsule refresh both use the durable refresh pipeline and
  update the visible last-run status.
- A valid linked-local refresh performs a depth-zero scan and persists the
  append-only local observation that freshness reads.
- In the isolated Windows UI, direct refresh changed Capsule from `Refresh
  local project observation` to the next independent `Refresh GitHub metadata`
  gate. The Sources & Health header changed from `No refresh recorded` to
  `Last: successful`.

### UXR-02 - Today completion has no visible recovery

Priority: Medium

The completion checkbox is efficient, but one click immediately removes the
item and changes the counters. No visible undo action or completion feedback
was available.

Recommended change: show a brief completion message with Undo.

### UXR-03 - Workboard lanes are weakly discoverable off-screen

Priority: Medium

At a common desktop width, Ready through Blocked were visible while In Progress
and Review Needed were off-screen. Horizontal scrolling worked and revealed a
scrollbar, but the initial view did not clearly advertise the hidden lanes.

Recommended change: expose a stronger horizontal-scroll cue or switch to the
tabbed lane presentation at a wider breakpoint.

### UXR-04 - Capsule context exposes internal field names

Priority: Medium

Understand displayed labels such as `DesiredOutcome`, `SuccessCriteria`,
`OutcomeSummary`, and `CurrentActiveTask`. Audit exposed camelCase and
snake_case values, and the longest field label wrapped one character onto a
new line.

Recommended change: use human-readable labels in Understand and stable label
widths in Audit. Keep raw protocol values in a subordinate technical detail
view when they are needed.

### UXR-05 - Benchmark controls need metric definitions

Priority: Low

The benchmark workflow is compact and functional, but the UI does not define
when a user should increment Context lookups, record acceptance, or classify
rework.

Recommended change: add concise tooltips or an information popover defining
each recorded metric.

## Disposition

The UI is useful enough for the synthetic project workflow and the measurement
instrument works end to end. UXR-01 is resolved locally and its repaired
workflow passed a direct isolated Windows UI retest. UXR-02 through UXR-05
remain targeted usability improvements rather than blockers. Review, merge,
and post-merge verification remain required.
