import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_atlas/app/theme.dart';
import 'package:project_atlas/db/app_db.dart';
import 'package:project_atlas/features/capsule/capsule_screen.dart';
import 'package:project_atlas/features/capsule/capsule_truth_editor.dart';
import 'package:project_atlas/services/atlas_agent_service.dart';
import 'package:project_atlas/services/project_capsule_service.dart';
import 'package:project_atlas/services/project_capsule_truth_service.dart';
import 'package:project_atlas/shared/models/app_state.dart';
import 'package:project_atlas/shared/models/app_state_scope.dart';
import 'package:project_atlas/shared/models/project_capsule_truth.dart';

void main() {
  testWidgets('history discloses its cap and loads the remaining revisions', (
    tester,
  ) async {
    final truth = ProjectCapsuleTruth.fromJson({
      'title': 'Atlas',
      'status': 'active',
    });
    final revisions = List<ProjectCapsuleAcceptedRevision>.generate(
      75,
      (index) => ProjectCapsuleAcceptedRevision(
        id: 'revision-${75 - index}',
        projectId: 'atlas',
        revisionNumber: 75 - index,
        parentRevisionId: index == 74 ? null : 'revision-${74 - index}',
        contentHash: truth.contentHash,
        truth: truth,
        changedFields: const {},
        actorType: 'operator',
        actorLabel: 'Paul',
        sourceKind: 'capsule_editor',
        sourceId: null,
        reason: null,
        acceptedAt: DateTime.utc(2026),
      ),
    );
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showCapsuleTruthHistory(
                context: context,
                revisions: revisions.take(50).toList(),
                totalRevisionCount: revisions.length,
                currentRevisionId: revisions.first.id,
                onLoadMore: (offset) async => revisions.skip(offset).toList(),
              ),
              child: const Text('Show history'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Show history'));
    await tester.pumpAndSettle();
    expect(find.text('50 of 75 accepted revisions shown.'), findsOneWidget);
    expect(
      find.byKey(const Key('capsule-truth-history-load-more')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const Key('capsule-truth-history-load-more')));
    await tester.pumpAndSettle();
    expect(find.text('75 of 75 accepted revisions shown.'), findsOneWidget);
    expect(
      find.byKey(const Key('capsule-truth-history-load-more')),
      findsNothing,
    );
  });

  testWidgets(
    'renders the resume contract at Act, Understand, and Audit depths',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(1600, 1000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final db = AppDb.withExecutor(NativeDatabase.memory());
      final state = AppState(db, enableBackgroundSummaryRefresh: false);
      addTearDown(() async {
        state.dispose();
        await db.close();
      });

      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      await db.updateProjectMeta('atlas', {
        'description': 'A governed local project command center.',
        'desiredOutcome': 'Resume without reconstructing context.',
        'successCriteria': 'Choose one justified action quickly.',
        'phase': 'build',
        'priority': 'high',
      });
      await state.addWorkItemToProject(
        'atlas',
        'Build capsule resume surface',
        readiness: 'ready',
        suggestedActor: 'codex',
        verificationNeeded: 'tests',
        nextAction: 'Implement the read-only vertical slice.',
      );
      final capsule = await _capsule(state, 'atlas');

      await tester.pumpWidget(_harness(state, loader: (_) async => capsule));
      await _pumpFrames(tester);

      expect(find.text('Project Capsule'), findsOneWidget);
      expect(find.text('Resume with shared project truth'), findsOneWidget);
      expect(find.text('Sources & Health'), findsOneWidget);
      expect(find.text('Act'), findsOneWidget);
      expect(find.text('Understand'), findsOneWidget);
      expect(find.text('Audit'), findsOneWidget);
      expect(find.text('Recommended next action'), findsOneWidget);
      expect(find.text('Build capsule resume surface'), findsOneWidget);
      expect(find.textContaining('Why here:'), findsOneWidget);
      expect(find.textContaining('Moves forward when:'), findsWidgets);
      expect(find.textContaining('Owner:'), findsWidgets);
      expect(find.textContaining('Next:'), findsOneWidget);
      expect(find.textContaining('Before it can move:'), findsOneWidget);
      expect(find.textContaining('Check:'), findsOneWidget);

      await tester.tap(find.text('Understand'));
      await _pumpFrames(tester);
      expect(find.text('Intent'), findsOneWidget);
      expect(
        find.text('Resume without reconstructing context.'),
        findsOneWidget,
      );
      expect(find.text('Accepted project state'), findsOneWidget);

      await tester.tap(find.text('Audit'));
      await _pumpFrames(tester);
      expect(find.text('Freshness preflight'), findsOneWidget);
      expect(find.text('Snapshot details'), findsOneWidget);
      await tester.scrollUntilVisible(
        find.text('Acceptance boundary'),
        300,
        scrollable: find
            .descendant(
              of: find.byKey(const Key('capsule-audit-list')),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      expect(find.text('Acceptance boundary'), findsOneWidget);
      expect(
        find.textContaining('Agent output remains a proposal'),
        findsOneWidget,
      );

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(minutes: 1));
    },
  );

  testWidgets('switches projects without retaining the prior capsule', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });

    await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
    await db.createProject('other', 'Other Project', DateTime.utc(2026));
    await db.updateProjectMeta('other', {
      'desiredOutcome': 'Prove project switching is coherent.',
    });
    final capsules = {
      'atlas': await _capsule(state, 'atlas'),
      'other': await _capsule(state, 'other'),
    };

    await tester.pumpWidget(
      _harness(state, loader: (projectId) async => capsules[projectId]),
    );
    await _pumpFrames(tester);
    expect(find.text('Project Atlas'), findsWidgets);

    await tester.tap(find.widgetWithText(OutlinedButton, 'Project Atlas'));
    await _pumpFrames(tester);
    expect(find.text('Other Project'), findsOneWidget);
    await tester.tap(find.text('Other Project'));
    await _pumpFrames(tester);

    expect(find.text('Other Project'), findsWidgets);
    await tester.tap(find.text('Understand'));
    await _pumpFrames(tester);
    expect(find.text('Prove project switching is coherent.'), findsOneWidget);
    expect(find.text('Resume without reconstructing context.'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('offers project-scoped recovery for missing local evidence', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });

    await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
    final base = await _capsule(state, 'atlas');
    final capsule = _withRecommendation(
      base!,
      const ProjectCapsuleRecommendation(
        action: 'Refresh local project observation before planning.',
        rationale: 'Project evidence is stale.',
        owner: 'human',
        transition: 'Complete the freshness preflight, then refresh Capsule.',
        gateKind: 'freshness',
        gateInstruction: 'Refresh local project observation before planning.',
        selectionLane: 'gate',
        selectionReason: 'Freshness preflight is required before planning.',
        wipCount: 0,
      ),
    );

    await tester.pumpWidget(_harness(state, loader: (_) async => capsule));
    await _pumpFrames(tester);

    expect(
      find.byKey(const Key('capsule-refresh-local-source')),
      findsOneWidget,
    );
    expect(
      find.byKey(const Key('capsule-open-linked-sources')),
      findsOneWidget,
    );
    expect(
      tester
          .widget<FilledButton>(
            find.byKey(const Key('capsule-refresh-local-source')),
          )
          .onPressed,
      isNotNull,
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('reviews and saves accepted truth with immutable history', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });
    await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
    await state.updateProjectMeta('atlas', {
      'desiredOutcome': 'Resume the existing project.',
      'phase': 'build',
    });

    await tester.pumpWidget(_harness(state));
    await _pumpFrames(tester);
    await tester.tap(find.text('Understand'));
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('capsule-edit-truth')));
    await _pumpFrames(tester);

    final titleField = find.byKey(const Key('capsule-edit-title'));
    await tester.ensureVisible(titleField);
    await tester.enterText(titleField, '');
    await tester.tap(find.byKey(const Key('capsule-review-changes')));
    await _pumpFrames(tester);
    expect(find.text('Project title is required.'), findsOneWidget);
    expect(find.byKey(const Key('capsule-truth-review-diff')), findsNothing);
    await tester.enterText(titleField, 'Project Atlas');

    final outcomeField = find.byKey(const Key('capsule-edit-desired-outcome'));
    await tester.ensureVisible(outcomeField);
    await tester.enterText(
      outcomeField,
      'Resume and delegate without reconstructing context.',
    );
    await tester.tap(find.byKey(const Key('capsule-review-changes')));
    await _pumpFrames(tester);

    expect(
      find.textContaining('Current: Resume the existing project.'),
      findsOneWidget,
    );
    expect(
      find.textContaining(
        'Proposed: Resume and delegate without reconstructing context.',
      ),
      findsOneWidget,
    );
    expect(
      (await db.getProjectFull('atlas'))!.desiredOutcome,
      'Resume the existing project.',
    );

    await tester.tap(find.byKey(const Key('capsule-save-accepted')));
    await _pumpFrames(tester);
    expect(
      (await db.getProjectFull('atlas'))!.desiredOutcome,
      'Resume and delegate without reconstructing context.',
    );
    expect(await state.getProjectCapsuleRevisions('atlas'), hasLength(3));

    await tester.tap(find.text('Understand'));
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('capsule-truth-history')));
    await _pumpFrames(tester);
    expect(find.text('Accepted truth history'), findsOneWidget);
    expect(find.text('Truth revision 3'), findsOneWidget);
    expect(find.text('Current head'), findsOneWidget);
    expect(find.text('3 of 3 accepted revisions shown.'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('saving one truth field preserves hidden legacy path metadata', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });
    await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
    await db.updateProjectMeta('atlas', {
      'description': 'Human-authored context.\nLocal path: C:\\private\\atlas',
      'desiredOutcome': 'Resume the existing project.',
      'scopeIncluded': 'Local project root: C:\\private\\atlas',
    });

    await tester.pumpWidget(_harness(state));
    await _pumpFrames(tester);
    await tester.tap(find.text('Understand'));
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('capsule-edit-truth')));
    await _pumpFrames(tester);

    final outcomeField = find.byKey(const Key('capsule-edit-desired-outcome'));
    await tester.ensureVisible(outcomeField);
    await tester.enterText(
      outcomeField,
      'Resume without reconstructing context.',
    );
    await tester.tap(find.byKey(const Key('capsule-review-changes')));
    await _pumpFrames(tester);
    expect(find.textContaining('Local path:'), findsNothing);
    expect(find.textContaining('Local project root:'), findsNothing);

    await tester.tap(find.byKey(const Key('capsule-save-accepted')));
    await _pumpFrames(tester);

    final project = await db.getProjectFull('atlas');
    expect(project!.description, contains('Local path: C:\\private\\atlas'));
    expect(
      project.scopeIncluded,
      contains('Local project root: C:\\private\\atlas'),
    );
    expect(project.desiredOutcome, 'Resume without reconstructing context.');
    final revisions = await state.getProjectCapsuleRevisions('atlas');
    expect(revisions.first.changedFields.keys, [
      'description',
      'desiredOutcome',
    ]);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('legacy Capsule phase is visible and must be normalized', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });
    await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
    await db.updateProjectMeta('atlas', {'phase': 'reference'});

    await tester.pumpWidget(_harness(state));
    await _pumpFrames(tester);
    await tester.tap(find.text('Understand'));
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('capsule-edit-truth')));
    await _pumpFrames(tester);

    expect(tester.takeException(), isNull);
    expect(
      find.text('Existing value: reference (normalize before saving)'),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const Key('capsule-review-changes')));
    await _pumpFrames(tester);
    expect(
      find.textContaining('Unsupported project phase: reference.'),
      findsOneWidget,
    );

    final phase = find.byKey(const Key('capsule-edit-phase'));
    await tester.scrollUntilVisible(
      phase,
      300,
      scrollable: find
          .descendant(
            of: find.byKey(const Key('capsule-truth-editor-fields')),
            matching: find.byType(Scrollable),
          )
          .first,
    );
    await tester.tap(phase);
    await _pumpFrames(tester);
    await tester.tap(find.text('Build').last);
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('capsule-review-changes')));
    await _pumpFrames(tester);
    expect(find.byKey(const Key('capsule-truth-review-diff')), findsOneWidget);
    await tester.tap(find.byKey(const Key('capsule-save-accepted')));
    await _pumpFrames(tester);
    expect((await db.getProjectFull('atlas'))!.phase, 'build');

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('history distinguishes an unrecorded current truth', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });
    await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
    await db.updateProjectMeta('atlas', {
      'desiredOutcome': 'A low-level unrecorded fixture change.',
    });

    await tester.pumpWidget(_harness(state));
    await _pumpFrames(tester);
    await tester.tap(find.text('Understand'));
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('capsule-truth-history')));
    await _pumpFrames(tester);

    expect(find.text('Latest recorded'), findsOneWidget);
    expect(find.text('Current head'), findsNothing);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('stale edit keeps typed input and leaves newer truth intact', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1600, 1000));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });
    await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
    await state.updateProjectMeta('atlas', {
      'desiredOutcome': 'Initial accepted outcome.',
    });

    await tester.pumpWidget(_harness(state));
    await _pumpFrames(tester);
    await tester.tap(find.text('Understand'));
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('capsule-edit-truth')));
    await _pumpFrames(tester);
    final outcomeField = find.byKey(const Key('capsule-edit-desired-outcome'));
    await tester.ensureVisible(outcomeField);
    await tester.enterText(outcomeField, 'Keep my unsaved edit.');

    await state.updateProjectMeta('atlas', {
      'desiredOutcome': 'A newer accepted outcome.',
    });
    await tester.tap(find.byKey(const Key('capsule-review-changes')));
    await _pumpFrames(tester);
    await tester.tap(find.byKey(const Key('capsule-save-accepted')));
    await _pumpFrames(tester);

    expect(
      find.textContaining('Accepted truth changed while this editor was open'),
      findsOneWidget,
    );
    expect(
      (await db.getProjectFull('atlas'))!.desiredOutcome,
      'A newer accepted outcome.',
    );
    await tester.tap(find.text('Back to edit'));
    await _pumpFrames(tester);
    expect(
      tester.widget<TextField>(outcomeField).controller!.text,
      'Keep my unsaved edit.',
    );

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('shows an explicit empty state', (tester) async {
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });

    await tester.pumpWidget(_harness(state));
    await _pumpFrames(tester);

    expect(find.text('No projects to resume'), findsOneWidget);
    expect(find.text('Open Projects'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });

  testWidgets('default loader completes from one-shot database reads', (
    tester,
  ) async {
    final db = AppDb.withExecutor(NativeDatabase.memory());
    final state = AppState(db, enableBackgroundSummaryRefresh: false);
    addTearDown(() async {
      state.dispose();
      await db.close();
    });

    await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
    await state.addWorkItemToProject(
      'atlas',
      'Exercise the real capsule loader',
      readiness: 'ready',
      suggestedActor: 'codex',
      lastReviewedAt: DateTime.now(),
    );

    await tester.pumpWidget(_harness(state));
    await _pumpFrames(tester);

    expect(find.text('Recommended next action'), findsOneWidget);
    final itemTitle = find.text('Exercise the real capsule loader');
    for (
      var attempt = 0;
      attempt < 5 && itemTitle.evaluate().isEmpty;
      attempt++
    ) {
      await tester.drag(find.byType(ListView).first, const Offset(0, -300));
      await tester.pumpAndSettle();
    }
    expect(itemTitle, findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 1));
  });
}

Widget _harness(AppState state, {ProjectCapsuleLoader? loader}) =>
    AppStateScope(
      state: state,
      child: MaterialApp(
        theme: buildAtlasTheme(),
        home: CapsuleScreen(loader: loader),
      ),
    );

Future<ProjectCapsuleSnapshot?> _capsule(AppState state, String projectId) =>
    ProjectCapsuleService(
      AtlasAgentProjectCapsuleSource(AtlasAgentService(state)),
      now: () => DateTime.utc(2026, 7, 17, 12),
    ).buildSnapshot(projectId);

ProjectCapsuleSnapshot _withRecommendation(
  ProjectCapsuleSnapshot capsule,
  ProjectCapsuleRecommendation recommendation,
) => ProjectCapsuleSnapshot.derived(
  generatedAt: capsule.generatedAt,
  project: capsule.project,
  intent: capsule.intent,
  acceptedState: capsule.acceptedState,
  scope: capsule.scope,
  safeConstraints: capsule.safeConstraints,
  verification: capsule.verification,
  audit: capsule.audit,
  authoredTruth: capsule.authoredTruth,
  truthRevisionId: capsule.truthRevisionId,
  truthRevisionNumber: capsule.truthRevisionNumber,
  truthRevisionCount: capsule.truthRevisionCount,
  truthRevisionRecorded: capsule.truthRevisionRecorded,
  recommendation: recommendation,
  readyItems: capsule.readyItems,
  decisionItems: capsule.decisionItems,
  inProgressItems: capsule.inProgressItems,
  reviewItems: capsule.reviewItems,
  blockedItems: capsule.blockedItems,
  listTotals: capsule.listTotals,
  decisions: capsule.decisions,
  risks: capsule.risks,
  gaps: capsule.gaps,
  warnings: capsule.warnings,
  errors: capsule.errors,
  pendingAgentProposals: capsule.pendingAgentProposals,
  pendingLlmTasks: capsule.pendingLlmTasks,
  confidence: capsule.confidence,
);

Future<void> _pumpFrames(WidgetTester tester) async {
  for (var i = 0; i < 12; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}
