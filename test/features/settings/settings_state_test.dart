import 'package:campus_compass/features/settings/settings_state.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('settings state round-trips preferences through JSON', () {
    const state = SettingsState(
      darkMode: true,
      defaultFilter: 'Upcoming',
      photoPath: '/profile.jpg',
    );
    final restored = SettingsState.fromJson(state.toJson());

    expect(restored.darkMode, isTrue);
    expect(restored.defaultFilter, 'Upcoming');
    expect(restored.photoPath, '/profile.jpg');
  });

  test('settings state rejects a non-boolean dark mode', () {
    expect(
      () => SettingsState.fromJson({'darkMode': 'yes'}),
      throwsA(isA<TypeError>()),
    );
  });
}
