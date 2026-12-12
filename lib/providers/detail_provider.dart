import 'package:flutter/foundation.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../models/wiki_summary.dart';
import '../services/api_exception.dart';
import '../services/weather_service.dart';
import '../services/wiki_service.dart';
import 'loadable.dart';

/// Weather and Wikipedia text of the countries opened on the Detail screen.
/// Results are kept per country code, so going back and forth does not
/// call the APIs again.
///
/// IMPORTANT: loadWeather / loadAbout are called from initState, so they must
/// not call notifyListeners() before their first `await`
/// (the widgets are being built at that moment).
class DetailProvider extends ChangeNotifier {
  DetailProvider({WeatherService? weatherService, WikiService? wikiService})
      : _weather = weatherService ?? WeatherService(),
        _wiki = wikiService ?? WikiService();

  final WeatherService _weather;
  final WikiService _wiki;

  final Map<String, Loadable<Forecast>> _forecasts = {};
  final Map<String, Loadable<WikiSummary?>> _summaries = {};

  Loadable<Forecast> weatherFor(String code) =>
      _forecasts[code] ?? const Loadable.loading();

  Loadable<WikiSummary?> aboutFor(String code) =>
      _summaries[code] ?? const Loadable.loading();

  /// [force] = the Retry button.
  Future<void> loadWeather(Country country, {bool force = false}) async {
    final code = country.code;
    final lat = country.lat;
    final lng = country.lng;

    if (lat == null || lng == null) {
      _forecasts[code] = Loadable.failed(
        ApiException('No coordinates for this country', canRetry: false),
      );
      return;
    }
    if (!_shouldLoad(_forecasts[code], force)) return;

    _forecasts[code] = const Loadable.loading();
    if (force) notifyListeners();

    try {
      _forecasts[code] = Loadable.done(await _weather.fetch(lat, lng));
    } catch (e) {
      _forecasts[code] = Loadable.failed(ApiException.from(e));
    }
    notifyListeners();
  }

  Future<void> loadAbout(Country country, {bool force = false}) async {
    final code = country.code;
    if (!_shouldLoad(_summaries[code], force)) return;

    _summaries[code] = const Loadable.loading();
    if (force) notifyListeners();

    try {
      _summaries[code] = Loadable.done(await _wiki.fetchSummary(country.name));
    } catch (e) {
      _summaries[code] = Loadable.failed(ApiException.from(e));
    }
    notifyListeners();
  }

  /// Load when nothing is known yet, or when the last try failed and
  /// trying again can help. A load already running is not started twice.
  bool _shouldLoad(Loadable<Object?>? existing, bool force) {
    if (force) return true;
    if (existing == null) return true;
    return existing.error != null && existing.error!.canRetry;
  }
}
