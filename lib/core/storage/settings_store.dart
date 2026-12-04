import 'package:shared_preferences/shared_preferences.dart';

class SettingsStore {
  SettingsStore(this._preferences);
  final SharedPreferences _preferences;

  bool get darkMode => _preferences.getBool('dark_mode') ?? false;
  String get defaultFilter => _preferences.getString('default_filter') ?? 'All';
  String? get photoPath => _preferences.getString('profile_photo');

  Future<void> saveDarkMode(bool value) =>
      _preferences.setBool('dark_mode', value);
  Future<void> saveDefaultFilter(String value) =>
      _preferences.setString('default_filter', value);
  Future<void> savePhotoPath(String? value) async {
    if (value == null) {
      await _preferences.remove('profile_photo');
    } else {
      await _preferences.setString('profile_photo', value);
    }
  }
}
