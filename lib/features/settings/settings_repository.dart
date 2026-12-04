import 'settings_state.dart';

abstract interface class SettingsRepository {
  SettingsState get current;
  Future<void> saveDarkMode(bool value);
  Future<void> saveDefaultFilter(String value);
  Future<void> savePhotoPath(String? value);
}
