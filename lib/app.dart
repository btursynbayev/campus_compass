import 'package:material_ui/material_ui.dart';

import 'core/api/api_client.dart';
import 'core/api/api_exception.dart';
import 'core/storage/token_store.dart';
import 'features/books/book_controller.dart';
import 'features/login/login_page.dart';
import 'features/sessions/session_controller.dart';
import 'features/settings/settings_controller.dart';
import 'home_shell.dart';

class StudyApp extends StatefulWidget {
  const StudyApp({
    required this.books,
    required this.sessions,
    required this.secureStore,
    required this.settings,
    required this.apiClients,
    required this.initialSignedIn,
    super.key,
  });

  final BookController books;
  final SessionController sessions;
  final TokenStore secureStore;
  final SettingsController settings;
  final List<ApiClient> apiClients;
  final bool initialSignedIn;

  @override
  State<StudyApp> createState() => _StudyAppState();
}

class _StudyAppState extends State<StudyApp> {
  late bool _signedIn = widget.initialSignedIn;

  @override
  void initState() {
    super.initState();
    widget.books.addListener(_checkExpiredToken);
    widget.sessions.addListener(_checkExpiredToken);
    if (_signedIn) _loadHomeData();
  }

  void _loadHomeData() {
    widget.books.load();
    widget.sessions.load();
  }

  void _checkExpiredToken() {
    if (widget.books.error is UnauthorizedException ||
        widget.sessions.apiError is UnauthorizedException) {
      _signOut();
    }
  }

  Future<void> _signIn() async {
    await widget.secureStore.saveToken('demo-token');
    if (!mounted) return;
    setState(() => _signedIn = true);
    _loadHomeData();
  }

  Future<void> _signOut() async {
    await widget.secureStore.clearToken();
    if (mounted) setState(() => _signedIn = false);
  }

  @override
  void dispose() {
    widget.books.removeListener(_checkExpiredToken);
    widget.sessions.removeListener(_checkExpiredToken);
    widget.books.dispose();
    widget.sessions.dispose();
    widget.settings.dispose();
    for (final client in widget.apiClients) {
      client.close();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: widget.settings,
    builder: (context, _) => MaterialApp(
      title: 'Study Buddy',
      debugShowCheckedModeBanner: false,
      themeMode: widget.settings.darkMode ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF356B60),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorSchemeSeed: const Color(0xFF80CBB8),
        brightness: Brightness.dark,
        useMaterial3: true,
      ),
      home: _signedIn
          ? HomeShell(
              books: widget.books,
              sessions: widget.sessions,
              settings: widget.settings,
              onSignOut: _signOut,
            )
          : LoginPage(onLogin: _signIn),
    ),
  );
}
