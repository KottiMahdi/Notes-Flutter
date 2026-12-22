import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notes_management_mobile_application/services/theme_preferences_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  test('theme preference defaults to system', () async {
    SharedPreferences.setMockInitialValues({});

    final service = ThemePreferencesService();

    expect(await service.loadThemeMode(), ThemeMode.system);
  });

  test('theme preference persists all three modes', () async {
    SharedPreferences.setMockInitialValues({});
    final service = ThemePreferencesService();

    for (final mode in ThemeMode.values) {
      await service.saveThemeMode(mode);
      expect(await service.loadThemeMode(), mode);
    }
  });

  test('legacy dark mode preference is migrated', () async {
    SharedPreferences.setMockInitialValues({'dark_mode': true});
    final service = ThemePreferencesService();

    expect(await service.loadThemeMode(), ThemeMode.dark);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getString('theme_mode'), 'dark');
  });
}
