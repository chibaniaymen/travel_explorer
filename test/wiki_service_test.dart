import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/services/api_exception.dart';
import 'package:travel_explorer/services/http_utils.dart';
import 'package:travel_explorer/services/wiki_service.dart';

import 'helpers.dart';

void main() {
  test('a normal page is returned', () async {
    final service = WikiService(
      get: (url, {headers}) async => jsonResponse({
        'title': 'Tunisia',
        'extract': 'Tunisia is a country in North Africa.',
        'type': 'standard',
      }),
    );

    final summary = await service.fetchSummary('Tunisia');
    expect(summary!.extract, contains('North Africa'));
  });

  test('a disambiguation page makes it try "(country)"', () async {
    final asked = <String>[];
    // ignore: prefer_function_declarations_over_variables
    final HttpGet get = (url, {headers}) async {
      asked.add(url.pathSegments.last);
      if (url.pathSegments.last == 'Georgia') {
        return jsonResponse({
          'title': 'Georgia',
          'extract': 'Georgia may refer to:',
          'type': 'disambiguation',
        });
      }
      return jsonResponse({
        'title': 'Georgia (country)',
        'extract': 'Georgia is a country in the Caucasus.',
        'type': 'standard',
      });
    };

    final summary = await WikiService(get: get).fetchSummary('Georgia');

    expect(summary!.title, 'Georgia (country)');
    expect(asked.length, 2);
  });

  test('no page at all is not an error: null', () async {
    final service =
        WikiService(get: (url, {headers}) async => jsonResponse({}, 404));
    expect(await service.fetchSummary('Atlantis'), isNull);
  });

  test('a server error can be retried', () async {
    final service =
        WikiService(get: (url, {headers}) async => jsonResponse({}, 500));

    await expectLater(
      service.fetchSummary('Tunisia'),
      throwsA(isA<ApiException>().having((e) => e.canRetry, 'canRetry', true)),
    );
  });
}
