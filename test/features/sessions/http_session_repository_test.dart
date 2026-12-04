import 'dart:convert';

import 'package:campus_compass/core/api/api_client.dart';
import 'package:campus_compass/features/sessions/http_session_repository.dart';
import 'package:campus_compass/features/sessions/study_session.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

import '../../helpers/memory_token_store.dart';

void main() {
  test('session repository uses the full CRUD HTTP contract', () async {
    final methods = <String>[];
    final session = _sessionJson('s1');
    final client = MockClient((request) async {
      methods.add(request.method);
      expect(request.url.host, 'api.example.test');
      switch ('${request.method} ${request.url.path}') {
        case 'GET /api/v1/sessions':
          return http.Response(jsonEncode([session]), 200);
        case 'GET /api/v1/sessions/s1':
          return http.Response(jsonEncode(session), 200);
        case 'POST /api/v1/sessions':
          expect(jsonDecode(request.body), isNot(contains('id')));
          return http.Response('{"id":"s2"}', 201);
        case 'PUT /api/v1/sessions/s1':
          expect(jsonDecode(request.body), isNot(contains('id')));
          return http.Response('{}', 200);
        case 'DELETE /api/v1/sessions/s1':
          return http.Response('', 204);
      }
      return http.Response('unexpected request', 500);
    });
    final api = ApiClient(
      client,
      host: 'api.example.test',
      secureStore: MemoryTokenStore(),
    );
    final repository = HttpSessionRepository(api);

    final sessions = await repository.getAll();
    expect(sessions.single.id, 's1');
    expect((await repository.getById('s1')).book?.title, 'Clean Code');
    final created = await repository.save(
      _session('new-draft', title: 'New session'),
    );
    expect(created.id, 's2');
    await repository.save(_session('s1', title: 'Updated session'));
    await repository.delete('s1');

    expect(methods, ['GET', 'GET', 'POST', 'PUT', 'DELETE']);
  });
}

Map<String, dynamic> _sessionJson(String id) => {
  'id': id,
  'title': 'Read Clean Code',
  'subject': 'Software design',
  'startsAt': '2026-12-04T10:00:00.000',
  'durationMinutes': 45,
  'book': {
    'key': '/works/1',
    'title': 'Clean Code',
    'author': {'name': 'Robert C. Martin', 'key': null},
    'first_publish_year': 2008,
    'subject': ['Programming'],
    'description': null,
  },
};

StudySession _session(String id, {required String title}) => StudySession(
  id: id,
  title: title,
  subject: 'Software design',
  startsAt: DateTime(2026, 12, 4, 10),
  durationMinutes: 45,
);
