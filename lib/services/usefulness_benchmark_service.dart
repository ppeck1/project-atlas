import 'dart:convert';

import '../db/app_db.dart';

const usefulnessRecommendationOutcomes = {'accepted', 'rejected'};
const usefulnessDelegationOutcomes = {
  'not_delegated',
  'completed',
  'failed',
  'cancelled',
};

class UsefulnessBenchmarkSession {
  final String id;
  final DateTime startedAt;
  final DateTime? choiceRecordedAt;
  final String? recommendationOutcome;
  final int contextLookupCount;
  final String? delegationOutcome;
  final DateTime? acceptanceRecordedAt;
  final int reworkCount;
  final DateTime? completedAt;

  const UsefulnessBenchmarkSession({
    required this.id,
    required this.startedAt,
    this.choiceRecordedAt,
    this.recommendationOutcome,
    this.contextLookupCount = 0,
    this.delegationOutcome,
    this.acceptanceRecordedAt,
    this.reworkCount = 0,
    this.completedAt,
  });

  bool get isComplete => completedAt != null;

  Duration? get resumeDuration => choiceRecordedAt?.difference(startedAt);

  Duration? get acceptanceDuration {
    final choice = choiceRecordedAt;
    final accepted = acceptanceRecordedAt;
    return choice == null || accepted == null
        ? null
        : accepted.difference(choice);
  }

  UsefulnessBenchmarkSession copyWith({
    DateTime? choiceRecordedAt,
    String? recommendationOutcome,
    int? contextLookupCount,
    String? delegationOutcome,
    DateTime? acceptanceRecordedAt,
    int? reworkCount,
    DateTime? completedAt,
  }) => UsefulnessBenchmarkSession(
    id: id,
    startedAt: startedAt,
    choiceRecordedAt: choiceRecordedAt ?? this.choiceRecordedAt,
    recommendationOutcome: recommendationOutcome ?? this.recommendationOutcome,
    contextLookupCount: contextLookupCount ?? this.contextLookupCount,
    delegationOutcome: delegationOutcome ?? this.delegationOutcome,
    acceptanceRecordedAt: acceptanceRecordedAt ?? this.acceptanceRecordedAt,
    reworkCount: reworkCount ?? this.reworkCount,
    completedAt: completedAt ?? this.completedAt,
  );

  factory UsefulnessBenchmarkSession.fromJson(Map<String, Object?> json) {
    final id = json['id'];
    final startedAt = DateTime.tryParse('${json['startedAt'] ?? ''}');
    final recommendation = json['recommendationOutcome'];
    final delegation = json['delegationOutcome'];
    final contextLookups = json['contextLookupCount'];
    final rework = json['reworkCount'];
    if (id is! String ||
        id.isEmpty ||
        startedAt == null ||
        contextLookups is! int ||
        contextLookups < 0 ||
        rework is! int ||
        rework < 0 ||
        (recommendation != null &&
            !usefulnessRecommendationOutcomes.contains(recommendation)) ||
        (delegation != null &&
            !usefulnessDelegationOutcomes.contains(delegation))) {
      throw const FormatException('Invalid usefulness benchmark session.');
    }
    return UsefulnessBenchmarkSession(
      id: id,
      startedAt: startedAt,
      choiceRecordedAt: _optionalDate(json['choiceRecordedAt']),
      recommendationOutcome: recommendation as String?,
      contextLookupCount: contextLookups,
      delegationOutcome: delegation as String?,
      acceptanceRecordedAt: _optionalDate(json['acceptanceRecordedAt']),
      reworkCount: rework,
      completedAt: _optionalDate(json['completedAt']),
    );
  }

  Map<String, Object?> toJson() => {
    'id': id,
    'startedAt': startedAt.toUtc().toIso8601String(),
    'choiceRecordedAt': choiceRecordedAt?.toUtc().toIso8601String(),
    'recommendationOutcome': recommendationOutcome,
    'contextLookupCount': contextLookupCount,
    'delegationOutcome': delegationOutcome,
    'acceptanceRecordedAt': acceptanceRecordedAt?.toUtc().toIso8601String(),
    'reworkCount': reworkCount,
    'completedAt': completedAt?.toUtc().toIso8601String(),
  };
}

class UsefulnessBenchmarkSummary {
  final int sessionCount;
  final int completedCount;
  final Duration? medianResumeTime;
  final Duration? medianAcceptanceTime;
  final int acceptedRecommendations;
  final int rejectedRecommendations;
  final int contextLookups;
  final int delegatedCompleted;
  final int delegatedFailed;
  final int reworkCount;

  const UsefulnessBenchmarkSummary({
    required this.sessionCount,
    required this.completedCount,
    required this.medianResumeTime,
    required this.medianAcceptanceTime,
    required this.acceptedRecommendations,
    required this.rejectedRecommendations,
    required this.contextLookups,
    required this.delegatedCompleted,
    required this.delegatedFailed,
    required this.reworkCount,
  });
}

class UsefulnessBenchmarkService {
  static const storageKey = 'usefulness_benchmark_v1';
  static const maxSessions = 200;
  static const maxStorageBytes = 256 * 1024;

  final AppDb db;
  final DateTime Function() _now;

  UsefulnessBenchmarkService(this.db, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  Future<List<UsefulnessBenchmarkSession>> load() async {
    final raw = await db.getMetaString(storageKey);
    if (raw == null || raw.isEmpty) return const [];
    if (utf8.encode(raw).length > maxStorageBytes) {
      throw const FormatException('Usefulness benchmark data is oversized.');
    }
    final decoded = jsonDecode(raw);
    if (decoded is! Map ||
        decoded['schema'] != 'atlas.usefulness_benchmark.v1' ||
        decoded['sessions'] is! List) {
      throw const FormatException('Invalid usefulness benchmark data.');
    }
    final sessions = (decoded['sessions'] as List)
        .map(
          (item) => UsefulnessBenchmarkSession.fromJson(
            (item as Map).map((key, value) => MapEntry('$key', value)),
          ),
        )
        .toList(growable: false);
    if (sessions.length > maxSessions) {
      throw const FormatException(
        'Usefulness benchmark has too many sessions.',
      );
    }
    return sessions;
  }

  Future<UsefulnessBenchmarkSession> start() async {
    final sessions = (await load()).toList();
    final active = sessions.where((session) => !session.isComplete).toList();
    if (active.isNotEmpty) return active.last;
    final now = _now().toUtc();
    final session = UsefulnessBenchmarkSession(
      id: 'benchmark-${now.microsecondsSinceEpoch}',
      startedAt: now,
    );
    sessions.add(session);
    await _save(sessions);
    return session;
  }

  Future<UsefulnessBenchmarkSession> recordChoice({
    required String sessionId,
    required String recommendationOutcome,
    required int contextLookupCount,
  }) {
    if (!usefulnessRecommendationOutcomes.contains(recommendationOutcome)) {
      throw ArgumentError.value(recommendationOutcome, 'recommendationOutcome');
    }
    if (contextLookupCount < 0 || contextLookupCount > 1000) {
      throw ArgumentError.value(contextLookupCount, 'contextLookupCount');
    }
    return _update(
      sessionId,
      (session) => session.copyWith(
        choiceRecordedAt: _now().toUtc(),
        recommendationOutcome: recommendationOutcome,
        contextLookupCount: contextLookupCount,
      ),
    );
  }

  Future<UsefulnessBenchmarkSession> recordDelegation({
    required String sessionId,
    required String outcome,
  }) {
    if (!usefulnessDelegationOutcomes.contains(outcome)) {
      throw ArgumentError.value(outcome, 'outcome');
    }
    return _update(
      sessionId,
      (session) => session.copyWith(delegationOutcome: outcome),
    );
  }

  Future<UsefulnessBenchmarkSession> recordAcceptance({
    required String sessionId,
    required int reworkCount,
  }) {
    if (reworkCount < 0 || reworkCount > 1000) {
      throw ArgumentError.value(reworkCount, 'reworkCount');
    }
    return _update(
      sessionId,
      (session) => session.copyWith(
        acceptanceRecordedAt: _now().toUtc(),
        reworkCount: reworkCount,
      ),
    );
  }

  Future<UsefulnessBenchmarkSession> complete(String sessionId) => _update(
    sessionId,
    (session) => session.copyWith(completedAt: _now().toUtc()),
  );

  UsefulnessBenchmarkSummary summarize(
    Iterable<UsefulnessBenchmarkSession> sessions,
  ) {
    final values = sessions.toList(growable: false);
    return UsefulnessBenchmarkSummary(
      sessionCount: values.length,
      completedCount: values.where((item) => item.isComplete).length,
      medianResumeTime: _median(
        values.map((item) => item.resumeDuration).whereType<Duration>(),
      ),
      medianAcceptanceTime: _median(
        values.map((item) => item.acceptanceDuration).whereType<Duration>(),
      ),
      acceptedRecommendations: values
          .where((item) => item.recommendationOutcome == 'accepted')
          .length,
      rejectedRecommendations: values
          .where((item) => item.recommendationOutcome == 'rejected')
          .length,
      contextLookups: values.fold(
        0,
        (total, item) => total + item.contextLookupCount,
      ),
      delegatedCompleted: values
          .where((item) => item.delegationOutcome == 'completed')
          .length,
      delegatedFailed: values
          .where((item) => item.delegationOutcome == 'failed')
          .length,
      reworkCount: values.fold(0, (total, item) => total + item.reworkCount),
    );
  }

  Future<UsefulnessBenchmarkSession> _update(
    String sessionId,
    UsefulnessBenchmarkSession Function(UsefulnessBenchmarkSession) update,
  ) async {
    final sessions = (await load()).toList();
    final index = sessions.indexWhere((session) => session.id == sessionId);
    if (index < 0) throw StateError('Benchmark session not found.');
    if (sessions[index].isComplete) {
      throw StateError('Benchmark session is already complete.');
    }
    final updated = update(sessions[index]);
    sessions[index] = updated;
    await _save(sessions);
    return updated;
  }

  Future<void> _save(List<UsefulnessBenchmarkSession> sessions) async {
    final retained = sessions.length <= maxSessions
        ? sessions
        : sessions.sublist(sessions.length - maxSessions);
    final encoded = jsonEncode({
      'schema': 'atlas.usefulness_benchmark.v1',
      'privacy': 'local_metrics_only',
      'sessions': retained.map((session) => session.toJson()).toList(),
    });
    if (utf8.encode(encoded).length > maxStorageBytes) {
      throw StateError('Usefulness benchmark storage limit exceeded.');
    }
    await db.setMetaString(storageKey, encoded);
  }
}

DateTime? _optionalDate(Object? value) {
  if (value == null) return null;
  final parsed = DateTime.tryParse('$value');
  if (parsed == null) {
    throw const FormatException('Invalid usefulness benchmark timestamp.');
  }
  return parsed;
}

Duration? _median(Iterable<Duration> values) {
  final sorted = values.map((item) => item.inMilliseconds).toList()..sort();
  if (sorted.isEmpty) return null;
  final middle = sorted.length ~/ 2;
  final milliseconds = sorted.length.isOdd
      ? sorted[middle]
      : ((sorted[middle - 1] + sorted[middle]) / 2).round();
  return Duration(milliseconds: milliseconds);
}
