import '../../core/api/api_exception.dart';
import 'study_session.dart';
import 'session_repository.dart';

class FakeSessionRepository implements SessionRepository {
  final List<StudySession> _items = [
    StudySession(
      id: 's1',
      title: 'Flutter practice',
      subject: 'Mobile development',
      startsAt: DateTime.now().add(const Duration(days: 1)),
      durationMinutes: 60,
    ),
    StudySession(
      id: 's2',
      title: 'Read chapter 3',
      subject: 'Software design',
      startsAt: DateTime.now().add(const Duration(days: 2)),
      durationMinutes: 45,
    ),
  ];

  bool failNextRequest = false;
  int _nextId = 3;

  void _checkFailure() {
    if (!failNextRequest) return;
    failNextRequest = false;
    throw const NoConnectionException();
  }

  @override
  Future<List<StudySession>> getAll() async {
    _checkFailure();
    return List.unmodifiable(_items);
  }

  @override
  Future<StudySession> getById(String id) async {
    _checkFailure();
    for (final item in _items) {
      if (item.id == id) return item;
    }
    throw const NotFoundException();
  }

  @override
  Future<StudySession> save(StudySession session) async {
    _checkFailure();
    final index = _items.indexWhere((item) => item.id == session.id);
    if (index == -1) {
      final saved = session.copyWith(id: 's${_nextId++}');
      _items.add(saved);
      return saved;
    }
    _items[index] = session;
    return session;
  }

  @override
  Future<void> delete(String id) async {
    _checkFailure();
    _items.removeWhere((item) => item.id == id);
  }
}
