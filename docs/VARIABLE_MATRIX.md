# Variable Matrix

This matrix describes the configuration variables used by the current public
Project Atlas source. It intentionally contains names, defaults, and handling
rules only—never live values, credentials, or machine-specific paths.

Last reviewed: 2026-07-27. This is a reconciliation reference: it records
where each value is read, how precedence works, and whether it is portable
between installs. It never records a live value.

## Build, launcher, and test inputs

| Variable | Read by | Default / precedence | Purpose and reconciliation note |
|---|---|---|---|
| `ATLAS_DATABASE_PATH` | `lib/db/db_open.dart` | Unset; platform app-support database when absent | Compile-time Dart define for an isolated database, such as portfolio capture or disposable testing. Do not embed a personal path in a published build. |
| `PROJECT_ATLAS_FLUTTER` | `launch.ps1` | PATH-discovered Flutter when unset | Optional Flutter executable override used by the development launcher. Path-sensitive and local-only. |
| `PROJECT_ATLAS_DART` | `launch.ps1` | PATH Dart, then Dart bundled with resolved Flutter | Optional Dart executable override used by the development launcher. Path-sensitive and local-only. |
| `ATLAS_MCP_SMOKE_DB` | `tools/seed_mcp_smoke_fixture_test.dart` and CI workflow | Unset outside CI | Process environment value naming the CI-owned smoke database. Never point it at a personal Atlas database. |

When unset, Atlas uses `project_atlas.sqlite` in the platform application
support directory. The override is compile-time, not a normal runtime setting.
`ATLAS_MCP_SMOKE_DB` is the process environment exception.

The application version is not an environment variable. `pubspec.yaml` is
authoritative, and `dart run tools/generate_build_metadata.dart` writes
`lib/app/build_metadata.dart` for Settings and MCP. CI fails if the generated
file differs. `requirements-ci.txt` similarly pins the gateway's direct Python
dependencies for the Windows CI environment.

## System-derived and transient process inputs

| Input | Used by | Handling | Reconciliation note |
|---|---|---|---|
| Windows process `Path` / `PATH` | `lib/services/mcp_connector_autostart_service.dart` | The hidden PowerShell launcher reads either spelling from the inherited process environment and restores the canonical `Path` spelling before it starts a child process. | This is not an Atlas setting and is never persisted. Record it here so a future launcher reconciliation does not mistake this compatibility normalization for user configuration. |
| `ATLAS_RUNTIME_COMMAND_B64` | Generated Windows runtime wrapper | Atlas injects one UTF-8/base64 operator-authored command for the child wrapper, then removes the variable before invoking the command. | Internal and process-local. Operators must not set it, persist it, or treat base64 as encryption. |
| `ATLAS_RUNTIME_WORKDIR_B64` | Generated Windows runtime wrapper | Atlas injects the optional UTF-8/base64 working directory, applies it with a literal-path operation, then removes the variable. | Internal and process-local. The value may reveal local layout and must never appear in public logs or fixtures. |

## MCP gateway environment

| Variable | Default | Required when | Sensitive |
|---|---|---|---|
| `PROJECT_ATLAS_EXE` | Repository release executable | The gateway should launch a different Atlas executable | Path may reveal local layout |
| `ATLAS_MCP_AUTH_MODE` | `static` | Selecting `static` or `oauth` authentication | No |
| `ATLAS_MCP_GATEWAY_TOKEN` | Unset | Static-token mode | **Yes** |
| `ATLAS_MCP_RESOURCE_URL` | Unset | OAuth mode | Public URL |
| `ATLAS_MCP_AUTHORIZATION_SERVERS` | Unset | OAuth mode; comma-separated issuer URLs | Usually no |
| `ATLAS_MCP_OAUTH_SCOPE` | `atlas.read` | Overriding the required OAuth scope | No |
| `ATLAS_MCP_RESOURCE_DOCUMENTATION` | Unset | Advertising operator documentation in protected-resource metadata | Public URL |
| `ATLAS_MCP_JWKS_URL` | Unset | OAuth JWT validation; mutually exclusive with introspection | Usually no |
| `ATLAS_MCP_INTROSPECTION_URL` | Unset | OAuth opaque-token validation; mutually exclusive with JWKS | Usually no |
| `ATLAS_MCP_INTROSPECTION_CLIENT_ID` | Unset | Authenticated token introspection | Identifier |
| `ATLAS_MCP_INTROSPECTION_CLIENT_SECRET` | Unset | Authenticated token introspection | **Yes** |
| `ATLAS_MCP_ALLOWED_ORIGINS` | Local origin only | Additional comma-separated browser origins | No, but security-sensitive |
| `ATLAS_MCP_DISCLOSURE_POLICY` | Unset | Every remote gateway start | Path may reveal local layout |
| `ATLAS_MCP_DISCLOSURE_AUDIT_LOG` | `.local/runs/atlas-mcp-disclosure-audit.jsonl` | Overriding the ignored audit destination | Path may reveal local layout |
| `ATLAS_MCP_PRIVATE_NAME_PATTERN` | Generic example-owner pattern | Extending outbound private-name redaction | May contain private names |

The gateway refuses to start without a disclosure policy. Static mode also
requires a token. OAuth mode requires a resource URL, at least one authorization
server, and exactly one token-validation mechanism: JWKS or introspection.

## MCP connector autostart file

The optional `.local/atlas_mcp_connector_autostart.json` file is ignored local
configuration, not an environment-variable source. Atlas validates existing
gateway metadata, required tool inventory, policy digest, and OAuth metadata
before it accepts a service as healthy. Gateway and tunnel stdout/stderr are
redirected into `.local/runs/`; process IDs and the autostart result are also
recorded there rather than mixed into the desktop process.

| JSON field | Default | Handling |
|---|---|---|
| `enabled` | `false` | The file is inert until explicitly enabled. |
| `pythonPath` | `python` | Local executable path; may reveal machine layout. |
| `gatewayScriptPath` | `tools/atlas_mcp_gateway.py` | Resolved relative to the detected repository root when not absolute. |
| `projectAtlasExePath` | `build/windows/x64/runner/Release/project_atlas.exe` | Must identify the local Atlas release executable. |
| `disclosurePolicyPath` | `.local/atlas_mcp_remote_disclosure.json` | Required ignored policy file; security-sensitive. |
| `disclosureAuditLogPath` | `.local/runs/atlas-mcp-disclosure-audit.jsonl` | Ignored local audit output. |
| `host` / `port` | `127.0.0.1` / `4874` | Loopback is the safe default; non-loopback binding is security-sensitive. |
| `authMode` | `oauth` | Autostart accepts the same hardened authentication contract as the gateway. |
| `resourceUrl` / `authorizationServers` / `scope` | Unset / empty / `atlas.read` | Required OAuth metadata when OAuth autostart is enabled. |
| `jwksUrl` / `introspectionUrl` | Unset | Exactly one is required for OAuth token validation. |
| `allowedOrigins` | Empty | Additional browser origins; security-sensitive. |
| `tunnelEnabled` | `true` | Requires a configured tunnel client before it can start successfully. |
| `tunnelClientPath` | Unset | Local executable path; never commit a machine-specific value. |
| `tunnelProfile` / `tunnelProfileDir` | `project-atlas` / `.local/tunnel-client/profiles` | Local tunnel profile inputs; keep credentials and provider state ignored. |

## Test and verification variables

| Variable | Used by | Purpose | Commit value? |
|---|---|---|---|
| `ATLAS_MCP_SMOKE_DB` | `tools/seed_mcp_smoke_fixture_test.dart` | Identifies the CI-owned database initialized by the release executable | No |

`tools/seed_portfolio_capture.py` takes an explicit `--db` argument instead of
an environment variable. It refuses paths that do not contain
`portfolio-capture`, requires an Atlas-initialized database containing its
required tables, and refuses to seed a database that already contains projects,
work items, or documents. The seeder does not independently enforce SQLite
`user_version`; the current runtime schema is documented in
[`DATA_MODEL.md`](DATA_MODEL.md). The fixture also seeds public-safe Project
Sources rows for the Sources & Health screenshot, including the v27 Capsule
ledger checkpoint required to render accepted truth. Disposable local-source
folders are created beside the isolated database so Capsule can demonstrate a
normal freshness preflight without using a real workspace path.

## In-application settings

These values are managed through the Settings screen. Except for the DPAPI
secret called out below, they are saved in Atlas's local `app_meta` table and
are not process environment variables.

| Setting key | UI purpose | Default | Sensitive |
|---|---|---|---|
| `ollama_host` | Local Ollama endpoint | `http://localhost:11434` | Usually no |
| `ollama_model` | Default local model | Unset; runtime falls back to `qwen3.5:9b` | No |
| `project_ai_summaries_enabled` | Shows the project AI summary surface | `false` | No |
| `project_ai_summary_include_library` | Includes linked Library documents in evidence packets | `true` | No |
| `project_ai_summary_allow_bulk_refresh` | Enables the Projects-toolbar batch refresh | `false`; effective only when summaries are enabled | No |
| `project_ai_summary_model` | Per-summary model override | Unset; falls back to `ollama_model`, then runtime fallback | No |
| `telegram_enabled` | Enables outbound task-list delivery | Disabled | No |
| `telegram_bot_token` | Telegram Bot API credential | Unset | **Yes — stored as Windows-DPAPI ciphertext in the app-support secret store, not in SQLite.** Legacy plaintext AppMeta values migrate and are deleted on first read. |
| `telegram_chat_id` | Telegram destination | Unset | Treat as private |
| `project_runtime_default_manifest_path` | Runtime manifest used for profile imports | Built-in neutral default path | Path may reveal local layout |
| `project_runtime_default_capsule_enabled` | Default capsule preflight toggle for imported/new runtime profiles | `true` | No |
| `project_runtime_default_capsule_mode` | Capsule preflight mode | `check`; valid values: `off`, `check`, `strict_check` | No |
| `project_runtime_default_capsule_source_path` | Default local capsule source | `.local\\project_protocol` | Path may reveal local layout |
| `project_runtime_default_capsule_profile` | Default capsule profile | `software_project` | No |

On startup or first read, Atlas copies the value from exactly one nonempty older
`project_runtime_default_%_yaml_path` setting into
`project_runtime_default_manifest_path`. It leaves the older setting intact for
downgrade compatibility. A current value always wins; multiple older
candidates fail closed.

The Settings form suggests `mistral` when its model field is blank, while the
runtime fallback is `qwen3.5:9b`. This is recorded intentionally for future
reconciliation: saving the Settings suggestion persists `mistral`; leaving the
stored value blank uses the runtime fallback. Do not treat the two as a single
default without a separate behavior-alignment change.

The app-support secret store uses `atlas_secure_secrets.json` with
`atlas_secure_secrets.json.bak` as its last atomic backup. Values must be
DPAPI ciphertext strings and the file is capped at 1 MiB. A malformed primary
is renamed with a `.corrupt-<timestamp>` suffix before Atlas attempts backup
recovery; an invalid or missing backup fails closed. These artifacts are
machine/user-bound and must never be copied as portable configuration.

## Persisted UI and operational state

These `app_meta` keys are real variables, but they are local state rather than
portable configuration. Do not copy them between installations unless a
reconciliation procedure explicitly calls for it.

| Key / pattern | Writer / reader | Unset behavior | Reconciliation note |
|---|---|---|---|
| `active_project_id` | project selection and creation | No active project until one is selected or created | References a local project ID. |
| `active_stage_<projectId>` | project workboard stage selection | First stage is used | Per-project local ID reference. |
| `project_detail::<projectId>::visible_sections` | Project Detail section controls | Default sections remain visible | JSON preference tied to a local project ID. |
| `projects_tab::category_sort`, `projects_tab::project_sort` | Projects screen sort controls | `name_az` | Enum UI preference, not project data. |
| `projects_tab::pinned_categories`, `projects_tab::pinned_projects`, `projects_tab::collapsed_sections`, `projects_tab::visible_categories` | Projects screen | Empty JSON arrays / no saved preference | JSON UI state; local project/category references may not transfer. |
| Projects search query and `/` focus registration | `ProjectsScreen` and `AtlasSearchFocusRegistry` | Empty query; `/` focuses the visible Projects query field | Transient widget state only. It is intentionally not written to `app_meta`, exported, or reconciled between installations. |
| `/operations?tab=linked&filter=linked&projectId=<id>` | Capsule freshness recovery -> Sources & Health | Without query values, Sources & Health opens Scans and Linked sources uses its normal Needs action filter | Transient route state only. The project ID scopes the visible registry rows and can be cleared in the toolbar; it is not persisted or exported. |
| `project_health_finding_suppressions_v1` | Project-health review workflow | Empty suppression list | JSON review-state preference; retain only with evidence. |
| `local_project_refresh_last_run_v1` | Linked-project refresh scheduler, Capsule, and Sources & Health | No previous run is shown | JSON status record containing trigger, outcome, timestamps, retry state, and aggregate counts. Capsule uses trigger `capsule`; row actions use `manual_source`. Every valid linked-local refresh also writes an append-only scan run and project observation before importing evidence. This is operational evidence, not portable configuration. |
| `usefulness_benchmark_v1` | Settings local usefulness benchmark | Empty session list | Versioned JSON containing timestamps, accepted/rejected categories, lookup counts, delegation outcome, and rework count only. It retains at most 200 sessions and 256 KiB, stores no project content, and has no outbound path. |

## Recovery paths and one-shot handoffs

Full-backup and project-recovery locations are selected through native file or
folder pickers, then passed directly to the recovery service for that one
operation. They are deliberately not persisted as `app_meta` settings: a path
can be private, stale, removable, or point at a different Atlas instance.

| Value / artifact | Writer / reader | Lifetime and handling | Reconciliation note |
|---|---|---|---|
| Full-backup destination, selected `manifest.json`, staging root, and live-recovery safety-backup root | Settings recovery UI -> `AtlasFullBackupService` / `AtlasLiveRecoveryService` | Native-picker result; operation-local only | Treat every selected path as private. A full restore validates and stages first; live replacement is restart-only, uses typed confirmation, and creates a new safety backup. |
| Project-recovery ZIP and staging root | Project Detail and Settings -> `ProjectBundleRecoveryService` | Native-picker result; operation-local only | Project recovery expands only into a separate staging folder; it does not overwrite the live project. |
| `recovery_handoffs/live-recovery-<id>.json` | `AtlasLiveRecoveryService` | App-support one-shot restart handoff, created only after confirmation | Contains selected local paths and must remain app-private. It is not portable configuration and should not be copied during reconciliation. |

## Linked-project compatibility contracts

- `.project/runtime_manifest.json` is the preferred project metadata file.
  When it is absent, Atlas accepts exactly one `.project/*.json` object with a
  nonempty `name` plus map-valued `commands` and `docs` fields.
- `secondary_sync` and `secondary_outbox` are preferred. When absent, Atlas can
  read exactly one non-Atlas `*_sync` map and exactly one non-Atlas
  `*_outbox` directory, while continuing to emit only generic secondary labels.
- Atlas never renames or writes these linked-project compatibility sources.
- Ambiguous fallback candidates are skipped instead of guessed.

## Fixed safety limits (not configuration variables)

These bounds are intentionally code-owned. Changing one is a behavior and
security review, not a deployment-time tuning exercise.

| Boundary | Current limit / default | Source |
|---|---|---|
| Local MCP JSON-RPC request | 1 MiB per line/request | `AtlasMcpJsonRpcServer.maxRequestBytes` |
| Runtime retained output | 16 KiB each for stdout and stderr, keeping the bounded tail and marking truncation | `RuntimeProcessRunner.defaultOutputByteLimit` |
| Runtime command timeout | 30 minutes for general commands; narrower actions use shorter explicit limits | `ProjectRuntimeService` |
| Runtime process-tree termination grace | 5 seconds | `RuntimeProcessRunner` |
| Runtime health HTTP status | Any `200` through `399` unless the service is constructed with an exact accepted set | `isAcceptedRuntimeHealthStatus` |
| Runtime readiness aggregation | All declared health and port checks must pass by default | `RuntimeReadinessPolicy.all` |
| Capsule identity file / directory scan | 1 MiB per metadata file, 1,000 entries, 5-second resolution timeout | `ProjectIdentityResolver` |
| Capsule identity cache | 128 revision-keyed entries | `ProjectIdentityResolver` |
| DPAPI secret-store file | 1 MiB, ciphertext strings only | `WindowsSecretStore` |
| Local usefulness benchmark | 200 sessions and 256 KiB | `UsefulnessBenchmarkService` |

## Gateway CLI and external manual contracts

`tools/atlas_mcp_gateway.py` accepts CLI flags for its host, port, executable,
authentication, disclosure policy, and timeout. CLI values take precedence over
the gateway environment values above, which in turn take precedence over code
defaults. The network defaults are loopback host `127.0.0.1`, port `4874`, a
45-second timeout, and no unsafe bind-all behavior. Treat non-loopback binding
and additional origins as security-sensitive operational choices.

The runtime manifest is an input file, not an environment variable. Its normal
local default is `.local\\runtime_manifest.yaml`; profile entries may include
`apps`, `name`, `enabled`, `path`, `start`, `stop`, `tests`, `ports`,
`urls[{label,url}]`, `health_urls`, `notes`, and `autostart`. Atlas reads these
operator-authored fields but does not invent runtime commands.

The following names appear in `docs/SHOPIFY_SEO_REVIEW.md` as a manual external
integration contract. No current production source reads them automatically;
they are documented here to prevent a future reconciler from mistaking them for
active Atlas configuration.

| Manual external variable | Intended meaning | Handling |
|---|---|---|
| `SHOPIFY_SHOP` | Shopify shop identifier | Treat as private business context. |
| `SHOPIFY_CLIENT_ID` | Shopify app identifier | Do not publish a live value. |
| `SHOPIFY_CLIENT_SECRET` | Shopify app secret | **Secret**; keep only in ignored operator storage. |
| `SHOPIFY_API_VERSION` | Requested Shopify API version | Explicit operator choice. |
| `SHOPIFY_SYNC_MODE` | Manual sync guardrail | Must remain `read_only`. |

## Handling rules

- Keep credentials and disclosure policies under ignored local storage.
- Never commit real values, `.env` files, app databases, audit logs, or capture
  build paths.
- Use HTTPS for non-loopback OAuth endpoints and browser origins.
- Treat a database path, executable path, chat identifier, and redaction pattern
  as potentially identifying even when they are not authentication secrets.
- Re-run the source, screenshot, and built-artifact privacy scans before a
  public release.
