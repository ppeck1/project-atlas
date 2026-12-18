import 'dart:convert';

import 'package:crypto/crypto.dart';

import '../db/app_db.dart';
import '../shared/models/app_state.dart';
import '../shared/models/project_metadata.dart' as project_meta;
import 'local_git_visibility_service.dart';
import 'local_project_refresh_service.dart';
import 'project_freshness_service.dart';
import 'project_identity_resolver.dart';
import 'project_capsule_truth_service.dart';
import 'workload_planning_service.dart';

class AtlasProjectStatus {
  final String id;
  final String title;
  final String status;
  final String? category;
  final String? owner;
  final String? phase;
  final String? priority;
  final DateTime createdAt;
  final int activeWorkItems;
  final int blockedWorkItems;
  final int documents;
  final int media;
  final int risks;
  final int decisions;
  final bool hasLocalRegistry;
  final DateTime? lastLocalObservationAt;
  final Map<String, Object?>? githubRemote;
  final AtlasProjectFreshnessSnapshot freshness;

  const AtlasProjectStatus({
    required this.id,
    required this.title,
    required this.status,
    required this.category,
    required this.owner,
    required this.phase,
    required this.priority,
    required this.createdAt,
    required this.activeWorkItems,
    required this.blockedWorkItems,
    required this.documents,
    required this.media,
    required this.risks,
    required this.decisions,
    required this.hasLocalRegistry,
    required this.lastLocalObservationAt,
    required this.githubRemote,
    required this.freshness,
  });

  int get blocksProgressWorkItems => blockedWorkItems;

  bool get needsAttention => freshness.attentionReasons.isNotEmpty;

  Map<String, Object?> toJson() => {
    'id': id,
    'title': title,
    'status': status,
    'category': category,
    'owner': owner,
    'phase': phase,
    'priority': priority,
    'createdAt': createdAt.toIso8601String(),
    'activeWorkItems': activeWorkItems,
    'blockedWorkItems': blockedWorkItems,
    'blocksProgressWorkItems': blocksProgressWorkItems,
    'documents': documents,
    'media': media,
    'risks': risks,
    'decisions': decisions,
    'hasLocalRegistry': hasLocalRegistry,
    'lastLocalObservationAt': lastLocalObservationAt?.toIso8601String(),
    'githubRemote': githubRemote,
    'freshness': freshness.toJson(),
    'attentionReasons': freshness.attentionReasons,
    'needsAttention': needsAttention,
  };
}

class AtlasProjectBrief {
  final AtlasProjectStatus status;
  final String? description;
  final String? category;
  final String? desiredOutcome;
  final String? successCriteria;
  final String? scopeIncluded;
  final String? scopeExcluded;
  final String? outcomeSummary;
  final String? lessonsLearned;
  final List<Map<String, Object?>> tags;
  final List<Map<String, Object?>> people;
  final List<Map<String, Object?>> risks;
  final List<Map<String, Object?>> decisions;
  final List<Map<String, Object?>> openWorkItems;
  final Map<String, Object?>? localRegistry;
  final Map<String, Object?>? latestLocalObservation;
  final Map<String, Object?>? githubRemote;

  const AtlasProjectBrief({
    required this.status,
    required this.description,
    required this.category,
    required this.desiredOutcome,
    required this.successCriteria,
    required this.scopeIncluded,
    required this.scopeExcluded,
    required this.outcomeSummary,
    required this.lessonsLearned,
    required this.tags,
    required this.people,
    required this.risks,
    required this.decisions,
    required this.openWorkItems,
    required this.localRegistry,
    required this.latestLocalObservation,
    required this.githubRemote,
  });

  Map<String, Object?> toJson() => {
    'status': status.toJson(),
    'description': description,
    'category': category,
    'desiredOutcome': desiredOutcome,
    'successCriteria': successCriteria,
    'scopeIncluded': scopeIncluded,
    'scopeExcluded': scopeExcluded,
    'outcomeSummary': outcomeSummary,
    'lessonsLearned': lessonsLearned,
    'tags': tags,
    'people': people,
    'risks': risks,
    'decisions': decisions,
    'openWorkItems': openWorkItems,
    'localRegistry': localRegistry,
    'latestLocalObservation': latestLocalObservation,
    'githubRemote': githubRemote,
  };
}

class AtlasProjectBootstrapContext {
  final String schema;
  final DateTime generatedAt;
  final AtlasProjectIdentity identity;
  final AtlasProjectBrief brief;
  final AtlasCapsuleStatus capsule;
  final AtlasProjectFreshnessSnapshot freshness;
  final List<Map<String, Object?>> pendingLlmTasks;
  final List<Map<String, Object?>> pendingAgentProposals;
  final String recommendedNextAction;
  final String confidence;
  final List<String> gaps;

  const AtlasProjectBootstrapContext({
    this.schema = 'atlas.project_bootstrap_context.v1',
    required this.generatedAt,
    required this.identity,
    required this.brief,
    required this.capsule,
    required this.freshness,
    required this.pendingLlmTasks,
    required this.pendingAgentProposals,
    required this.recommendedNextAction,
    required this.confidence,
    required this.gaps,
  });

  Map<String, Object?> toJson() => {
    'schema': schema,
    'generatedAt': generatedAt.toIso8601String(),
    'identity': identity.toJson(),
    'brief': brief.toJson(),
    'capsule': capsule.toJson(),
    'freshness': freshness.toJson(),
    'pendingLlmTasks': pendingLlmTasks,
    'pendingAgentProposals': pendingAgentProposals,
    'recommendedNextAction': recommendedNextAction,
    'confidence': confidence,
    'gaps': gaps,
  };
}

class AtlasProjectPlanningContext {
  final String schema;
  final DateTime generatedAt;
  final Map<String, Object?> project;
  final Map<String, Object?> currentAcceptedTruth;
  final Map<String, Object?> workload;
  final Map<String, Object?> safeConstraints;
  final Map<String, Object?> verification;
  final List<Map<String, Object?>> recentEvidence;
  final List<Map<String, Object?>> contextExcerpts;

  const AtlasProjectPlanningContext({
    this.schema = 'atlas.project_planning_context.v1',
    required this.generatedAt,
    required this.project,
    required this.currentAcceptedTruth,
    required this.workload,
    required this.safeConstraints,
    required this.verification,
    required this.recentEvidence,
    required this.contextExcerpts,
  });

  Map<String, Object?> toJson() => {
    'schema': schema,
    'generatedAt': generatedAt.toIso8601String(),
    'project': project,
    'currentAcceptedTruth': currentAcceptedTruth,
    'workload': workload,
    'safeConstraints': safeConstraints,
    'verification': verification,
    'recentEvidence': recentEvidence,
    'contextExcerpts': contextExcerpts,
  };
}

class AtlasLlmTaskBootstrapContext {
  final String schema;
  final DateTime generatedAt;
  final Map<String, Object?> task;
  final AtlasProjectBootstrapContext projectBootstrap;

  const AtlasLlmTaskBootstrapContext({
    this.schema = 'atlas.llm_task_bootstrap_context.v1',
    required this.generatedAt,
    required this.task,
    required this.projectBootstrap,
  });

  Map<String, Object?> toJson() => {
    'schema': schema,
    'generatedAt': generatedAt.toIso8601String(),
    'task': task,
    'projectBootstrap': projectBootstrap.toJson(),
  };
}

class AtlasProposalResult {
  final String proposalId;
  final String type;
  final String? projectId;
  final String title;
  final Map<String, Object?> payload;
  final List<String> validationErrors;
  final List<String> warnings;
  final DateTime createdAt;
  final String? draftId;

  const AtlasProposalResult({
    required this.proposalId,
    required this.type,
    required this.projectId,
    required this.title,
    required this.payload,
    required this.validationErrors,
    required this.warnings,
    required this.createdAt,
    required this.draftId,
  });

  bool get acceptedForReview => draftId != null && validationErrors.isEmpty;

  Map<String, Object?> toJson() => {
    'proposalId': proposalId,
    'type': type,
    'projectId': projectId,
    'title': title,
    'payload': payload,
    'validationErrors': validationErrors,
    'warnings': warnings,
    'createdAt': createdAt.toIso8601String(),
    'draftId': draftId,
    'acceptedForReview': acceptedForReview,
  };
}

class AtlasProposalDraft {
  final Draft draft;
  final String proposalId;
  final String type;
  final String? projectId;
  final Map<String, Object?> payload;
  final List<String> validationErrors;
  final List<String> warnings;
  final DateTime? createdAt;
  final String reviewStatus;
  final String? reviewMessage;
  final Map<String, Object?> envelope;

  const AtlasProposalDraft({
    required this.draft,
    required this.proposalId,
    required this.type,
    required this.projectId,
    required this.payload,
    required this.validationErrors,
    required this.warnings,
    required this.createdAt,
    required this.reviewStatus,
    required this.reviewMessage,
    required this.envelope,
  });

  bool get isPending => reviewStatus == AtlasAgentService.reviewStatusPending;
  bool get isApproved =>
      reviewStatus == AtlasAgentService.reviewStatusApproved || draft.accepted;
  bool get isRejected => reviewStatus == AtlasAgentService.reviewStatusRejected;

  factory AtlasProposalDraft.fromDraft(Draft draft) {
    final envelope = _decodeEnvelope(draft.inputJson);
    final createdAtRaw = envelope['createdAt'];
    final reviewStatus =
        _clean(envelope['reviewStatus']) ??
        (draft.accepted
            ? AtlasAgentService.reviewStatusApproved
            : AtlasAgentService.reviewStatusPending);
    return AtlasProposalDraft(
      draft: draft,
      proposalId: _clean(envelope['proposalId']) ?? draft.id,
      type: _clean(envelope['type']) ?? draft.kind,
      projectId: _clean(envelope['projectId']) ?? draft.projectId,
      payload: _objectMap(envelope['payload']),
      validationErrors: _stringList(envelope['validationErrors']),
      warnings: _stringList(envelope['warnings']),
      createdAt: createdAtRaw is String
          ? DateTime.tryParse(createdAtRaw)
          : null,
      reviewStatus: reviewStatus,
      reviewMessage: _clean(envelope['reviewMessage']),
      envelope: envelope,
    );
  }

  Map<String, Object?> toJson() => {
    'draftId': draft.id,
    'proposalId': proposalId,
    'type': type,
    'projectId': projectId,
    'title': draft.title,
    'payload': payload,
    'validationErrors': validationErrors,
    'warnings': warnings,
    'createdAt': createdAt?.toIso8601String(),
    'reviewStatus': reviewStatus,
    'reviewMessage': reviewMessage,
  };

  static Map<String, Object?> _decodeEnvelope(String? raw) {
    if (raw == null || raw.trim().isEmpty) return const {};
    try {
      final decoded = jsonDecode(raw);
      return _objectMap(decoded);
    } catch (_) {
      return const {};
    }
  }

  static Map<String, Object?> _objectMap(Object? value) {
    if (value is! Map) return const {};
    return value.map((key, value) => MapEntry('$key', value));
  }

  static List<String> _stringList(Object? value) {
    if (value is! Iterable) return const [];
    return value.map((item) => '$item').toList(growable: false);
  }

  static String? _clean(Object? value) {
    if (value == null) return null;
    final trimmed = '$value'.trim();
    return trimmed.isEmpty ? null : trimmed;
  }
}

class AtlasProposalApplyResult {
  final String draftId;
  final String proposalId;
  final String type;
  final String reviewStatus;
  final String message;
  final String? entityId;

  const AtlasProposalApplyResult({
    required this.draftId,
    required this.proposalId,
    required this.type,
    required this.reviewStatus,
    required this.message,
    required this.entityId,
  });

  Map<String, Object?> toJson() => {
    'draftId': draftId,
    'proposalId': proposalId,
    'type': type,
    'reviewStatus': reviewStatus,
    'message': message,
    'entityId': entityId,
  };
}

class AtlasLlmTaskTransitionException implements Exception {
  final String taskId;
  final LlmTaskTerminalResult result;

  const AtlasLlmTaskTransitionException({
    required this.taskId,
    required this.result,
  });

  String get code => switch (result.conflictReason) {
    LlmTaskLeaseConflictReason.wrongOwner ||
    LlmTaskLeaseConflictReason.expiredLease ||
    LlmTaskLeaseConflictReason.staleAttempt => 'llm_task_lease_conflict',
    LlmTaskLeaseConflictReason.idempotencyMismatch =>
      'llm_task_idempotency_conflict',
    LlmTaskLeaseConflictReason.invalidStatus => 'llm_task_transition_conflict',
    null when result.outcome == LlmTaskTerminalOutcome.notFound =>
      'llm_task_not_found',
    null => 'llm_task_transition_conflict',
  };

  Map<String, Object?> toJson() => {
    'code': code,
    'taskId': taskId,
    'reason': result.conflictReason?.name ?? result.outcome.name,
    'status': result.task?.status,
    'leasedBy': result.task?.leasedBy,
    'leaseAttempt': result.task?.attempts,
    'leaseExpiresAt': result.task?.leaseExpiresAt?.toIso8601String(),
  };

  @override
  String toString() =>
      'LLM task transition rejected for $taskId: '
      '${result.conflictReason?.name ?? result.outcome.name}.';
}

enum AtlasProposalConflictReason {
  missingBaseSnapshot,
  missingManifestBaseSnapshot,
  staleTask,
  staleTagSet,
  staleManifestTruth,
  staleProjectTagSet,
  invalidProjectTagSet,
  ambiguousManifestTag,
  unverifiableManifestReplay,
  taskNotFound,
  manifestProjectNotFound,
  invalidManifestTagInput,
  wrongProject,
  invalidReviewState,
}

class AtlasProposalConflict implements Exception {
  final String draftId;
  final String? workItemId;
  final AtlasProposalConflictReason reason;

  const AtlasProposalConflict({
    required this.draftId,
    required this.reason,
    this.workItemId,
  });

  String get code => switch (reason) {
    AtlasProposalConflictReason.missingBaseSnapshot =>
      'proposal_missing_base_snapshot',
    AtlasProposalConflictReason.missingManifestBaseSnapshot =>
      'proposal_missing_manifest_base_snapshot',
    AtlasProposalConflictReason.staleTask => 'proposal_stale_task',
    AtlasProposalConflictReason.staleTagSet => 'proposal_stale_tag_set',
    AtlasProposalConflictReason.staleManifestTruth =>
      'proposal_stale_manifest_truth',
    AtlasProposalConflictReason.staleProjectTagSet =>
      'proposal_stale_project_tag_set',
    AtlasProposalConflictReason.invalidProjectTagSet =>
      'proposal_invalid_project_tag_set',
    AtlasProposalConflictReason.ambiguousManifestTag =>
      'proposal_ambiguous_manifest_tag',
    AtlasProposalConflictReason.unverifiableManifestReplay =>
      'proposal_unverifiable_manifest_replay',
    AtlasProposalConflictReason.taskNotFound => 'proposal_task_not_found',
    AtlasProposalConflictReason.manifestProjectNotFound =>
      'proposal_manifest_project_not_found',
    AtlasProposalConflictReason.invalidManifestTagInput =>
      'proposal_invalid_manifest_tag_input',
    AtlasProposalConflictReason.wrongProject => 'proposal_wrong_project',
    AtlasProposalConflictReason.invalidReviewState =>
      'proposal_invalid_review_state',
  };

  Map<String, Object?> toJson() => {
    'code': code,
    'draftId': draftId,
    'workItemId': workItemId,
    'reason': reason.name,
  };

  @override
  String toString() =>
      'Proposal application rejected for $draftId: ${reason.name}.';
}

class AtlasAgentService {
  final AppState state;
  final Future<void> Function(String step)? _proposalApprovalStepHook;
  final DateTime Function() _now;

  AtlasAgentService(
    this.state, {
    Future<void> Function(String step)? proposalApprovalStepHook,
    DateTime Function()? now,
  }) : _proposalApprovalStepHook = proposalApprovalStepHook,
       _now = now ?? DateTime.now;

  static const String proposalDraftKind = 'atlas_agent_proposal';
  static const String handoffDraftKind = 'project_handoff';
  static const String reviewStatusPending = 'pending';
  static const String reviewStatusApproved = 'approved';
  static const String reviewStatusRejected = 'rejected';
  static const String _reviewStatusApplying = 'applying';

  static final Set<String> projectStatuses = Set.unmodifiable(
    project_meta.projectStatusValues,
  );

  static final Set<String> attentionProjectStatuses = Set.unmodifiable(
    project_meta.attentionProjectStatuses,
  );

  static const Set<String> projectPhases = {
    '',
    'idea',
    'design',
    'build',
    'test',
    'ship',
    'stabilize',
  };

  static const Set<String> priorities = {'low', 'normal', 'high', 'urgent'};

  static const Set<String> workItemStatuses = {
    'inbox',
    'next',
    'doing',
    'waiting',
    'done',
    'archived',
  };

  static const Set<String> llmTaskStatuses = {
    'pending',
    'leased',
    'completed',
    'failed',
    'cancelled',
  };

  static const Set<String> manifestFields = {
    'title',
    'owner',
    'status',
    'category',
    'description',
    'desiredOutcome',
    'successCriteria',
    'phase',
    'priority',
    'scopeIncluded',
    'scopeExcluded',
    'outcomeSummary',
    'lessonsLearned',
    'tags',
    'repo',
    'localPath',
    'people',
    'risks',
    'decisions',
  };

  static const Set<String> applyableManifestFields = {
    'title',
    'owner',
    'status',
    'category',
    'description',
    'desiredOutcome',
    'successCriteria',
    'phase',
    'priority',
    'scopeIncluded',
    'scopeExcluded',
    'outcomeSummary',
    'lessonsLearned',
  };

  Future<List<AtlasProjectStatus>> listProjects({
    bool includeArchived = true,
  }) async {
    final projects = await state.getVisibleProjects(
      includeArchived: includeArchived,
    );
    final rows = <AtlasProjectStatus>[];
    for (final project in projects) {
      rows.add(await _buildProjectStatus(project));
    }
    rows.sort((a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()));
    return rows;
  }

  Future<AtlasProjectStatus?> getProjectStatus(String projectId) async {
    final project = await _visibleProject(projectId);
    if (project == null) return null;
    return _buildProjectStatus(project);
  }

  Future<AtlasProjectBrief?> getProjectBrief(String projectId) async {
    final project = await _visibleProject(projectId);
    if (project == null) return null;

    final status = await _buildProjectStatus(project);
    final tags = await state.getTagsForProject(projectId);
    final people = await state.getProjectPeople(projectId);
    final risks = await state.getProjectRisks(projectId);
    final decisions = await state.getProjectDecisions(projectId);
    final items = await state.getWorkItemsForProject(projectId);
    final registry = await state.getProjectRegistryForAtlasProject(projectId);
    final observation = await state.getLatestLocalProjectObservation(projectId);
    final githubRemote = await state.getLatestProjectGitRemoteStatus(projectId);
    final openItems =
        items
            .where((item) => !{'done', 'archived'}.contains(item.status))
            .toList()
          ..sort((a, b) {
            final priority = _priorityRank(
              b.priority,
            ).compareTo(_priorityRank(a.priority));
            if (priority != 0) return priority;
            return b.updatedAt.compareTo(a.updatedAt);
          });

    return AtlasProjectBrief(
      status: status,
      description: _clean(project.description),
      category: _clean(project.category),
      desiredOutcome: _clean(project.desiredOutcome),
      successCriteria: _clean(project.successCriteria),
      scopeIncluded: _clean(project.scopeIncluded),
      scopeExcluded: _clean(project.scopeExcluded),
      outcomeSummary: _clean(project.outcomeSummary),
      lessonsLearned: _clean(project.lessonsLearned),
      tags: tags.map(_tagToJson).toList(),
      people: people.map(_personToJson).toList(),
      risks: risks.map(_riskToJson).toList(),
      decisions: decisions.map(_decisionToJson).toList(),
      openWorkItems: openItems.map(_workItemToJson).toList(),
      localRegistry: registry == null ? null : _registryToJson(registry),
      latestLocalObservation: observation == null
          ? null
          : _observationToJson(observation),
      githubRemote: githubRemote?.toJson(),
    );
  }

  Future<AtlasProjectIdentity?> getProjectIdentity(String projectId) async {
    final project = await _visibleProject(projectId);
    if (project == null) return null;
    final registry = await state.getProjectRegistryForAtlasProject(projectId);
    final githubRemote = await state.getLatestProjectGitRemoteStatus(projectId);
    return const ProjectIdentityResolver().resolveIdentity(
      projectId: project.id,
      title: project.title,
      status: project.status,
      localRegistry: registry == null ? null : _registryToJson(registry),
      localPath: registry?.localPath,
      repoRoot: registry?.gitRoot ?? registry?.localPath,
      githubRemote: githubRemote?.toJson(),
    );
  }

  Future<AtlasCapsuleStatus?> getProjectCapsuleStatus(String projectId) async {
    final project = await _visibleProject(projectId);
    if (project == null) return null;
    final registry = await state.getProjectRegistryForAtlasProject(projectId);
    return const ProjectIdentityResolver().resolveCapsuleStatus(
      projectId: projectId,
      localPath: registry?.localPath,
      sourceRevision: registry?.updatedAt.toIso8601String(),
    );
  }

  Future<AtlasProjectBootstrapContext?> getProjectBootstrapContext(
    String projectId,
  ) async {
    final project = await _visibleProject(projectId);
    if (project == null) return null;
    final brief = await getProjectBrief(projectId);
    final identity = await getProjectIdentity(projectId);
    final capsule = await getProjectCapsuleStatus(projectId);
    if (brief == null || identity == null || capsule == null) return null;
    final freshness = await _buildProjectFreshness(project, capsule: capsule);

    final pendingTasks = await listLlmTasks(
      projectId: projectId,
      status: 'pending',
      limit: 25,
    );
    final pendingProposals = (await listRecentAgentProposalReviews(limit: 25))
        .where(
          (proposal) => proposal.projectId == projectId && proposal.isPending,
        )
        .map((proposal) => proposal.toJson())
        .toList(growable: false);
    final gaps = {
      ...identity.issues,
      if (brief.localRegistry == null) 'Project has no linked local registry.',
      if (pendingTasks.isEmpty)
        'No pending LLM task is queued for this project.',
      ...capsule.errors,
    }.toList(growable: false);
    final recommendedNextAction = pendingTasks.isNotEmpty
        ? 'Claim next pending LLM task: ${pendingTasks.first.title}.'
        : capsule.errors.isNotEmpty
        ? 'Resolve capsule visibility errors before agent startup.'
        : 'Review project brief and create or claim the next work order.';
    final confidence = capsule.errors.isNotEmpty
        ? 'low'
        : capsule.warnings.isNotEmpty || gaps.isNotEmpty
        ? 'medium'
        : 'high';

    return AtlasProjectBootstrapContext(
      generatedAt: DateTime.now(),
      identity: identity,
      brief: brief,
      capsule: capsule,
      freshness: freshness,
      pendingLlmTasks: pendingTasks
          .map((task) => task.toJson())
          .toList(growable: false),
      pendingAgentProposals: pendingProposals,
      recommendedNextAction: recommendedNextAction,
      confidence: confidence,
      gaps: gaps,
    );
  }

  Future<AtlasProjectPlanningContext?> getProjectPlanningContext(
    String projectId,
  ) async {
    final project = await _visibleProject(projectId);
    if (project == null) return null;
    final workload = await projectWorkload(projectId, suggestionLimit: 5);
    final capsule = await getProjectCapsuleStatus(projectId);
    final freshness = await _buildProjectFreshness(project, capsule: capsule);
    final status = await _buildProjectStatus(
      project,
      freshnessOverride: freshness,
    );
    final validation = capsule?.toJson()['validation'];
    final observation = await state.getLatestLocalProjectObservation(projectId);
    final inProgress = workload.cards
        .where((card) => card.boardGroup == 'in_progress')
        .toList(growable: false);

    return AtlasProjectPlanningContext(
      generatedAt: DateTime.now(),
      project: {
        'projectId': status.id,
        'title': status.title,
        'category': status.category,
        'status': status.status,
        'phase': status.phase,
        'priority': status.priority,
        'needsAttention': status.needsAttention,
        'freshness': _planningFreshnessDigest(freshness),
        'attentionReasons': freshness.attentionReasons,
      },
      currentAcceptedTruth: {
        'acceptedVersion': _planningSafeString(
          capsule?.projectManifest?['version'],
        ),
        'currentActiveTask': _firstCardTitle(inProgress),
        'workInProgressCount': inProgress.length,
        'latestAcceptedCheckpoint': _latestAcceptedCheckpoint(capsule),
        'currentBranchOrPhase': status.phase,
        'knownDirtyTreeState': {
          'available': observation != null,
          'dirtyCount': observation?.dirtyCount,
        },
        'latestVerificationStatus': _verificationStatus(validation),
        'freshnessStatus': freshness.status,
        'freshnessReasons': freshness.staleReasons,
        'actionRequiredBeforePlanning': freshness.actionRequiredBeforePlanning,
        'blockedOrDeferredItems': workload.cards
            .where((card) => card.blocksProgress)
            .take(5)
            .map((card) => _planningCardDigest(card, now: workload.generatedAt))
            .toList(growable: false),
      },
      workload: {
        'counts': workload.toJson()['counts'],
        'readyItems': workload.suggestedNextItems
            .take(5)
            .map((card) => _planningCardDigest(card, now: workload.generatedAt))
            .toList(growable: false),
        'blockedItems': workload.cards
            .where((card) => card.blocksProgress)
            .take(5)
            .map((card) => _planningCardDigest(card, now: workload.generatedAt))
            .toList(growable: false),
        'reviewNeededItems': workload.reviewNeededItems
            .take(5)
            .map((card) => _planningCardDigest(card, now: workload.generatedAt))
            .toList(growable: false),
        'revalidationItems': workload.revalidationItems
            .take(5)
            .map((card) => _planningCardDigest(card, now: workload.generatedAt))
            .toList(growable: false),
        'planningCandidateItems': workload.planningCandidateItems
            .take(5)
            .map((card) => _planningCardDigest(card, now: workload.generatedAt))
            .toList(growable: false),
      },
      safeConstraints: safePlanningConstraints(),
      verification: planningVerification(validation, workload),
      recentEvidence: _planningRecentEvidence(
        status: status,
        capsule: capsule,
        observation: observation,
        freshness: freshness,
      ),
      contextExcerpts: _planningContextExcerpts(project, capsule),
    );
  }

  Future<List<AtlasProjectStatus>> getStaleProjects() async =>
      (await listProjects())
          .where((project) => project.needsAttention)
          .toList();

  Future<WorkloadSnapshot> workloadSnapshot({
    WorkloadFilters filters = const WorkloadFilters(),
    int suggestionLimit = 5,
  }) async {
    final projectId = cleanWorkloadText(filters.projectId);
    if (projectId != null && await _visibleProject(projectId) == null) {
      throw WorkloadArgumentException(
        field: 'projectId',
        receivedValue: filters.projectId,
        allowedValues: const ['visible project id'],
      );
    }
    return state.getWorkloadSnapshot(
      filters: filters,
      suggestionLimit: suggestionLimit,
    );
  }

  Future<WorkloadSnapshot> projectWorkload(
    String projectId, {
    WorkloadFilters filters = const WorkloadFilters(),
    int suggestionLimit = 5,
  }) async {
    final project = await _visibleProject(projectId);
    if (project == null) {
      throw WorkloadArgumentException(
        field: 'projectId',
        receivedValue: projectId,
        allowedValues: const ['visible project id'],
      );
    }
    return state.getWorkloadSnapshot(
      filters: filters.copyWith(projectId: project.id),
      now: _now(),
      suggestionLimit: suggestionLimit,
    );
  }

  Future<List<Map<String, Object?>>> suggestNextWork({
    String? projectId,
    int limit = 5,
  }) async {
    if (limit < 1 || limit > 50) {
      throw WorkloadArgumentException(
        field: 'limit',
        receivedValue: limit,
        allowedValues: const ['integer from 1 through 50'],
      );
    }
    final cleanProjectId = _clean(projectId);
    final filters = cleanProjectId == null
        ? const WorkloadFilters()
        : WorkloadFilters(projectId: cleanProjectId);
    if (cleanProjectId != null &&
        await _visibleProject(cleanProjectId) == null) {
      throw WorkloadArgumentException(
        field: 'projectId',
        receivedValue: cleanProjectId,
        allowedValues: const ['visible project id'],
      );
    }
    final snapshot = await state.getWorkloadSnapshot(
      filters: filters,
      suggestionLimit: limit,
    );
    return snapshot.suggestedNextItems
        .take(limit)
        .map((card) => card.toJson(now: snapshot.generatedAt))
        .toList(growable: false);
  }

  Future<Map<String, Object?>> workItemContextBundle(String workItemId) =>
      state.getWorkItemContextBundle(workItemId);

  Future<LocalProjectBatchRefreshResult> refreshLinkedLocalProjects({
    bool includeSourceDocuments = true,
  }) => state.refreshLinkedLocalProjects(
    includeSourceDocuments: includeSourceDocuments,
  );

  Future<ProjectEnrichmentRunResult> runProjectEnrichment({
    bool refreshLinkedProjects = true,
    bool includeSourceDocuments = true,
    bool refreshSummaries = false,
  }) => state.runProjectEnrichment(
    refreshLinkedProjects: refreshLinkedProjects,
    includeSourceDocuments: includeSourceDocuments,
    refreshSummaries: refreshSummaries,
    betweenProjects: Duration.zero,
  );

  Future<List<ProjectEnrichmentRun>> listProjectEnrichmentRuns({
    int limit = 20,
  }) => state.getProjectEnrichmentRuns(limit: limit);

  Future<Map<String, Object?>?> getProjectEnrichmentRun(String runId) async {
    final run = await state.getProjectEnrichmentRun(runId);
    if (run == null) return null;
    final findings = await state.getProjectEnrichmentFindingsForRun(runId);
    final steps = await state.getProjectEnrichmentStepsForRun(runId);
    final proposals = await state.getProjectEnrichmentProposalsForRun(runId);
    return {
      'run': run.toJson(),
      'findings': findings.map((finding) => finding.toJson()).toList(),
      'steps': steps.map((step) => step.toJson()).toList(),
      'proposals': proposals.map((proposal) => proposal.toJson()).toList(),
    };
  }

  Future<LocalProjectRefreshPreview> previewLocalRefresh(String projectId) =>
      state.previewLocalProjectRefresh(projectId);

  Future<ProjectReconciliationPreview> previewProjectReconciliation(
    String projectId,
  ) async {
    final errors = <String>[];
    await _validateProject(projectId, errors);
    if (errors.isNotEmpty) throw StateError(errors.join(' '));
    return state.previewProjectReconciliation(projectId);
  }

  Future<LocalGitVisibilityReport> inspectGitVisibility(String projectId) =>
      state.inspectLocalGitVisibility(projectId);

  Future<ProjectGitRemoteStatus?> getGithubRemoteStatus(String projectId) =>
      state.getLatestProjectGitRemoteStatus(projectId);

  Future<ProjectGitRemoteStatus> refreshGithubRemoteStatus(String projectId) =>
      state.refreshProjectGithubRemoteMetadata(projectId);

  Future<LlmTaskQueueItem> enqueueLlmTask({
    required String projectId,
    String? workItemId,
    required String title,
    required String objective,
    String priority = 'normal',
    Map<String, Object?> context = const {},
    String createdBy = 'mcp',
  }) async {
    final errors = <String>[];
    await _validateProject(projectId, errors);
    final cleanTitle = _clean(title);
    final cleanObjective = _clean(objective);
    final cleanPriority = _clean(priority) ?? 'normal';
    if (cleanTitle == null) errors.add('LLM task title is required.');
    if (cleanObjective == null) errors.add('LLM task objective is required.');
    if (!priorities.contains(cleanPriority)) {
      errors.add('Unsupported priority: $cleanPriority.');
    }
    if (workItemId != null && workItemId.trim().isNotEmpty) {
      final item = await state.getWorkItem(workItemId);
      final owningProject = await state.getProjectForWorkItem(workItemId);
      if (item == null || owningProject?.id != projectId) {
        errors.add('Work item is not part of project $projectId: $workItemId.');
      }
    }
    if (errors.isNotEmpty) throw StateError(errors.join(' '));
    final taskId = await state.enqueueLlmTask(
      projectId: projectId,
      workItemId: _clean(workItemId),
      title: cleanTitle!,
      objective: cleanObjective!,
      priority: cleanPriority,
      context: context,
      createdBy: _clean(createdBy) ?? 'mcp',
    );
    final task = await state.getLlmTask(taskId);
    if (task == null) throw StateError('LLM task was not saved: $taskId');
    return task;
  }

  Future<List<LlmTaskQueueItem>> listLlmTasks({
    String? projectId,
    String? status,
    int limit = 50,
  }) async {
    final cleanStatus = _clean(status);
    if (cleanStatus != null && !llmTaskStatuses.contains(cleanStatus)) {
      throw StateError('Unsupported LLM task status: $cleanStatus.');
    }
    if (projectId != null && projectId.trim().isNotEmpty) {
      final project = await _visibleProject(projectId);
      if (project == null) {
        throw StateError('Project not found or not visible: $projectId.');
      }
    }
    return state.getLlmTasks(
      projectId: _clean(projectId),
      status: cleanStatus,
      limit: limit,
    );
  }

  Future<LlmTaskQueueItem?> getLlmTask(String taskId) =>
      state.getLlmTask(taskId);

  Future<Map<String, Object?>?> getLlmTaskDetail(String taskId) async {
    final task = await state.getLlmTask(taskId);
    if (task == null) return null;
    final media = await state.getMediaForLlmTask(taskId);
    return {
      ...task.toJson(),
      'media': media.map(_mediaToJson).toList(growable: false),
    };
  }

  Future<AtlasLlmTaskBootstrapContext> getLlmTaskBootstrap(
    String taskId, {
    String? projectId,
  }) async {
    final cleanTaskId = _clean(taskId);
    if (cleanTaskId == null) throw StateError('Task ID is required.');
    final task = await state.getLlmTask(cleanTaskId);
    if (task == null) throw StateError('LLM task not found: $cleanTaskId');
    final expectedProjectId = _clean(projectId);
    if (expectedProjectId != null && task.projectId != expectedProjectId) {
      throw StateError(
        'LLM task $cleanTaskId belongs to ${task.projectId}, not $expectedProjectId.',
      );
    }
    if (task.status == 'completed' || task.status == 'cancelled') {
      throw StateError(
        'LLM task $cleanTaskId is ${task.status}; bootstrap is only available for pending, leased, or failed tasks.',
      );
    }
    final taskDetail = await getLlmTaskDetail(cleanTaskId);
    if (taskDetail == null) {
      throw StateError('LLM task detail not found: $cleanTaskId');
    }
    final projectBootstrap = await getProjectBootstrapContext(task.projectId);
    if (projectBootstrap == null) {
      throw StateError(
        'Project bootstrap context not available for ${task.projectId}.',
      );
    }
    return AtlasLlmTaskBootstrapContext(
      generatedAt: DateTime.now(),
      task: taskDetail,
      projectBootstrap: projectBootstrap,
    );
  }

  Future<LlmTaskQueueItem> updateLlmTask({
    required String taskId,
    required String projectId,
    String? workItemId,
    required String title,
    required String objective,
    String priority = 'normal',
    Map<String, Object?> context = const {},
  }) async {
    final task = await state.getLlmTask(taskId);
    if (task == null) throw StateError('LLM task not found: $taskId');
    if (task.status == 'completed') {
      throw StateError('Completed LLM tasks cannot be edited.');
    }
    final errors = <String>[];
    final cleanProjectId = _clean(projectId);
    if (cleanProjectId == null) {
      errors.add('Project ID is required.');
    } else {
      await _validateProject(cleanProjectId, errors);
    }
    final cleanTitle = _clean(title);
    final cleanObjective = _clean(objective);
    final cleanPriority = _clean(priority) ?? 'normal';
    if (cleanTitle == null) errors.add('LLM task title is required.');
    if (cleanObjective == null) errors.add('LLM task objective is required.');
    if (!priorities.contains(cleanPriority)) {
      errors.add('Unsupported priority: $cleanPriority.');
    }
    final cleanWorkItemId = _clean(workItemId);
    if (cleanWorkItemId != null && cleanProjectId != null) {
      final item = await state.getWorkItem(cleanWorkItemId);
      final owningProject = await state.getProjectForWorkItem(cleanWorkItemId);
      if (item == null || owningProject?.id != cleanProjectId) {
        errors.add(
          'Work item is not part of project $cleanProjectId: $cleanWorkItemId.',
        );
      }
    }
    if (errors.isNotEmpty) throw StateError(errors.join(' '));
    return state.updateLlmTask(
      taskId: taskId,
      projectId: cleanProjectId!,
      workItemId: cleanWorkItemId,
      title: cleanTitle!,
      objective: cleanObjective!,
      priority: cleanPriority,
      context: context,
    );
  }

  Future<LlmTaskQueueItem?> claimLlmTask({
    String? taskId,
    required String workerId,
    int leaseMinutes = 60,
  }) {
    final worker = _clean(workerId);
    if (worker == null) throw StateError('Worker ID is required.');
    return state.claimLlmTask(
      taskId: _clean(taskId),
      leasedBy: worker,
      leaseDuration: Duration(minutes: leaseMinutes <= 0 ? 60 : leaseMinutes),
    );
  }

  Future<LlmTaskQueueItem> completeLlmTask({
    required String taskId,
    required String workerId,
    required int leaseAttempt,
    required Map<String, Object?> result,
    String? proposalTitle,
    String? proposalBody,
  }) async {
    final task = await state.getLlmTask(taskId);
    if (task == null) throw StateError('LLM task not found: $taskId');
    final worker = _clean(workerId);
    if (worker == null) throw StateError('Worker ID is required.');
    if (leaseAttempt <= 0) throw StateError('Lease attempt is required.');

    LlmTaskCompletionDraftPayload? handoffDraft;
    Map<String, Object?>? proposalEnvelope;
    final body = _clean(proposalBody);
    if (body != null) {
      final project = await state.getProjectFull(task.projectId);
      if (project == null) {
        throw StateError('Project not found: ${task.projectId}');
      }
      final taskAttemptKey = '${task.id}:$leaseAttempt';
      final digest = sha256.convert(utf8.encode(taskAttemptKey)).toString();
      final payload = <String, Object?>{
        'title': _clean(proposalTitle) ?? 'LLM result: ${task.title}',
        'body': body,
      };
      final draftTitle = 'Handoff for queued task: ${task.title}';
      proposalEnvelope = <String, Object?>{
        'schema': 'atlas.agent.proposal.v1',
        'proposalId': 'proposal_llm_$digest',
        'type': 'handoff_record',
        'projectId': task.projectId,
        'taskAttemptKey': taskAttemptKey,
        'payload': payload,
        'validationErrors': const <String>[],
        'warnings': const <String>[],
        'createdAt': (task.leasedAt ?? task.updatedAt).toIso8601String(),
      };
      handoffDraft = LlmTaskCompletionDraftPayload(
        id: 'llm_completion_$digest',
        kind: proposalDraftKind,
        title: draftTitle,
        body: _proposalBody('handoff_record', draftTitle, payload, const []),
        inputJson: jsonEncode(proposalEnvelope),
        projectId: task.projectId,
      );
    }

    final transition = await state.completeLlmTask(
      taskId: taskId,
      workerId: worker,
      leaseAttempt: leaseAttempt,
      result: result,
      handoffDraft: handoffDraft,
    );
    final completed = _terminalTaskOrThrow(taskId, transition);
    if (transition.applied && proposalEnvelope != null) {
      await state.db.logEvent(
        area: 'agent',
        action: 'propose_handoff_record',
        entityType: 'project',
        entityId: task.projectId,
        inputJson: jsonEncode(proposalEnvelope),
      );
    }
    return completed;
  }

  Future<LlmTaskQueueItem> failLlmTask({
    required String taskId,
    required String workerId,
    required int leaseAttempt,
    required String error,
    Map<String, Object?> result = const {},
  }) async {
    final worker = _clean(workerId);
    if (worker == null) throw StateError('Worker ID is required.');
    if (leaseAttempt <= 0) throw StateError('Lease attempt is required.');
    final cleanError = _clean(error);
    if (cleanError == null) throw StateError('Failure reason is required.');
    final transition = await state.failLlmTask(
      taskId: taskId,
      workerId: worker,
      leaseAttempt: leaseAttempt,
      error: cleanError,
      result: result,
    );
    return _terminalTaskOrThrow(taskId, transition);
  }

  LlmTaskQueueItem _terminalTaskOrThrow(
    String taskId,
    LlmTaskTerminalResult result,
  ) {
    final task = result.task;
    if ((result.applied || result.idempotentReplay) && task != null) {
      return task;
    }
    throw AtlasLlmTaskTransitionException(taskId: taskId, result: result);
  }

  Future<LlmTaskQueueItem> cancelLlmTask({
    required String taskId,
    String? reason,
  }) async {
    final task = await state.getLlmTask(taskId);
    if (task == null) throw StateError('LLM task not found: $taskId');
    if (task.status == 'completed') {
      throw StateError('Completed LLM tasks cannot be cancelled.');
    }
    return state.cancelLlmTask(taskId, reason: _clean(reason));
  }

  Future<LlmTaskQueueItem> requeueLlmTask({required String taskId}) async {
    final task = await state.getLlmTask(taskId);
    if (task == null) throw StateError('LLM task not found: $taskId');
    if (!{'failed', 'cancelled'}.contains(task.status)) {
      throw StateError('Only failed or cancelled LLM tasks can be requeued.');
    }
    return state.requeueLlmTask(taskId);
  }

  Future<List<Draft>> listRecentAgentProposals({int limit = 50}) async {
    final drafts = await state.getDrafts();
    return drafts
        .where((draft) => draft.kind == proposalDraftKind)
        .take(limit)
        .toList();
  }

  Future<List<AtlasProposalDraft>> listRecentAgentProposalReviews({
    int limit = 50,
  }) async => (await listRecentAgentProposals(
    limit: limit,
  )).map(AtlasProposalDraft.fromDraft).toList();

  Future<AtlasProposalDraft?> getAgentProposalReview(String draftId) async {
    final draft = await state.getDraft(draftId);
    if (draft == null || draft.kind != proposalDraftKind) return null;
    return AtlasProposalDraft.fromDraft(draft);
  }

  Future<AtlasProposalApplyResult> approveAgentProposal(String draftId) async {
    final draft = await _loadProposalDraft(draftId);
    final proposal = AtlasProposalDraft.fromDraft(draft);
    if (proposal.isApproved) {
      return _approvedProposalReplay(proposal);
    }
    if (proposal.isRejected) {
      throw AtlasProposalConflict(
        draftId: draft.id,
        reason: AtlasProposalConflictReason.invalidReviewState,
      );
    }
    if (!proposal.isPending) {
      throw AtlasProposalConflict(
        draftId: draft.id,
        reason: AtlasProposalConflictReason.invalidReviewState,
      );
    }
    if (proposal.validationErrors.isNotEmpty) {
      throw StateError(
        'Proposal has validation errors: ${proposal.validationErrors.join('; ')}',
      );
    }

    final result = await state.db.transaction(() async {
      if (!await _tryClaimProposalDraft(draft, proposal)) {
        final current = AtlasProposalDraft.fromDraft(
          await _loadProposalDraft(draft.id),
        );
        if (current.isApproved) return _approvedProposalReplay(current);
        throw AtlasProposalConflict(
          draftId: draft.id,
          reason: AtlasProposalConflictReason.invalidReviewState,
        );
      }

      final entityId = await _applyProposal(proposal);
      await _proposalApprovalStepHook?.call('after-proposal-side-effect');
      final message = _approvalMessage(proposal, entityId);
      await _markProposalReviewed(
        draft: draft,
        proposal: proposal,
        status: reviewStatusApproved,
        accepted: true,
        message: message,
        entityId: entityId,
      );
      await _proposalApprovalStepHook?.call('after-proposal-review');
      return AtlasProposalApplyResult(
        draftId: draft.id,
        proposalId: proposal.proposalId,
        type: proposal.type,
        reviewStatus: reviewStatusApproved,
        message: message,
        entityId: entityId,
      );
    });
    state.notifyAgentProposalChanged();
    return result;
  }

  Future<AtlasProposalApplyResult> rejectAgentProposal(
    String draftId, {
    String? reason,
  }) async {
    final draft = await _loadProposalDraft(draftId);
    final proposal = AtlasProposalDraft.fromDraft(draft);
    if (proposal.isApproved) {
      throw AtlasProposalConflict(
        draftId: draft.id,
        reason: AtlasProposalConflictReason.invalidReviewState,
      );
    }
    if (proposal.isRejected) {
      return _rejectedProposalReplay(proposal);
    }
    if (!proposal.isPending) {
      throw AtlasProposalConflict(
        draftId: draft.id,
        reason: AtlasProposalConflictReason.invalidReviewState,
      );
    }
    final message = _clean(reason) ?? 'Rejected by reviewer.';
    final result = await state.db.transaction(() async {
      if (!await _tryClaimProposalDraft(draft, proposal)) {
        final current = AtlasProposalDraft.fromDraft(
          await _loadProposalDraft(draft.id),
        );
        if (current.isRejected) return _rejectedProposalReplay(current);
        throw AtlasProposalConflict(
          draftId: draft.id,
          reason: AtlasProposalConflictReason.invalidReviewState,
        );
      }
      final acceptedTruthRevision = await _acceptedTruthRevisionForProposal(
        proposal,
      );
      if (acceptedTruthRevision != null) {
        if (proposal.type == 'manifest_update') {
          throw AtlasProposalConflict(
            draftId: draft.id,
            reason: AtlasProposalConflictReason.unverifiableManifestReplay,
          );
        }
        throw StateError(
          'This proposal already changed accepted project truth in revision '
          '${acceptedTruthRevision.revisionNumber}. Approve it to recover the '
          'review record; it can no longer be rejected.',
        );
      }
      await _markProposalReviewed(
        draft: draft,
        proposal: proposal,
        status: reviewStatusRejected,
        accepted: false,
        message: message,
        entityId: proposal.projectId,
      );
      return AtlasProposalApplyResult(
        draftId: draft.id,
        proposalId: proposal.proposalId,
        type: proposal.type,
        reviewStatus: reviewStatusRejected,
        message: message,
        entityId: proposal.projectId,
      );
    });
    state.notifyAgentProposalChanged();
    return result;
  }

  Future<AtlasProposalResult> proposeStatusChange({
    required String projectId,
    required String status,
    String? reason,
  }) async {
    final errors = <String>[];
    final project = await _validateProject(projectId, errors);
    final cleanStatus = _clean(status);
    if (cleanStatus == null || !projectStatuses.contains(cleanStatus)) {
      errors.add('Unsupported project status: $status.');
    }
    final truthRevisionId = project == null
        ? null
        : (await state.getProjectCapsuleTruth(project.id))?.revisionId;
    if (project != null && truthRevisionId == null) {
      errors.add('Accepted project truth could not be loaded.');
    }
    return _saveProposal(
      type: 'status_change',
      project: project,
      title: project == null
          ? 'Project status change'
          : 'Set ${project.title} to $cleanStatus',
      payload: {
        'status': cleanStatus,
        'reason': _clean(reason),
        'baseTruthRevisionId': truthRevisionId,
      },
      validationErrors: errors,
    );
  }

  Future<AtlasProposalResult> proposeTaskUpdate({
    required String projectId,
    String? workItemId,
    required String title,
    String? description,
    String status = 'next',
    String priority = 'normal',
    DateTime? dueAt,
    String? blockedReason,
    Iterable<String>? tagNames,
  }) async {
    final errors = <String>[];
    final warnings = <String>[];
    final project = await _validateProject(projectId, errors);
    final cleanTitle = _clean(title);
    final cleanWorkItemId = _clean(workItemId);
    final cleanStatus = _clean(status) ?? 'next';
    final cleanPriority = _clean(priority) ?? 'normal';
    Map<String, Object?>? baseTaskSnapshot;

    if (cleanTitle == null) {
      errors.add('Task title is required.');
    }
    if (!workItemStatuses.contains(cleanStatus)) {
      errors.add('Unsupported work item status: $status.');
    }
    if (!priorities.contains(cleanPriority)) {
      errors.add('Unsupported priority: $priority.');
    }
    if (cleanWorkItemId != null) {
      final item = await state.getWorkItem(cleanWorkItemId);
      if (item == null) {
        errors.add('Work item not found: $cleanWorkItemId.');
      } else {
        final ownerProject = await state.getProjectForWorkItem(cleanWorkItemId);
        if (ownerProject?.id != projectId) {
          errors.add('Work item does not belong to project $projectId.');
        } else {
          baseTaskSnapshot = await _taskProposalBaseSnapshot(item, projectId);
        }
      }
    } else {
      warnings.add('This proposal creates a new project task if approved.');
    }

    return _saveProposal(
      type: 'task_update',
      project: project,
      title: project == null
          ? 'Task update'
          : '${cleanWorkItemId == null ? 'Create' : 'Update'} task for ${project.title}',
      payload: {
        'workItemId': cleanWorkItemId,
        'title': cleanTitle,
        'description': _clean(description),
        'status': cleanStatus,
        'priority': cleanPriority,
        'dueAt': dueAt?.toIso8601String(),
        'blockedReason': _clean(blockedReason),
        'tagNamesSpecified': tagNames != null,
        if (tagNames != null) 'tagNames': _cleanList(tagNames),
        'baseTaskSnapshot': ?baseTaskSnapshot,
      },
      validationErrors: errors,
      warnings: warnings,
    );
  }

  Future<AtlasProposalResult> proposeManifestUpdate({
    required String projectId,
    required Map<String, Object?> fields,
    String? reason,
  }) async {
    final errors = <String>[];
    final project = await _validateProject(projectId, errors);
    final cleanFields = <String, Object?>{};
    for (final entry in fields.entries) {
      if (!manifestFields.contains(entry.key)) {
        errors.add('Unsupported manifest field: ${entry.key}.');
      } else if (entry.key == 'tags') {
        final tagNames = _parseManifestTagNames(entry.value);
        if (tagNames == null) {
          errors.add(
            'Manifest tags must be an array of unique, nonblank strings.',
          );
        } else {
          cleanFields[entry.key] = tagNames;
        }
      } else {
        cleanFields[entry.key] = entry.value;
      }
    }
    if (cleanFields.isEmpty) {
      errors.add('At least one manifest field is required.');
    }
    final title = _clean(cleanFields['title'] as String?);
    if (cleanFields.containsKey('title') && title == null) {
      errors.add('Project title cannot be blank.');
    }
    final status = _clean(cleanFields['status'] as String?);
    if (status != null && !projectStatuses.contains(status)) {
      errors.add('Unsupported project status: $status.');
    }
    final phase = _clean(cleanFields['phase'] as String?);
    if (phase != null && !projectPhases.contains(phase)) {
      errors.add('Unsupported project phase: $phase.');
    }
    final priority = _clean(cleanFields['priority'] as String?);
    if (priority != null && !priorities.contains(priority)) {
      errors.add('Unsupported priority: $priority.');
    }
    final baseManifestSnapshot = project == null
        ? null
        : await _manifestProposalBaseSnapshot(project.id);
    if (project != null && baseManifestSnapshot == null) {
      errors.add('Accepted project manifest state could not be loaded.');
    }

    return _saveProposal(
      type: 'manifest_update',
      project: project,
      title: project == null
          ? 'Project manifest update'
          : 'Update manifest for ${project.title}',
      payload: {
        'fields': cleanFields,
        'reason': _clean(reason),
        'baseTruthRevisionId': baseManifestSnapshot?['truthRevisionId'],
        'baseManifestSnapshot': baseManifestSnapshot,
      },
      validationErrors: errors,
    );
  }

  Future<AtlasProposalResult> recordValidationRun({
    required String projectId,
    required String command,
    required bool passed,
    int? exitCode,
    String? summary,
    String? logExcerpt,
  }) async {
    final errors = <String>[];
    final project = await _validateProject(projectId, errors);
    if (_clean(command) == null) {
      errors.add('Validation command is required.');
    }
    return _saveProposal(
      type: 'validation_run',
      project: project,
      title: project == null
          ? 'Validation run'
          : 'Record validation for ${project.title}',
      payload: {
        'command': _clean(command),
        'passed': passed,
        'exitCode': exitCode,
        'summary': _clean(summary),
        'logExcerpt': _clean(logExcerpt),
      },
      validationErrors: errors,
    );
  }

  Future<AtlasProposalResult> recordHandoff({
    required String projectId,
    required String title,
    required String body,
  }) async {
    final errors = <String>[];
    final project = await _validateProject(projectId, errors);
    if (_clean(title) == null) {
      errors.add('Handoff title is required.');
    }
    if (_clean(body) == null) {
      errors.add('Handoff body is required.');
    }
    return _saveProposal(
      type: 'handoff_record',
      project: project,
      title: project == null
          ? 'Project handoff'
          : 'Handoff for ${project.title}',
      payload: {'title': _clean(title), 'body': _clean(body)},
      validationErrors: errors,
    );
  }

  Future<AtlasProposalResult> proposeCloseout({
    required String projectId,
    String? runId,
    String? runState,
    required String summary,
    Map<String, Object?> scope = const {},
    Iterable<String> changedFiles = const [],
    Iterable<Map<String, Object?>> validation = const [],
    Map<String, Object?> capsuleDoctor = const {},
    Iterable<String> packetPaths = const [],
    Map<String, Object?> gitState = const {},
    String? commitRecommendation,
    Iterable<String> risks = const [],
    Iterable<String> overrides = const [],
    String? nextAction,
  }) async {
    final errors = <String>[];
    final warnings = <String>[];
    final project = await _validateProject(projectId, errors);
    final cleanSummary = _clean(summary);
    if (cleanSummary == null) {
      errors.add('Closeout summary is required.');
    }
    final cleanValidation = validation
        .map((entry) => Map<String, Object?>.from(entry))
        .toList(growable: false);
    if (cleanValidation.isEmpty) {
      warnings.add('No validation evidence was included.');
    }
    final cleanRunId = _clean(runId);
    if (cleanRunId == null) {
      warnings.add('No run ID was included.');
    }

    return _saveProposal(
      type: 'closeout_record',
      project: project,
      title: project == null
          ? 'Agent closeout'
          : 'Agent closeout for ${project.title}',
      payload: {
        'runId': cleanRunId,
        'runState': _clean(runState),
        'summary': cleanSummary,
        'scope': Map<String, Object?>.from(scope),
        'changedFiles': _cleanList(changedFiles),
        'validation': cleanValidation,
        'capsuleDoctor': Map<String, Object?>.from(capsuleDoctor),
        'packetPaths': _cleanList(packetPaths),
        'gitState': Map<String, Object?>.from(gitState),
        'commitRecommendation': _clean(commitRecommendation),
        'risks': _cleanList(risks),
        'overrides': _cleanList(overrides),
        'nextAction': _clean(nextAction),
      },
      validationErrors: errors,
      warnings: warnings,
    );
  }

  Future<Project?> _visibleProject(String projectId) async {
    final project = await state.getProjectFull(projectId);
    if (project == null ||
        project.deletedAt != null ||
        project.status.trim().toLowerCase() == 'deleted' ||
        project.id == AppDb.kGeneralTasksProjectId ||
        project.description == AppDb.kGeneralTasksProjectDescription) {
      return null;
    }
    return project;
  }

  Future<Draft> _loadProposalDraft(String draftId) async {
    final draft = await state.getDraft(draftId);
    if (draft == null) {
      throw StateError('Agent proposal draft not found: $draftId');
    }
    if (draft.kind != proposalDraftKind) {
      throw StateError('Draft is not an agent proposal: $draftId');
    }
    return draft;
  }

  Future<bool> _tryClaimProposalDraft(
    Draft draft,
    AtlasProposalDraft proposal,
  ) async {
    final expectedInputJson = draft.inputJson;
    if (expectedInputJson == null || expectedInputJson.trim().isEmpty) {
      throw AtlasProposalConflict(
        draftId: draft.id,
        reason: AtlasProposalConflictReason.invalidReviewState,
      );
    }
    final claimedEnvelope = Map<String, Object?>.from(proposal.envelope)
      ..['reviewStatus'] = _reviewStatusApplying;
    return state.db.tryClaimPendingProposalDraft(
      id: draft.id,
      expectedInputJson: expectedInputJson,
      claimedInputJson: jsonEncode(claimedEnvelope),
    );
  }

  AtlasProposalApplyResult _approvedProposalReplay(
    AtlasProposalDraft proposal,
  ) => AtlasProposalApplyResult(
    draftId: proposal.draft.id,
    proposalId: proposal.proposalId,
    type: proposal.type,
    reviewStatus: reviewStatusApproved,
    message:
        proposal.reviewMessage ??
        _clean(proposal.envelope['reviewMessage']?.toString()) ??
        'Proposal was already approved.',
    entityId:
        _clean(proposal.envelope['reviewEntityId']?.toString()) ??
        proposal.projectId,
  );

  AtlasProposalApplyResult _rejectedProposalReplay(
    AtlasProposalDraft proposal,
  ) => AtlasProposalApplyResult(
    draftId: proposal.draft.id,
    proposalId: proposal.proposalId,
    type: proposal.type,
    reviewStatus: reviewStatusRejected,
    message: proposal.reviewMessage ?? 'Proposal was already rejected.',
    entityId:
        _clean(proposal.envelope['reviewEntityId']?.toString()) ??
        proposal.projectId,
  );

  Future<String?> _applyProposal(AtlasProposalDraft proposal) async {
    final projectId = proposal.projectId;
    switch (proposal.type) {
      case 'status_change':
        if (projectId == null) throw StateError('Project ID is required.');
        final status = _payloadString(proposal.payload, 'status');
        if (status == null || !projectStatuses.contains(status)) {
          throw StateError('Unsupported project status: $status');
        }
        final baseTruthRevisionId = _payloadString(
          proposal.payload,
          'baseTruthRevisionId',
        );
        if (baseTruthRevisionId == null) {
          throw StateError(
            'This proposal predates accepted-truth versioning and must be recreated.',
          );
        }
        await state.updateProjectMeta(
          projectId,
          {'status': status},
          actor: 'Atlas Agent',
          sourceKind: 'agent_proposal',
          sourceId: proposal.draft.id,
          expectedTruthRevisionId: baseTruthRevisionId,
          reason: _payloadString(proposal.payload, 'reason'),
          notify: false,
        );
        return projectId;
      case 'task_update':
        return _applyTaskProposal(proposal);
      case 'manifest_update':
        return _applyManifestProposal(proposal);
      case 'validation_run':
        return _applyValidationProposal(proposal);
      case 'handoff_record':
        return _applyHandoffProposal(proposal);
      case 'closeout_record':
        return _applyCloseoutProposal(proposal);
      default:
        throw StateError('Unsupported proposal type: ${proposal.type}');
    }
  }

  Future<String> _applyTaskProposal(AtlasProposalDraft proposal) async {
    final projectId = proposal.projectId;
    if (projectId == null) throw StateError('Project ID is required.');
    final title = _payloadString(proposal.payload, 'title');
    if (title == null) throw StateError('Task title is required.');
    final status = _payloadString(proposal.payload, 'status') ?? 'next';
    final priority = _payloadString(proposal.payload, 'priority') ?? 'normal';
    if (!workItemStatuses.contains(status)) {
      throw StateError('Unsupported work item status: $status');
    }
    if (!priorities.contains(priority)) {
      throw StateError('Unsupported priority: $priority');
    }
    final hasTagNames = proposal.payload.containsKey('tagNames');
    final parsedTagNames = hasTagNames
        ? _parseManifestTagNames(proposal.payload['tagNames'])
        : const <String>[];
    if (parsedTagNames == null) {
      throw StateError('Task tag names are invalid and must be recreated.');
    }
    final rawTagNamesSpecified = proposal.payload['tagNamesSpecified'];
    final hasTagNamesSpecified = proposal.payload.containsKey(
      'tagNamesSpecified',
    );
    if (hasTagNamesSpecified && rawTagNamesSpecified is! bool) {
      throw StateError('Task tag intent is invalid and must be recreated.');
    }
    final tagNamesSpecified = rawTagNamesSpecified is bool
        ? rawTagNamesSpecified
        : parsedTagNames.isNotEmpty;
    if (hasTagNamesSpecified && hasTagNames != tagNamesSpecified) {
      throw StateError(
        'Task tag intent is inconsistent and must be recreated.',
      );
    }
    final tagNames = parsedTagNames;
    final dueAt = _payloadDate(proposal.payload, 'dueAt');
    final workItemId = _payloadString(proposal.payload, 'workItemId');
    if (workItemId != null) {
      await _validateTaskProposalBase(proposal, workItemId, projectId);
    }
    final tagIds = await _ensureTagIds(tagNames);
    if (workItemId == null) {
      final createdId = await state.addWorkItemToProject(
        projectId,
        title,
        description: _payloadString(proposal.payload, 'description'),
        status: status,
        priority: priority,
        dueAt: dueAt,
        blockedReason: _payloadString(proposal.payload, 'blockedReason'),
        source: 'Atlas agent proposal ${proposal.proposalId}',
        tagIds: tagIds,
        notify: false,
      );
      await _proposalApprovalStepHook?.call('after-task-write');
      return createdId;
    }

    await state.updateWorkItem(
      id: workItemId,
      title: title,
      description: _payloadString(proposal.payload, 'description'),
      status: status,
      priority: priority,
      dueAt: dueAt,
      clearDueAt: proposal.payload.containsKey('dueAt') && dueAt == null,
      blockedReason: _payloadString(proposal.payload, 'blockedReason'),
      clearBlockedReason:
          proposal.payload.containsKey('blockedReason') &&
          _payloadString(proposal.payload, 'blockedReason') == null,
      notify: false,
    );
    await _proposalApprovalStepHook?.call('after-task-write');
    if (tagNamesSpecified) {
      await state.setWorkItemTags(workItemId, tagIds);
      await _proposalApprovalStepHook?.call('after-task-tags-write');
    }
    return workItemId;
  }

  Future<String> _applyManifestProposal(AtlasProposalDraft proposal) async {
    final projectId = proposal.projectId;
    if (projectId == null) throw StateError('Project ID is required.');
    if (await _acceptedTruthRevisionForProposal(proposal) != null) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.unverifiableManifestReplay,
      );
    }
    final fields = AtlasProposalDraft._objectMap(proposal.payload['fields']);
    final unsupported =
        fields.keys
            .where(
              (key) => key != 'tags' && !applyableManifestFields.contains(key),
            )
            .toList()
          ..sort();
    if (unsupported.isNotEmpty) {
      throw StateError(
        'These manifest fields still require manual review: ${unsupported.join(', ')}',
      );
    }

    final base = await _validateManifestProposalBase(proposal, projectId);
    final tagNames = fields.containsKey('tags')
        ? _parseManifestTagNames(fields['tags'])
        : null;
    if (fields.containsKey('tags') && tagNames == null) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.invalidManifestTagInput,
      );
    }

    final meta = <String, Object?>{};
    for (final entry in fields.entries) {
      if (applyableManifestFields.contains(entry.key)) {
        meta[entry.key] = entry.value;
      }
    }
    if (meta.isNotEmpty) {
      await state.updateProjectMeta(
        projectId,
        meta,
        actor: 'Atlas Agent',
        sourceKind: 'agent_proposal',
        sourceId: proposal.draft.id,
        expectedTruthRevisionId: base.truthRevisionId,
        reason: _payloadString(proposal.payload, 'reason'),
        notify: false,
      );
      await _proposalApprovalStepHook?.call('after-manifest-truth-write');
    }
    if (fields.containsKey('tags')) {
      final tagIds = await _ensureManifestTagIds(proposal, tagNames!);
      await state.setProjectTags(projectId, tagIds);
      await _proposalApprovalStepHook?.call('after-manifest-tags-write');
    }
    return projectId;
  }

  Future<String?> _applyValidationProposal(AtlasProposalDraft proposal) async {
    await state.db.logEvent(
      area: 'agent',
      action: 'validation_run_approved',
      entityType: 'project',
      entityId: proposal.projectId,
      inputJson: jsonEncode(proposal.toJson()),
    );
    return proposal.projectId;
  }

  Future<String> _applyHandoffProposal(AtlasProposalDraft proposal) async {
    final projectId = proposal.projectId;
    if (projectId == null) throw StateError('Project ID is required.');
    final title =
        _payloadString(proposal.payload, 'title') ?? 'Project handoff';
    final body = _payloadString(proposal.payload, 'body');
    if (body == null) throw StateError('Handoff body is required.');
    return state.saveDraft(
      kind: handoffDraftKind,
      title: title,
      body: body,
      projectId: projectId,
      inputJson: jsonEncode({
        'sourceProposalId': proposal.proposalId,
        'sourceDraftId': proposal.draft.id,
      }),
    );
  }

  Future<String> _applyCloseoutProposal(AtlasProposalDraft proposal) async {
    final projectId = proposal.projectId;
    if (projectId == null) throw StateError('Project ID is required.');
    final summary =
        _payloadString(proposal.payload, 'summary') ?? 'Agent closeout';
    final draftId = await state.saveDraft(
      kind: handoffDraftKind,
      title: 'Agent closeout: $summary',
      body: _closeoutHandoffBody(proposal),
      projectId: projectId,
      inputJson: jsonEncode({
        'sourceProposalId': proposal.proposalId,
        'sourceDraftId': proposal.draft.id,
        'sourceType': proposal.type,
      }),
    );
    await state.db.logEvent(
      area: 'agent',
      action: 'closeout_record_approved',
      entityType: 'project',
      entityId: projectId,
      inputJson: jsonEncode(proposal.toJson()),
      outputJson: jsonEncode({'handoffDraftId': draftId}),
    );
    return draftId;
  }

  Future<void> _markProposalReviewed({
    required Draft draft,
    required AtlasProposalDraft proposal,
    required String status,
    required bool accepted,
    required String message,
    required String? entityId,
  }) async {
    final reviewedAt = DateTime.now();
    final envelope = Map<String, Object?>.from(proposal.envelope)
      ..['reviewStatus'] = status
      ..['reviewedAt'] = reviewedAt.toIso8601String()
      ..['reviewMessage'] = message
      ..['reviewEntityId'] = entityId;
    final updatedBody =
        '${draft.body.trimRight()}\n\n---\nReview: $status\n$message\n';
    await state.updateDraftReview(
      id: draft.id,
      accepted: accepted,
      inputJson: jsonEncode(envelope),
      body: updatedBody,
    );
    await state.db.logEvent(
      area: 'agent',
      action: 'proposal_$status',
      entityType: proposal.projectId == null ? 'draft' : 'project',
      entityId: proposal.projectId ?? draft.id,
      inputJson: jsonEncode(proposal.toJson()),
      outputJson: jsonEncode({
        'draftId': draft.id,
        'message': message,
        'entityId': entityId,
      }),
    );
  }

  Future<ProjectCapsuleAcceptedRevision?> _acceptedTruthRevisionForProposal(
    AtlasProposalDraft proposal,
  ) {
    final projectId = proposal.projectId;
    if (projectId == null ||
        !{'status_change', 'manifest_update'}.contains(proposal.type)) {
      return Future.value(null);
    }
    return ProjectCapsuleTruthService(state.db).findAcceptedRevisionBySource(
      projectId: projectId,
      sourceKind: 'agent_proposal',
      sourceId: proposal.draft.id,
    );
  }

  String _approvalMessage(AtlasProposalDraft proposal, String? entityId) {
    return switch (proposal.type) {
      'status_change' => 'Project status updated.',
      'task_update' =>
        entityId == null
            ? 'Task update approved.'
            : 'Task update approved: $entityId.',
      'manifest_update' => 'Project manifest fields updated.',
      'validation_run' => 'Validation run recorded.',
      'handoff_record' =>
        entityId == null
            ? 'Handoff recorded.'
            : 'Handoff draft created: $entityId.',
      'closeout_record' =>
        entityId == null
            ? 'Closeout recorded.'
            : 'Closeout handoff draft created: $entityId.',
      _ => 'Proposal approved.',
    };
  }

  Future<Project?> _validateProject(
    String projectId,
    List<String> errors,
  ) async {
    final project = await _visibleProject(projectId);
    if (project == null) {
      errors.add('Project not found or not visible: $projectId.');
    }
    return project;
  }

  Future<AtlasProjectStatus> _buildProjectStatus(
    Project project, {
    AtlasProjectFreshnessSnapshot? freshnessOverride,
  }) async {
    final items = await state.getWorkItemsForProject(project.id);
    final activeItems = items
        .where((item) => !{'done', 'archived'}.contains(item.status))
        .toList();
    final docs = await state.db.getDocumentsForProject(project.id);
    final media = await state.getProjectMedia(project.id);
    final risks = await state.getProjectRisks(project.id);
    final decisions = await state.getProjectDecisions(project.id);
    final registry = await state.getProjectRegistryForAtlasProject(project.id);
    final observation = await state.getLatestLocalProjectObservation(
      project.id,
    );
    final githubRemote = await state.getLatestProjectGitRemoteStatus(
      project.id,
    );
    final blockedWorkItems = activeItems
        .where(
          (item) => workloadBlocksProgress(
            readiness: item.readiness,
            status: item.status,
            blockerReason: item.blockedReason,
          ),
        )
        .length;
    final freshness =
        freshnessOverride ??
        const ProjectFreshnessService().build(
          project: project,
          registry: registry,
          observation: observation,
          githubRemote: githubRemote,
          activeWorkItems: activeItems.length,
          blockedWorkItems: blockedWorkItems,
          now: _now(),
        );

    return AtlasProjectStatus(
      id: project.id,
      title: project.title,
      status: project.status,
      category: _clean(project.category),
      owner: _clean(project.owner),
      phase: _clean(project.phase),
      priority: _clean(project.priority),
      createdAt: project.createdAt,
      activeWorkItems: activeItems.length,
      blockedWorkItems: blockedWorkItems,
      documents: docs.length,
      media: media.length,
      risks: risks.length,
      decisions: decisions.length,
      hasLocalRegistry: registry != null,
      lastLocalObservationAt: observation?.observedAt,
      githubRemote: githubRemote?.toJson(),
      freshness: freshness,
    );
  }

  Future<AtlasProjectFreshnessSnapshot> _buildProjectFreshness(
    Project project, {
    AtlasCapsuleStatus? capsule,
  }) async {
    final items = await state.getWorkItemsForProject(project.id);
    final activeItems = items
        .where((item) => !{'done', 'archived'}.contains(item.status))
        .toList();
    final registry = await state.getProjectRegistryForAtlasProject(project.id);
    final observation = await state.getLatestLocalProjectObservation(
      project.id,
    );
    final githubRemote = await state.getLatestProjectGitRemoteStatus(
      project.id,
    );
    return const ProjectFreshnessService().build(
      project: project,
      registry: registry,
      observation: observation,
      githubRemote: githubRemote,
      capsule: capsule,
      activeWorkItems: activeItems.length,
      blockedWorkItems: activeItems
          .where(
            (item) => workloadBlocksProgress(
              readiness: item.readiness,
              status: item.status,
              blockerReason: item.blockedReason,
            ),
          )
          .length,
      now: _now(),
    );
  }

  Future<AtlasProposalResult> _saveProposal({
    required String type,
    required Project? project,
    required String title,
    required Map<String, Object?> payload,
    required List<String> validationErrors,
    List<String> warnings = const [],
  }) async {
    final now = DateTime.now();
    final proposalId = 'proposal_${now.microsecondsSinceEpoch}';
    final envelope = {
      'schema': 'atlas.agent.proposal.v1',
      'proposalId': proposalId,
      'type': type,
      'projectId': project?.id,
      'payload': payload,
      'validationErrors': validationErrors,
      'warnings': warnings,
      'createdAt': now.toIso8601String(),
    };
    if (validationErrors.isNotEmpty) {
      return AtlasProposalResult(
        proposalId: proposalId,
        type: type,
        projectId: project?.id,
        title: title,
        payload: payload,
        validationErrors: List.unmodifiable(validationErrors),
        warnings: List.unmodifiable(warnings),
        createdAt: now,
        draftId: null,
      );
    }

    final draftId = await state.saveDraft(
      kind: proposalDraftKind,
      title: title,
      body: _proposalBody(type, title, payload, warnings),
      inputJson: jsonEncode(envelope),
      projectId: project?.id,
    );
    await state.db.logEvent(
      area: 'agent',
      action: 'propose_$type',
      entityType: project == null ? 'atlas' : 'project',
      entityId: project?.id,
      inputJson: jsonEncode(envelope),
    );
    return AtlasProposalResult(
      proposalId: proposalId,
      type: type,
      projectId: project?.id,
      title: title,
      payload: payload,
      validationErrors: const [],
      warnings: List.unmodifiable(warnings),
      createdAt: now,
      draftId: draftId,
    );
  }

  String _proposalBody(
    String type,
    String title,
    Map<String, Object?> payload,
    List<String> warnings,
  ) {
    final buffer = StringBuffer()
      ..writeln('# $title')
      ..writeln()
      ..writeln('Type: `$type`')
      ..writeln()
      ..writeln('```json')
      ..writeln(const JsonEncoder.withIndent('  ').convert(payload))
      ..writeln('```');
    if (warnings.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('Warnings:');
      for (final warning in warnings) {
        buffer.writeln('- $warning');
      }
    }
    return buffer.toString();
  }

  String _closeoutHandoffBody(AtlasProposalDraft proposal) {
    final payload = proposal.payload;
    final buffer = StringBuffer()
      ..writeln('# Agent Closeout')
      ..writeln()
      ..writeln('Proposal: `${proposal.proposalId}`')
      ..writeln(
        'Run ID: `${_payloadString(payload, 'runId') ?? 'not provided'}`',
      )
      ..writeln(
        'Run state: `${_payloadString(payload, 'runState') ?? 'unknown'}`',
      )
      ..writeln()
      ..writeln('## Summary')
      ..writeln()
      ..writeln(_payloadString(payload, 'summary') ?? 'No summary provided.');
    _writeStringListSection(
      buffer,
      'Changed files',
      _payloadStringList(payload, 'changedFiles'),
    );
    _writeJsonSection(buffer, 'Validation', payload['validation']);
    _writeJsonSection(buffer, 'Capsule doctor', payload['capsuleDoctor']);
    _writeStringListSection(
      buffer,
      'Packet paths',
      _payloadStringList(payload, 'packetPaths'),
    );
    _writeJsonSection(buffer, 'Git state', payload['gitState']);
    _writeStringListSection(
      buffer,
      'Risks',
      _payloadStringList(payload, 'risks'),
    );
    _writeStringListSection(
      buffer,
      'Overrides',
      _payloadStringList(payload, 'overrides'),
    );
    final commitRecommendation = _payloadString(
      payload,
      'commitRecommendation',
    );
    if (commitRecommendation != null) {
      buffer
        ..writeln()
        ..writeln('## Commit recommendation')
        ..writeln()
        ..writeln(commitRecommendation);
    }
    final nextAction = _payloadString(payload, 'nextAction');
    if (nextAction != null) {
      buffer
        ..writeln()
        ..writeln('## Next action')
        ..writeln()
        ..writeln(nextAction);
    }
    _writeJsonSection(buffer, 'Scope', payload['scope']);
    return buffer.toString();
  }

  static void _writeStringListSection(
    StringBuffer buffer,
    String title,
    List<String> values,
  ) {
    if (values.isEmpty) return;
    buffer
      ..writeln()
      ..writeln('## $title')
      ..writeln();
    for (final value in values) {
      buffer.writeln('- $value');
    }
  }

  static void _writeJsonSection(
    StringBuffer buffer,
    String title,
    Object? value,
  ) {
    final isEmptyMap = value is Map && value.isEmpty;
    final isEmptyList = value is Iterable && value.isEmpty;
    if (value == null || isEmptyMap || isEmptyList) return;
    buffer
      ..writeln()
      ..writeln('## $title')
      ..writeln()
      ..writeln('```json')
      ..writeln(const JsonEncoder.withIndent('  ').convert(value))
      ..writeln('```');
  }

  static Map<String, Object?> _planningFreshnessDigest(
    AtlasProjectFreshnessSnapshot freshness,
  ) {
    final local = freshness.localObservation;
    final github = freshness.github;
    return {
      'schema': freshness.schema,
      'status': freshness.status,
      'confidence': freshness.confidence,
      'staleReasons': freshness.staleReasons,
      'attentionReasons': freshness.attentionReasons,
      'actionRequiredBeforePlanning': freshness.actionRequiredBeforePlanning,
      'timestamps': freshness.timestamps,
      'localObservation': {
        'status': local['status'],
        'evidenceSource': local['evidenceSource'],
        'lastObservedAt': local['lastObservedAt'],
        'ageDays': local['ageDays'],
        'dirtyCount': local['dirtyCount'],
        'branch': _planningSafeString(local['branch']),
        'confidence': local['confidence'],
      },
      'github': {
        'refreshStatus': github['refreshStatus'],
        'evidenceSource': github['evidenceSource'],
        'checkedAt': github['checkedAt'],
        'ageDays': github['ageDays'],
        'remotePushedAt': github['remotePushedAt'],
        'remoteUpdatedAt': github['remoteUpdatedAt'],
        'defaultBranch': _planningSafeString(github['defaultBranch']),
        'visibility': github['visibility'],
        'hasOnlineHead': github['onlineHeadSha'] != null,
        'confidence': github['confidence'],
        'error': _planningSafeString(github['error']),
      },
      'capsule': freshness.capsule,
    };
  }

  static Map<String, Object?> safePlanningConstraints() => {
    'humanFinal': true,
    'noDirectFileMutationByChatGPT': true,
    'noRemoteWriteTools': true,
    'noQueueClaimOrComplete': true,
    'noProjectBriefExposureByDefault': true,
    'noRawLocalPaths': true,
    'noSecrets': true,
    'noToolBus': true,
    'noCloudAdapter': true,
    'noAutonomousExecution': true,
  };

  static Map<String, Object?> _planningCardDigest(
    WorkloadCard card, {
    required DateTime now,
  }) => {
    'id': card.id,
    'kind': card.kind,
    'title': _planningSafeString(card.title),
    'readiness': card.readiness,
    'boardGroup': card.boardGroup,
    'size': card.size,
    'risk': card.risk,
    'suggestedActor': card.suggestedActor,
    'verificationNeeded': card.verificationNeeded,
    'priority': card.priority,
    'status': card.status,
    'blocksProgress': card.blocksProgress,
    'nextAction': _planningSafeString(card.nextAction),
    'blockerReason': _planningSafeString(card.blockerReason),
    'planningNotes': _planningSafeString(card.planningNotes),
    'lastReviewedAt': card.lastReviewedAt?.toIso8601String(),
    'stale': card.isStale(now),
    'staleReasons': card.staleReasons(now),
    'planningValidationIssues': card.planningValidationIssues,
    'originKind': card.originKind,
    'showInMainWorkboard': card.showInMainWorkboard,
  };

  static Map<String, Object?> planningVerification(
    Object? validation,
    WorkloadSnapshot workload,
  ) {
    final commands = <String>{
      ..._validationCommands(validation, 'required'),
      ..._validationCommands(validation, 'focused'),
      ..._validationCommands(validation, 'smoke'),
    }.toList(growable: false);
    final manual = <String>{
      ..._validationCommands(validation, 'manual'),
      'Confirm only read-only connector tools are exposed remotely.',
      'Confirm generated planning packet contains no local absolute paths.',
      if (workload.cards.any((card) => card.verificationNeeded != 'none'))
        'Run the verification named by selected workload cards before closeout.',
    }.toList(growable: false);
    return {
      'commands': commands,
      'manualChecks': manual,
      'workloadVerificationNeeded': workload.cards
          .map((card) => card.verificationNeeded)
          .where((value) => value != 'none')
          .toSet()
          .toList(growable: false),
    };
  }

  static List<Map<String, Object?>> _planningRecentEvidence({
    required AtlasProjectStatus status,
    required AtlasCapsuleStatus? capsule,
    required ProjectObservation? observation,
    required AtlasProjectFreshnessSnapshot freshness,
  }) => [
    {
      'kind': 'project_status',
      'label': 'Atlas project status',
      'status': status.status,
      'detail':
          'Phase ${status.phase ?? 'unknown'}, priority ${status.priority ?? 'normal'}.',
    },
    {
      'kind': 'freshness',
      'label': 'Project freshness preflight',
      'status': freshness.status,
      'detail': freshness.actionRequiredBeforePlanning,
      'reasons': freshness.staleReasons,
    },
    {
      'kind': 'capsule',
      'label': 'Project protocol metadata',
      'status': capsule?.evidenceAvailability ?? 'not_linked',
      'detail': capsule == null
          ? 'No capsule metadata is linked.'
          : 'Warnings ${capsule.warnings.length}, errors ${capsule.errors.length}.',
    },
    if (observation != null)
      {
        'kind': 'local_observation',
        'label': 'Latest local observation',
        'status': observation.dirtyCount == 0 ? 'clean' : 'dirty',
        'detail': 'Tracked dirty count: ${observation.dirtyCount}.',
      },
  ];

  static List<Map<String, Object?>> _planningContextExcerpts(
    Project project,
    AtlasCapsuleStatus? capsule,
  ) {
    final excerpts = <Map<String, Object?>>[];
    void add(String source, String authority, Object? value) {
      final summary = _planningSafeString(value);
      if (summary == null) return;
      excerpts.add({
        'source': source,
        'authority': authority,
        'summary': summary,
      });
    }

    add('project.description', 'atlas-project-metadata', project.description);
    add(
      'project.desiredOutcome',
      'atlas-project-metadata',
      project.desiredOutcome,
    );
    add(
      'project.successCriteria',
      'atlas-project-metadata',
      project.successCriteria,
    );
    add(
      'project.scopeExcluded',
      'atlas-project-metadata',
      project.scopeExcluded,
    );
    final manifest = capsule?.projectManifest;
    add(
      'project_manifest.display_name',
      'capsule-project-manifest',
      manifest?['display_name'],
    );
    add(
      'project_manifest.repo_kind',
      'capsule-project-manifest',
      manifest?['repo_kind'],
    );
    return excerpts;
  }

  static List<String> _validationCommands(Object? validation, String key) {
    if (validation is! Map) return const [];
    final value = validation[key];
    if (value is! Iterable) return const [];
    return value
        .map(_planningSafeString)
        .whereType<String>()
        .toList(growable: false);
  }

  static String? _verificationStatus(Object? validation) {
    if (validation is! Map || validation.isEmpty) return 'unknown';
    final required = _validationCommands(validation, 'required');
    if (required.isEmpty) return 'configured_without_required_commands';
    return 'commands_configured';
  }

  static String? _latestAcceptedCheckpoint(AtlasCapsuleStatus? capsule) {
    final manifest = capsule?.projectManifest;
    return _planningSafeString(
      manifest?['accepted_version'] ??
          manifest?['version'] ??
          manifest?['schema_version'],
    );
  }

  static String? _firstCardTitle(List<WorkloadCard> cards) {
    if (cards.isEmpty) return null;
    return _planningSafeString(cards.first.title);
  }

  static String? _planningSafeString(Object? value) {
    if (value == null) return null;
    var text = '$value'.trim();
    if (text.isEmpty) return null;
    text = text
        .replaceAll(
          RegExp(r'''(?<![A-Za-z0-9])(?:[A-Za-z]:[\\/][^\s"'<>|]+)'''),
          '[redacted:path]',
        )
        .replaceAll(
          RegExp(r'''file:///[A-Za-z]:/[^\s"'<>]+'''),
          '[redacted:path]',
        )
        .replaceAll(
          RegExp(r'\.env\b', caseSensitive: false),
          '[redacted:secret-file]',
        )
        .replaceAll(
          RegExp(
            r'(token|secret|api[_-]?key|password)\s*[:=]\s*[A-Za-z0-9_\-\.]{8,}',
            caseSensitive: false,
          ),
          '[redacted:secret]',
        );
    if (text.length > 280) {
      text = '${text.substring(0, 277)}...';
    }
    return text;
  }

  int _priorityRank(String priority) => switch (priority) {
    'urgent' => 4,
    'high' => 3,
    'normal' => 2,
    'low' => 1,
    _ => 0,
  };

  Map<String, Object?> _tagToJson(Tag tag) => {
    'id': tag.id,
    'name': tag.name,
    'color': tag.color,
  };

  Map<String, Object?> _personToJson(ProjectPerson person) => {
    'id': person.id,
    'name': person.name,
    'role': person.role,
    'authority': person.authority,
    'createdAt': person.createdAt.toIso8601String(),
  };

  Map<String, Object?> _riskToJson(ProjectRisk risk) => {
    'id': risk.id,
    'title': risk.title,
    'description': risk.desc,
    'severity': risk.severity,
    'createdAt': risk.createdAt.toIso8601String(),
  };

  Map<String, Object?> _decisionToJson(ProjectDecision decision) => {
    'id': decision.id,
    'title': decision.title,
    'context': decision.ctx,
    'decider': decision.decider,
    'createdAt': decision.createdAt.toIso8601String(),
  };

  Map<String, Object?> _workItemToJson(WorkItem item) => {
    'id': item.id,
    'title': item.title,
    'description': item.description,
    'owner': item.owner,
    'status': item.status,
    'priority': item.priority,
    'dueAt': item.dueAt?.toIso8601String(),
    'blockedReason': item.blockedReason,
    'source': item.source,
    'createdAt': item.createdAt.toIso8601String(),
    'updatedAt': item.updatedAt.toIso8601String(),
  };

  Map<String, Object?> _mediaToJson(ProjectMediaItem item) => {
    'id': item.id,
    'projectId': item.projectId,
    'title': item.title,
    'originalFilename': item.originalFilename,
    'mediaType': item.mediaType,
    'mimeType': item.mimeType,
    'extension': item.extension,
    'byteSize': item.byteSize,
    'caption': item.caption,
    'source': item.source,
    'storedPath': item.storedPath,
    'createdAt': item.createdAt.toIso8601String(),
    'updatedAt': item.updatedAt.toIso8601String(),
  };

  Map<String, Object?> _registryToJson(ProjectRegistryEntry registry) => {
    'id': registry.id,
    'atlasProjectId': registry.atlasProjectId,
    'displayName': registry.displayName,
    'localPath': registry.localPath,
    'gitRoot': registry.gitRoot,
    'classification': registry.classification,
    'reviewState': registry.reviewState,
    'notes': registry.notes,
    'createdAt': registry.createdAt.toIso8601String(),
    'updatedAt': registry.updatedAt.toIso8601String(),
    'lastReviewedAt': registry.lastReviewedAt?.toIso8601String(),
  };

  Map<String, Object?> _observationToJson(ProjectObservation observation) => {
    'id': observation.id,
    'registryId': observation.registryId,
    'scanRunId': observation.scanRunId,
    'observedPath': observation.observedPath,
    'classificationGuess': observation.classificationGuess,
    'confidence': observation.confidence,
    'branch': observation.branch,
    'headSha': observation.headSha,
    'dirtyCount': observation.dirtyCount,
    'remoteUrl': observation.remoteUrl,
    'markerFilesJson': observation.markerFilesJson,
    'warningsJson': observation.warningsJson,
    'rawJson': observation.rawJson,
    'observedAt': observation.observedAt.toIso8601String(),
  };

  static String? _clean(String? value) {
    final trimmed = value?.trim();
    if (trimmed == null || trimmed.isEmpty) return null;
    return trimmed;
  }

  static List<String> _cleanList(Iterable<String> values) =>
      values.map(_clean).whereType<String>().toSet().toList()..sort();

  static String? _payloadString(Map<String, Object?> payload, String key) {
    final value = payload[key];
    if (value == null) return null;
    return _clean('$value');
  }

  static List<String> _payloadStringList(
    Map<String, Object?> payload,
    String key,
  ) => _valueStringList(payload[key]);

  static List<String> _valueStringList(Object? value) {
    if (value is Iterable) {
      return value.map((item) => _clean('$item')).whereType<String>().toList();
    }
    final single = _clean(value?.toString());
    return single == null ? const [] : [single];
  }

  static DateTime? _payloadDate(Map<String, Object?> payload, String key) {
    final value = payload[key];
    if (value is DateTime) return value;
    if (value is String) return DateTime.tryParse(value);
    return null;
  }

  Future<Map<String, Object?>> _taskProposalBaseSnapshot(
    WorkItem item,
    String projectId,
  ) async {
    final tags = await state.db.getTagsForWorkItem(item.id);
    final taskState = <String, Object?>{
      'id': item.id,
      'projectId': projectId,
      'stageId': item.stageId,
      'title': item.title,
      'description': item.description,
      'owner': item.owner,
      'status': item.status,
      'priority': item.priority,
      'dueAt': item.dueAt?.toUtc().toIso8601String(),
      'createdAt': item.createdAt.toUtc().toIso8601String(),
      'blockedReason': item.blockedReason,
      'source': item.source,
      'phoneQueue': item.phoneQueue,
      'completed': item.completed,
      'readiness': item.readiness,
      'size': item.size,
      'risk': item.risk,
      'suggestedActor': item.suggestedActor,
      'verificationNeeded': item.verificationNeeded,
      'nextAction': item.nextAction,
      'planningNotes': item.planningNotes,
      'lastReviewedAt': item.lastReviewedAt?.toUtc().toIso8601String(),
    };
    final tagState =
        tags
            .map(
              (tag) => <String, Object?>{
                'id': tag.id,
                'name': tag.name.trim().toLowerCase(),
                'color': tag.color,
              },
            )
            .toList()
          ..sort((left, right) => '${left['id']}'.compareTo('${right['id']}'));
    return {
      'schema': 'atlas.task_proposal_base.v1',
      'taskHash': _canonicalDigest(taskState),
      'tagSetHash': _canonicalDigest(tagState),
    };
  }

  Future<Map<String, Object?>?> _manifestProposalBaseSnapshot(
    String projectId,
  ) => state.db.transaction(() async {
    final truth = await state.getProjectCapsuleTruth(projectId);
    if (truth == null) return null;
    final projectTagSetHash = await _projectTagSetHash(projectId);
    if (projectTagSetHash == null) return null;
    return <String, Object?>{
      'schema': 'atlas.manifest_proposal_base.v1',
      'projectId': projectId,
      'truthRevisionId': truth.revisionId,
      'projectTagSetHash': projectTagSetHash,
    };
  });

  Future<String?> _projectTagSetHash(String projectId) async {
    final assignments = await state.db.getProjectTagAssignments(projectId);
    final projection = <Map<String, Object?>>[];
    for (final assignment in assignments) {
      final tag = await state.db.getTag(assignment.tagId);
      if (tag == null) return null;
      projection.add({
        'id': assignment.tagId,
        'name': tag.name.trim().toLowerCase(),
        'color': _clean(tag.color),
      });
    }
    projection.sort(
      (left, right) => '${left['id']}'.compareTo('${right['id']}'),
    );
    return _canonicalDigest(projection);
  }

  Future<_ManifestProposalBase> _validateManifestProposalBase(
    AtlasProposalDraft proposal,
    String projectId,
  ) async {
    final raw = proposal.payload['baseManifestSnapshot'];
    if (raw is! Map) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.missingManifestBaseSnapshot,
      );
    }
    final base = raw.map((key, value) => MapEntry('$key', value));
    final truthRevisionId = _clean(base['truthRevisionId']?.toString());
    final projectTagSetHash = _clean(base['projectTagSetHash']?.toString());
    final digestPattern = RegExp(r'^[0-9a-f]{64}$');
    if (base.length != 4 ||
        base['schema'] != 'atlas.manifest_proposal_base.v1' ||
        base['projectId'] != projectId ||
        truthRevisionId == null ||
        projectTagSetHash == null ||
        !digestPattern.hasMatch(projectTagSetHash)) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.missingManifestBaseSnapshot,
      );
    }
    if (await _visibleProject(projectId) == null) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.manifestProjectNotFound,
      );
    }
    final currentTruth = await state.getProjectCapsuleTruth(projectId);
    if (currentTruth == null) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.manifestProjectNotFound,
      );
    }
    if (currentTruth.revisionId != truthRevisionId) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.staleManifestTruth,
      );
    }
    final currentProjectTagSetHash = await _projectTagSetHash(projectId);
    if (currentProjectTagSetHash == null) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.invalidProjectTagSet,
      );
    }
    if (currentProjectTagSetHash != projectTagSetHash) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        reason: AtlasProposalConflictReason.staleProjectTagSet,
      );
    }
    return _ManifestProposalBase(truthRevisionId: truthRevisionId);
  }

  static List<String>? _parseManifestTagNames(Object? value) {
    if (value is! List) return null;
    final result = <String>[];
    final canonical = <String>{};
    for (final item in value) {
      if (item is! String) return null;
      final name = _clean(item);
      if (name == null || !canonical.add(name.toLowerCase())) return null;
      result.add(name);
    }
    return List.unmodifiable(result);
  }

  Future<List<String>> _ensureManifestTagIds(
    AtlasProposalDraft proposal,
    Iterable<String> tagNames,
  ) async {
    final existing = await state.db.getTags();
    final byName = <String, List<Tag>>{};
    for (final tag in existing) {
      final normalized = tag.name.trim().toLowerCase();
      byName.putIfAbsent(normalized, () => <Tag>[]).add(tag);
    }
    final resolved = <String>[];
    final missing = <String>[];
    for (final name in tagNames) {
      final matches = byName[name.trim().toLowerCase()] ?? const <Tag>[];
      if (matches.length > 1) {
        throw AtlasProposalConflict(
          draftId: proposal.draft.id,
          reason: AtlasProposalConflictReason.ambiguousManifestTag,
        );
      }
      if (matches.isEmpty) {
        missing.add(name);
      } else {
        resolved.add(matches.single.id);
      }
    }
    for (final name in missing) {
      resolved.add(await state.saveTag(name: name));
    }
    return List.unmodifiable(resolved);
  }

  Future<void> _validateTaskProposalBase(
    AtlasProposalDraft proposal,
    String workItemId,
    String projectId,
  ) async {
    final rawBase = proposal.payload['baseTaskSnapshot'];
    if (rawBase is! Map) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        workItemId: workItemId,
        reason: AtlasProposalConflictReason.missingBaseSnapshot,
      );
    }
    final base = rawBase.map((key, value) => MapEntry('$key', value));
    final taskHash = _clean(base['taskHash']?.toString());
    final tagSetHash = _clean(base['tagSetHash']?.toString());
    final digestPattern = RegExp(r'^[0-9a-f]{64}$');
    if (base['schema'] != 'atlas.task_proposal_base.v1' ||
        taskHash == null ||
        !digestPattern.hasMatch(taskHash) ||
        tagSetHash == null ||
        !digestPattern.hasMatch(tagSetHash)) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        workItemId: workItemId,
        reason: AtlasProposalConflictReason.missingBaseSnapshot,
      );
    }
    final item = await state.getWorkItem(workItemId);
    if (item == null) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        workItemId: workItemId,
        reason: AtlasProposalConflictReason.taskNotFound,
      );
    }
    final ownerProject = await state.getProjectForWorkItem(workItemId);
    if (ownerProject?.id != projectId) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        workItemId: workItemId,
        reason: AtlasProposalConflictReason.wrongProject,
      );
    }
    final current = await _taskProposalBaseSnapshot(item, projectId);
    if (current['taskHash'] != base['taskHash']) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        workItemId: workItemId,
        reason: AtlasProposalConflictReason.staleTask,
      );
    }
    if (current['tagSetHash'] != base['tagSetHash']) {
      throw AtlasProposalConflict(
        draftId: proposal.draft.id,
        workItemId: workItemId,
        reason: AtlasProposalConflictReason.staleTagSet,
      );
    }
  }

  static String _canonicalDigest(Object? value) => sha256
      .convert(utf8.encode(jsonEncode(_canonicalJsonValue(value))))
      .toString();

  static Object? _canonicalJsonValue(Object? value) {
    if (value is Map) {
      final entries = value.entries.toList()
        ..sort((left, right) => '${left.key}'.compareTo('${right.key}'));
      return <String, Object?>{
        for (final entry in entries)
          '${entry.key}': _canonicalJsonValue(entry.value),
      };
    }
    if (value is Iterable) {
      return value.map(_canonicalJsonValue).toList(growable: false);
    }
    return value;
  }

  Future<List<String>> _ensureTagIds(Iterable<String> tagNames) async {
    final ids = <String>[];
    for (final name in tagNames.map(_clean).whereType<String>()) {
      final existing = await state.db.findTagByName(name);
      ids.add(existing?.id ?? await state.saveTag(name: name));
    }
    return ids.toSet().toList();
  }
}

class _ManifestProposalBase {
  final String truthRevisionId;

  const _ManifestProposalBase({required this.truthRevisionId});
}
