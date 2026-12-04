import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_author.dart';
import 'book_search_result.dart';
import 'book_repository.dart';

class FakeBookRepository implements BookRepository {
  static const _books = [
    Book(
      id: '/works/1',
      title: 'Clean Code',
      author: BookAuthor(name: 'Robert C. Martin'),
      year: 2008,
      subjects: ['Programming', 'Software'],
    ),
    Book(
      id: '/works/2',
      title: 'Flutter in Action',
      author: BookAuthor(name: 'Eric Windmill'),
      year: 2020,
      subjects: ['Flutter', 'Programming'],
    ),
    Book(
      id: '/works/3',
      title: 'The Pragmatic Programmer',
      author: BookAuthor(name: 'David Thomas'),
      year: 1999,
      subjects: ['Programming', 'Career'],
    ),
    Book(
      id: '/works/4',
      title: 'Atomic Habits',
      author: BookAuthor(name: 'James Clear'),
      year: 2018,
      subjects: ['Habits', 'Productivity'],
    ),
  ];

  bool failNextRequest = false;

  @override
  Future<BookSearchResult> search(String query) async {
    await Future<void>.delayed(const Duration(milliseconds: 250));
    if (failNextRequest) {
      failNextRequest = false;
      throw const NoConnectionException();
    }
    if (query.trim().isEmpty) return const BookSearchResult(books: _books);
    final value = query.toLowerCase();
    final results = _books
        .where(
          (book) =>
              '${book.title} ${book.author.name} ${book.subjects.join(' ')}'
                  .toLowerCase()
                  .contains(value),
        )
        .toList();
    return BookSearchResult(books: results);
  }
}
