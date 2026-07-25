# Sanitized migration fixtures

`schema_v19_sanitized.sql` is a deterministic, reviewable SQL snapshot created
from a public-data-only database produced by Project Atlas at historical commit
`7c7d0eb202b656b54189dfc59f054a085a9bf261`, where
`AppDb.schemaVersion` was `19`.

It was generated in a detached worktree after regenerating that commit's Drift
part:

```powershell
dart run build_runner build
flutter test test\generate_sanitized_fixture_test.dart --concurrency=1 `
  --dart-define=ATLAS_FIXTURE_OUTPUT=<output.sqlite>
```

The generated database was dumped to SQL, with `PRAGMA user_version = 19`
recorded explicitly. The one-off generator used fixed public identifiers and
timestamps and inserted only:

- one project, stage, work item, document, and pending queue row;
- placeholder content under `C:\fixture\public-project`; and
- the active-project metadata key.

No personal Atlas database, filesystem path, source excerpt, credential, or
other user data was read. The checked-in SQL fixture materializes a database
with:

- `PRAGMA user_version = 19`;
- `PRAGMA quick_check = ok`; and
- normalized-LF SHA-256
  `658b46c76def1191e1d8d7ce863b9473316079351fc2cf850b09df7aed88805f`.

`test/schema27_sanitized_migration_test.dart` pins that digest, materializes and
verifies the historical pre-migration shape, migrates the disposable database
to the current schema, and proves row preservation plus the Capsule and queue
integrity boundaries.
