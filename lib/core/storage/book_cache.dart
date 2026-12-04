import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../features/books/book.dart';
import '../../features/books/book_search_result.dart';

class BookCache {
  Future<File> _file() async {
    final directory = await getApplicationDocumentsDirectory();
    return File('${directory.path}/last_books.json');
  }

  Future<void> save(List<Book> books) async {
    final file = await _file();
    await file.writeAsString(
      jsonEncode({
        'savedAt': DateTime.now().toIso8601String(),
        'books': books.map((book) => book.toJson()).toList(),
      }),
    );
  }

  Future<BookSearchResult?> read() async {
    try {
      final file = await _file();
      if (!await file.exists()) return null;
      final data =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      final books = (data['books'] as List<dynamic>)
          .map((item) => Book.fromJson(item as Map<String, dynamic>))
          .toList();
      return BookSearchResult(
        books: books,
        isStale: true,
        savedAt: DateTime.parse(data['savedAt'] as String),
      );
    } on FileSystemException {
      return null;
    } on FormatException {
      return null;
    } on TypeError {
      return null;
    }
  }
}
