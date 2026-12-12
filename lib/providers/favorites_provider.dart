import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Favorite country codes, saved with shared_preferences (PE-02).
class FavoritesProvider extends ChangeNotifier {
  static const _key = 'favorites';

  final Set<String> _codes = {};

  List<String> get all => _codes.toList();
  int get count => _codes.length;
  bool isFavorite(String code) => _codes.contains(code);

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _codes.addAll(prefs.getStringList(_key) ?? []);
    } catch (_) {
      // storage not available: start with no favorites
    }
    notifyListeners();
  }

  Future<void> toggle(String code) async {
    if (_codes.contains(code)) {
      _codes.remove(code);
    } else {
      _codes.add(code);
    }
    notifyListeners(); // UI first, disk after
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_key, _codes.toList());
    } catch (_) {
      // the favorite still works until the app is closed
    }
  }
}
