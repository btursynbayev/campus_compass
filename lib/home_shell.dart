import 'package:material_ui/material_ui.dart';

import 'features/books/book_controller.dart';
import 'features/books/books_page.dart';
import 'features/sessions/session_controller.dart';
import 'features/sessions/sessions_page.dart';
import 'features/settings/settings_page.dart';
import 'features/settings/settings_controller.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({
    required this.books,
    required this.sessions,
    required this.settings,
    required this.onSignOut,
    super.key,
  });

  final BookController books;
  final SessionController sessions;
  final SettingsController settings;
  final Future<void> Function() onSignOut;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      BooksPage(controller: widget.books, sessions: widget.sessions),
      SessionsPage(controller: widget.sessions, settings: widget.settings),
      SettingsPage(settings: widget.settings, onSignOut: widget.onSignOut),
    ];
    return Scaffold(
      body: SafeArea(
        child: IndexedStack(index: _index, children: pages),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (value) => setState(() => _index = value),
        destinations: [
          NavigationDestination(icon: Icon(Icons.search), label: 'Books'),
          NavigationDestination(
            // Only this small badge needs to rebuild when the session count changes.
            icon: ListenableBuilder(
              listenable: widget.sessions,
              builder: (context, _) => Badge(
                isLabelVisible: widget.sessions.sessions.isNotEmpty,
                label: Text('${widget.sessions.sessions.length}'),
                child: const Icon(Icons.event_note),
              ),
            ),
            label: 'My plan',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
