import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/providers/countries_provider.dart';

Country _c(String name, String code, String region, int population) => Country(
      name: name,
      code: code,
      flagUrl: 'https://example.com/$code.png',
      region: region,
      population: population,
    );

void main() {
  late CountriesProvider provider;

  setUp(() {
    provider = CountriesProvider()
      ..countries = [
        _c('Tunisia', 'TN', 'Africa', 11),
        _c('Japan', 'JP', 'Asia', 125),
        _c('Egypt', 'EG', 'Africa', 110),
        _c('France', 'FR', 'Europe', 68),
      ];
  });

  test('sorts by name by default', () {
    expect(provider.filtered.map((c) => c.code),
        ['EG', 'FR', 'JP', 'TN']);
  });

  test('sorts by population (highest first)', () {
    provider.setSort(SortOption.population);
    expect(provider.filtered.map((c) => c.code),
        ['JP', 'EG', 'FR', 'TN']);
  });

  test('search is case-insensitive', () {
    provider.setQuery('  tUN ');
    expect(provider.filtered.map((c) => c.code), ['TN']);
  });

  test('filters by region', () {
    provider.setRegion('Africa');
    expect(provider.filtered.map((c) => c.code), ['EG', 'TN']);
  });

  test('regions are distinct and sorted', () {
    expect(provider.regions, ['Africa', 'Asia', 'Europe']);
  });

  test('byCode returns null for an unknown code', () {
    expect(provider.byCode('TN')?.name, 'Tunisia');
    expect(provider.byCode('ZZ'), isNull);
  });
}
