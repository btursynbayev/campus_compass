import 'dart:async';

import 'package:campus_compass/core/api/api_exception.dart';
import 'package:campus_compass/features/sessions/fake_session_repository.dart';
import 'package:campus_compass/features/sessions/session_controller.dart';
import 'package:campus_compass/features/sessions/session_repository.dart';
import 'package:campus_compass/features/sessions/study_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('session controller shows the planned sessions', () async {
    final controller = SessionController(FakeSessionRepository());
    await controller.load();
    expect(controller.sessions, hasLength(2));
    expect(controller.apiError, isNull);
    controller.dispose();
  });

  test('session controller reports an offline failure', () async {
    final repository = FakeSessionRepository()..failNextRequest = true;
    final controller = SessionController(repository);
    await controller.load();
    expect(controller.apiError, isA<NoConnectionException>());
    controller.dispose();
  });

  test('fake session repository reads a session by id', () async {
    final repository = FakeSessionRepository();
    final session = await repository.getById('s1');
    expect(session.title, 'Flutter practice');
  });

  test('fake session repository assigns stable IDs to new sessions', () async {
    final repository = FakeSessionRepository();
    final saved = await repository.save(_session());
    expect(saved.id, 's3');
    expect((await repository.getAll()).last.id, 's3');
  });

  test('session save does not notify after controller disposal', () async {
    final repository = _SlowSessionRepository();
    final controller = SessionController(repository);
    var notifications = 0;
    controller.addListener(() => notifications++);

    final pending = controller.save(_session());
    expect(notifications, 1);
    controller.dispose();
    repository.saveCompleter.complete(_session());
    expect(await pending, isNotNull);
    expect(notifications, 1);
  });
}

class _SlowSessionRepository implements SessionRepository {
  final saveCompleter = Completer<StudySession>();

  @override
  Future<List<StudySession>> getAll() async => const [];

  @override
  Future<StudySession> getById(String id) async => _session();

  @override
  Future<StudySession> save(StudySession session) => saveCompleter.future;

  @override
  Future<void> delete(String id) async {}
}

StudySession _session() => StudySession(
  id: 'new-session',
  title: 'Practice',
  subject: 'Dart',
  startsAt: DateTime(2026, 12, 4),
  durationMinutes: 45,
);
