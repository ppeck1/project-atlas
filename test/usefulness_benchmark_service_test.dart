import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:project_atlas/db/app_db.dart';
import 'package:project_atlas/services/usefulness_benchmark_service.dart';

void main() {
  late AppDb db;
  late DateTime now;
  late UsefulnessBenchmarkService service;

  setUp(() {
    db = AppDb.withExecutor(NativeDatabase.memory());
    now = DateTime.utc(2026, 7, 27, 12);
    service = UsefulnessBenchmarkService(db, now: () => now);
  });

  tearDown(() async {
    await db.close();
  });

  test('records the complete local usefulness benchmark contract', () async {
    final session = await service.start();
    now = now.add(const Duration(seconds: 30));
    await service.recordChoice(
      sessionId: session.id,
      recommendationOutcome: 'accepted',
      contextLookupCount: 2,
    );
    await service.recordDelegation(sessionId: session.id, outcome: 'completed');
    now = now.add(const Duration(minutes: 2));
    await service.recordAcceptance(sessionId: session.id, reworkCount: 1);
    await service.complete(session.id);

    final sessions = await service.load();
    final summary = service.summarize(sessions);
    expect(sessions, hasLength(1));
    expect(sessions.single.resumeDuration, const Duration(seconds: 30));
    expect(sessions.single.acceptanceDuration, const Duration(minutes: 2));
    expect(summary.completedCount, 1);
    expect(summary.acceptedRecommendations, 1);
    expect(summary.contextLookups, 2);
    expect(summary.delegatedCompleted, 1);
    expect(summary.reworkCount, 1);

    final raw = await db.getMetaString(UsefulnessBenchmarkService.storageKey);
    final decoded = jsonDecode(raw!) as Map<String, Object?>;
    expect(decoded['privacy'], 'local_metrics_only');
    expect(raw, isNot(contains('projectId')));
    expect(raw, isNot(contains('title')));
  });

  test('returns the active session instead of creating duplicates', () async {
    final first = await service.start();
    now = now.add(const Duration(minutes: 1));
    final second = await service.start();

    expect(second.id, first.id);
    expect(await service.load(), hasLength(1));
  });

  test('rejects malformed or oversized persisted benchmark data', () async {
    await db.setMetaString(
      UsefulnessBenchmarkService.storageKey,
      '{"schema":"wrong","sessions":[]}',
    );
    await expectLater(service.load(), throwsFormatException);

    await db.setMetaString(
      UsefulnessBenchmarkService.storageKey,
      'x' * (UsefulnessBenchmarkService.maxStorageBytes + 1),
    );
    await expectLater(service.load(), throwsFormatException);
  });
}
