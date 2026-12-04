import 'book_search_result.dart';

abstract interface class BookRepository {
  Future<BookSearchResult> search(String query);
}
