import 'package:http/http.dart' as http;

import 'api_exception.dart';
import 'http_utils.dart';

/// Frankfurter: exchange rates, no API key needed.
/// It only supports ~30 major currencies (TND is NOT one of them), so we
/// check the supported list BEFORE asking for a rate (a 404 would count as
/// a failed request).
class CurrencyService {
  static Map<String, String>? _supportedCache; // code -> name, loaded once

  Future<Map<String, String>> fetchSupported() async {
    final cached = _supportedCache;
    if (cached != null) return cached;

    try {
      final res = await http
          .get(Uri.https('api.frankfurter.dev', '/v1/currencies'))
          .timeout(const Duration(seconds: 10));
      checkStatus(res);

      final json = decodeJson(res) as Map<String, dynamic>;
      final supported = json.map((k, v) => MapEntry(k, v as String));
      _supportedCache = supported;
      return supported;
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  /// How many [to] you get for 1 [from].
  Future<double> fetchRate({required String from, required String to}) async {
    if (from == to) return 1.0;

    try {
      final res = await http
          .get(Uri.https('api.frankfurter.dev', '/v1/latest', {
            'from': from,
            'to': to,
          }))
          .timeout(const Duration(seconds: 10));
      checkStatus(res);

      final json = decodeJson(res) as Map<String, dynamic>;
      final rates = json['rates'] as Map<String, dynamic>;
      return (rates[to] as num).toDouble();
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
