# Project Atlas

Four of the twelve nurses on your roster work nights. You can book another instructor or use the recording. Choose a plan, clear the login problems and hand the schedule off to the next person.

This browser example uses a fictional team. The Windows application also keeps revision history, checks for conflicting edits and lets a person review proposed changes before they become part of the plan.

[Plan the workshop](https://ppeck.me/demo/atlas-workshop/) · [Explore the desktop workflow](https://github.com/ppeck1/project-atlas/blob/main/DEMO.md) · [Read the tests](https://github.com/ppeck1/project-atlas/tree/main/test)

**A local-first Windows command center for resuming projects, choosing the next
justified action, and collaborating with review-gated AI.**

Project Atlas is a Flutter desktop application backed by Drift and SQLite. I
built it to make complex project work legible without moving the working record
into a hosted service. It combines day-to-day execution with auditable project
state, evidence, and deliberately constrained automation.

Created and maintained by [Paul Peck](https://github.com/ppeck1).

![Project Atlas Projects screen](docs/screenshots/projects.png)

_Actual Project Atlas Windows capture. Every screenshot in this README was
regenerated from the current release build using a newly initialized,
public-safe demo database._ Version, schema, fixture, file size, and SHA-256
evidence for the exact six-image set are recorded in the
[capture manifest](docs/screenshots/capture_manifest.json).

Projects also has a local search field: press `/` while the Projects view is
active to focus it, then filter by a project's title, description, owner,
category, or phase without disturbing the existing tags, status, phase, and
priority filters.

## Portfolio snapshot

| Area | What this repository demonstrates |
|---|---|
| Product design | One desktop workflow spanning Capsule, Today, Workboard, Projects, Sources & Health, Library, Review, and Settings |
| Desktop engineering | Flutter for Windows, responsive information-dense surfaces, navigation, dialogs, and long-lived local state |
| Data integrity | Drift/SQLite persistence, schema migrations, timestamp contracts, linked sources, documents, and repository-style queries |
| Governed automation | Operator-defined runtime actions, proposal-first AI writes, leases, review drafts, and auditable outcomes |
| Security boundaries | Local-first storage, no telemetry, DPAPI-protected integration secrets, strict local MCP schemas, and a deny-by-default remote projection |
| Delivery discipline | Pinned CI tools, generated build metadata, format/codegen drift gates, Windows release builds, privacy audits, and MCP smoke coverage |

## Product surfaces

### Resume from accepted project truth

Capsule brings intent, accepted state, current work, decisions, risks, evidence
posture, and the recommended next action into one progressive-disclosure
surface. Its Act, Understand, and Audit views share one live snapshot revision,
while the authored project contract has a separate accepted revision.

Humans can edit the authored contract, inspect every changed field, and then
explicitly save it as accepted truth. Atlas appends immutable revision history
with a verified ledger checkpoint and rejects stale saves. If project data
changes while Capsule is open, Atlas names the newer revision and offers an
explicit refresh. Agent-originated changes continue through the proposal review
queue; they cannot silently become accepted state.

![Project Atlas Capsule screen](docs/screenshots/capsule.png)

### Plan the day without losing project context

The Today view rolls up work that is in progress, overdue, due soon, blocked,
or high priority. Items remain grouped by project and can be filtered without
flattening the underlying ownership and evidence.

![Project Atlas Today screen](docs/screenshots/today.png)

### Turn project state into an execution queue

The Workboard separates ready work, decisions, blocked items, and work in
progress. Readiness, actor, risk, size, review state, and verification needs are
first-class planning fields rather than free-form conventions. A compact
overview keeps the five lanes usable at desktop width, and each project is
anchored to its accepted Capsule truth revision.

![Project Atlas Workboard screen](docs/screenshots/workboard.png)

### Reconcile sources before refreshing evidence

The secondary Sources & Health surface separates canonical Atlas projects from
the source rows that support them. Its plain-language tabs cover scans, review,
linked sources, health checks, and issues. Source topology chips make local
working folders, legacy remote URLs, ignored rows, and unresolved authority
visible before a refresh can change Atlas bookkeeping. When Capsule requires a
fresh local observation, its action refreshes the selected project's linked
source directly; Source details opens the Linked sources tab already scoped to
that project. Successful local refreshes persist both the new observation and
the visible last-run outcome.

![Project Atlas Sources and Health linked sources screen](docs/screenshots/operations-project-sources.png)

### Keep source material beside the work

The Library imports and previews project-linked documents while preserving the
local-first boundary. Search and project filters make technical evidence
available without turning a project brief into an untraceable summary.

![Project Atlas Library screen](docs/screenshots/library.png)

## What I built

- A project model with outcomes, scope, phases, priorities, risks, decisions,
  people, tags, media, and linked evidence.
- A versioned Project Capsule with reviewed human edits, immutable accepted
  history, stale-write protection, and distinct live-snapshot and truth
  revisions.
- A workload model that distinguishes execution-ready work from blocked,
  stale, review-dependent, and decision-dependent items.
- Fast local Project search, with a `/` shortcut that focuses the query without
  replacing the screen's structured filters.
- Project discovery and health review with shallow scans, candidate triage,
  source topology, reconciliation previews, findings, and operator acceptance.
- Searchable document and media import with format-aware extraction and
  Markdown previews.
- Runtime profiles for launch, stop, test, URL, port, and health-check actions.
  Commands run through bounded, redacted process capture with timeouts,
  process-tree termination, explicit autostart, and configurable all/any
  readiness checks. Atlas stores commands supplied by the operator; it does not
  invent them.
- Local Ollama summaries and an LLM task queue with evidence packets,
  proposal-first writes, leases, failure-closed parsing, and review drafts.
- A trusted local MCP interface with strict JSON-RPC envelopes, exact argument
  schemas, a 1 MiB request ceiling, and server-captured proposal bases.
- A separate remote MCP projection that exposes only approved tools, aliases,
  projects, and fields, with hardened connector health checks and isolated
  autostart logs.
- Resilient linked-project refresh with explicit success, partial, failed, and
  already-running outcomes; persisted last-run state; and bounded retry
  backoff.
- A local usefulness benchmark that records only workflow timings, outcome
  categories, lookup counts, and rework counts. It stores no project content
  and sends nothing over the network.
- Optional outbound GitHub metadata and Telegram task-list integrations,
  initiated by the operator.

## Architecture choices

| Decision | Why |
|---|---|
| Local SQLite is the source of truth | Projects, documents, drafts, and evidence remain usable offline and under the operator's control |
| UI, services, database, and MCP layers are separated | Each boundary can be tested and constrained independently |
| AI output enters as proposals | Generated content cannot silently become accepted project state |
| Runtime commands are operator-authored | Automation remains explicit and reviewable |
| Remote MCP is narrower than local MCP | Public or connector-facing access cannot inherit the trusted desktop surface by accident |
| Build identity is generated from `pubspec.yaml` | Settings, MCP, captures, and release checks cannot quietly report different versions |
| Synthetic capture fixtures are reproducible | Portfolio images can show the real app without publishing a private workspace |

See [Architecture](docs/ARCHITECTURE.md), [Data model](docs/DATA_MODEL.md),
and [MCP security model](docs/MCP_SECURITY_MODEL.md) for the implementation
details behind those decisions.

## Stack

- Flutter and Dart for the Windows desktop application
- Drift and SQLite for relational local persistence and migrations
- Python for the authenticated MCP gateway, disclosure policy, and smoke tools
- GitHub Actions for code generation, analysis, tests, release builds, and MCP
  verification
- Ollama for optional local model execution

## Verified baseline

| Component | Current repository baseline |
|---|---|
| Package version | `1.4.2+3` |
| Database schema | `27` |
| Flutter in CI | `3.44.1` |
| Python in CI | `3.12.10` with pinned direct dependencies |
| Windows runner | `windows-2022` |

## Privacy and trust boundary

Atlas has no hosted account, analytics, telemetry, or cloud sync. Data leaves
the machine only when an operator explicitly invokes an enabled integration.
The local SQLite database is currently plaintext. Telegram bot credentials are
stored separately with Windows DPAPI protection in an atomic, size-bounded
secret store that quarantines corruption and fails closed when recovery is not
possible. The optional usefulness benchmark remains inside local SQLite and
contains metrics only. Review
[SECURITY.md](SECURITY.md) before using real sensitive material.

The Settings portable export is useful for inspection and selective transfer,
but it is not a complete backup and cannot restore an Atlas instance. The
separate Recovery workflow creates a checksum-verified full bundle, restores
only into a staging folder for validation, and requires typed confirmation,
restart, and a fresh safety backup before it can replace a live Atlas instance.

Example data in the public repository is limited to demo fixtures and the real
application captures shown above. Those captures were made from an isolated
demo database, not the maintainer's working Atlas data.

## Try it

The latest verified Windows package is available from
[Releases](https://github.com/ppeck1/project-atlas/releases/latest).

To build from source, use Windows 10 or 11 with Flutter 3.44.1:

```powershell
git clone https://github.com/ppeck1/project-atlas.git
cd project-atlas
flutter pub get
dart run build_runner build
flutter run -d windows
```

The normal development launcher is also available:

```powershell
.\launch.ps1 -Full  # first run or generated-code refresh
.\launch.ps1        # later runs
```

## Verification

```powershell
dart format --output=none --set-exit-if-changed lib test tools
dart run tools/generate_build_metadata.dart
dart run build_runner build
flutter analyze
flutter test
python -m unittest discover -s tools -p "test_*.py" -v
python tools/preflight_freshness_gate.py --offline
python tools/repository_self_audit.py
flutter build windows --release
python tools/repository_self_audit.py --release-dir build/windows/x64/runner/Release
```

GitHub Actions runs those gates on pinned Windows, Flutter, and Python versions.
It also checks generated build metadata and Drift output for diffs, compiles the
gateway scripts, seeds an isolated database, exercises MCP against the built
Windows executable, and scans the release directory for private artifact types
and common secret markers.

## Repository guide

- `lib/features/` — desktop screens and interaction flows
- `lib/db/` — Drift schema, migrations, queries, and document extraction
- `lib/services/` — project refresh, runtime, AI, GitHub, and integrations
- `lib/mcp/` — trusted local MCP adapter and stdio server
- `tools/` — remote projection, gateway, capture fixture, smoke, and maintenance
- `test/` — unit, widget, migration, policy, and adapter coverage
- `demo/` — explicitly synthetic import fixtures
- `docs/` — architecture, data model, security, and maintainer references

## Maintainer references

- [Variable matrix](docs/VARIABLE_MATRIX.md)
- [Public maintainer handoff](HANDOFF.md)
- [Demo walkthrough](DEMO.md)
- [Contributing](CONTRIBUTING.md)
- [Security policy](SECURITY.md)

## Current limitations

- Windows is the supported desktop target.
- The local database is not encrypted at rest. Telegram bot credentials use
  Windows DPAPI and remain available only to the Windows user that saved them.
- The Settings portable export is selective and non-restorable; full recovery
  uses a separate, checksum-validated bundle and a guarded restart-only flow.
- AI quality depends on the locally selected Ollama model.
- Runtime actions execute operator-provided commands and require the same care
  as running those commands directly. Output retention and timeouts reduce
  exposure and runaway work; they do not make an untrusted command safe.
- Remote MCP access requires operator-managed authentication, tunneling, and a
  local disclosure policy; this repository does not host a shared gateway.

## License

MIT. See [LICENSE](LICENSE).
