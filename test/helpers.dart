import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:travel_explorer/models/country.dart';

/// A 200 (or other) response with a UTF-8 JSON body.
http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

/// A country as REST Countries v5 sends it.
Map<String, dynamic> rawCountry(
  String code,
  String name, {
  String region = 'Africa',
  int population = 1000000,
  String? capital = 'Capital',
  String? currency = 'EUR',
  double? area = 1000,
}) =>
    {
      'names': {'common': name},
      'codes': {'alpha_2': code},
      'flag': {'url_png': 'https://example.com/${code.toLowerCase()}.png'},
      'capitals': capital == null
          ? []
          : [
              {'name': capital}
            ],
      'region': region,
      'population': population,
      'currencies': currency == null
          ? []
          : [
              {'code': currency}
            ],
      'coordinates': {'lat': 10.5, 'lng': 20.5},
      'area': {'kilometers': area},
    };

Country country(
  String code,
  String region, {
  String? capital,
  int population = 1000,
  double? area,
}) =>
    Country(
      name: 'Country $code',
      code: code,
      flagUrl: 'https://example.com/$code.png',
      region: region,
      population: population,
      capital: capital ?? 'Capital $code',
      areaKm2: area,
    );
