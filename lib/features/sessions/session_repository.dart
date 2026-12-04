import 'study_session.dart';

abstract interface class SessionRepository {
  Future<List<StudySession>> getAll();
  Future<StudySession> getById(String id);
  Future<StudySession> save(StudySession session);
  Future<void> delete(String id);
}
