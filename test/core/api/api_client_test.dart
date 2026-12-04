import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:campus_compass/core/api/api_client.dart';
import 'package:campus_compass/core/api/api_exception.dart';

import '../../helpers/memory_token_store.dart';

void main() {
  test('adds the stored bearer token and builds an HTTPS URI', () async {
    final tokens = MemoryTokenStore()..token = 'sample-token';
    final client = MockClient((request) async {
      expect(
        request.url,
        Uri.https('api.example.test', '/books', {'q': 'dart'}),
      );
      expect(request.headers['Authorization'], 'Bearer sample-token');
      return http.Response('{"ok":true}', 200);
    });
    final api = ApiClient(
      client,
      host: 'api.example.test',
      secureStore: tokens,
    );

    expect(await api.getJson('/books', query: {'q': 'dart'}), {'ok': true});
  });

  test('maps 401 to UnauthorizedException', () async {
    final api = _apiWithStatus(401);
    await expectLater(
      api.getJson('/items'),
      throwsA(isA<UnauthorizedException>()),
    );
  });

  test('maps 404 to NotFoundException', () async {
    final api = _apiWithStatus(404);
    await expectLater(api.getJson('/items'), throwsA(isA<NotFoundException>()));
  });

  test('maps 503 to ServerException with its status', () async {
    final api = _apiWithStatus(503);
    await expectLater(
      api.getJson('/items'),
      throwsA(
        isA<ServerException>().having(
          (error) => error.statusCode,
          'status',
          503,
        ),
      ),
    );
  });

  test('maps socket errors to NoConnectionException', () async {
    final client = MockClient(
      (_) async => throw const SocketException('offline'),
    );
    final api = ApiClient(
      client,
      host: 'api.example.test',
      secureStore: MemoryTokenStore(),
    );
    await expectLater(
      api.getJson('/items'),
      throwsA(isA<NoConnectionException>()),
    );
  });

  test('maps timeouts to NoConnectionException', () async {
    final pending = Completer<http.Response>();
    final api = ApiClient(
      MockClient((_) => pending.future),
      host: 'api.example.test',
      secureStore: MemoryTokenStore(),
      timeout: const Duration(milliseconds: 5),
    );
    await expectLater(
      api.getJson('/items'),
      throwsA(isA<NoConnectionException>()),
    );
  });
}

ApiClient _apiWithStatus(int status) => ApiClient(
  MockClient((_) async => http.Response('{}', status)),
  host: 'api.example.test',
  secureStore: MemoryTokenStore(),
);
