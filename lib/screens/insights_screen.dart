import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import '../utils/format.dart';
import '../utils/stats.dart';
import '../widgets/flag_image.dart';
import '../widgets/section_card.dart';
import 'detail_screen.dart';

/// Numbers about the world (from the countries list) and about YOUR travels.
class InsightsScreen extends StatelessWidget {
  const InsightsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountriesProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final trips = context.watch<TripsProvider>().trips;

    if (countries.status != Status.done) {
      return Scaffold(
        appBar: AppBar(title: const Text('Insights')),
        body: const Center(child: Text('Insights appear once countries load.')),
      );
    }

    final list = countries.countries;
    final regions = regionStats(list);
    final maxPopulation = regions.isEmpty ? 1 : regions.first.population;
    final totalPopulation = list.fold<int>(0, (s, c) => s + c.population);
    final totalArea = list.fold<double>(0, (s, c) => s + (c.areaKm2 ?? 0));
    final now = DateTime.now();

    final planned = trips.where((t) => t.phaseAt(now) != TripPhase.past);
    final visited = {
      for (final t in trips)
        if (t.phaseAt(now) == TripPhase.past) t.countryCode,
    };
    final nextTrip = planned.isEmpty ? null : planned.first; // sorted by date

    return Scaffold(
      appBar: AppBar(title: const Text('Insights')),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          SectionCard(
            title: 'Your travels',
            icon: Icons.luggage_outlined,
            child: Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _Stat('${favorites.count}', 'favorites'),
                _Stat('${planned.length}', 'trips ahead'),
                _Stat('${visited.length}', 'countries visited'),
                _Stat(
                  '${planned.fold<int>(0, (s, t) => s + t.nights)}',
                  'nights planned',
                ),
                if (nextTrip != null)
                  _Stat(
                    nextTrip.phaseAt(now) == TripPhase.ongoing
                        ? 'now'
                        : '${nextTrip.daysUntil(now)} d',
                    'next: ${nextTrip.countryName}',
                  ),
              ],
            ),
          ),
          SectionCard(
            title: 'World at a glance',
            icon: Icons.public,
            child: Wrap(
              spacing: 24,
              runSpacing: 12,
              children: [
                _Stat('${list.length}', 'countries'),
                _Stat(formatCompact(totalPopulation), 'people'),
                _Stat('${formatCompact(totalArea)} km²', 'land area'),
              ],
            ),
          ),
          SectionCard(
            title: 'Population by region',
            icon: Icons.bar_chart,
            child: Column(
              children: [
                for (final r in regions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(child: Text(r.region)),
                            Text(
                              '${formatCompact(r.population)} · ${r.countries} countries',
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        LinearProgressIndicator(
                          value: maxPopulation == 0
                              ? 0
                              : r.population / maxPopulation,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
          _TopList(
            title: 'Most populated',
            icon: Icons.people_outline,
            countries: topBy(list, (c) => c.population),
            value: (c) => formatCompact(c.population),
          ),
          _TopList(
            title: 'Largest',
            icon: Icons.crop_square,
            countries: topBy(list, (c) => c.areaKm2),
            value: (c) => '${formatCompact(c.areaKm2 ?? 0)} km²',
          ),
          _TopList(
            title: 'Most crowded (people per km²)',
            icon: Icons.groups_outlined,
            countries: topBy(list, (c) => c.density),
            value: (c) => formatNumber(c.density ?? 0),
          ),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat(this.value, this.label);

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(value, style: textTheme.headlineSmall),
        Text(label, style: textTheme.bodySmall),
      ],
    );
  }
}

class _TopList extends StatelessWidget {
  const _TopList({
    required this.title,
    required this.icon,
    required this.countries,
    required this.value,
  });

  final String title;
  final IconData icon;
  final List<Country> countries;
  final String Function(Country) value;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      title: title,
      icon: icon,
      child: Column(
        children: [
          for (var i = 0; i < countries.length; i++)
            ListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              leading: ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: FlagImage(
                    url: countries[i].flagUrl, width: 40, height: 28),
              ),
              title: Text('${i + 1}. ${countries[i].name}'),
              trailing: Text(value(countries[i])),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => DetailScreen(country: countries[i]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
