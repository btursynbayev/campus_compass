import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import '../../core/env.dart';
import 'study_session.dart';
import 'session_repository.dart';

class HttpSessionRepository implements SessionRepository {
  HttpSessionRepository(this._api);
  final ApiClient _api;

  String _path([String? id]) =>
      '${Env.sessionsPath}${id == null ? '' : '/${Uri.encodeComponent(id)}'}';

  @override
  Future<StudySession> getById(String id) async {
    final data = await _api.getJson(_path(id));
    if (data is! Map<String, dynamic>) {
      _logBadResponse('session.object');
      throw const BadResponseException('session', 'object');
    }
    try {
      return StudySession.fromJson(data);
    } on TypeError {
      _logBadResponse('session.field');
      throw const BadResponseException('session', 'field type');
    } on FormatException {
      _logBadResponse('session.date');
      throw const BadResponseException('session', 'date');
    }
  }

  @override
  Future<List<StudySession>> getAll() async {
    final data = await _api.getJson(_path());
    if (data is! List<dynamic>) {
      _logBadResponse('sessions.list');
      throw const BadResponseException('sessions', 'list');
    }
    return data.map((item) {
      if (item is! Map<String, dynamic>) {
        _logBadResponse('session.object');
        throw const BadResponseException('session', 'object');
      }
      try {
        return StudySession.fromJson(item);
      } on TypeError {
        _logBadResponse('session.field');
        throw const BadResponseException('session', 'field type');
      } on FormatException {
        _logBadResponse('session.date');
        throw const BadResponseException('session', 'date');
      }
    }).toList();
  }

  @override
  Future<StudySession> save(StudySession session) async {
    final creating = session.id.startsWith('new-');
    final response = await _api.sendJson(
      creating ? 'POST' : 'PUT',
      _path(creating ? null : session.id),
      body: session.toJson()..remove('id'),
    );
    final expectedStatus = creating ? 201 : 200;
    if (response.statusCode != expectedStatus) {
      throw ServerException(response.statusCode);
    }
    if (!creating || response.body.isEmpty) return session;
    try {
      final data = _decodeObject(response.body);
      final id = data['id'] as String?;
      return id == null ? session : session.copyWith(id: id);
    } on TypeError {
      _logBadResponse('session.id');
      throw const BadResponseException('session', 'id');
    } on FormatException {
      _logBadResponse('session.json');
      throw const BadResponseException('session', 'json');
    }
  }

  @override
  Future<void> delete(String id) async {
    final response = await _api.sendJson('DELETE', _path(id));
    if (response.statusCode != 200 && response.statusCode != 204) {
      throw ServerException(response.statusCode);
    }
  }

  Map<String, dynamic> _decodeObject(String body) {
    final decoded = jsonDecode(body);
    if (decoded is! Map<String, dynamic>) {
      _logBadResponse('session.object');
      throw const BadResponseException('session', 'object');
    }
    return decoded;
  }

  void _logBadResponse(String field) {
    if (kDebugMode) developer.log('Invalid $field', name: 'api');
  }
}
