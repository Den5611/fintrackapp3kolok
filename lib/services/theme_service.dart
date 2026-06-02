import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ThemeService {
  static final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(
    ThemeMode.light,
  );

  static void setTheme(bool isDark) {
    themeNotifier.value = isDark ? ThemeMode.dark : ThemeMode.light;
  }
}

class SettingsService {
  static const _storage = FlutterSecureStorage();
  static const _darkThemeKey = 'dark_theme';

  static Future<bool> loadDarkTheme() async {
    return (await _storage.read(key: _darkThemeKey)) == 'true';
  }

  static Future<void> saveDarkTheme(bool value) async {
    await _storage.write(key: _darkThemeKey, value: value.toString());
    ThemeService.setTheme(value);
  }

  static Future<bool> loadScreenshotProtection() async {
    return (await _storage.read(key: 'screen_protection')) == 'true';
  }
}
