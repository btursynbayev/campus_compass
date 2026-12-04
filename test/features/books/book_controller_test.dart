import 'dart:async';

import 'package:campus_compass/core/api/api_exception.dart';
import 'package:campus_compass/features/books/book_controller.dart';
import 'package:campus_compass/features/books/book_repository.dart';
import 'package:campus_compass/features/books/book_search_result.dart';
import 'package:campus_compass/features/books/fake_book_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('book controller shows fake catalogue data', () async {
    final controller = BookController(FakeBookRepository());
    await controller.load();
    expect(controller.books, isNotEmpty);
    expect(controller.error, isNull);
    controller.dispose();
  });

  test('book controller reports an offline failure', () async {
    final repository = FakeBookRepository()..failNextRequest = true;
    final controller = BookController(repository);
    await controller.load();
    expect(controller.error, isA<NoConnectionException>());
    controller.dispose();
  });

  test('book controller ignores a request completed after disposal', () async {
    final repository = _SlowBookRepository();
    final controller = BookController(repository);
    var notifications = 0;
    controller.addListener(() => notifications++);

    final pending = controller.load();
    expect(notifications, 1);
    controller.dispose();
    repository.completer.complete(const BookSearchResult(books: []));
    await pending;

    expect(notifications, 1);
  });
}

class _SlowBookRepository implements BookRepository {
  final completer = Completer<BookSearchResult>();

  @override
  Future<BookSearchResult> search(String query) => completer.future;
}
