import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/services/api_exception.dart';
import 'package:travel_explorer/services/currency_service.dart';
import 'package:travel_explorer/services/http_utils.dart';

import 'helpers.dart';

/// Fake Frankfurter + fake fallback. Every requested path is recorded.
HttpGet fakeApis(List<String> paths, {Object? fallbackBody}) =>
    (url, {headers}) async {
      paths.add('${url.host}${url.path}');
      if (url.host == 'api.frankfurter.dev' && url.path == '/v1/currencies') {
        return jsonResponse({'EUR': 'Euro', 'USD': 'US Dollar'});
      }
      if (url.host == 'api.frankfurter.dev' && url.path == '/v1/latest') {
        return jsonResponse({
          'date': '2026-12-11',
          'rates': {'USD': 1.1},
        });
      }
      return jsonResponse(fallbackBody ??
          {
            'result': 'success',
            'rates': {'TND': 3.4},
          });
    };

void main() {
  test('same currency: rate 1, no request', () async {
    final paths = <String>[];
    final q = await CurrencyService(get: fakeApis(paths))
        .fetchQuote(from: 'EUR', to: 'EUR');

    expect(q.rate, 1);
    expect(paths, isEmpty);
  });

  test('a supported pair uses Frankfurter', () async {
    final paths = <String>[];
    final q = await CurrencyService(get: fakeApis(paths))
        .fetchQuote(from: 'EUR', to: 'USD');

    expect(q.rate, 1.1);
    expect(q.source, contains('Frankfurter'));
    expect(q.date, '2026-12-11');
  });

  test('TND is not in Frankfurter: the fallback API is used', () async {
    final paths = <String>[];
    final q = await CurrencyService(get: fakeApis(paths))
        .fetchQuote(from: 'EUR', to: 'TND');

    expect(q.rate, 3.4);
    expect(q.source, contains('fallback'));
    // no failing /v1/latest request was made
    expect(paths.contains('api.frankfurter.dev/v1/latest'), false);
  });

  test('the supported list is downloaded only once', () async {
    final paths = <String>[];
    final service = CurrencyService(get: fakeApis(paths));
    await service.fetchSupported();
    await service.fetchSupported();

    expect(paths.where((p) => p.endsWith('/v1/currencies')).length, 1);
  });

  test('a fallback answer without the rate is an error that cannot retry',
      () async {
    final service = CurrencyService(
      get: fakeApis([], fallbackBody: {'result': 'error'}),
    );

    await expectLater(
      service.fetchQuote(from: 'EUR', to: 'TND'),
      throwsA(isA<ApiException>().having((e) => e.canRetry, 'canRetry', false)),
    );
  });
}
