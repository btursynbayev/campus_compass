import '../books/book.dart';

class StudySession {
  const StudySession({
    required this.id,
    required this.title,
    required this.subject,
    required this.startsAt,
    required this.durationMinutes,
    this.book,
  });

  final String id;
  final String title;
  final String subject;
  final DateTime startsAt;
  final int durationMinutes;
  final Book? book;

  DateTime get endsAt => startsAt.add(Duration(minutes: durationMinutes));
  bool get isUpcoming => endsAt.isAfter(DateTime.now());

  factory StudySession.fromJson(Map<String, dynamic> json) {
    final rawBook = json['book'];
    if (rawBook != null && rawBook is! Map<String, dynamic>) {
      throw const FormatException('Session book must be an object.');
    }
    return StudySession(
      id: json['id'] as String,
      title: json['title'] as String,
      subject: json['subject'] as String,
      startsAt: DateTime.parse(json['startsAt'] as String),
      durationMinutes: (json['durationMinutes'] as num).toInt(),
      book: rawBook == null ? null : Book.fromJson(rawBook),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'subject': subject,
    'startsAt': startsAt.toIso8601String(),
    'durationMinutes': durationMinutes,
    'book': book?.toJson(),
  };

  StudySession copyWith({
    String? id,
    String? title,
    String? subject,
    DateTime? startsAt,
    int? durationMinutes,
    Book? book,
  }) => StudySession(
    id: id ?? this.id,
    title: title ?? this.title,
    subject: subject ?? this.subject,
    startsAt: startsAt ?? this.startsAt,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    book: book ?? this.book,
  );
}
