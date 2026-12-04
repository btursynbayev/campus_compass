import 'package:flutter/foundation.dart';

import 'settings_repository.dart';
import 'settings_state.dart';

class SettingsController extends ChangeNotifier {
  SettingsController(this._repository) : state = _repository.current;

  final SettingsRepository _repository;
  SettingsState state;
  bool _isDisposed = false;

  bool get darkMode => state.darkMode;
  String get defaultFilter => state.defaultFilter;
  String? get photoPath => state.photoPath;

  Future<void> setDarkMode(bool value) async {
    if (_isDisposed) return;
    await _repository.saveDarkMode(value);
    if (_isDisposed) return;
    state = state.copyWith(darkMode: value);
    notifyListeners();
  }

  Future<void> setDefaultFilter(String value) async {
    if (_isDisposed) return;
    await _repository.saveDefaultFilter(value);
    if (_isDisposed) return;
    state = state.copyWith(defaultFilter: value);
    notifyListeners();
  }

  Future<void> setPhotoPath(String? value) async {
    if (_isDisposed) return;
    await _repository.savePhotoPath(value);
    if (_isDisposed) return;
    state = state.copyWith(photoPath: value, clearPhotoPath: value == null);
    notifyListeners();
  }

  @override
  void dispose() {
    _isDisposed = true;
    super.dispose();
  }
}
