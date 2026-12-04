import 'package:campus_compass/app.dart';
import 'package:campus_compass/core/storage/settings_store.dart';
import 'package:campus_compass/features/books/book_controller.dart';
import 'package:campus_compass/features/books/fake_book_repository.dart';
import 'package:campus_compass/features/sessions/fake_session_repository.dart';
import 'package:campus_compass/features/sessions/session_controller.dart';
import 'package:campus_compass/features/settings/preferences_settings_repository.dart';
import 'package:campus_compass/features/settings/settings_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'memory_token_store.dart';

Future<StudyApp> makeApp({
  FakeBookRepository? bookRepository,
  FakeSessionRepository? sessionRepository,
  bool signedIn = false,
}) async {
  SharedPreferences.setMockInitialValues({});
  final preferences = await SharedPreferences.getInstance();
  return StudyApp(
    books: BookController(bookRepository ?? FakeBookRepository()),
    sessions: SessionController(sessionRepository ?? FakeSessionRepository()),
    secureStore: MemoryTokenStore(),
    settings: SettingsController(
      PreferencesSettingsRepository(SettingsStore(preferences)),
    ),
    apiClients: const [],
    initialSignedIn: signedIn,
  );
}
