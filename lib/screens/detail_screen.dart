import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../utils/format.dart';
import '../widgets/about_card.dart';
import '../widgets/budget_card.dart';
import '../widgets/flag_image.dart';
import '../widgets/section_card.dart';
import '../widgets/weather_card.dart';
import 'trip_form_screen.dart';

/// Everything about one country: facts, Wikipedia text, weather, budget.
class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.country, this.heroTag});

  final Country country;
  final String? heroTag;

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoritesProvider>().isFavorite(country.code);
    final tag = heroTag;

    final flag = AspectRatio(
      aspectRatio: 3 / 2,
      child: FlagImage(
        url: country.flagUrl,
        semanticLabel: 'Flag of ${country.name}',
      ),
    );

    final facts = <(IconData, String, String)>[
      if (country.capital != null)
        (Icons.location_city, 'Capital', country.capital!),
      (Icons.public, 'Region', country.region),
      (Icons.people_outline, 'Population', formatNumber(country.population)),
      if (country.areaKm2 != null)
        (Icons.crop_square, 'Area', '${formatNumber(country.areaKm2!)} km²'),
      if (country.density != null)
        (
          Icons.groups_outlined,
          'Density',
          '${formatNumber(country.density!)} per km²'
        ),
      if (country.currencyCode != null)
        (Icons.payments_outlined, 'Currency', country.currencyCode!),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(
              isFav ? Icons.favorite : Icons.favorite_border,
              color: isFav ? Colors.red : null,
            ),
            onPressed: () =>
                context.read<FavoritesProvider>().toggle(country.code),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: tag == null ? flag : Hero(tag: tag, child: flag),
                ),
              ),
            ),
          ),
          SectionCard(
            title: 'Facts',
            icon: Icons.info_outline,
            child: Column(
              children: [
                for (final (icon, label, value) in facts)
                  ListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(icon),
                    title: Text(label),
                    trailing: Text(value),
                  ),
              ],
            ),
          ),
          AboutCard(country: country),
          WeatherCard(country: country),
          BudgetCard(country: country),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton.icon(
              icon: const Icon(Icons.flight_takeoff),
              label: const Text('Plan a trip'),
              onPressed: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => TripFormScreen(country: country),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
