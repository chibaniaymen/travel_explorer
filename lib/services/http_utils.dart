import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_exception.dart';

/// The shape of `http.get`. Services receive it in their constructor, so the
/// unit tests can give them a fake instead of calling the real internet.
typedef HttpGet = Future<http.Response> Function(
  Uri url, {
  Map<String, String>? headers,
});

/// Anything other than 200 is NOT data. Never auto-retry 4xx errors.
void checkStatus(http.Response res) {
  final code = res.statusCode;
  if (code == 200) return;
  if (code == 401 || code == 403) {
    throw ApiException('API key problem: check your setup', canRetry: false);
  }
  if (code == 429) {
    throw ApiException('Request limit reached, try again later',
        canRetry: false);
  }
  if (code >= 500) {
    throw ApiException('Server error, try again later');
  }
  throw ApiException('Request error ($code)', canRetry: false);
}

/// Decodes the body as UTF-8 (so accents like "Côte d'Ivoire" are kept).
dynamic decodeJson(http.Response res) => jsonDecode(utf8.decode(res.bodyBytes));
