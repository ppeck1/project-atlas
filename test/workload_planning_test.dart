import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_atlas/db/app_db.dart';
import 'package:project_atlas/services/workload_planning_service.dart';
import 'package:project_atlas/shared/models/app_state.dart';

void main() {
  group('workload planning', () {
    late AppDb db;
    late AppState state;

    setUp(() {
      db = AppDb.withExecutor(NativeDatabase.memory());
      state = AppState(db, enableBackgroundSummaryRefresh: false);
    });

    tearDown(() async {
      state.dispose();
      await db.close();
    });

    test('work item and LLM queue planning metadata default safely', () async {
      await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
      final stage = (await db.getStagesForProject('atlas')).single;
      final workItemId = await db.addWorkItem(
        stageId: stage.id,
        title: 'Default planning task',
      );
      final queueId = await db.enqueueLlmTask(
        projectId: 'atlas',
        title: 'Default queue task',
        objective: 'Check defaults.',
        contextJson: '{}',
      );

      final item = await db.getWorkItem(workItemId);
      final task = await db.getLlmTask(queueId);

      expect(item!.readiness, 'ready');
      expect(item.size, 'medium');
      expect(item.risk, 'low_code');
      expect(item.suggestedActor, 'user');
      expect(item.verificationNeeded, 'none');
      expect(item.nextAction, isNull);
      expect(item.planningNotes, isNull);
      expect(item.lastReviewedAt, isNull);

      expect(task!.readiness, 'ready');
      expect(task.size, 'medium');
      expect(task.risk, 'low_code');
      expect(task.suggestedActor, 'user');
      expect(task.verificationNeeded, 'none');
      expect(task.nextAction, isNull);
      expect(task.blockerReason, isNull);
      expect(task.planningNotes, isNull);
      expect(task.lastReviewedAt, isNull);
    });

    test('filters and scores ready-only deterministic next work', () async {
      await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
      final stage = (await db.getStagesForProject('atlas')).single;
      final now = DateTime(2026, 7, 4);
      final readyId = await db.addWorkItem(
        stageId: stage.id,
        title: 'Ship docs patch',
        priority: 'high',
      );
      await db.updateWorkItem(
        id: readyId,
        readiness: 'ready',
        size: 'tiny',
        risk: 'docs_only',
        suggestedActor: 'codex',
        verificationNeeded: 'tests',
        nextAction: 'Run focused workload tests.',
        lastReviewedAt: now,
      );
      final blockedId = await db.addWorkItem(
        stageId: stage.id,
        title: 'Blocked schema change',
        priority: 'urgent',
        blockedReason: 'Needs owner decision.',
      );
      await db.updateWorkItem(
        id: blockedId,
        readiness: 'blocked',
        size: 'tiny',
        risk: 'db_schema',
        suggestedActor: 'user',
      );
      final decisionId = await db.addWorkItem(
        stageId: stage.id,
        title: 'Pick release owner',
        priority: 'urgent',
      );
      await db.updateWorkItem(
        id: decisionId,
        readiness: 'needs_decision',
        size: 'tiny',
        risk: 'docs_only',
        suggestedActor: 'user',
      );
      final reviewId = await db.addWorkItem(
        stageId: stage.id,
        title: 'Review generated handoff',
        priority: 'normal',
      );
      await db.updateWorkItem(
        id: reviewId,
        readiness: 'review_needed',
        blockedReason: 'Needs PR approval.',
      );
      final queueId = await db.enqueueLlmTask(
        projectId: 'atlas',
        workItemId: readyId,
        title: 'Queue context draft',
        objective: 'Prepare review notes.',
        contextJson: '{}',
        readiness: 'needs_context',
        size: 'small',
        risk: 'medium_code',
        suggestedActor: 'local_llm',
      );

      final snapshot = await state.getWorkloadSnapshot(now: now);
      final codexOnly = await state.getWorkloadSnapshot(
        filters: const WorkloadFilters(actor: 'codex'),
        now: now,
      );
      final blockedOnly = await state.getWorkloadSnapshot(
        filters: const WorkloadFilters(blockedOnly: true),
        now: now,
      );
      final blocksProgressOnly = await state.getWorkloadSnapshot(
        filters: const WorkloadFilters(blocksProgressOnly: true),
        now: now,
      );

      expect(snapshot.readyTasks, 1);
      expect(snapshot.blockedTasks, 1);
      expect(snapshot.blockedBoardGroupTasks, 1);
      expect(snapshot.blocksProgressTasks, 2);
      expect(snapshot.reviewNeededTasks, 1);
      expect(snapshot.staleTasks, 4);
      expect(codexOnly.cards.map((card) => card.id), [readyId]);
      expect(blockedOnly.cards.map((card) => card.id), [blockedId]);
      expect(
        blocksProgressOnly.cards.map((card) => card.id),
        containsAll([blockedId, reviewId]),
      );
      final reviewCard = snapshot.cards.singleWhere(
        (card) => card.id == reviewId,
      );
      expect(reviewCard.boardGroup, 'review_needed');
      expect(reviewCard.blocksProgress, isTrue);
      expect(snapshot.suggestedNextItems.first.id, readyId);
      expect(snapshot.suggestedNextItems.map((card) => card.id), [readyId]);
      expect(
        snapshot.planningCandidateItems.map((card) => card.id),
        containsAll([decisionId, queueId]),
      );
      final json = snapshot.toJson();
      final counts = json['counts'] as Map;
      expect(counts['blocked'], 1);
      expect(counts['blockedBoardGroup'], 1);
      expect(counts['blocksProgress'], 2);
      expect(counts['workItems'], 4);
      expect(counts['llmQueueItems'], 1);
      expect(
        ((json['executionCandidates'] as List).first as Map)['id'],
        readyId,
      );
      expect(
        (json['planningCandidateItems'] as List).map(
          (item) => (item as Map)['id'],
        ),
        containsAll([decisionId, queueId]),
      );
      expect(
        snapshot.suggestedNextItems.map((card) => card.id),
        isNot(contains(reviewId)),
      );
      expect(
        snapshot.suggestedNextItems.map((card) => card.id),
        isNot(contains(blockedId)),
      );
      expect(
        snapshot.suggestedNextItems.map((card) => card.id),
        isNot(contains(decisionId)),
      );
    });

    test(
      'classifies stale reasons and demotes imported checklist rows globally',
      () async {
        await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
        final stage = (await db.getStagesForProject('atlas')).single;
        final importedId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Run manifest test command',
          source: 'Runtime manifest imported checklist',
        );
        final importedRefreshId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Run the manifest test command if present.',
          source: 'local_refresh',
        );
        final olderLaunchId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Launch the project from an existing launcher.',
          source: 'local_refresh:legacy-launcher',
        );
        final olderMetadataId = await db.addWorkItem(
          stageId: stage.id,
          title:
              'Let the existing launcher update .project/example.json validation metadata after each check.',
          source: 'local_refresh:legacy-launcher',
        );
        final manualShapeId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Launch the project from a manual checklist.',
          status: 'done',
        );
        final manualId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Operator selected work',
          priority: 'high',
          lastReviewedAt: DateTime(2026, 7, 8),
        );

        final global = await state.getWorkloadSnapshot(
          now: DateTime(2026, 7, 8),
        );
        final project = await state.getWorkloadSnapshot(
          filters: const WorkloadFilters(projectId: 'atlas'),
          now: DateTime(2026, 7, 8),
        );

        final imported = global.cards.singleWhere(
          (card) => card.id == importedId,
        );
        final importedRefresh = global.cards.singleWhere(
          (card) => card.id == importedRefreshId,
        );
        final manual = global.cards.singleWhere((card) => card.id == manualId);
        final manualShape = global.cards.singleWhere(
          (card) => card.id == manualShapeId,
        );
        final olderLaunch = global.cards.singleWhere(
          (card) => card.id == olderLaunchId,
        );
        final olderMetadata = global.cards.singleWhere(
          (card) => card.id == olderMetadataId,
        );
        expect(imported.originKind, 'imported_checklist');
        expect(importedRefresh.originKind, 'imported_checklist');
        expect(olderLaunch.originKind, 'imported_checklist');
        expect(olderMetadata.originKind, 'imported_checklist');
        expect(manualShape.originKind, 'manual');
        expect(imported.showInMainWorkboard, isFalse);
        expect(importedRefresh.showInMainWorkboard, isFalse);
        expect(olderLaunch.showInMainWorkboard, isFalse);
        expect(olderMetadata.showInMainWorkboard, isFalse);
        expect(manualShape.showInMainWorkboard, isTrue);
        expect(
          imported.staleReasons(DateTime(2026, 7, 8)),
          contains('imported_template_unreviewed'),
        );
        expect(
          importedRefresh.staleReasons(DateTime(2026, 7, 8)),
          contains('imported_template_unreviewed'),
        );
        expect(manual.originKind, 'manual');
        expect(global.suggestedNextItems.map((card) => card.id), [manualId]);
        expect(project.suggestedNextItems.map((card) => card.id), [manualId]);
        expect(
          project.revalidationItems.map((card) => card.id),
          contains(importedId),
        );
        expect(
          (global.toJson()['counts'] as Map)['demotedImportedChecklist'],
          4,
        );
        expect(
          ((global.toJson()['counts'] as Map)['byOrigin']
              as Map)['imported_checklist'],
          4,
        );
      },
    );

    test(
      'invalid persisted metadata and manual-review queues fail closed',
      () async {
        await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
        final stage = (await db.getStagesForProject('atlas')).single;
        final now = DateTime(2026, 7, 8);
        final workItemId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Corrupt persisted work item',
          lastReviewedAt: now,
        );
        final queueId = await db.enqueueLlmTask(
          projectId: 'atlas',
          title: 'Explicit manual review queue item',
          objective: 'Must not become executable.',
          contextJson: '{}',
          readiness: 'review_needed',
          suggestedActor: 'manual_review',
          verificationNeeded: 'manual_ui',
        );
        await db.customStatement(
          '''UPDATE work_items
             SET readiness = ?, size = ?, risk = ?, suggested_actor = ?,
                 verification_needed = ?
             WHERE id = ?''',
          ['unknown', 'huge', 'safe', 'robot', 'maybe', workItemId],
        );
        final snapshot = await state.getWorkloadSnapshot(
          filters: const WorkloadFilters(projectId: 'atlas'),
          now: now,
        );
        final workItem = snapshot.cards.singleWhere(
          (card) => card.id == workItemId,
        );
        final queueItem = snapshot.cards.singleWhere(
          (card) => card.id == queueId,
        );

        for (final card in [workItem, queueItem]) {
          expect(card.boardGroup, 'review_needed');
          expect(card.readiness, 'review_needed');
          expect(card.suggestedActor, 'manual_review');
          expect(
            snapshot.suggestedNextItems.map((item) => item.id),
            isNot(contains(card.id)),
          );
          expect(
            snapshot.reviewNeededItems.map((item) => item.id),
            contains(card.id),
          );
        }
        expect(workItem.hasInvalidPlanningData, isTrue);
        expect(queueItem.hasInvalidPlanningData, isFalse);
        expect(
          workItem.planningValidationIssues.map((issue) => issue['field']),
          containsAll([
            'readiness',
            'size',
            'risk',
            'suggestedActor',
            'verificationNeeded',
          ]),
        );
        expect(queueItem.planningValidationIssues, isEmpty);
        expect(
          (workItem.toJson(now: now)['planningValidationIssues'] as List),
          isNotEmpty,
        );

        await state.updateWorkloadPlanning(
          items: [
            WorkloadItemRef(kind: WorkloadCard.workItemKind, id: workItemId),
          ],
          readiness: 'review_needed',
          size: 'large',
          risk: 'external_facing',
          suggestedActor: 'manual_review',
          verificationNeeded: 'manual_ui',
          lastReviewedAt: now,
        );
        final repaired = await state.getWorkloadSnapshot(
          filters: const WorkloadFilters(projectId: 'atlas'),
          now: now,
        );
        final repairedItem = repaired.cards.singleWhere(
          (card) => card.id == workItemId,
        );
        expect(repairedItem.hasInvalidPlanningData, isFalse);
        expect(repairedItem.boardGroup, 'review_needed');
        expect(repairedItem.suggestedActor, 'manual_review');
        expect(
          repaired.suggestedNextItems.map((item) => item.id),
          isNot(contains(workItemId)),
        );
      },
    );

    test(
      'invalid mutation values are rejected instead of normalized',
      () async {
        await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
        final stage = (await db.getStagesForProject('atlas')).single;
        final workItemId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Validate planning mutation',
        );

        await expectLater(
          state.updateWorkloadPlanning(
            items: [
              WorkloadItemRef(kind: WorkloadCard.workItemKind, id: workItemId),
            ],
            readiness: 'mystery_lane',
          ),
          throwsA(
            isA<WorkloadArgumentException>()
                .having((error) => error.field, 'field', 'readiness')
                .having(
                  (error) => error.receivedValue,
                  'receivedValue',
                  'mystery_lane',
                ),
          ),
        );
        expect((await db.getWorkItem(workItemId))!.readiness, 'ready');
      },
    );

    test(
      'bulk planning validates every ref before mutating any item',
      () async {
        await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
        final stage = (await db.getStagesForProject('atlas')).single;
        final firstId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Must remain unchanged',
        );
        final secondId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Also remains unchanged',
        );

        await expectLater(
          state.updateWorkloadPlanning(
            items: [
              WorkloadItemRef(kind: WorkloadCard.workItemKind, id: firstId),
              const WorkloadItemRef(
                kind: WorkloadCard.workItemKind,
                id: 'missing-work-item',
              ),
              WorkloadItemRef(kind: WorkloadCard.workItemKind, id: secondId),
            ],
            readiness: 'blocked',
            suggestedActor: 'manual_review',
            blockerReason: 'This mutation must be atomic.',
          ),
          throwsA(
            isA<WorkloadArgumentException>().having(
              (error) => error.field,
              'field',
              'items',
            ),
          ),
        );

        final first = (await db.getWorkItem(firstId))!;
        final second = (await db.getWorkItem(secondId))!;
        expect(first.readiness, 'ready');
        expect(first.suggestedActor, 'user');
        expect(first.blockedReason, isNull);
        expect(second.readiness, 'ready');
        expect(second.suggestedActor, 'user');
        expect(second.blockedReason, isNull);
      },
    );

    test(
      'stale ready work requires revalidation at the fourteen-day boundary',
      () async {
        await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
        final stage = (await db.getStagesForProject('atlas')).single;
        final now = DateTime.utc(2026, 7, 18, 12);
        final boundaryId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Exactly current enough',
          priority: 'low',
          size: 'large',
          risk: 'external_facing',
          lastReviewedAt: now.subtract(const Duration(days: 14)),
        );
        final staleId = await db.addWorkItem(
          stageId: stage.id,
          title: 'One millisecond too old',
          priority: 'urgent',
          size: 'tiny',
          risk: 'docs_only',
          lastReviewedAt: now
              .subtract(const Duration(days: 14))
              .subtract(const Duration(milliseconds: 1)),
        );
        final neverReviewedId = await db.addWorkItem(
          stageId: stage.id,
          title: 'Never reviewed urgent item',
          priority: 'urgent',
          size: 'tiny',
          risk: 'docs_only',
        );

        final staleSnapshot = await state.getWorkloadSnapshot(
          filters: const WorkloadFilters(projectId: 'atlas'),
          now: now,
        );

        expect(staleSnapshot.suggestedNextItems.map((card) => card.id), [
          boundaryId,
        ]);
        expect(staleSnapshot.revalidationTotal, 2);
        expect(
          staleSnapshot.revalidationItems.map((card) => card.id),
          containsAll([staleId, neverReviewedId]),
        );
        expect(
          staleSnapshot.reviewNeededItems.map((card) => card.id),
          containsAll([staleId, neverReviewedId]),
        );
        expect(
          staleSnapshot.cards
              .singleWhere((card) => card.id == staleId)
              .staleReasons(now),
          contains('old_last_reviewed_at'),
        );
        expect(
          staleSnapshot.cards
              .singleWhere((card) => card.id == neverReviewedId)
              .staleReasons(now),
          contains('no_last_reviewed_at'),
        );
        expect(
          (staleSnapshot.toJson()['counts'] as Map)['revalidationNeeded'],
          2,
        );

        await state.updateWorkloadPlanning(
          items: [
            WorkloadItemRef(kind: WorkloadCard.workItemKind, id: staleId),
          ],
          lastReviewedAt: now,
        );
        final revalidated = await state.getWorkloadSnapshot(
          filters: const WorkloadFilters(projectId: 'atlas'),
          now: now,
        );
        expect(
          revalidated.suggestedNextItems.map((card) => card.id),
          contains(staleId),
        );
        expect(
          revalidated.revalidationItems.map((card) => card.id),
          isNot(contains(staleId)),
        );
      },
    );

    test('bulk planning updates and creates linked queue items', () async {
      await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
      final stage = (await db.getStagesForProject('atlas')).single;
      final workItemId = await db.addWorkItem(
        stageId: stage.id,
        title: 'Implement board filter',
        priority: 'high',
      );

      await state.updateWorkloadPlanning(
        items: [
          WorkloadItemRef(kind: WorkloadCard.workItemKind, id: workItemId),
        ],
        readiness: 'needs_decision',
        size: 'small',
        risk: 'medium_code',
        suggestedActor: 'claude',
        verificationNeeded: 'smoke',
        nextAction: 'Decide UI copy.',
        planningNotes: 'Keep proposal-first.',
        lastReviewedAt: DateTime(2026, 7, 4),
      );
      final queueId = await state.createLlmTaskFromWorkItem(workItemId);

      final item = await db.getWorkItem(workItemId);
      final task = await db.getLlmTask(queueId);

      expect(item!.readiness, 'needs_decision');
      expect(item.size, 'small');
      expect(item.risk, 'medium_code');
      expect(item.suggestedActor, 'claude');
      expect(item.verificationNeeded, 'smoke');
      expect(item.nextAction, 'Decide UI copy.');
      expect(item.planningNotes, 'Keep proposal-first.');
      expect(item.lastReviewedAt, DateTime(2026, 7, 4));
      expect(task!.workItemId, workItemId);
      expect(task.readiness, 'needs_decision');
      expect(task.size, 'small');
      expect(task.risk, 'medium_code');
      expect(task.suggestedActor, 'claude');
      expect(task.verificationNeeded, 'smoke');
    });

    test(
      'records accepted Capsule authority for workload projections',
      () async {
        await db.createProject('atlas', 'Atlas', DateTime(2026, 1, 1));
        final snapshot = await state.getWorkloadSnapshot(
          filters: const WorkloadFilters(projectId: 'atlas'),
        );
        final json = snapshot.toJson();
        final projection = json['projection'] as Map<String, Object?>;

        expect(
          projection['authority'],
          'accepted_capsule_and_operational_records',
        );
        expect(snapshot.capsuleRevisionByProject['atlas'], isNotEmpty);
        expect(snapshot.unrecordedCapsuleProjects, isEmpty);
      },
    );
  });
}
