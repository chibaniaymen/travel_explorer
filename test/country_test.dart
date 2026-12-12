import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';

import 'helpers.dart';

void main() {
  group('Country.fromJson', () {
    test('reads the REST Countries v5 shape', () {
      final c = Country.fromJson(rawCountry('TN', 'Tunisia',
          region: 'Africa', population: 11800000, currency: 'TND'));

      expect(c.name, 'Tunisia');
      expect(c.code, 'TN');
      expect(c.flagUrl, 'https://example.com/tn.png');
      expect(c.region, 'Africa');
      expect(c.population, 11800000);
      expect(c.capital, 'Capital');
      expect(c.currencyCode, 'TND');
      expect(c.lat, 10.5);
      expect(c.lng, 20.5);
      expect(c.areaKm2, 1000);
    });

    test('survives missing fields', () {
      final c = Country.fromJson({
        'codes': {'alpha_2': 'XX'},
      });

      expect(c.name, 'XX'); // falls back to the code
      expect(c.region, 'Other');
      expect(c.population, 0);
      expect(c.capital, isNull);
      expect(c.currencyCode, isNull);
      expect(c.density, isNull);
      expect(c.flagUrl, contains('xx.png'));
    });

    test('region can be an object', () {
      final c = Country.fromJson({
        'codes': {'alpha_2': 'FR'},
        'region': {'name': 'Europe'},
      });
      expect(c.region, 'Europe');
    });

    test('toJson can be read back by fromJson (offline cache)', () {
      final original = Country.fromJson(rawCountry('JP', 'Japan',
          region: 'Asia', population: 124000000, currency: 'JPY'));
      final copy = Country.fromJson(original.toJson());

      expect(copy.name, original.name);
      expect(copy.code, original.code);
      expect(copy.flagUrl, original.flagUrl);
      expect(copy.region, original.region);
      expect(copy.population, original.population);
      expect(copy.capital, original.capital);
      expect(copy.currencyCode, original.currencyCode);
      expect(copy.lat, original.lat);
      expect(copy.areaKm2, original.areaKm2);
    });

    test('round trip keeps a country without capital and currency', () {
      final original = Country.fromJson(
          rawCountry('AQ', 'Nowhere', capital: null, currency: null));
      final copy = Country.fromJson(original.toJson());

      expect(copy.capital, isNull);
      expect(copy.currencyCode, isNull);
    });
  });

  test('density = population / area', () {
    final c = Country.fromJson(
        rawCountry('BE', 'Belgium', population: 1000, area: 10));
    expect(c.density, 100);
  });

  test('density is null when the area is 0', () {
    final c = Country.fromJson(
        rawCountry('VA', 'Vatican', population: 800, area: 0));
    expect(c.density, isNull);
  });
}
