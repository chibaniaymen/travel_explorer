import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../services/api_exception.dart';
import '../services/country_service.dart';

enum Status { loading, error, done }

enum SortOption { name, population }

/// Holds the countries list AND the search / filter / sort state (SM-01).
class CountriesProvider extends ChangeNotifier {
  CountriesProvider({CountryService? service})
      : _service = service ?? CountryService();

  final CountryService _service;

  Status status = Status.loading;
  List<Country> countries = [];
  ApiException? error;
  String? refreshError; // a failed pull-to-refresh keeps the old list

  String query = '';
  String? region; // null = all regions
  SortOption sort = SortOption.name;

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
    }
    return list;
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

  /// [refresh] = pull to refresh: keep showing the current list instead of
  /// replacing the whole screen with a spinner.
  Future<void> load({bool refresh = false}) async {
    final keepData = refresh && countries.isNotEmpty;
    if (!keepData) {
      status = Status.loading;
      notifyListeners();
    }
    error = null;
    refreshError = null;

    try {
      countries = await _service.fetchAll();
      status = Status.done;
    } catch (e) {
      final ex = ApiException.from(e);
      if (keepData) {
        refreshError = ex.message;
      } else {
        error = ex;
        status = Status.error;
      }
    }
    notifyListeners();
  }
}
