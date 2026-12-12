import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'http_utils.dart';

/// An exchange rate and where it comes from.
class Quote {
  const Quote({required this.rate, required this.source, this.date});

  final double rate; // how many "to" for 1 "from"
  final String source;
  final String? date;
}

/// Frankfurter: exchange rates, no API key needed.
///
/// Frankfurter only supports ~30 currencies (TND is NOT one of them), so:
///  1. the supported list is checked BEFORE asking for a rate
///     (a 404 would count as a failed request);
///  2. when a currency is not supported, a fallback API (open.er-api.com)
///     is used, so Tunisia (TND), Egypt (EGP)... still get a conversion.
class CurrencyService {
  CurrencyService({HttpGet? get}) : _get = get ?? http.get;

  final HttpGet _get;
  Map<String, String>? _supported; // code -> name, loaded once

  /// Currencies Frankfurter does not have but that matter for this app.
  /// They are offered in the "home currency" list and use the fallback.
  static const extraCurrencies = <String, String>{
    'TND': 'Tunisian Dinar',
    'MAD': 'Moroccan Dirham',
    'DZD': 'Algerian Dinar',
    'EGP': 'Egyptian Pound',
    'SAR': 'Saudi Riyal',
    'AED': 'UAE Dirham',
    'QAR': 'Qatari Riyal',
  };

  Future<Map<String, String>> fetchSupported() async {
    final cached = _supported;
    if (cached != null) return cached;

    try {
      final res = await _get(Uri.https('api.frankfurter.dev', '/v1/currencies'))
          .timeout(const Duration(seconds: 10));
      checkStatus(res);

      final json = decodeJson(res) as Map<String, dynamic>;
      final supported = json.map((k, v) => MapEntry(k, v as String));
      _supported = supported;
      return supported;
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  /// How many [to] you get for 1 [from].
  Future<Quote> fetchQuote({required String from, required String to}) async {
    if (from == to) return const Quote(rate: 1, source: 'Same currency');

    try {
      final supported = await fetchSupported();
      if (supported.containsKey(from) && supported.containsKey(to)) {
        return await _frankfurter(from, to);
      }
      return await _fallback(from, to);
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<Quote> _frankfurter(String from, String to) async {
    final res = await _get(
      Uri.https('api.frankfurter.dev', '/v1/latest', {'from': from, 'to': to}),
    ).timeout(const Duration(seconds: 10));
    checkStatus(res);

    final json = decodeJson(res) as Map<String, dynamic>;
    final rates = json['rates'] as Map<String, dynamic>;
    return Quote(
      rate: (rates[to] as num).toDouble(),
      source: 'Frankfurter (European Central Bank)',
      date: json['date'] as String?,
    );
  }

  Future<Quote> _fallback(String from, String to) async {
    final res = await _get(Uri.https('open.er-api.com', '/v6/latest/$from'))
        .timeout(const Duration(seconds: 10));
    checkStatus(res);

    final json = decodeJson(res) as Map<String, dynamic>;
    final rates = json['rates'];
    final rate = rates is Map ? rates[to] : null;
    if (json['result'] != 'success' || rate is! num) {
      throw ApiException('No exchange rate available for $from → $to',
          canRetry: false);
    }
    return Quote(
      rate: rate.toDouble(),
      source: 'open.er-api.com (fallback, currency not in Frankfurter)',
    );
  }
}
