import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/country.dart';
import 'package:travel_explorer/models/trip.dart';

void main() {
  group('Country.fromJson', () {
    test('parses a full REST Countries v5 object', () {
      final c = Country.fromJson({
        'names': {'common': 'Tunisia'},
        'codes': {'alpha_2': 'TN'},
        'flag': {'url_png': 'https://example.com/tn.png'},
        'capitals': [
          {'name': 'Tunis'}
        ],
        'region': 'Africa',
        'population': 11818618,
        'currencies': [
          {'code': 'TND'}
        ],
        'coordinates': {'lat': 34, 'lng': 9},
        'area': {'kilometers': 163610},
      });

      expect(c.name, 'Tunisia');
      expect(c.code, 'TN');
      expect(c.flagUrl, 'https://example.com/tn.png');
      expect(c.capital, 'Tunis');
      expect(c.region, 'Africa');
      expect(c.population, 11818618);
      expect(c.currencyCode, 'TND');
      expect(c.lat, 34.0); // int in JSON -> double
      expect(c.areaKm2, 163610.0);
    });

    test('does not crash when fields are missing', () {
      final c = Country.fromJson({
        'names': {'common': 'Nowhere'},
        'codes': {'alpha_2': 'XX'},
      });

      expect(c.capital, isNull); // some countries have no capital
      expect(c.currencyCode, isNull);
      expect(c.lat, isNull);
      expect(c.population, 0);
      expect(c.region, 'Other');
      expect(c.flagUrl, contains('/xx.png')); // fallback flag URL
    });

    test('accepts a region given as an object', () {
      final c = Country.fromJson({
        'names': {'common': 'Japan'},
        'codes': {'alpha_2': 'JP'},
        'region': {'name': 'Asia'},
      });
      expect(c.region, 'Asia');
    });
  });

  group('Trip JSON', () {
    test('toJson / fromJson round trip', () {
      final trip = Trip(
        id: '1',
        countryCode: 'JP',
        countryName: 'Japan',
        start: DateTime(2027, 4, 1),
        end: DateTime(2027, 4, 15),
        notes: 'Cherry blossoms',
      );
      final copy = Trip.fromJson(trip.toJson());

      expect(copy.id, '1');
      expect(copy.countryName, 'Japan');
      expect(copy.start, DateTime(2027, 4, 1));
      expect(copy.end, DateTime(2027, 4, 15));
      expect(copy.notes, 'Cherry blossoms');
    });
  });
}
