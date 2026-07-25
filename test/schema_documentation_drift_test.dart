import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_atlas/db/app_db.dart';

final _currentSchemaMarker = RegExp(
  r'<!--\s*atlas-current-schema:\s*(\d+)\s*-->',
);
final _currentSchemaProse = RegExp(r'The current schema version is `(\d+)`\.');

int _documentedSchemaVersion(String contents, {required String source}) {
  final matches = _currentSchemaMarker.allMatches(contents).toList();
  if (matches.length != 1) {
    throw StateError(
      '$source must contain exactly one atlas-current-schema marker; '
      'found ${matches.length}.',
    );
  }
  return int.parse(matches.single.group(1)!);
}

int _visibleSchemaVersion(String contents, {required String source}) {
  final matches = _currentSchemaProse.allMatches(contents).toList();
  if (matches.length != 1) {
    throw StateError(
      '$source must contain exactly one visible current-schema declaration; '
      'found ${matches.length}.',
    );
  }
  return int.parse(matches.single.group(1)!);
}

void _verifySchemaContract({
  required String contents,
  required String source,
  required int runtimeVersion,
  required int userVersion,
}) {
  final documentedVersion = _documentedSchemaVersion(contents, source: source);
  final visibleVersion = _visibleSchemaVersion(contents, source: source);
  if (documentedVersion != visibleVersion ||
      documentedVersion != runtimeVersion ||
      userVersion != runtimeVersion) {
    throw StateError(
      'Schema version drift in $source: documented=$documentedVersion, '
      'visible=$visibleVersion, runtime=$runtimeVersion, '
      'user_version=$userVersion.',
    );
  }
}

void main() {
  group('schema documentation contract', () {
    test(
      'current prose and marker match runtime and a fresh database',
      () async {
        final dataModel = File('docs/DATA_MODEL.md');
        expect(dataModel.existsSync(), isTrue);

        final db = AppDb.withExecutor(NativeDatabase.memory());
        try {
          final row = await db.customSelect('PRAGMA user_version').getSingle();
          final userVersion = row.data.values.single as int;

          _verifySchemaContract(
            contents: await dataModel.readAsString(),
            source: dataModel.path,
            runtimeVersion: db.schemaVersion,
            userVersion: userVersion,
          );
        } finally {
          await db.close();
        }
      },
    );

    test('missing marker fails closed', () {
      expect(
        () => _documentedSchemaVersion(
          '# Data model\n\nNo schema marker.\n',
          source: 'missing.md',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('found 0'),
          ),
        ),
      );
    });

    test('duplicate markers fail closed', () {
      expect(
        () => _documentedSchemaVersion(
          '<!-- atlas-current-schema: 3 -->\n'
          '<!-- atlas-current-schema: 4 -->\n',
          source: 'duplicate.md',
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            contains('found 2'),
          ),
        ),
      );
    });

    test('documented runtime and fresh database mismatch fails closed', () {
      expect(
        () => _verifySchemaContract(
          contents:
              'The current schema version is `8`.\n'
              '<!-- atlas-current-schema: 8 -->',
          source: 'mismatch.md',
          runtimeVersion: 9,
          userVersion: 9,
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('documented=8'),
              contains('visible=8'),
              contains('runtime=9'),
              contains('user_version=9'),
            ),
          ),
        ),
      );
    });

    test('visible current-schema prose mismatch fails closed', () {
      expect(
        () => _verifySchemaContract(
          contents:
              'The current schema version is `8`.\n'
              '<!-- atlas-current-schema: 9 -->',
          source: 'visible-mismatch.md',
          runtimeVersion: 9,
          userVersion: 9,
        ),
        throwsA(
          isA<StateError>().having(
            (error) => error.message,
            'message',
            allOf(
              contains('documented=9'),
              contains('visible=8'),
              contains('runtime=9'),
              contains('user_version=9'),
            ),
          ),
        ),
      );
    });
  });
}
