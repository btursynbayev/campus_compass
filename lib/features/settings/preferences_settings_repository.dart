import '../../core/storage/settings_store.dart';
import 'settings_repository.dart';
import 'settings_state.dart';

class PreferencesSettingsRepository implements SettingsRepository {
  PreferencesSettingsRepository(this._store);
  final SettingsStore _store;

  @override
  SettingsState get current => SettingsState(
    darkMode: _store.darkMode,
    defaultFilter: _store.defaultFilter,
    photoPath: _store.photoPath,
  );

  @override
  Future<void> saveDarkMode(bool value) => _store.saveDarkMode(value);

  @override
  Future<void> saveDefaultFilter(String value) =>
      _store.saveDefaultFilter(value);

  @override
  Future<void> savePhotoPath(String? value) => _store.savePhotoPath(value);
}
