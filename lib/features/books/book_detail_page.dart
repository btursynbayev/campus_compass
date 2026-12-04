import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/app_routes.dart';
import 'book.dart';
import '../sessions/session_controller.dart';
import '../sessions/session_form_page.dart';

class BookDetailPage extends StatelessWidget {
  const BookDetailPage({required this.book, required this.sessions, super.key});

  final Book book;
  final SessionController sessions;

  Future<void> _openCatalogueEntry(BuildContext context) async {
    final uri = Uri.https('openlibrary.org', book.id);
    final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the book link.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Book details')),
    body: ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Icon(Icons.auto_stories_outlined, size: 72),
        const SizedBox(height: 16),
        Text(book.title, style: Theme.of(context).textTheme.headlineSmall),
        Text('by ${book.author.name}'),
        const SizedBox(height: 20),
        Text('First published: ${book.year == 0 ? 'unknown' : book.year}'),
        const SizedBox(height: 16),
        Text(book.description ?? 'A book selected for your study list.'),
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          children: book.subjects
              .map((subject) => Chip(label: Text(subject)))
              .toList(),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(
            MaterialPageRoute<void>(
              settings: const RouteSettings(name: AppRoutes.sessionForm),
              builder: (_) => SessionFormPage(
                controller: sessions,
                suggestedTitle: 'Read ${book.title}',
                suggestedSubject: book.subjects.firstOrNull ?? 'Reading',
                suggestedBook: book,
              ),
            ),
          ),
          icon: const Icon(Icons.add_task),
          label: const Text('Plan a study session'),
        ),
        const SizedBox(height: 8),
        TextButton.icon(
          onPressed: () => _openCatalogueEntry(context),
          icon: const Icon(Icons.open_in_new),
          label: const Text('Open in Open Library'),
        ),
      ],
    ),
  );
}
