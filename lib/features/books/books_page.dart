import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../core/api/api_error_message.dart';
import '../../core/app_routes.dart';
import 'book.dart';
import '../../core/widgets/empty_view.dart';
import '../../core/widgets/error_view.dart';
import '../../core/widgets/loading_view.dart';
import '../sessions/session_controller.dart';
import 'book_card.dart';
import 'book_controller.dart';
import 'book_detail_page.dart';

class BooksPage extends StatefulWidget {
  const BooksPage({
    required this.controller,
    required this.sessions,
    super.key,
  });
  final BookController controller;
  final SessionController sessions;

  @override
  State<BooksPage> createState() => _BooksPageState();
}

class _BooksPageState extends State<BooksPage> {
  final _search = TextEditingController();
  Timer? _searchDebounce;

  void _searchChanged(String value) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      if (mounted) unawaited(_searchNow(value));
    });
  }

  Future<void> _searchNow(String value) {
    _searchDebounce?.cancel();
    return widget.controller.load(search: value);
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _search.dispose();
    super.dispose();
  }

  void _openBook(Book book) => Navigator.of(context).push(
    MaterialPageRoute<void>(
      settings: const RouteSettings(name: AppRoutes.bookDetail),
      builder: (_) => BookDetailPage(book: book, sessions: widget.sessions),
    ),
  );

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Discover books')),
    body: ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) => Column(
        children: [
          _buildSearchField(),
          if (widget.controller.isStale) _buildOfflineBanner(),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _searchNow(_search.text),
              child: _buildResults(context),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildSearchField() => Padding(
    padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
    child: TextField(
      controller: _search,
      textInputAction: TextInputAction.search,
      onChanged: _searchChanged,
      onSubmitted: (value) => unawaited(_searchNow(value)),
      decoration: InputDecoration(
        hintText: 'Search title, author, topic',
        prefixIcon: const Icon(Icons.search),
        border: const OutlineInputBorder(),
        suffixIcon: IconButton(
          icon: const Icon(Icons.clear),
          onPressed: () {
            _search.clear();
            unawaited(_searchNow(''));
          },
        ),
      ),
    ),
  );

  Widget _buildOfflineBanner() => MaterialBanner(
    content: Text(
      'Offline copy from ${_cacheAge()}. Showing the last books saved on this device.',
    ),
    leading: const Icon(Icons.cloud_off_outlined),
    actions: [
      TextButton(
        onPressed: () => unawaited(_searchNow(_search.text)),
        child: const Text('Try online again'),
      ),
    ],
  );

  String _cacheAge() {
    final cachedAt = widget.controller.cachedAt;
    if (cachedAt == null) return 'an unknown time';
    final minutes = DateTime.now().difference(cachedAt).inMinutes;
    if (minutes < 1) return 'just now';
    if (minutes < 60) return '$minutes minutes ago';
    final hours = minutes ~/ 60;
    if (hours < 24) return '$hours hours ago';
    return '${hours ~/ 24} days ago';
  }

  Widget _buildResults(BuildContext context) {
    if (widget.controller.isLoading) return const LoadingView();
    final error = widget.controller.error;
    if (error != null) {
      return ErrorView(
        message: apiErrorMessage(error),
        onRetry: () => unawaited(_searchNow(_search.text)),
      );
    }
    if (widget.controller.books.isEmpty) {
      return const EmptyView(message: 'No books found. Try another search.');
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 600) return _buildGrid();
        return _buildList();
      },
    );
  }

  Widget _buildGrid() => GridView.builder(
    padding: const EdgeInsets.all(12),
    gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
      maxCrossAxisExtent: 360,
      mainAxisExtent: 150,
      crossAxisSpacing: 8,
      mainAxisSpacing: 8,
    ),
    itemCount: widget.controller.books.length,
    itemBuilder: (context, index) => _cardFor(index),
  );

  Widget _buildList() => ListView.builder(
    padding: const EdgeInsets.all(12),
    itemCount: widget.controller.books.length,
    itemBuilder: (context, index) => _cardFor(index),
  );

  Widget _cardFor(int index) {
    final book = widget.controller.books[index];
    return BookCard(book: book, onTap: () => _openBook(book));
  }
}
