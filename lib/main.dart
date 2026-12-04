import 'package:shared_preferences/shared_preferences.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/api/api_client.dart';
import 'core/env.dart';
import 'core/storage/book_cache.dart';
import 'core/storage/secure_store.dart';
import 'core/storage/settings_store.dart';
import 'features/books/book_controller.dart';
import 'features/books/fake_book_repository.dart';
import 'features/books/http_book_repository.dart';
import 'features/books/book_repository.dart';
import 'features/sessions/fake_session_repository.dart';
import 'features/sessions/http_session_repository.dart';
import 'features/sessions/session_repository.dart';
import 'features/sessions/session_controller.dart';
import 'features/settings/settings_controller.dart';
import 'features/settings/preferences_settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final preferences = await SharedPreferences.getInstance();
  final secureStore = SecureStore();
  final initialToken = await secureStore.readToken();
  final settings = SettingsController(
    PreferencesSettingsRepository(SettingsStore(preferences)),
  );
  final apiClients = <ApiClient>[];
  final BookRepository bookRepository;
  final SessionRepository sessionRepository;
  if (Env.useFakes) {
    bookRepository = FakeBookRepository();
    sessionRepository = FakeSessionRepository();
  } else {
    final booksApi = ApiClient.standard(
      host: Env.booksHost,
      secureStore: secureStore,
    );
    final sessionsApi = ApiClient.standard(
      host: Env.sessionsHost,
      secureStore: secureStore,
    );
    apiClients.addAll([booksApi, sessionsApi]);
    bookRepository = HttpBookRepository(booksApi, BookCache());
    sessionRepository = HttpSessionRepository(sessionsApi);
  }
  final books = BookController(bookRepository);
  final sessions = SessionController(sessionRepository);

  runApp(
    StudyApp(
      books: books,
      sessions: sessions,
      secureStore: secureStore,
      settings: settings,
      apiClients: apiClients,
      initialSignedIn: initialToken != null,
    ),
  );
}
