import 'package:campus_compass/features/books/book.dart';
import 'package:campus_compass/features/sessions/study_session.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('session parses duration and derives its end time', () {
    final session = StudySession.fromJson({
      'id': 's1',
      'title': 'Read chapter',
      'subject': 'Design',
      'startsAt': '2026-12-03T10:00:00.000',
      'durationMinutes': 45.0,
    });

    expect(session.endsAt, DateTime(2026, 12, 3, 10, 45));
    expect(StudySession.fromJson(session.toJson()).durationMinutes, 45);
  });

  test('session keeps its selected book joined through JSON', () {
    final book = Book.fromJson({
      'key': '/works/123',
      'title': 'Readable code',
      'author_name': ['A. Writer'],
    });
    final session = StudySession(
      id: 's2',
      title: 'Read a chapter',
      subject: 'Programming',
      startsAt: DateTime(2026, 12, 3),
      durationMinutes: 45,
      book: book,
    );

    expect(
      StudySession.fromJson(session.toJson()).book?.title,
      'Readable code',
    );
  });

  test('session rejects a malformed date', () {
    expect(
      () => StudySession.fromJson({
        'id': 's1',
        'title': 'Read chapter',
        'subject': 'Design',
        'startsAt': 'tomorrow',
        'durationMinutes': 45,
      }),
      throwsFormatException,
    );
  });
}
