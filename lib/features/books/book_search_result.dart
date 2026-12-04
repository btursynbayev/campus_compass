import 'book.dart';

class BookSearchResult {
  const BookSearchResult({
    required this.books,
    this.isStale = false,
    this.savedAt,
  });
  final List<Book> books;
  final bool isStale;
  final DateTime? savedAt;
}
