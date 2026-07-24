import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:project_atlas/db/app_db.dart';
import 'package:project_atlas/services/atlas_agent_service.dart';
import 'package:project_atlas/services/project_capsule_service.dart';
import 'package:project_atlas/services/project_capsule_truth_service.dart';
import 'package:project_atlas/shared/models/app_state.dart';

void main() {
  group('ProjectCapsuleService', () {
    late AppDb db;
    late AppState state;
    late ProjectCapsuleService service;

    setUp(() {
      db = AppDb.withExecutor(NativeDatabase.memory());
      state = AppState(db, enableBackgroundSummaryRefresh: false);
      final now = DateTime.utc(2026, 7, 17, 12);
      service = ProjectCapsuleService(
        AtlasAgentProjectCapsuleSource(
          AtlasAgentService(state, now: () => now),
        ),
        truthService: ProjectCapsuleTruthService(db),
        now: () => now,
      );
    });

    tearDown(() async {
      state.dispose();
      await db.close();
    });

    test(
      'shares one revision across compact views and preserves boundaries',
      () async {
        await _seed(state, db);
        final snapshot = (await service.buildSnapshot('atlas'))!;

        expect(snapshot.schema, ProjectCapsuleSnapshot.schemaName);
        expect(snapshot.revisionId, startsWith('derived-'));
        expect(snapshot.contentHash, hasLength(64));
        expect(snapshot.truthRevisionId, isNotEmpty);
        expect(snapshot.truthRevisionCount, 1);
        expect(
          snapshot.intent['desiredOutcome'],
          'Resume without reconstruction.',
        );
        expect(
          snapshot.readyItems.single.title,
          'Build capsule resume surface',
        );
        expect(snapshot.readyItems.single.owner, 'operator');
        expect(snapshot.readyItems.single.suggestedActor, 'codex');
        expect(snapshot.decisionItems.single.title, 'Choose navigation label');
        expect(snapshot.blockedItems.single.title, 'Publish screenshots');
        expect(snapshot.decisions.single['title'], 'Keep human acceptance');
        expect(snapshot.risks.single['title'], 'Context drift');
        expect(snapshot.acceptedState['currentActiveTask'], isNull);

        final act = snapshot.toJson(view: ProjectCapsuleView.act);
        final understand = snapshot.toJson(view: ProjectCapsuleView.understand);
        final audit = snapshot.toJson(view: ProjectCapsuleView.audit);
        final full = snapshot.toJson();
        for (final view in [act, understand, audit, full]) {
          expect(view['revisionId'], snapshot.revisionId);
          expect(view['contentHash'], snapshot.contentHash);
          expect(view, contains('acceptanceBoundary'));
          expect(view, contains('truthRevision'));
        }
        expect(act, contains('readyItems'));
        expect(act, isNot(contains('intent')));
        expect(understand, contains('intent'));
        expect(understand, isNot(contains('readyItems')));
        expect(audit, contains('verification'));
        expect(audit, isNot(contains('decisions')));
        expect(jsonEncode(act).length, lessThan(jsonEncode(full).length));

        final serialized = jsonEncode(full);
        for (final excluded in [
          'localPath',
          'repoRoot',
          'projectManifest',
          'opsCapsule',
          'contextJson',
          'resultJson',
          'payload',
        ]) {
          expect(serialized, isNot(contains(excluded)));
        }
        expect(serialized, contains('humanAcceptanceRequired'));
      },
    );

    test('only in-progress work becomes the accepted active task', () async {
      await _seed(state, db);
      await state.addWorkItemToProject(
        'atlas',
        'Execute accepted work',
        owner: 'operator',
        status: 'doing',
        readiness: 'ready',
        lastReviewedAt: DateTime.utc(2026, 7, 17, 11),
      );

      final snapshot = (await service.buildSnapshot('atlas'))!;
      expect(
        snapshot.acceptedState['currentActiveTask'],
        'Execute accepted work',
      );
    });

    test('reports omitted frontier items with exact totals', () async {
      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      for (var index = 0; index < 6; index++) {
        await state.addWorkItemToProject(
          'atlas',
          'Ready item $index',
          readiness: 'ready',
          suggestedActor: 'codex',
          lastReviewedAt: DateTime.utc(2026, 7, 17, 11),
        );
      }

      final snapshot = (await service.buildSnapshot('atlas'))!;

      expect(snapshot.readyItems, hasLength(5));
      expect(snapshot.listTotals['readyItems'], 6);
      expect(
        (snapshot.toJson(view: ProjectCapsuleView.act)['listTotals']
            as Map<String, int>)['readyItems'],
        6,
      );
    });

    test('deeply freezes projected state behind the revision hash', () async {
      await _seed(state, db);
      final snapshot = (await service.buildSnapshot('atlas'))!;
      final originalHash = snapshot.contentHash;
      final freshness = snapshot.audit['freshness']! as Map<String, Object?>;
      final timestamps = freshness['timestamps']! as Map<String, Object?>;

      expect(() => freshness['status'] = 'changed', throwsUnsupportedError);
      expect(() => timestamps['createdAt'] = 'changed', throwsUnsupportedError);
      expect(
        () => snapshot.decisions.single['title'] = 'changed',
        throwsUnsupportedError,
      );
      expect(snapshot.contentHash, originalHash);
    });

    test('revision changes only when projected content changes', () async {
      await _seed(state, db);
      final first = (await service.buildSnapshot('atlas'))!;
      final second = (await service.buildSnapshot('atlas'))!;
      expect(second.revisionId, first.revisionId);

      await db.updateProjectMeta('atlas', {
        'desiredOutcome': 'Resume and delegate without reconstruction.',
      });
      final changed = (await service.buildSnapshot('atlas'))!;
      expect(changed.revisionId, isNot(first.revisionId));
    });

    test(
      'work changes snapshot revision without changing truth revision',
      () async {
        await _seed(state, db);
        final first = (await service.buildSnapshot('atlas'))!;

        await state.addWorkItemToProject(
          'atlas',
          'A new derived work item',
          readiness: 'needs_decision',
        );
        final second = (await service.buildSnapshot('atlas'))!;

        expect(second.revisionId, isNot(first.revisionId));
        expect(second.truthRevisionId, first.truthRevisionId);
        expect(
          second.authoredTruth.contentHash,
          first.authoredTruth.contentHash,
        );
      },
    );

    test('freshness preflight takes precedence over execution', () async {
      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      await state.addWorkItemToProject(
        'atlas',
        'Implement next slice',
        readiness: 'ready',
        suggestedActor: 'codex',
      );
      await state.addWorkItemToProject(
        'atlas',
        'Review agent result',
        readiness: 'review_needed',
        suggestedActor: 'manual_review',
        verificationNeeded: 'tests',
      );

      final snapshot = (await service.buildSnapshot('atlas'))!;
      expect(
        snapshot.recommendation.action,
        'Link or classify the project local registry before planning.',
      );
      expect(snapshot.recommendation.owner, 'human');
    });

    test('review-ready work wins once evidence is current', () async {
      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      final sourceDirectory = await Directory.systemTemp.createTemp(
        'atlas_capsule_source_',
      );
      addTearDown(() => sourceDirectory.delete(recursive: true));
      final metadataDirectory = Directory(
        p.join(sourceDirectory.path, '.project'),
      );
      await metadataDirectory.create();
      await File(
        p.join(metadataDirectory.path, 'project_manifest.json'),
      ).writeAsString('{"accepted_version":"v1","validation":{}}');
      await File(
        p.join(metadataDirectory.path, 'ops_capsule.json'),
      ).writeAsString('{}');
      await _linkObservedPath(db, 'atlas', sourceDirectory.path);
      final readyId = await state.addWorkItemToProject(
        'atlas',
        'Implement next slice',
        owner: 'operator',
        readiness: 'ready',
        suggestedActor: 'codex',
        lastReviewedAt: DateTime.utc(2026, 7, 17, 11),
      );
      final reviewId = await state.addWorkItemToProject(
        'atlas',
        'Review agent result',
        owner: 'operator',
        readiness: 'review_needed',
        suggestedActor: 'manual_review',
        verificationNeeded: 'tests',
      );

      final snapshot = (await service.buildSnapshot('atlas'))!;
      expect(snapshot.recommendation.action, 'Review agent result.');
      expect(snapshot.recommendation.owner, 'human');
      expect(snapshot.recommendation.transition, contains('accept'));
      final recommendation = snapshot.recommendation.toJson();
      expect(recommendation['schema'], 'atlas.project_recommendation.v2');
      expect(recommendation['subject'], {
        'id': reviewId,
        'kind': 'work_item',
        'title': 'Review agent result',
      });
      expect(recommendation['actors'], {
        'accountableOwner': 'operator',
        'nextActor': 'human',
      });
      expect(recommendation['gate'], {
        'kind': 'review',
        'instruction': contains('accept'),
      });
      expect(recommendation['proof'], {'required': true, 'kind': 'tests'});
      expect(recommendation['selection'], containsPair('lane', 'review'));
      expect(snapshot.readyItems.map((item) => item.id), contains(readyId));
    });

    test(
      'recommendation v2 finishes WIP before selecting fresh ready work',
      () async {
        await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
        final sourceDirectory = await Directory.systemTemp.createTemp(
          'atlas_capsule_wip_',
        );
        addTearDown(() => sourceDirectory.delete(recursive: true));
        final metadataDirectory = Directory(
          p.join(sourceDirectory.path, '.project'),
        );
        await metadataDirectory.create();
        await File(
          p.join(metadataDirectory.path, 'project_manifest.json'),
        ).writeAsString('{"accepted_version":"v1","validation":{}}');
        await File(
          p.join(metadataDirectory.path, 'ops_capsule.json'),
        ).writeAsString('{}');
        await _linkObservedPath(db, 'atlas', sourceDirectory.path);

        final wipId = await state.addWorkItemToProject(
          'atlas',
          'Finish bounded extraction',
          owner: 'operator',
          status: 'doing',
          readiness: 'ready',
          suggestedActor: 'claude',
          verificationNeeded: 'smoke',
          nextAction: 'Complete and verify the in-progress slice.',
          lastReviewedAt: DateTime.utc(2026, 7, 17, 11),
        );
        final readyId = await state.addWorkItemToProject(
          'atlas',
          'Start portable export',
          owner: 'release-owner',
          readiness: 'ready',
          priority: 'urgent',
          size: 'tiny',
          risk: 'docs_only',
          suggestedActor: 'codex',
          verificationNeeded: 'tests',
          lastReviewedAt: DateTime.utc(2026, 7, 17, 11),
        );

        final snapshot = (await service.buildSnapshot('atlas'))!;
        final recommendation = snapshot.recommendation.toJson();
        final subject = recommendation['subject']! as Map<String, Object?>;
        final actors = recommendation['actors']! as Map<String, Object?>;
        final gate = recommendation['gate']! as Map<String, Object?>;
        final proof = recommendation['proof']! as Map<String, Object?>;
        final selection = recommendation['selection']! as Map<String, Object?>;

        expect(snapshot.readyItems.map((item) => item.id), contains(readyId));
        expect(
          snapshot.inProgressItems.map((item) => item.id),
          contains(wipId),
        );
        expect(
          snapshot.recommendation.action,
          'Continue Finish bounded extraction.',
        );
        expect(snapshot.recommendation.owner, 'operator');
        expect(recommendation['schema'], 'atlas.project_recommendation.v2');
        expect(subject, {
          'id': wipId,
          'kind': 'work_item',
          'title': 'Finish bounded extraction',
        });
        expect(actors, {'accountableOwner': 'operator', 'nextActor': 'claude'});
        expect(gate['kind'], 'none');
        expect(
          gate['instruction'],
          'Complete and verify the in-progress slice.',
        );
        expect(proof, {'required': true, 'kind': 'smoke'});
        expect(selection, {
          'policy': 'gates_then_wip_then_ready.v1',
          'lane': 'in_progress',
          'reason':
              'Existing work in progress is completed before new work starts.',
          'wipCount': 1,
        });
      },
    );

    test('stale work is a human revalidation action, not ready work', () async {
      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      await _linkCurrentProtocolEvidence(db, 'atlas');
      final staleId = await state.addWorkItemToProject(
        'atlas',
        'Recheck stale export assumptions',
        owner: 'operator',
        readiness: 'ready',
        suggestedActor: 'codex',
        nextAction: 'Start portable export.',
        lastReviewedAt: DateTime.utc(2026, 7, 1),
      );

      final snapshot = (await service.buildSnapshot('atlas'))!;
      final revalidation = snapshot.reviewItems.singleWhere(
        (item) => item.id == staleId,
      );
      final transition = revalidation.transition.toLowerCase();

      expect(snapshot.readyItems, isEmpty);
      expect(revalidation.lane, 'human_must_revalidate');
      expect(transition, isNot(contains('ready')));
      expect(transition, isNot(contains('start')));
      expect(
        snapshot.recommendation.action,
        'Revalidate ${revalidation.title}.',
      );
      expect(snapshot.recommendation.nextActor, 'human');
      expect(snapshot.recommendation.gateKind, 'revalidation');
      expect(snapshot.recommendation.selectionLane, 'revalidation');
    });

    test('stale ready work does not displace existing WIP', () async {
      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      await _linkCurrentProtocolEvidence(db, 'atlas');
      final staleId = await state.addWorkItemToProject(
        'atlas',
        'Old urgent candidate',
        owner: 'operator',
        readiness: 'ready',
        priority: 'urgent',
        suggestedActor: 'codex',
        lastReviewedAt: DateTime.utc(2026, 7, 1),
      );
      final wipId = await state.addWorkItemToProject(
        'atlas',
        'Finish active bounded slice',
        owner: 'operator',
        status: 'doing',
        readiness: 'ready',
        suggestedActor: 'claude',
        lastReviewedAt: DateTime.utc(2026, 7, 17, 11),
      );

      final snapshot = (await service.buildSnapshot('atlas'))!;

      expect(
        snapshot.reviewItems.singleWhere((item) => item.id == staleId).lane,
        'human_must_revalidate',
      );
      expect(snapshot.recommendation.subjectId, wipId);
      expect(snapshot.recommendation.selectionLane, 'in_progress');
      expect(
        snapshot.recommendation.action,
        'Continue Finish active bounded slice.',
      );
    });

    test('fresh ready work is selected ahead of a blocked item', () async {
      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      await _linkCurrentProtocolEvidence(db, 'atlas');
      final readyId = await state.addWorkItemToProject(
        'atlas',
        'Execute fresh bounded slice',
        owner: 'operator',
        readiness: 'ready',
        suggestedActor: 'codex',
        nextAction: 'Execute and attach test evidence.',
        lastReviewedAt: DateTime.utc(2026, 7, 17, 11),
      );
      final blockedId = await state.addWorkItemToProject(
        'atlas',
        'Wait for external release window',
        owner: 'release-owner',
        readiness: 'blocked',
        blockedReason: 'Release window is closed.',
      );

      final snapshot = (await service.buildSnapshot('atlas'))!;

      expect(snapshot.readyItems.map((item) => item.id), contains(readyId));
      expect(snapshot.blockedItems.map((item) => item.id), contains(blockedId));
      expect(snapshot.recommendation.subjectId, readyId);
      expect(snapshot.recommendation.selectionLane, 'ready');
      expect(
        snapshot.recommendation.action,
        'Execute and attach test evidence.',
      );
    });

    test(
      'pending proposal recommendation preserves proposal identity',
      () async {
        await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
        await _linkCurrentProtocolEvidence(db, 'atlas');
        final proposal =
            await AtlasAgentService(
              state,
              now: () => DateTime.utc(2026, 7, 17, 12),
            ).proposeTaskUpdate(
              projectId: 'atlas',
              title: 'Proposed bounded follow-up',
            );

        final snapshot = (await service.buildSnapshot('atlas'))!;
        final subject =
            snapshot.recommendation.toJson()['subject']!
                as Map<String, Object?>;

        expect(snapshot.pendingAgentProposals, 1);
        expect(snapshot.recommendation.subjectKind, 'agent_proposal');
        expect(snapshot.recommendation.subjectId, proposal.proposalId);
        expect(subject['id'], proposal.proposalId);
        expect(subject['title'], isNotEmpty);
      },
    );

    test('redacts local paths from diagnostics and blocks on errors', () async {
      await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
      await _linkObservedPath(db, 'atlas', r'B:\private\AtlasCapsuleSecret');
      await state.addWorkItemToProject(
        'atlas',
        'Unsafe execution candidate',
        owner: 'operator',
        readiness: 'ready',
      );

      final snapshot = (await service.buildSnapshot('atlas'))!;
      final serialized = jsonEncode(snapshot.toJson());
      expect(serialized, isNot(contains(r'B:\private')));
      expect(serialized, isNot(contains('AtlasCapsuleSecret')));
      expect(serialized, contains('[local path]'));
      expect(
        snapshot.recommendation.action,
        'Resolve protocol evidence errors before selecting work.',
      );
    });

    test('returns null outside the visible-project boundary', () async {
      await db.createProject('deleted', 'Deleted', DateTime.utc(2026));
      await db.softDeleteProject('deleted', 'fixture');
      expect(await service.buildSnapshot('deleted'), isNull);
    });
  });
}

Future<void> _linkObservedPath(
  AppDb db,
  String projectId,
  String observedPath,
) async {
  final observedAt = DateTime.utc(2026, 7, 17, 11);
  final scanRunId = await db.startProjectScanRun(
    rootsJson: '[]',
    startedAt: observedAt,
  );
  final observationId = 'observation-$projectId';
  await db.addProjectObservation(
    id: observationId,
    scanRunId: scanRunId,
    observedPath: observedPath,
    classificationGuess: 'software',
    confidence: 100,
    markerFilesJson: '[]',
    warningsJson: '[]',
    rawJson: '{"displayName":"Project Atlas"}',
    observedAt: observedAt,
  );
  await db.reviewProjectObservation(
    observationId: observationId,
    reviewState: 'accepted',
    atlasProjectId: projectId,
  );
}

Future<void> _linkCurrentProtocolEvidence(AppDb db, String projectId) async {
  final sourceDirectory = await Directory.systemTemp.createTemp(
    'atlas_capsule_current_',
  );
  addTearDown(() => sourceDirectory.delete(recursive: true));
  final metadataDirectory = Directory(p.join(sourceDirectory.path, '.project'));
  await metadataDirectory.create();
  await File(
    p.join(metadataDirectory.path, 'project_manifest.json'),
  ).writeAsString('{"accepted_version":"v1","validation":{}}');
  await File(
    p.join(metadataDirectory.path, 'ops_capsule.json'),
  ).writeAsString('{}');
  await _linkObservedPath(db, projectId, sourceDirectory.path);
}

Future<void> _seed(AppState state, AppDb db) async {
  await db.createProject('atlas', 'Project Atlas', DateTime.utc(2026));
  await db.updateProjectMeta('atlas', {
    'description': 'A governed local project command center.',
    'desiredOutcome': 'Resume without reconstruction.',
    'successCriteria': 'Choose one justified action in under two minutes.',
    'scopeIncluded': 'Capsule projection and resume UI.',
    'scopeExcluded': 'Workflow engine and remote MCP changes.',
    'phase': 'build',
    'priority': 'high',
  });
  await state.addProjectDecision(
    'atlas',
    'Keep human acceptance',
    'Agent output remains proposed until reviewed.',
    'Paul',
  );
  await state.addProjectRisk(
    'atlas',
    'Context drift',
    'Multiple packet builders can disagree.',
    'high',
  );
  await state.addWorkItemToProject(
    'atlas',
    'Build capsule resume surface',
    owner: 'operator',
    readiness: 'ready',
    priority: 'high',
    suggestedActor: 'codex',
    verificationNeeded: 'tests',
    nextAction: 'Implement the read-only vertical slice.',
    lastReviewedAt: DateTime.utc(2026, 7, 17, 11),
  );
  await state.addWorkItemToProject(
    'atlas',
    'Choose navigation label',
    readiness: 'needs_decision',
  );
  await state.addWorkItemToProject(
    'atlas',
    'Publish screenshots',
    readiness: 'blocked',
    blockedReason: 'Wait for the UI contract to stabilize.',
  );
}
