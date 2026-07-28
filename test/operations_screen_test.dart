import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_atlas/app/theme.dart';
import 'package:project_atlas/db/app_db.dart';
import 'package:project_atlas/features/operations/operations_screen.dart';
import 'package:project_atlas/shared/models/app_state.dart';
import 'package:project_atlas/shared/models/app_state_scope.dart';

void main() {
  testWidgets(
    'opens contextual source links on the scoped Linked sources view',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1400, 900));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final db = AppDb.withExecutor(NativeDatabase.memory());
      final state = AppState(db, enableBackgroundSummaryRefresh: false);
      addTearDown(() async {
        state.dispose();
        await db.close();
      });

      final now =
          DateTime.utc(2026, 7, 28).millisecondsSinceEpoch ~/
          Duration.millisecondsPerSecond;
      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      await db.createProject('other', 'Other Project', DateTime.utc(2026));
      await _insertRegistry(
        db,
        id: 'atlas-source',
        projectId: 'atlas',
        displayName: 'Project Atlas',
        localPath: r'B:\dev\Project_Atlas',
        now: now,
      );
      await _insertRegistry(
        db,
        id: 'other-source',
        projectId: 'other',
        displayName: 'Other Project',
        localPath: r'B:\dev\Other_Project',
        now: now,
      );

      await tester.pumpWidget(
        AppStateScope(
          state: state,
          child: MaterialApp(
            theme: buildAtlasTheme(),
            home: const OperationsScreen(
              initialTab: 'linked',
              initialRegistryFilter: 'linked',
              initialProjectId: 'atlas',
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Project Atlas'), findsWidgets);
      expect(find.text('Other Project'), findsNothing);
      expect(find.byKey(const Key('registry-project-scope')), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Linked'))
            .selected,
        isTrue,
      );

      tester
          .widget<IconButton>(
            find.byKey(const Key('registry-clear-project-scope')),
          )
          .onPressed!();
      await tester.pumpAndSettle();

      expect(find.text('Other Project'), findsWidgets);
      expect(find.byKey(const Key('registry-project-scope')), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(minutes: 1));
    },
  );
}

Future<void> _insertRegistry(
  AppDb db, {
  required String id,
  required String projectId,
  required String displayName,
  required String localPath,
  required int now,
}) => db.customStatement(
  '''INSERT INTO project_registry (
         id, atlas_project_id, display_name, local_path, git_root,
         classification, review_state, notes, created_at, updated_at,
         last_reviewed_at
       ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)''',
  [
    id,
    projectId,
    displayName,
    localPath,
    localPath,
    'software',
    'linked',
    null,
    now,
    now,
    now,
  ],
);
