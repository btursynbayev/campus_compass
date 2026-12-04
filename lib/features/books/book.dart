import 'book_author.dart';

class Book {
  const Book({
    required this.id,
    required this.title,
    required this.author,
    required this.year,
    required this.subjects,
    this.description,
  });

  final String id;
  final String title;
  final BookAuthor author;
  final int year;
  final List<String> subjects;
  final String? description;

  Book copyWith({
    String? id,
    String? title,
    BookAuthor? author,
    int? year,
    List<String>? subjects,
    String? description,
  }) => Book(
    id: id ?? this.id,
    title: title ?? this.title,
    author: author ?? this.author,
    year: year ?? this.year,
    subjects: subjects ?? this.subjects,
    description: description ?? this.description,
  );

  factory Book.fromJson(Map<String, dynamic> json) {
    final nestedAuthor = json['author'];
    if (nestedAuthor is Map<String, dynamic>) {
      return Book(
        id: json['key'] as String,
        title: json['title'] as String,
        author: BookAuthor.fromJson(nestedAuthor),
        year: (json['first_publish_year'] as num?)?.toInt() ?? 0,
        subjects: (json['subject'] as List<dynamic>? ?? const [])
            .whereType<String>()
            .take(4)
            .toList(),
        description: json['description'] as String?,
      );
    }
    final authorNames = json['author_name'] as List<dynamic>? ?? const [];
    final authorKeys = json['author_key'] as List<dynamic>? ?? const [];
    final subjects = json['subject'] as List<dynamic>? ?? const [];
    return Book(
      id: json['key'] as String,
      title: json['title'] as String? ?? 'Untitled',
      author: BookAuthor.fromJson({
        'name': authorNames.isEmpty
            ? 'Unknown author'
            : authorNames.first as String,
        'key': authorKeys.isEmpty ? null : authorKeys.first as String,
      }),
      year: (json['first_publish_year'] as num?)?.toInt() ?? 0,
      subjects: subjects.whereType<String>().take(4).toList(),
      description: json['description'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
    'key': id,
    'title': title,
    'author': author.toJson(),
    'first_publish_year': year,
    'subject': subjects,
    'description': description,
  };
}
