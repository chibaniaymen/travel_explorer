import 'package:http/http.dart' as http;

import '../models/wiki_summary.dart';
import 'api_exception.dart';
import 'http_utils.dart';

/// Wikipedia REST API (optional API of the brief): no key needed.
class WikiService {
  WikiService({HttpGet? get}) : _get = get ?? http.get;

  final HttpGet _get;

  /// Returns null when Wikipedia has no usable page for this country
  /// (that is not an error: the screen just hides the text).
  Future<WikiSummary?> fetchSummary(String countryName) async {
    try {
      // "Georgia" is a disambiguation page, "Georgia (country)" is the right one
      for (final title in [countryName, '$countryName (country)']) {
        final summary = await _fetchTitle(title);
        if (summary != null && summary.isUsable) return summary;
      }
      return null;
    } catch (e) {
      throw ApiException.from(e);
    }
  }

  Future<WikiSummary?> _fetchTitle(String title) async {
    final res = await _get(
      Uri.https('en.wikipedia.org',
          '/api/rest_v1/page/summary/${title.replaceAll(' ', '_')}'),
    ).timeout(const Duration(seconds: 10));

    if (res.statusCode == 404) return null; // no such page
    checkStatus(res);
    return WikiSummary.fromJson(decodeJson(res) as Map<String, dynamic>);
  }
}
