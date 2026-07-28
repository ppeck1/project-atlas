import '../db/app_db.dart';

const workloadReadinessValues = [
  'ready',
  'blocked',
  'needs_decision',
  'needs_context',
  'review_needed',
];

const workloadSizeValues = ['tiny', 'small', 'medium', 'large'];

const workloadRiskValues = [
  'docs_only',
  'low_code',
  'medium_code',
  'db_schema',
  'release',
  'external_facing',
];

const workloadActorValues = [
  'user',
  'codex',
  'claude',
  'local_llm',
  'manual_review',
];

const workloadVerificationValues = [
  'none',
  'tests',
  'smoke',
  'build',
  'manual_ui',
];

const workloadBoardGroups = [
  'ready',
  'needs_decision',
  'blocked',
  'in_progress',
  'review_needed',
  'done_closed',
];

String normalizeWorkloadReadiness(String? value, {String fallback = 'ready'}) =>
    _normalizeOption(value, workloadReadinessValues, fallback);

String normalizeWorkloadSize(String? value, {String fallback = 'medium'}) =>
    _normalizeOption(value, workloadSizeValues, fallback);

String normalizeWorkloadRisk(String? value, {String fallback = 'low_code'}) =>
    _normalizeOption(value, workloadRiskValues, fallback);

String normalizeWorkloadActor(String? value, {String fallback = 'user'}) =>
    _normalizeOption(value, workloadActorValues, fallback);

String normalizeWorkloadVerification(
  String? value, {
  String fallback = 'none',
}) => _normalizeOption(value, workloadVerificationValues, fallback);

class WorkloadArgumentException implements Exception {
  final String field;
  final Object? receivedValue;
  final List<String> allowedValues;
  final String code;

  const WorkloadArgumentException({
    required this.field,
    required this.receivedValue,
    required this.allowedValues,
    this.code = 'invalid_argument',
  });

  Map<String, Object?> toJson() => {
    'code': code,
    'field': field,
    'receivedValue': receivedValue,
    'allowedValues': allowedValues,
  };

  @override
  String toString() =>
      '$code: $field must be one of ${allowedValues.join(', ')}';
}

String requireWorkloadOption(
  Object? value, {
  required String field,
  required List<String> allowedValues,
}) {
  if (value is! String) {
    throw WorkloadArgumentException(
      field: field,
      receivedValue: value,
      allowedValues: allowedValues,
    );
  }
  final normalized = value.trim().toLowerCase().replaceAll(' ', '_');
  if (!allowedValues.contains(normalized)) {
    throw WorkloadArgumentException(
      field: field,
      receivedValue: value,
      allowedValues: allowedValues,
    );
  }
  return normalized;
}

String requireWorkloadReadiness(Object? value) => requireWorkloadOption(
  value,
  field: 'readiness',
  allowedValues: workloadReadinessValues,
);

String requireWorkloadSize(Object? value) => requireWorkloadOption(
  value,
  field: 'size',
  allowedValues: workloadSizeValues,
);

String requireWorkloadRisk(Object? value) => requireWorkloadOption(
  value,
  field: 'risk',
  allowedValues: workloadRiskValues,
);

String requireWorkloadActor(Object? value) => requireWorkloadOption(
  value,
  field: 'actor',
  allowedValues: workloadActorValues,
);

String requireWorkloadVerification(Object? value) => requireWorkloadOption(
  value,
  field: 'verificationNeeded',
  allowedValues: workloadVerificationValues,
);

String workloadLabel(String value) {
  final text = value.replaceAll('_', ' ');
  return text.isEmpty ? value : text[0].toUpperCase() + text.substring(1);
}

String? cleanWorkloadText(String? value) {
  final trimmed = value?.trim();
  return trimmed == null || trimmed.isEmpty ? null : trimmed;
}

bool workloadBlocksProgress({
  required String readiness,
  required String status,
  String? blockerReason,
}) {
  final normalizedStatus = status.trim().toLowerCase();
  if ({
    'done',
    'archived',
    'completed',
    'cancelled',
  }.contains(normalizedStatus)) {
    return false;
  }
  return normalizeWorkloadReadiness(readiness) == 'blocked' ||
      normalizedStatus == 'waiting' ||
      cleanWorkloadText(blockerReason) != null;
}

String _normalizeOption(String? value, List<String> allowed, String fallback) {
  final raw = (value ?? '').trim().toLowerCase().replaceAll(' ', '_');
  return allowed.contains(raw) ? raw : fallback;
}

class WorkloadFilters {
  final String? projectId;
  final String? readiness;
  final String? actor;
  final String? risk;
  final String? size;
  final bool blockedOnly;
  final bool blocksProgressOnly;
  final bool reviewNeededOnly;
  final bool staleOnly;
  final bool highPriorityOnly;

  const WorkloadFilters({
    this.projectId,
    this.readiness,
    this.actor,
    this.risk,
    this.size,
    this.blockedOnly = false,
    this.blocksProgressOnly = false,
    this.reviewNeededOnly = false,
    this.staleOnly = false,
    this.highPriorityOnly = false,
  });

  WorkloadFilters copyWith({
    String? projectId,
    bool clearProjectId = false,
    String? readiness,
    bool clearReadiness = false,
    String? actor,
    bool clearActor = false,
    String? risk,
    bool clearRisk = false,
    String? size,
    bool clearSize = false,
    bool? blockedOnly,
    bool? blocksProgressOnly,
    bool? reviewNeededOnly,
    bool? staleOnly,
    bool? highPriorityOnly,
  }) {
    return WorkloadFilters(
      projectId: clearProjectId ? null : projectId ?? this.projectId,
      readiness: clearReadiness ? null : readiness ?? this.readiness,
      actor: clearActor ? null : actor ?? this.actor,
      risk: clearRisk ? null : risk ?? this.risk,
      size: clearSize ? null : size ?? this.size,
      blockedOnly: blockedOnly ?? this.blockedOnly,
      blocksProgressOnly: blocksProgressOnly ?? this.blocksProgressOnly,
      reviewNeededOnly: reviewNeededOnly ?? this.reviewNeededOnly,
      staleOnly: staleOnly ?? this.staleOnly,
      highPriorityOnly: highPriorityOnly ?? this.highPriorityOnly,
    );
  }

  Map<String, Object?> toJson() => {
    'projectId': projectId,
    'readiness': readiness,
    'actor': actor,
    'risk': risk,
    'size': size,
    'blockedOnly': blockedOnly,
    'blocksProgressOnly': blocksProgressOnly,
    'reviewNeededOnly': reviewNeededOnly,
    'staleOnly': staleOnly,
    'highPriorityOnly': highPriorityOnly,
  };
}

class _ValidatedPlanning {
  final String readiness;
  final String size;
  final String risk;
  final String actor;
  final String verification;
  final List<Map<String, Object?>> issues;

  const _ValidatedPlanning({
    required this.readiness,
    required this.size,
    required this.risk,
    required this.actor,
    required this.verification,
    required this.issues,
  });
}

_ValidatedPlanning _validatedPlanning({
  required String? readiness,
  required String? size,
  required String? risk,
  required String? actor,
  required String? verification,
}) {
  final issues = <Map<String, Object?>>[];
  String read(
    String field,
    String? value,
    List<String> allowed,
    String safeFallback,
  ) {
    final normalized = (value ?? '').trim().toLowerCase().replaceAll(' ', '_');
    if (allowed.contains(normalized)) return normalized;
    issues.add({
      'code': 'invalid_planning_value',
      'field': field,
      'receivedValueType': value == null ? 'null' : 'string',
      'allowedValues': allowed,
    });
    return safeFallback;
  }

  final parsedReadiness = read(
    'readiness',
    readiness,
    workloadReadinessValues,
    'review_needed',
  );
  final parsedSize = read('size', size, workloadSizeValues, 'large');
  final parsedRisk = read('risk', risk, workloadRiskValues, 'external_facing');
  final parsedActor = read(
    'suggestedActor',
    actor,
    workloadActorValues,
    'manual_review',
  );
  final parsedVerification = read(
    'verificationNeeded',
    verification,
    workloadVerificationValues,
    'manual_ui',
  );
  return _ValidatedPlanning(
    readiness: issues.isEmpty ? parsedReadiness : 'review_needed',
    size: parsedSize,
    risk: parsedRisk,
    actor: issues.isEmpty ? parsedActor : 'manual_review',
    verification: issues.isEmpty ? parsedVerification : 'manual_ui',
    issues: List.unmodifiable(issues),
  );
}

class WorkloadItemRef {
  final String kind;
  final String id;

  const WorkloadItemRef({required this.kind, required this.id});

  factory WorkloadItemRef.fromCard(WorkloadCard card) =>
      WorkloadItemRef(kind: card.kind, id: card.id);

  Map<String, Object?> toJson() => {'kind': kind, 'id': id};
}

class WorkloadCard {
  static const workItemKind = 'work_item';
  static const llmQueueKind = 'llm_queue_item';

  final String kind;
  final String id;
  final String projectId;
  final String projectTitle;
  final String title;
  final String? owner;
  final String readiness;
  final String boardGroup;
  final String size;
  final String risk;
  final String suggestedActor;
  final String verificationNeeded;
  final String priority;
  final String status;
  final DateTime? dueAt;
  final String? workItemId;
  final String? llmTaskId;
  final List<String> linkedLlmTaskIds;
  final List<String> linkedLlmTaskStatuses;
  final String? nextAction;
  final String? blockerReason;
  final String? planningNotes;
  final DateTime? lastReviewedAt;
  final DateTime createdAt;
  final DateTime updatedAt;
  final String originKind;
  final bool showInMainWorkboard;
  final List<Map<String, Object?>> planningValidationIssues;

  const WorkloadCard({
    required this.kind,
    required this.id,
    required this.projectId,
    required this.projectTitle,
    required this.title,
    required this.owner,
    required this.readiness,
    required this.boardGroup,
    required this.size,
    required this.risk,
    required this.suggestedActor,
    required this.verificationNeeded,
    required this.priority,
    required this.status,
    required this.dueAt,
    required this.workItemId,
    required this.llmTaskId,
    required this.linkedLlmTaskIds,
    required this.linkedLlmTaskStatuses,
    required this.nextAction,
    required this.blockerReason,
    required this.planningNotes,
    required this.lastReviewedAt,
    required this.createdAt,
    required this.updatedAt,
    required this.originKind,
    required this.showInMainWorkboard,
    this.planningValidationIssues = const [],
  });

  bool get isWorkItem => kind == workItemKind;
  bool get isLlmQueueItem => kind == llmQueueKind;
  bool get isBlocked => boardGroup == 'blocked';
  bool get blocksProgress => workloadBlocksProgress(
    readiness: readiness,
    status: status,
    blockerReason: blockerReason,
  );
  bool get isReviewNeeded => boardGroup == 'review_needed';
  bool get hasInvalidPlanningData => planningValidationIssues.isNotEmpty;
  bool get isHighPriority => priority == 'high' || priority == 'urgent';
  bool requiresRevalidation(DateTime now) =>
      boardGroup == 'ready' && isStale(now);

  bool isStale(DateTime now) {
    final reviewedAt = lastReviewedAt;
    if (reviewedAt == null) return true;
    return reviewedAt.isBefore(now.subtract(const Duration(days: 14)));
  }

  List<String> staleReasons(DateTime now) {
    final reasons = <String>[];
    final reviewedAt = lastReviewedAt;
    if (reviewedAt == null) {
      reasons.add(
        originKind == 'imported_checklist'
            ? 'imported_template_unreviewed'
            : 'no_last_reviewed_at',
      );
    } else if (reviewedAt.isBefore(now.subtract(const Duration(days: 14)))) {
      reasons.add('old_last_reviewed_at');
    }
    if (originKind == 'placeholder') {
      reasons.add('placeholder_title');
    }
    return reasons;
  }

  int score(DateTime now) => WorkloadPlanner.scoreCard(this, now: now);

  Map<String, Object?> toJson({DateTime? now}) {
    final resolvedNow = now ?? DateTime.now();
    return {
      'kind': kind,
      'id': id,
      'projectId': projectId,
      'projectTitle': projectTitle,
      'title': title,
      'owner': owner,
      'readiness': readiness,
      'boardGroup': boardGroup,
      'size': size,
      'risk': risk,
      'suggestedActor': suggestedActor,
      'verificationNeeded': verificationNeeded,
      'priority': priority,
      'status': status,
      'blocksProgress': blocksProgress,
      'dueAt': dueAt?.toIso8601String(),
      'workItemId': workItemId,
      'llmTaskId': llmTaskId,
      'linkedLlmTaskIds': linkedLlmTaskIds,
      'linkedLlmTaskStatuses': linkedLlmTaskStatuses,
      'llmQueueLinked': linkedLlmTaskIds.isNotEmpty || llmTaskId != null,
      'nextAction': nextAction,
      'blockerReason': blockerReason,
      'planningNotes': planningNotes,
      'lastReviewedAt': lastReviewedAt?.toIso8601String(),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
      'stale': isStale(resolvedNow),
      'staleReasons': staleReasons(resolvedNow),
      'originKind': originKind,
      'showInMainWorkboard': showInMainWorkboard,
      'planningValidationIssues': planningValidationIssues,
      'hasInvalidPlanningData': hasInvalidPlanningData,
      'requiresRevalidation': requiresRevalidation(resolvedNow),
      'score': score(resolvedNow),
    };
  }
}

class WorkloadSnapshot {
  final DateTime generatedAt;
  final WorkloadFilters filters;
  final List<WorkloadCard> cards;
  final List<WorkloadCard> suggestedNextItems;
  final List<WorkloadCard> planningCandidateItems;
  final List<WorkloadCard> reviewNeededItems;
  final List<WorkloadCard> revalidationItems;
  final int suggestedNextTotal;
  final int reviewNeededTotal;
  final int revalidationTotal;
  final Map<String, int> countsByGroup;
  final Map<String, int> tasksByActor;
  final Map<String, int> tasksByRisk;
  final Map<String, int> tasksByOrigin;
  final int staleTasks;
  final int demotedImportedChecklistTasks;
  final Map<String, String> capsuleRevisionByProject;
  final Set<String> unrecordedCapsuleProjects;

  const WorkloadSnapshot({
    required this.generatedAt,
    required this.filters,
    required this.cards,
    required this.suggestedNextItems,
    required this.planningCandidateItems,
    required this.reviewNeededItems,
    required this.revalidationItems,
    required this.suggestedNextTotal,
    required this.reviewNeededTotal,
    required this.revalidationTotal,
    required this.countsByGroup,
    required this.tasksByActor,
    required this.tasksByRisk,
    required this.tasksByOrigin,
    required this.staleTasks,
    required this.demotedImportedChecklistTasks,
    this.capsuleRevisionByProject = const {},
    this.unrecordedCapsuleProjects = const {},
  });

  WorkloadSnapshot withCapsuleProjection({
    required Map<String, String> capsuleRevisionByProject,
    required Set<String> unrecordedCapsuleProjects,
  }) => WorkloadSnapshot(
    generatedAt: generatedAt,
    filters: filters,
    cards: cards,
    suggestedNextItems: suggestedNextItems,
    planningCandidateItems: planningCandidateItems,
    reviewNeededItems: reviewNeededItems,
    revalidationItems: revalidationItems,
    suggestedNextTotal: suggestedNextTotal,
    reviewNeededTotal: reviewNeededTotal,
    revalidationTotal: revalidationTotal,
    countsByGroup: countsByGroup,
    tasksByActor: tasksByActor,
    tasksByRisk: tasksByRisk,
    tasksByOrigin: tasksByOrigin,
    staleTasks: staleTasks,
    demotedImportedChecklistTasks: demotedImportedChecklistTasks,
    capsuleRevisionByProject: Map.unmodifiable(capsuleRevisionByProject),
    unrecordedCapsuleProjects: Set.unmodifiable(unrecordedCapsuleProjects),
  );

  int get readyTasks => countsByGroup['ready'] ?? 0;
  int get blockedTasks => countsByGroup['blocked'] ?? 0;
  int get blockedBoardGroupTasks => blockedTasks;
  int get blocksProgressTasks =>
      cards.where((card) => card.blocksProgress).length;
  int get reviewNeededTasks => countsByGroup['review_needed'] ?? 0;
  int get workItems =>
      cards.where((card) => card.kind == WorkloadCard.workItemKind).length;
  int get llmQueueItems =>
      cards.where((card) => card.kind == WorkloadCard.llmQueueKind).length;

  Map<String, Object?> toJson() => {
    'schema': 'atlas.workload_snapshot.v1',
    'generatedAt': generatedAt.toIso8601String(),
    'filters': filters.toJson(),
    'projection': {
      'authority': 'accepted_capsule_and_operational_records',
      'capsuleRevisionByProject': capsuleRevisionByProject,
      'unrecordedCapsuleProjects': unrecordedCapsuleProjects.toList()..sort(),
    },
    'counts': {
      'total': cards.length,
      'ready': readyTasks,
      'blocked': blockedTasks,
      'blockedBoardGroup': blockedBoardGroupTasks,
      'blocksProgress': blocksProgressTasks,
      'reviewNeeded': reviewNeededTasks,
      'revalidationNeeded': revalidationTotal,
      'stale': staleTasks,
      'workItems': workItems,
      'llmQueueItems': llmQueueItems,
      'byGroup': countsByGroup,
      'byActor': tasksByActor,
      'byRisk': tasksByRisk,
      'byOrigin': tasksByOrigin,
      'demotedImportedChecklist': demotedImportedChecklistTasks,
    },
    'suggestedNextItems': suggestedNextItems
        .map((card) => card.toJson(now: generatedAt))
        .toList(growable: false),
    'suggestedNextTotal': suggestedNextTotal,
    'executionCandidates': suggestedNextItems
        .map((card) => card.toJson(now: generatedAt))
        .toList(growable: false),
    'planningCandidateItems': planningCandidateItems
        .map((card) => card.toJson(now: generatedAt))
        .toList(growable: false),
    'reviewNeededItems': reviewNeededItems
        .map((card) => card.toJson(now: generatedAt))
        .toList(growable: false),
    'reviewNeededTotal': reviewNeededTotal,
    'revalidationItems': revalidationItems
        .map((card) => card.toJson(now: generatedAt))
        .toList(growable: false),
    'revalidationTotal': revalidationTotal,
    'cards': cards
        .map((card) => card.toJson(now: generatedAt))
        .toList(growable: false),
  };
}

class WorkloadPlanner {
  static List<WorkloadCard> buildCards({
    required List<Project> projects,
    required List<Stage> stages,
    required List<WorkItem> workItems,
    required List<LlmTaskQueueItem> llmTasks,
  }) {
    final projectsById = {for (final project in projects) project.id: project};
    final stagesById = {for (final stage in stages) stage.id: stage};
    final tasksByWorkItemId = <String, List<LlmTaskQueueItem>>{};
    for (final task in llmTasks) {
      final workItemId = cleanWorkloadText(task.workItemId);
      if (workItemId == null) continue;
      tasksByWorkItemId.putIfAbsent(workItemId, () => []).add(task);
    }

    final cards = <WorkloadCard>[];
    for (final item in workItems) {
      final stage = stagesById[item.stageId];
      final project = stage == null ? null : projectsById[stage.projectId];
      if (stage == null || project == null) continue;
      final linkedTasks = tasksByWorkItemId[item.id] ?? const [];
      final planning = _validatedPlanning(
        readiness: item.readiness,
        size: item.size,
        risk: item.risk,
        actor: item.suggestedActor,
        verification: item.verificationNeeded,
      );
      final readiness = planning.readiness;
      final blockerReason = cleanWorkloadText(item.blockedReason);
      final status = item.status.trim().isEmpty ? 'next' : item.status.trim();
      final originKind = _originKindForWorkItem(item);
      cards.add(
        WorkloadCard(
          kind: WorkloadCard.workItemKind,
          id: item.id,
          projectId: project.id,
          projectTitle: project.title,
          title: item.title,
          owner: cleanWorkloadText(item.owner),
          readiness: readiness,
          boardGroup: boardGroupFor(
            readiness: readiness,
            status: status,
            blockerReason: blockerReason,
          ),
          size: planning.size,
          risk: planning.risk,
          suggestedActor: planning.actor,
          verificationNeeded: planning.verification,
          priority: item.priority.trim().isEmpty ? 'normal' : item.priority,
          status: status,
          dueAt: item.dueAt,
          workItemId: item.id,
          llmTaskId: null,
          linkedLlmTaskIds: linkedTasks
              .map((task) => task.id)
              .toList(growable: false),
          linkedLlmTaskStatuses: linkedTasks
              .map((task) => task.status)
              .toList(growable: false),
          nextAction: cleanWorkloadText(item.nextAction),
          blockerReason: blockerReason,
          planningNotes: cleanWorkloadText(item.planningNotes),
          lastReviewedAt: item.lastReviewedAt,
          createdAt: item.createdAt,
          updatedAt: item.updatedAt,
          originKind: originKind,
          showInMainWorkboard: _showInMainWorkboard(originKind),
          planningValidationIssues: planning.issues,
        ),
      );
    }

    for (final task in llmTasks) {
      final project = projectsById[task.projectId];
      if (project == null) continue;
      final planning = _validatedPlanning(
        readiness: task.readiness,
        size: task.size,
        risk: task.risk,
        actor: task.suggestedActor,
        verification: task.verificationNeeded,
      );
      final readiness = planning.readiness;
      final blockerReason = cleanWorkloadText(task.blockerReason);
      final originKind = _originKindForLlmTask(task);
      cards.add(
        WorkloadCard(
          kind: WorkloadCard.llmQueueKind,
          id: task.id,
          projectId: project.id,
          projectTitle: project.title,
          title: task.title,
          owner: null,
          readiness: readiness,
          boardGroup: boardGroupFor(
            readiness: readiness,
            status: task.status,
            blockerReason: blockerReason,
            isQueueItem: true,
          ),
          size: planning.size,
          risk: planning.risk,
          suggestedActor: planning.actor,
          verificationNeeded: planning.verification,
          priority: task.priority.trim().isEmpty ? 'normal' : task.priority,
          status: task.status,
          dueAt: null,
          workItemId: cleanWorkloadText(task.workItemId),
          llmTaskId: task.id,
          linkedLlmTaskIds: const [],
          linkedLlmTaskStatuses: const [],
          nextAction: cleanWorkloadText(task.nextAction),
          blockerReason: blockerReason,
          planningNotes: cleanWorkloadText(task.planningNotes),
          lastReviewedAt: task.lastReviewedAt,
          createdAt: task.createdAt,
          updatedAt: task.updatedAt,
          originKind: originKind,
          showInMainWorkboard: _showInMainWorkboard(originKind),
          planningValidationIssues: planning.issues,
        ),
      );
    }

    cards.sort((a, b) {
      final group = _groupRank(
        a.boardGroup,
      ).compareTo(_groupRank(b.boardGroup));
      if (group != 0) return group;
      return b.updatedAt.compareTo(a.updatedAt);
    });
    return cards;
  }

  static WorkloadSnapshot snapshot({
    required List<WorkloadCard> cards,
    WorkloadFilters filters = const WorkloadFilters(),
    DateTime? now,
    int suggestionLimit = 5,
  }) {
    final generatedAt = now ?? DateTime.now();
    final filtered = applyFilters(cards, filters, now: generatedAt);
    final countsByGroup = <String, int>{
      for (final group in workloadBoardGroups) group: 0,
    };
    final byActor = <String, int>{};
    final byRisk = <String, int>{};
    final byOrigin = <String, int>{};
    var stale = 0;
    for (final card in filtered) {
      countsByGroup[card.boardGroup] =
          (countsByGroup[card.boardGroup] ?? 0) + 1;
      byActor[card.suggestedActor] = (byActor[card.suggestedActor] ?? 0) + 1;
      byRisk[card.risk] = (byRisk[card.risk] ?? 0) + 1;
      byOrigin[card.originKind] = (byOrigin[card.originKind] ?? 0) + 1;
      if (card.isStale(generatedAt)) stale++;
    }
    final demoteImportedChecklist = filters.projectId == null;
    final executionCandidates =
        filtered
            .where(
              (card) => _isExecutionCandidate(
                card,
                now: generatedAt,
                demoteImportedChecklist: demoteImportedChecklist,
              ),
            )
            .toList(growable: false)
          ..sort((a, b) {
            final score = a.score(generatedAt).compareTo(b.score(generatedAt));
            if (score != 0) return score;
            return b.updatedAt.compareTo(a.updatedAt);
          });
    final planningCandidates =
        filtered.where(_isPlanningCandidate).toList(growable: false)
          ..sort((a, b) {
            final score = a.score(generatedAt).compareTo(b.score(generatedAt));
            if (score != 0) return score;
            return b.updatedAt.compareTo(a.updatedAt);
          });
    final revalidation =
        filtered
            .where((card) => card.requiresRevalidation(generatedAt))
            .toList(growable: false)
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final explicitReview =
        filtered
            .where((card) => card.boardGroup == 'review_needed')
            .toList(growable: false)
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    final reviewNeeded = <WorkloadCard>[...explicitReview, ...revalidation];
    return WorkloadSnapshot(
      generatedAt: generatedAt,
      filters: filters,
      cards: List.unmodifiable(filtered),
      suggestedNextItems: List.unmodifiable(
        executionCandidates.take(suggestionLimit),
      ),
      planningCandidateItems: List.unmodifiable(
        planningCandidates.take(suggestionLimit),
      ),
      reviewNeededItems: List.unmodifiable(reviewNeeded.take(suggestionLimit)),
      revalidationItems: List.unmodifiable(revalidation.take(suggestionLimit)),
      suggestedNextTotal: executionCandidates.length,
      reviewNeededTotal: reviewNeeded.length,
      revalidationTotal: revalidation.length,
      countsByGroup: Map.unmodifiable(countsByGroup),
      tasksByActor: Map.unmodifiable(byActor),
      tasksByRisk: Map.unmodifiable(byRisk),
      tasksByOrigin: Map.unmodifiable(byOrigin),
      staleTasks: stale,
      demotedImportedChecklistTasks: demoteImportedChecklist
          ? filtered
                .where(
                  (card) =>
                      card.originKind == 'imported_checklist' &&
                      card.boardGroup == 'ready',
                )
                .length
          : 0,
    );
  }

  static List<WorkloadCard> applyFilters(
    List<WorkloadCard> cards,
    WorkloadFilters filters, {
    DateTime? now,
  }) {
    final generatedAt = now ?? DateTime.now();
    final readiness = filters.readiness == null
        ? null
        : requireWorkloadOption(
            filters.readiness,
            field: 'readiness',
            allowedValues: workloadReadinessValues,
          );
    final actor = filters.actor == null
        ? null
        : requireWorkloadOption(
            filters.actor,
            field: 'actor',
            allowedValues: workloadActorValues,
          );
    final risk = filters.risk == null
        ? null
        : requireWorkloadOption(
            filters.risk,
            field: 'risk',
            allowedValues: workloadRiskValues,
          );
    final size = filters.size == null
        ? null
        : requireWorkloadOption(
            filters.size,
            field: 'size',
            allowedValues: workloadSizeValues,
          );
    return cards
        .where((card) {
          if (filters.projectId != null &&
              card.projectId != filters.projectId) {
            return false;
          }
          if (readiness != null) {
            if (card.readiness != readiness && card.boardGroup != readiness) {
              return false;
            }
          }
          if (actor != null && card.suggestedActor != actor) {
            return false;
          }
          if (risk != null && card.risk != risk) {
            return false;
          }
          if (size != null && card.size != size) {
            return false;
          }
          if (filters.blockedOnly && !card.isBlocked) return false;
          if (filters.blocksProgressOnly && !card.blocksProgress) return false;
          if (filters.reviewNeededOnly && !card.isReviewNeeded) return false;
          if (filters.staleOnly && !card.isStale(generatedAt)) return false;
          if (filters.highPriorityOnly && !card.isHighPriority) return false;
          return true;
        })
        .toList(growable: false);
  }

  static String boardGroupFor({
    required String readiness,
    required String status,
    String? blockerReason,
    bool isQueueItem = false,
  }) {
    final cleanStatus = status.trim().toLowerCase();
    if (cleanStatus == 'done' ||
        cleanStatus == 'archived' ||
        cleanStatus == 'completed' ||
        cleanStatus == 'cancelled') {
      return 'done_closed';
    }
    if (cleanStatus == 'doing' || cleanStatus == 'leased') {
      return 'in_progress';
    }
    if (readiness == 'review_needed' || cleanStatus == 'failed') {
      return 'review_needed';
    }
    if (readiness == 'blocked' ||
        cleanStatus == 'waiting' ||
        cleanWorkloadText(blockerReason) != null) {
      return 'blocked';
    }
    if (readiness == 'needs_decision' || readiness == 'needs_context') {
      return 'needs_decision';
    }
    return 'ready';
  }

  static int scoreCard(WorkloadCard card, {DateTime? now}) {
    final generatedAt = now ?? DateTime.now();
    var score = switch (card.boardGroup) {
      'ready' => 0,
      'needs_decision' => card.readiness == 'needs_context' ? 12 : 20,
      'blocked' => 80,
      _ => 200,
    };
    score += switch (card.priority) {
      'urgent' => 0,
      'high' => 4,
      'normal' => 8,
      'low' => 12,
      _ => 10,
    };
    score += switch (card.size) {
      'tiny' => 0,
      'small' => 2,
      'medium' => 5,
      'large' => 10,
      _ => 6,
    };
    score += switch (card.risk) {
      'docs_only' => 0,
      'low_code' => 2,
      'medium_code' => 5,
      'db_schema' => 8,
      'release' => 9,
      'external_facing' => 10,
      _ => 6,
    };
    final dueAt = card.dueAt;
    if (dueAt != null) {
      final today = DateTime(
        generatedAt.year,
        generatedAt.month,
        generatedAt.day,
      );
      if (dueAt.isBefore(today)) {
        score -= 8;
      } else if (dueAt.isBefore(today.add(const Duration(days: 1)))) {
        score -= 4;
      }
    }
    if (card.isStale(generatedAt)) score += 40;
    return score;
  }

  static bool _isExecutionCandidate(
    WorkloadCard card, {
    required DateTime now,
    bool demoteImportedChecklist = false,
  }) =>
      card.boardGroup == 'ready' &&
      !card.hasInvalidPlanningData &&
      !card.requiresRevalidation(now) &&
      (!demoteImportedChecklist || card.originKind != 'imported_checklist');

  static bool _isPlanningCandidate(WorkloadCard card) =>
      card.boardGroup == 'needs_decision' &&
      (card.readiness == 'needs_decision' || card.readiness == 'needs_context');

  static int _groupRank(String group) => switch (group) {
    'ready' => 0,
    'needs_decision' => 1,
    'blocked' => 2,
    'in_progress' => 3,
    'review_needed' => 4,
    'done_closed' => 5,
    _ => 6,
  };

  static String _originKindForWorkItem(WorkItem item) {
    final source = cleanWorkloadText(item.source)?.toLowerCase() ?? '';
    if (_looksLikeImportedChecklist(item.title, source)) {
      return 'imported_checklist';
    }
    if (_looksLikePlaceholderTitle(item.title)) return 'placeholder';
    if (source.contains('atlas agent proposal')) return 'agent_proposal';
    if (source.contains('local_refresh')) return 'local_refresh';
    return item.source == null ? 'manual' : 'imported_work_item';
  }

  static String _originKindForLlmTask(LlmTaskQueueItem task) {
    final contextSource = cleanWorkloadText(
      task.context['source']?.toString(),
    )?.toLowerCase();
    final createdBy = task.createdBy.trim().toLowerCase();
    if (_looksLikeImportedChecklist(task.title, contextSource ?? createdBy)) {
      return 'imported_checklist';
    }
    if (_looksLikePlaceholderTitle(task.title)) return 'placeholder';
    if (contextSource == 'workboard_bulk_action' ||
        createdBy == 'ui_planning') {
      return 'workboard_generated';
    }
    if (contextSource == 'project_detail_header' || createdBy == 'ui') {
      return 'manual';
    }
    if (createdBy == 'codex' || contextSource == 'codex') {
      return 'agent_generated';
    }
    return 'llm_queue';
  }

  static bool _showInMainWorkboard(String originKind) =>
      originKind != 'imported_checklist';

  static bool _looksLikeImportedChecklist(String title, String source) {
    final normalizedTitle = title.trim().toLowerCase();
    final isLocalRefresh = source.startsWith('local_refresh:');
    return source.contains('runtime manifest') ||
        source.contains('launcher manifest') ||
        normalizedTitle.contains('runtime manifest') ||
        normalizedTitle == 'launch project' ||
        normalizedTitle == 'launch the project from the configured launcher.' ||
        (isLocalRefresh &&
            normalizedTitle.startsWith('launch the project from ')) ||
        normalizedTitle == 'run health checks' ||
        normalizedTitle.startsWith('run health checks ') ||
        normalizedTitle == 'run manifest test command' ||
        normalizedTitle.startsWith('run the manifest test command') ||
        normalizedTitle == 'run manifest build command' ||
        normalizedTitle.startsWith('run the manifest build command') ||
        normalizedTitle == 'let the runtime manifest update metadata' ||
        normalizedTitle.startsWith('let the runtime manifest update ') ||
        (isLocalRefresh &&
            normalizedTitle.startsWith('let ') &&
            normalizedTitle.contains(' update .project/') &&
            normalizedTitle.contains(' validation metadata after each check'));
  }

  static bool _looksLikePlaceholderTitle(String title) {
    final normalized = title.trim().toLowerCase();
    return normalized == 'test review' ||
        normalized == 'test' ||
        RegExp(r'^test\d*$').hasMatch(normalized);
  }
}
