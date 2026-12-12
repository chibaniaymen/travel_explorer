import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/status.dart';
import '../services/api_exception.dart';
import '../services/currency_service.dart';
import 'loadable.dart';

/// PERSONAL TWIST: "Trip budget".
/// Keeps the home currency, the daily budget and the number of days (saved),
/// and the exchange rates already downloaded.
///
/// Like DetailProvider: loadQuote is called from initState, so it does not
/// notify before its first `await`.
class BudgetProvider extends ChangeNotifier {
  BudgetProvider({CurrencyService? service})
      : _service = service ?? CurrencyService();

  static const _homeKey = 'budget_home';
  static const _dailyKey = 'budget_daily';
  static const _daysKey = 'budget_days';

  final CurrencyService _service;

  String home = 'EUR';
  double daily = 100;
  int days = 7;

  /// code -> name. Starts with a short list, completed by the API.
  Map<String, String> currencies = {
    'EUR': 'Euro',
    'USD': 'US Dollar',
    ...CurrencyService.extraCurrencies,
  };

  final Map<String, Loadable<Quote>> _quotes = {};

  Future<void> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      home = prefs.getString(_homeKey) ?? home;
      daily = prefs.getDouble(_dailyKey) ?? daily;
      days = prefs.getInt(_daysKey) ?? days;
    } catch (_) {
      // storage not available: keep the defaults
    }
    notifyListeners();

    try {
      final supported = await _service.fetchSupported();
      currencies = {...CurrencyService.extraCurrencies, ...supported};
      notifyListeners();
    } catch (_) {
      // keep the short list: the budget still works
    }
  }

  String _key(String target) => '$home>$target';

  Loadable<Quote> quoteFor(String target) =>
      _quotes[_key(target)] ?? const Loadable.loading();

  /// Rate "home -> target". [force] = the Retry button.
  Future<void> loadQuote(String target, {bool force = false}) async {
    final key = _key(target);
    final existing = _quotes[key];

    if (!force && existing != null) {
      final retryable = existing.status == Status.error &&
          (existing.error?.canRetry ?? false);
      if (!retryable) return; // already known, or loading right now
    }

    _quotes[key] = const Loadable.loading();
    if (force) notifyListeners();

    try {
      _quotes[key] =
          Loadable.done(await _service.fetchQuote(from: home, to: target));
    } catch (e) {
      _quotes[key] = Loadable.failed(ApiException.from(e));
    }
    notifyListeners();
  }

  void setHome(String code) {
    home = code;
    notifyListeners();
    _save();
  }

  void setDaily(double value) {
    daily = value;
    notifyListeners();
    _save();
  }

  void setDays(int value) {
    days = value;
    notifyListeners();
    _save();
  }

  Future<void> _save() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_homeKey, home);
      await prefs.setDouble(_dailyKey, daily);
      await prefs.setInt(_daysKey, days);
    } catch (_) {
      // the values stay in memory until the app is closed
    }
  }
}
