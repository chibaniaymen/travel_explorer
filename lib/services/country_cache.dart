import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/country.dart';

/// The saved list + the moment it was saved.
class CachedCountries {
  const CachedCountries(this.countries, this.savedAt);

  final List<Country> countries;
  final DateTime savedAt;

  bool isFresh(Duration ttl, DateTime now) => now.difference(savedAt) < ttl;
}

/// Offline cache of the countries list (shared_preferences).
/// It also protects the REST Countries quota (1,000 requests / month).
class CountryCache {
  static const _dataKey = 'countries_cache_v1';
  static const _timeKey = 'countries_cache_time_v1';

  Future<CachedCountries?> read() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_dataKey);
      final millis = prefs.getInt(_timeKey);
      if (raw == null || millis == null) return null;

      final list = (jsonDecode(raw) as List)
          .map((e) => Country.fromJson(e as Map<String, dynamic>))
          .toList();
      if (list.isEmpty) return null;
      return CachedCountries(
          list, DateTime.fromMillisecondsSinceEpoch(millis));
    } catch (_) {
      return null; // a corrupted cache is the same as no cache
    }
  }

  Future<void> write(List<Country> countries, DateTime now) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
          _dataKey, jsonEncode(countries.map((c) => c.toJson()).toList()));
      await prefs.setInt(_timeKey, now.millisecondsSinceEpoch);
    } catch (_) {
      // not being able to save the cache must never break the app
    }
  }
}
