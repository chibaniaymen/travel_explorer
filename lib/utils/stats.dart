import '../models/country.dart';

/// Totals for one region (used by the Insights screen).
class RegionStat {
  const RegionStat({
    required this.region,
    required this.countries,
    required this.population,
    required this.area,
  });

  final String region;
  final int countries;
  final int population;
  final double area; // km²
}

/// Groups the countries by region, biggest population first.
List<RegionStat> regionStats(List<Country> countries) {
  final groups = <String, List<Country>>{};
  for (final c in countries) {
    groups.putIfAbsent(c.region, () => []).add(c);
  }
  final stats = [
    for (final entry in groups.entries)
      RegionStat(
        region: entry.key,
        countries: entry.value.length,
        population: entry.value.fold<int>(0, (sum, c) => sum + c.population),
        area: entry.value.fold<double>(0, (sum, c) => sum + (c.areaKm2 ?? 0)),
      ),
  ];
  stats.sort((a, b) => b.population.compareTo(a.population));
  return stats;
}

/// The [n] countries with the highest [value] (countries without a value are skipped).
List<Country> topBy(
  List<Country> countries,
  num? Function(Country) value, {
  int n = 5,
}) {
  final withValue = countries.where((c) => value(c) != null).toList()
    ..sort((a, b) => value(b)!.compareTo(value(a)!));
  return withValue.take(n).toList();
}
