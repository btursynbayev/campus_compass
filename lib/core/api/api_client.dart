import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../storage/token_store.dart';
import 'api_exception.dart';

class ApiClient {
  factory ApiClient.standard({
    required String host,
    required TokenStore secureStore,
  }) => ApiClient(http.Client(), host: host, secureStore: secureStore);

  ApiClient(
    this._client, {
    required this.host,
    required this.secureStore,
    this.timeout = const Duration(seconds: 10),
  });

  final http.Client _client;
  final String host;
  final TokenStore secureStore;
  final Duration timeout;

  void close() => _client.close();

  Future<dynamic> getJson(String path, {Map<String, String>? query}) async {
    final uri = Uri.https(host, path, query);
    final response = await _send('GET', uri);
    try {
      return jsonDecode(response.body);
    } on FormatException {
      if (kDebugMode) {
        developer.log('Invalid JSON field at $path', name: 'api');
      }
      throw BadResponseException(path, 'json');
    }
  }

  Future<http.Response> sendJson(
    String method,
    String path, {
    Object? body,
  }) async {
    final uri = Uri.https(host, path);
    return _send(method, uri, body: body);
  }

  Future<http.Response> _send(String method, Uri uri, {Object? body}) async {
    final stopwatch = Stopwatch()..start();
    final headers = <String, String>{'Accept': 'application/json'};
    if (body != null) {
      headers['Content-Type'] = 'application/json';
    }
    final token = await secureStore.readToken();
    if (token != null && token.isNotEmpty) {
      headers['Authorization'] = 'Bearer $token';
    }
    try {
      final request = http.Request(method, uri)..headers.addAll(headers);
      if (body != null) request.body = jsonEncode(body);
      Future<http.Response> sendAndReadBody() async {
        final streamed = await _client.send(request);
        return http.Response.fromStream(streamed);
      }

      final response = await sendAndReadBody().timeout(timeout);
      _log(method, uri, response.statusCode, stopwatch);
      _check(response.statusCode);
      return response;
    } on SocketException {
      _log(method, uri, 'network-error', stopwatch);
      throw const NoConnectionException();
    } on TimeoutException {
      _log(method, uri, 'timeout', stopwatch);
      throw const NoConnectionException();
    } on http.ClientException {
      _log(method, uri, 'client-error', stopwatch);
      throw const NoConnectionException();
    }
  }

  void _check(int statusCode) {
    if (statusCode >= 200 && statusCode < 300) return;
    if (statusCode == 401) throw const UnauthorizedException();
    if (statusCode == 404) throw const NotFoundException();
    if (statusCode >= 500) throw ServerException(statusCode);
    if (statusCode >= 400) throw ClientException(statusCode);
    throw BadResponseException('response', 'status $statusCode');
  }

  void _log(String method, Uri uri, Object statusCode, Stopwatch stopwatch) {
    if (kDebugMode) {
      developer.log(
        '$method ${uri.path} $statusCode ${stopwatch.elapsedMilliseconds}ms',
        name: 'api',
      );
    }
  }
}
