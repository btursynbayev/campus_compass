import 'package:flutter/foundation.dart';

import '../../core/api/api_exception.dart';
import 'book.dart';
import 'book_repository.dart';

class BookController extends ChangeNotifier {
  BookController(this._repository);
  final BookRepository _repository;

  List<Book> books = const [];
  bool isLoading = false;
  bool isStale = false;
  DateTime? cachedAt;
  ApiException? error;
  String query = '';
  int _requestNumber = 0;
  bool _isDisposed = false;

  Future<void> load({String search = ''}) async {
    if (_isDisposed) return;
    final requestNumber = ++_requestNumber;
    query = search;
    isLoading = true;
    error = null;
    notifyListeners();
    try {
      final result = await _repository.search(search);
      if (requestNumber != _requestNumber) return;
      books = result.books;
      isStale = result.isStale;
      cachedAt = result.savedAt;
    } on ApiException catch (exception) {
      if (requestNumber != _requestNumber) return;
      error = exception;
      isStale = false;
      cachedAt = null;
    }
    if (requestNumber == _requestNumber) {
      isLoading = false;
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _isDisposed = true;
    _requestNumber++;
    super.dispose();
  }
}
