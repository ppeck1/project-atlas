import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_atlas/db/app_db.dart';
import 'package:project_atlas/services/project_capsule_truth_service.dart';
import 'package:sqlite3/sqlite3.dart' as sqlite3;

void main() {
  test(
    'sanitized schema v19 fixture migrates to v27 without loss',
    () async {
      final fixture = await _materializeSanitizedV19Fixture();
      addTearDown(() => fixture.directory.delete(recursive: true));

      final before = sqlite3.sqlite3.open(fixture.file.path);
      try {
        expect(before.userVersion, 19);
        expect(_columns(before, 'work_items'), isNot(contains('readiness')));
        expect(_columns(before, 'documents'), isNot(contains('deleted_at')));
        expect(
          _columns(before, 'project_registry'),
          isNot(contains('source_role')),
        );
        expect(_columns(before, 'llm_task_queue'), hasLength(19));
        expect(
          before.select(
            "SELECT name FROM sqlite_master WHERE type='table' "
            "AND name LIKE 'project_capsule_%'",
          ),
          isEmpty,
        );
      } finally {
        before.dispose();
      }

      final migrated = AppDb.withExecutor(NativeDatabase(fixture.file));
      try {
        final project = await migrated.getProjectFull('project-public');
        final workItem = await migrated.getWorkItem('work-public');
        final document = await migrated
            .customSelect(
              "SELECT title, original_filename, deleted_at FROM documents "
              "WHERE id = 'document-public'",
            )
            .getSingle();
        final queueItem = await migrated.getLlmTask('queue-public');
        final truth = await ProjectCapsuleTruthService(
          migrated,
        ).load('project-public');

        expect(migrated.schemaVersion, 27);
        expect(project!.title, 'Public Migration Project');
        expect(project.desiredOutcome, 'Preserve deterministic public rows.');
        expect(workItem!.title, 'Preserve legacy work');
        expect(workItem.readiness, 'ready');
        expect(workItem.size, 'medium');
        expect(workItem.risk, 'low_code');
        expect(workItem.suggestedActor, 'user');
        expect(workItem.verificationNeeded, 'none');
        expect(document.read<String>('title'), 'Public document');
        expect(document.read<String>('original_filename'), 'public.txt');
        expect(document.data['deleted_at'], isNull);
        expect(queueItem!.title, 'Preserve legacy queue row');
        expect(queueItem.workItemId, 'work-public');
        expect(queueItem.readiness, 'ready');
        expect(queueItem.status, 'pending');

        expect(truth!.revisionNumber, 1);
        expect(truth.revisionCount, 1);
        expect(truth.headMatchesCurrent, isTrue);
        expect(truth.truth.description, 'Sanitized fixture description.');
        expect(truth.truth.scopeIncluded, isNull);
        expect(
          truth.truth.toJson().toString(),
          isNot(contains(r'C:\fixture\public-project')),
        );

        expect(
          await migrated
              .customSelect("PRAGMA foreign_key_check('llm_task_queue')")
              .get(),
          isEmpty,
        );
        expect(
          await migrated.customSelect('PRAGMA foreign_key_check').get(),
          isEmpty,
        );
        expect(
          (await migrated.customSelect('PRAGMA quick_check').getSingle())
              .data
              .values
              .single,
          'ok',
        );

        final queueForeignKeys = await migrated
            .customSelect("PRAGMA foreign_key_list('llm_task_queue')")
            .get();
        expect(
          queueForeignKeys.map((row) => row.data['table']).toSet(),
          containsAll(['projects', 'work_items']),
        );
        await expectLater(
          migrated.customStatement(
            "UPDATE llm_task_queue SET status = 'invented' "
            "WHERE id = 'queue-public'",
          ),
          throwsA(isA<Exception>()),
        );

        final triggers =
            (await migrated
                    .customSelect(
                      "SELECT name FROM sqlite_master WHERE type = 'trigger'",
                    )
                    .get())
                .map((row) => row.read<String>('name'))
                .toSet();
        expect(
          triggers,
          containsAll([
            'guard_project_capsule_revisions_update',
            'guard_project_capsule_revisions_delete',
            'dirty_project_capsule_checkpoint_insert',
            'dirty_project_capsule_checkpoint_update',
            'dirty_project_capsule_checkpoint_delete',
            'guard_llm_task_queue_project_insert',
            'guard_llm_task_queue_project_update',
            'guard_llm_task_queue_work_item_reparent',
            'guard_llm_task_queue_stage_reparent',
          ]),
        );
        await expectLater(
          migrated.customStatement(
            "UPDATE project_capsule_revisions SET actor_label = 'forged'",
          ),
          throwsA(isA<Exception>()),
        );

        final checkpoint = await migrated
            .customSelect(
              'SELECT head_revision_number, revision_count, dirty, '
              'head_content_hash, ledger_digest '
              'FROM project_capsule_ledger_checkpoints '
              "WHERE project_id = 'project-public'",
            )
            .getSingle();
        expect(checkpoint.read<int>('head_revision_number'), 1);
        expect(checkpoint.read<int>('revision_count'), 1);
        expect(checkpoint.read<int>('dirty'), 0);
        expect(checkpoint.read<String>('head_content_hash'), hasLength(64));
        expect(checkpoint.read<String>('ledger_digest'), hasLength(64));
      } finally {
        await migrated.close();
      }

      final after = sqlite3.sqlite3.open(fixture.file.path);
      try {
        expect(after.userVersion, 27);
        expect(
          after
              .select(
                "SELECT COUNT(*) AS count FROM projects "
                "WHERE id = 'project-public'",
              )
              .single['count'],
          1,
        );
        expect(
          after
              .select(
                "SELECT COUNT(*) AS count FROM work_items "
                "WHERE id = 'work-public'",
              )
              .single['count'],
          1,
        );
        expect(
          after
              .select(
                "SELECT COUNT(*) AS count FROM documents "
                "WHERE id = 'document-public'",
              )
              .single['count'],
          1,
        );
        expect(
          after
              .select(
                "SELECT COUNT(*) AS count FROM llm_task_queue "
                "WHERE id = 'queue-public'",
              )
              .single['count'],
          1,
        );
      } finally {
        after.dispose();
      }
    },
    timeout: const Timeout(Duration(minutes: 2)),
  );
}

Future<({Directory directory, File file})>
_materializeSanitizedV19Fixture() async {
  const expectedSha256 =
      '658b46c76def1191e1d8d7ce863b9473316079351fc2cf850b09df7aed88805f';
  final source = File(
    p.join('test', 'fixtures', 'migrations', 'schema_v19_sanitized.sql'),
  );
  expect(source.existsSync(), isTrue, reason: source.path);
  final sourceSql = (await source.readAsString()).replaceAll('\r\n', '\n');
  expect(
    sha256.convert(utf8.encode(sourceSql)).toString(),
    expectedSha256,
    reason:
        'The pinned historical fixture must change only intentionally; '
        'line endings are normalized for cross-platform checkout.',
  );
  final directory = await Directory.systemTemp.createTemp(
    'atlas_sanitized_v19_',
  );
  final file = File(p.join(directory.path, 'atlas.sqlite'));
  final database = sqlite3.sqlite3.open(file.path);
  try {
    database.execute(sourceSql);
  } finally {
    database.dispose();
  }
  return (directory: directory, file: file);
}

List<String> _columns(sqlite3.Database database, String table) => database
    .select('PRAGMA table_info("$table")')
    .map((row) => row['name'] as String)
    .toList(growable: false);
