import 'package:campus_compass/features/books/book.dart';
import 'package:campus_compass/features/books/book_author.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('book parses a nested author and round-trips through JSON', () {
    final book = Book.fromJson({
      'key': '/works/123',
      'title': 'Readable code',
      'author_name': ['A. Writer'],
      'author_key': ['OL42A'],
      'first_publish_year': 2022.0,
      'subject': ['Dart', 'Software'],
    });

    expect(book.author.name, 'A. Writer');
    expect(book.year, 2022);
    expect(Book.fromJson(book.toJson()).author.openLibraryKey, 'OL42A');
  });

  test('book rejects an author field with the wrong JSON type', () {
    expect(
      () => Book.fromJson({'key': '/works/1', 'author_name': 42}),
      throwsA(isA<TypeError>()),
    );
  });

  test('author round-trips its name and catalogue key', () {
    const author = BookAuthor(name: 'A. Writer', openLibraryKey: 'OL9A');
    expect(BookAuthor.fromJson(author.toJson()).openLibraryKey, 'OL9A');
  });

  test('author rejects a non-string name', () {
    expect(() => BookAuthor.fromJson({'name': 7}), throwsA(isA<TypeError>()));
  });
}
