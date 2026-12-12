import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Dark / light mode (bonus), remembered between launches.
class ThemeProvider extends ChangeNotifier {
  static const _key = 'theme_mode';

  ThemeMode mode = ThemeMode.system;

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      mode = switch (prefs.getString(_key)) {
        'dark' => ThemeMode.dark,
        'light' => ThemeMode.light,
        _ => ThemeMode.system,
      };
    } catch (_) {
      mode = ThemeMode.system;
    }
    notifyListeners();
  }

  Future<void> toggle({required bool isDark}) async {
    mode = isDark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, mode == ThemeMode.dark ? 'dark' : 'light');
    } catch (_) {
      // the theme still changes until the app is closed
    }
  }
}
