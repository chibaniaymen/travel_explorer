/// A country, parsed from REST Countries v5.
///
/// Only the fields requested with `response_fields` are used:
/// names.common, codes.alpha_2, flag.url_png, capitals, region, population,
/// currencies, coordinates, area.kilometers
///
/// The parsing is defensive: a missing or oddly shaped field never crashes
/// the whole list (one bad country must not break the screen).
class Country {
  const Country({
    required this.name,
    required this.code,
    required this.flagUrl,
    required this.region,
    required this.population,
    this.capital,
    this.currencyCode,
    this.lat,
    this.lng,
    this.areaKm2,
  });

  final String name;
  final String code; // alpha-2, e.g. "TN" (used as the favorite key)
  final String flagUrl;
  final String region;
  final int population;
  final String? capital;
  final String? currencyCode; // e.g. "TND"
  final double? lat;
  final double? lng;
  final double? areaKm2;

  /// Inhabitants per km², or null when the area is unknown.
  double? get density {
    final area = areaKm2;
    if (area == null || area <= 0) return null;
    return population / area;
  }

  factory Country.fromJson(Map<String, dynamic> json) {
    final code = _str(_at(json['codes'], 'alpha_2')) ?? '';
    final population = json['population'];

    return Country(
      name: _str(_at(json['names'], 'common')) ?? code,
      code: code,
      // flagcdn.com is only the fallback when the API gives no flag URL
      flagUrl: _str(_at(json['flag'], 'url_png')) ??
          'https://flagcdn.com/w320/${code.toLowerCase()}.png',
      region: _nameOf(json['region'], ['name', 'common', 'value']) ?? 'Other',
      population: population is num ? population.toInt() : 0,
      capital: _first(json['capitals'], ['name']),
      currencyCode: _first(json['currencies'], ['code']),
      lat: _num(_at(json['coordinates'], 'lat')),
      lng: _num(_at(json['coordinates'], 'lng')),
      areaKm2: _num(_at(json['area'], 'kilometers')),
    );
  }

  /// Same shape as the API, so [Country.fromJson] can read it back
  /// (used by the offline cache).
  Map<String, dynamic> toJson() => {
        'names': {'common': name},
        'codes': {'alpha_2': code},
        'flag': {'url_png': flagUrl},
        'capitals': capital == null
            ? <Map<String, dynamic>>[]
            : [
                {'name': capital}
              ],
        'region': region,
        'population': population,
        'currencies': currencyCode == null
            ? <Map<String, dynamic>>[]
            : [
                {'code': currencyCode}
              ],
        'coordinates': {'lat': lat, 'lng': lng},
        'area': {'kilometers': areaKm2},
      };
}

dynamic _at(dynamic map, String key) => map is Map ? map[key] : null;

String? _str(dynamic v) => v is String && v.isNotEmpty ? v : null;

double? _num(dynamic v) => v is num ? v.toDouble() : null;

/// A text value that can be a plain String or a Map holding the text.
String? _nameOf(dynamic item, List<String> keys) {
  if (item is String && item.isNotEmpty) return item;
  if (item is Map) {
    for (final k in keys) {
      final v = item[k];
      if (v is String && v.isNotEmpty) return v;
    }
  }
  return null;
}

/// First element of a list (capitals, currencies...), or null if empty.
String? _first(dynamic list, List<String> keys) {
  if (list is List && list.isNotEmpty) return _nameOf(list.first, keys);
  return null;
}
