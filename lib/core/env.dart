class Env {
  static const useFakes = bool.fromEnvironment('USE_FAKES', defaultValue: true);
  static const name = String.fromEnvironment(
    'ENV_NAME',
    defaultValue: 'development',
  );
  static const booksHost = String.fromEnvironment(
    'BOOKS_HOST',
    defaultValue: 'openlibrary.org',
  );
  static const sessionsHost = String.fromEnvironment(
    'SESSIONS_HOST',
    defaultValue: 'example.mockapi.io',
  );
  static const sessionsPath = String.fromEnvironment(
    'SESSIONS_PATH',
    defaultValue: '/api/v1/sessions',
  );
}
