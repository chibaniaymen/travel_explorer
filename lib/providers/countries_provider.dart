import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../models/status.dart';
import '../services/api_exception.dart';
import '../services/country_cache.dart';
import '../services/country_service.dart';
import '../utils/format.dart';

export '../models/status.dart';

enum SortOption { name, population, area }

/// Holds the countries list AND the search / filter / sort state (SM-01).
///
/// Loading order (saves the 1,000 requests / month of the free plan):
///  1. a saved list younger than [cacheTtl]  -> used, NO request at all
///  2. otherwise the API                     -> result saved for next time
///  3. API failed but a saved list exists    -> saved list + a notice (offline)
///  4. API failed and nothing saved          -> error screen with Retry
class CountriesProvider extends ChangeNotifier {
  CountriesProvider({
    CountryService? service,
    CountryCache? cache,
    DateTime Function()? clock,
    this.cacheTtl = const Duration(hours: 24),
  })  : _service = service ?? CountryService(),
        _cache = cache ?? CountryCache(),
        _now = clock ?? DateTime.now;

  final CountryService _service;
  final CountryCache _cache;
  final DateTime Function() _now;
  final Duration cacheTtl;

  Status status = Status.loading;
  List<Country> countries = [];
  ApiException? error;

  /// Shown in a banner when the list comes from the saved copy.
  String? notice;

  /// A failed pull-to-refresh keeps the old list and only shows this message.
  String? refreshError;

  /// When the list in [countries] was downloaded.
  DateTime? lastUpdated;

  String query = '';
  String? region; // null = all regions
  SortOption sort = SortOption.name;
  bool favoritesOnly = false;

  /// Distinct regions, for the filter dropdown.
  List<String> get regions {
    final set = <String>{for (final c in countries) c.region};
    return set.toList()..sort();
  }

  /// Search + region filter + sort, applied to the full list.
  List<Country> get filtered {
    final q = query.trim().toLowerCase();
    final list = countries.where((c) {
      final matchesName = q.isEmpty || c.name.toLowerCase().contains(q);
      final matchesRegion = region == null || c.region == region;
      return matchesName && matchesRegion;
    }).toList();

    switch (sort) {
      case SortOption.name:
        list.sort((a, b) => a.name.compareTo(b.name));
      case SortOption.population:
        list.sort((a, b) => b.population.compareTo(a.population));
      case SortOption.area:
        list.sort((a, b) => (b.areaKm2 ?? 0).compareTo(a.areaKm2 ?? 0));
    }
    return list;
  }

  /// [filtered] + the "favorites only" switch (favorites live in another provider).
  List<Country> visible(bool Function(String code) isFavorite) {
    final list = filtered;
    if (!favoritesOnly) return list;
    return list.where((c) => isFavorite(c.code)).toList();
  }

  Country? byCode(String code) {
    for (final c in countries) {
      if (c.code == code) return c;
    }
    return null;
  }

  void setQuery(String value) {
    query = value;
    notifyListeners();
  }

  void setRegion(String? value) {
    region = value;
    notifyListeners();
  }

  void setSort(SortOption value) {
    sort = value;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    favoritesOnly = value;
    notifyListeners();
  }

  void _show(List<Country> list, DateTime savedAt) {
    countries = list;
    lastUpdated = savedAt;
    status = Status.done;
  }

  /// [refresh] = pull to refresh: always ask the API, and keep showing the
  /// current list instead of replacing the whole screen with a spinner.
  Future<void> load({bool refresh = false}) async {
    final keepData = refresh && countries.isNotEmpty;
    if (!keepData) {
      status = Status.loading;
      notifyListeners();
    }
    error = null;
    refreshError = null;

    final cached = await _cache.read();

    // 1. fresh saved list: no request
    if (!refresh && cached != null && cached.isFresh(cacheTtl, _now())) {
      _show(cached.countries, cached.savedAt);
      notice = null;
      notifyListeners();
      return;
    }

    try {
      // 2. ask the API, then save the result
      final fresh = await _service.fetchAll();
      final now = _now();
      _show(fresh, now);
      notice = null;
      await _cache.write(fresh, now);
    } catch (e) {
      final ex = ApiException.from(e);
      if (keepData) {
        refreshError = ex.message;
      } else if (cached != null) {
        // 3. stale data is better than an error screen
        _show(cached.countries, cached.savedAt);
        final age = timeAgo(_now().difference(cached.savedAt));
        notice = 'Showing saved countries (updated $age). ${ex.message}';
      } else {
        // 4. nothing to show
        error = ex;
        status = Status.error;
      }
    }
    notifyListeners();
  }
}
