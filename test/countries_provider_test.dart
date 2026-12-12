import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:travel_explorer/providers/countries_provider.dart';
import 'package:travel_explorer/services/country_cache.dart';
import 'package:travel_explorer/services/country_service.dart';
import 'package:travel_explorer/services/http_utils.dart';

import 'helpers.dart';

/// A fake REST Countries: 2 countries on page 1, 1 on page 2.
/// Every requested offset is recorded in [offsets].
HttpGet pagedApi(List<int> offsets) => (url, {headers}) async {
      final offset = int.parse(url.queryParameters['offset']!);
      offsets.add(offset);
      final page = offset == 0
          ? [
              rawCountry('TN', 'Tunisia',
                  region: 'Africa', population: 11800000),
              rawCountry('FR', 'France', region: 'Europe', population: 68000000),
            ]
          : [
              rawCountry('JP', 'Japan', region: 'Asia', population: 124000000),
            ];
      return jsonResponse({
        'data': {
          'objects': page,
          'meta': {'more': offset == 0},
        },
      });
    };

HttpGet failingApi() =>
    (url, {headers}) async => throw http.ClientException('no internet');

final t0 = DateTime(2026, 12, 11, 12);

CountriesProvider make(HttpGet get, {DateTime Function()? clock}) =>
    CountriesProvider(
      service: CountryService(apiKey: 'test-key', get: get),
      cache: CountryCache(),
      clock: clock ?? () => t0,
    );

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('loads every page, then saves the list', () async {
    final offsets = <int>[];
    final p = make(pagedApi(offsets));
    await p.load();

    expect(p.status, Status.done);
    expect(p.countries.length, 3);
    expect(offsets, [0, 100]);
    expect(await CountryCache().read(), isNotNull);
  });

  test('a fresh saved list means NO request at all', () async {
    await make(pagedApi([])).load();

    final offsets = <int>[];
    final second = make(pagedApi(offsets));
    await second.load();

    expect(second.status, Status.done);
    expect(second.countries.length, 3);
    expect(offsets, isEmpty);
  });

  test('pull to refresh always asks the API', () async {
    await make(pagedApi([])).load();

    final offsets = <int>[];
    final second = make(pagedApi(offsets));
    await second.load(); // from the cache
    await second.load(refresh: true);

    expect(offsets, [0, 100]);
  });

  test('API down + old saved list = saved list with a notice', () async {
    await make(pagedApi([])).load();

    final later = make(failingApi(), clock: () => t0.add(const Duration(hours: 48)));
    await later.load();

    expect(later.status, Status.done);
    expect(later.countries.length, 3);
    expect(later.notice, contains('saved'));
  });

  test('a failed refresh keeps the list and shows a message', () async {
    final p = make(pagedApi([]));
    await p.load();

    final broken = CountriesProvider(
      service: CountryService(apiKey: 'k', get: failingApi()),
      cache: CountryCache(),
      clock: () => t0,
    );
    await broken.load(); // fresh cache: fine
    await broken.load(refresh: true);

    expect(broken.status, Status.done);
    expect(broken.countries.length, 3);
    expect(broken.refreshError, isNotNull);
  });

  test('API down and nothing saved = error screen that can retry', () async {
    final p = make(failingApi());
    await p.load();

    expect(p.status, Status.error);
    expect(p.error!.canRetry, true);
  });

  test('a 401 cannot be retried', () async {
    final p = make((url, {headers}) async => jsonResponse({}, 401));
    await p.load();

    expect(p.status, Status.error);
    expect(p.error!.canRetry, false);
  });

  test('a missing API key shows a clear error and makes no request', () async {
    var calls = 0;
    final p = CountriesProvider(
      service: CountryService(
        apiKey: '',
        get: (url, {headers}) async {
          calls++;
          return jsonResponse({});
        },
      ),
      cache: CountryCache(),
    );
    await p.load();

    expect(p.status, Status.error);
    expect(p.error!.canRetry, false);
    expect(p.error!.message, contains('API key'));
    expect(calls, 0);
  });

  group('search, filter, sort', () {
    late CountriesProvider p;

    setUp(() async {
      p = make(pagedApi([]));
      await p.load();
    });

    test('regions are sorted and distinct', () {
      expect(p.regions, ['Africa', 'Asia', 'Europe']);
    });

    test('search ignores case', () {
      p.setQuery('FRA');
      expect(p.filtered.map((c) => c.name), ['France']);
    });

    test('region filter', () {
      p.setRegion('Africa');
      expect(p.filtered.map((c) => c.name), ['Tunisia']);
    });

    test('sort by population, biggest first', () {
      p.setSort(SortOption.population);
      expect(p.filtered.first.name, 'Japan');
    });

    test('favorites only', () {
      p.setFavoritesOnly(true);
      expect(p.visible((code) => code == 'TN').map((c) => c.code), ['TN']);
    });

    test('byCode', () {
      expect(p.byCode('JP')?.name, 'Japan');
      expect(p.byCode('ZZ'), isNull);
    });
  });
}
