import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/error/app_logger.dart';
import '../core/error/failures.dart';

class ThemePreferencesService {
  static const _themeModeKey = 'theme_mode';
  static const _legacyDarkModeKey = 'dark_mode';

  /// Falls back to system mode if local storage is unreadable.
  Future<ThemeMode> loadThemeMode() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      final storedMode = preferences.getString(_themeModeKey);
      if (storedMode != null) {
        return _fromStorageValue(storedMode);
      }

      final legacyDarkMode = preferences.getBool(_legacyDarkModeKey);
      if (legacyDarkMode != null) {
        final migratedMode = legacyDarkMode ? ThemeMode.dark : ThemeMode.light;
        await preferences.setString(
          _themeModeKey,
          _toStorageValue(migratedMode),
        );
        return migratedMode;
      }

      return ThemeMode.system;
    } catch (error, stackTrace) {
      AppLogger.error('Could not load theme mode',
          error: error, stackTrace: stackTrace, name: 'cache');
      return ThemeMode.system;
    }
  }

  Future<void> saveThemeMode(ThemeMode mode) async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(_themeModeKey, _toStorageValue(mode));
    } catch (error, stackTrace) {
      throw CacheFailure(cause: error, stackTrace: stackTrace);
    }
  }

  ThemeMode _fromStorageValue(String value) {
    switch (value) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      case 'system':
      default:
        return ThemeMode.system;
    }
  }

  String _toStorageValue(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'light';
      case ThemeMode.dark:
        return 'dark';
      case ThemeMode.system:
        return 'system';
    }
  }
}
