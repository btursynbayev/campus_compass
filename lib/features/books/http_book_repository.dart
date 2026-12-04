import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_search_result.dart';
import '../../core/storage/book_cache.dart';
import 'book_repository.dart';

class HttpBookRepository implements BookRepository {
  HttpBookRepository(this._api, this._cache);
  final ApiClient _api;
  final BookCache _cache;

  @override
  Future<BookSearchResult> search(String query) async {
    try {
      final data = await _api.getJson(
        '/search.json',
        query: {
          'q': query.trim().isEmpty ? 'programming' : query.trim(),
          'limit': '20',
        },
      );
      if (data is! Map<String, dynamic> || data['docs'] is! List<dynamic>) {
        _logBadResponse('docs');
        throw const BadResponseException('books', 'docs');
      }
      final books = (data['docs'] as List<dynamic>).map((item) {
        if (item is! Map<String, dynamic>) {
          _logBadResponse('book');
          throw const BadResponseException('book', 'object');
        }
        try {
          return Book.fromJson(item);
        } on TypeError {
          _logBadResponse('book fields');
          throw const BadResponseException('book', 'field type');
        } on FormatException {
          _logBadResponse('book values');
          throw const BadResponseException('book', 'field value');
        }
      }).toList();
      await _cache.save(books);
      return BookSearchResult(books: books);
    } on NoConnectionException {
      final cached = await _cache.read();
      if (cached == null) rethrow;
      final normalizedQuery = query.trim().toLowerCase();
      final books = normalizedQuery.isEmpty
          ? cached.books
          : cached.books
                .where(
                  (book) =>
                      '${book.title} ${book.author.name} ${book.subjects.join(' ')}'
                          .toLowerCase()
                          .contains(normalizedQuery),
                )
                .toList();
      return BookSearchResult(
        books: books,
        isStale: true,
        savedAt: cached.savedAt,
      );
    }
  }

  void _logBadResponse(String field) {
    if (kDebugMode) developer.log('Invalid books.$field', name: 'api');
  }
}
