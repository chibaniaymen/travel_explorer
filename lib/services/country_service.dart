import 'package:http/http.dart' as http;

import '../models/country.dart';
import 'api_exception.dart';
import 'http_utils.dart';

/// REST Countries v5. The key is NEVER in the code:
///   flutter run --dart-define-from-file=env.json
class CountryService {
  CountryService({String? apiKey, HttpGet? get})
      : _apiKey = apiKey ?? const String.fromEnvironment('RC_API_KEY'),
        _get = get ?? http.get;

  final String _apiKey;
  final HttpGet _get;

  static const _fields = 'names.common,codes.alpha_2,flag.url_png,capitals,'
      'region,population,currencies,coordinates,area.kilometers';

  /// Loads every page (100 countries max per request): offsets 0, 100, 200.
  Future<List<Country>> fetchAll() async {
    if (_apiKey.isEmpty) {
      throw ApiException(
        'API key missing. Run the app with --dart-define=RC_API_KEY=your_key',
        canRetry: false,
      );
    }

    try {
      final countries = <Country>[];
      var offset = 0;
      var more = true;

      while (more && offset < 300) {
        // safety cap: 3 requests = 1 full load
        final res = await _get(
          Uri.https('api.restcountries.com', '/countries/v5', {
            'limit': '100',
            'offset': '$offset',
            'response_fields': _fields,
          }),
          headers: {'Authorization': 'Bearer $_apiKey'},
        ).timeout(const Duration(seconds: 15));

        checkStatus(res);

        final body = decodeJson(res);
        final data = body is Map ? body['data'] : null;
        if (data is! Map || data['objects'] is! List) {
          throw ApiException('Unexpected response from REST Countries',
              canRetry: false);
        }

        for (final item in data['objects'] as List) {
          final country = Country.fromJson(item as Map<String, dynamic>);
          if (country.code.isNotEmpty) countries.add(country);
        }

        final meta = data['meta'];
        more = meta is Map && meta['more'] == true;
        offset += 100;
      }

      if (countries.isEmpty) {
        throw ApiException('The API returned no countries');
      }
      return countries;
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
