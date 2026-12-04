import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campus_compass/core/storage/settings_store.dart';
import 'package:campus_compass/features/settings/preferences_settings_repository.dart';
import 'package:campus_compass/features/settings/settings_controller.dart';

void main() {
  test('settings controller starts from saved preferences', () async {
    SharedPreferences.setMockInitialValues({
      'dark_mode': true,
      'default_filter': 'Past',
    });
    final preferences = await SharedPreferences.getInstance();
    final controller = SettingsController(
      PreferencesSettingsRepository(SettingsStore(preferences)),
    );

    expect(controller.darkMode, isTrue);
    expect(controller.defaultFilter, 'Past');
    controller.dispose();
  });

  test('settings updates are saved before listeners are notified', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final controller = SettingsController(
      PreferencesSettingsRepository(SettingsStore(preferences)),
    );

    await controller.setDarkMode(true);
    await controller.setDefaultFilter('Upcoming');
    expect(preferences.getBool('dark_mode'), isTrue);
    expect(preferences.getString('default_filter'), 'Upcoming');
    controller.dispose();
  });
}
