import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'study_session.dart';
import 'session_repository.dart';

class SessionController extends ChangeNotifier {
  SessionController(this._repository);
  final SessionRepository _repository;

  List<StudySession> sessions = const [];
  bool isLoading = false;
  bool isSaving = false;
  final Set<String> _deletingIds = {};
  ApiException? apiError;
  int _requestNumber = 0;
  bool _isDisposed = false;

  Future<void> load() async {
    if (_isDisposed) return;
    final requestNumber = ++_requestNumber;
    isLoading = true;
    apiError = null;
    notifyListeners();
    try {
      final latestSessions = await _repository.getAll();
      if (requestNumber != _requestNumber) return;
      sessions = latestSessions;
    } on ApiException catch (exception) {
      if (requestNumber != _requestNumber) return;
      apiError = exception;
    }
    if (requestNumber == _requestNumber) {
      isLoading = false;
      notifyListeners();
    }
  }

  Future<StudySession?> save(StudySession session) async {
    if (_isDisposed || isSaving) return null;
    isSaving = true;
    apiError = null;
    notifyListeners();
    try {
      final savedSession = await _repository.save(session);
      isSaving = false;
      if (_isDisposed) return savedSession;
      await load();
      return savedSession;
    } on ApiException catch (exception) {
      isSaving = false;
      if (_isDisposed) return null;
      apiError = exception;
      notifyListeners();
      return null;
    }
  }

  Future<bool> delete(String id) async {
    if (_isDisposed || _deletingIds.contains(id)) return false;
    _deletingIds.add(id);
    apiError = null;
    notifyListeners();
    try {
      await _repository.delete(id);
      _deletingIds.remove(id);
      if (_isDisposed) return true;
      await load();
      return true;
    } on ApiException catch (exception) {
      _deletingIds.remove(id);
      if (_isDisposed) return false;
      apiError = exception;
      notifyListeners();
      return false;
    }
  }

  bool isDeleting(String id) => _deletingIds.contains(id);

  @override
  void dispose() {
    _isDisposed = true;
    _requestNumber++;
    super.dispose();
  }
}
