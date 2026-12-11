import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../providers/favorites_provider.dart';
import '../utils/format.dart';
import '../widgets/budget_card.dart';
import '../widgets/flag_image.dart';
import '../widgets/weather_card.dart';
import 'trip_form_screen.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    final isFav = context.watch<FavoritesProvider>().isFavorite(country.code);

    return Scaffold(
      appBar: AppBar(
        title: Text(country.name),
        actions: [
          IconButton(
            tooltip: isFav ? 'Remove from favorites' : 'Add to favorites',
            icon: Icon(isFav ? Icons.favorite : Icons.favorite_border),
            color: isFav ? Colors.red : null,
            onPressed: () =>
                context.read<FavoritesProvider>().toggle(country.code),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Hero(
            tag: 'flag-${country.code}',
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: FlagImage(
                url: country.flagUrl,
                height: 200,
                width: double.infinity,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(country.name, style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 8),
          _InfoRow(Icons.location_city, 'Capital', country.capital ?? 'N/A'),
          _InfoRow(Icons.public, 'Region', country.region),
          _InfoRow(Icons.people, 'Population', formatNumber(country.population)),
          _InfoRow(
            Icons.square_foot,
            'Area',
            country.areaKm2 == null
                ? 'N/A'
                : '${formatNumber(country.areaKm2!)} km²',
          ),
          _InfoRow(Icons.attach_money, 'Currency',
              country.currencyCode ?? 'N/A'),
          const SizedBox(height: 12),
          FilledButton.icon(
            icon: const Icon(Icons.flight_takeoff),
            label: const Text('Plan a trip'),
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => TripFormScreen(
                  countryCode: country.code,
                  countryName: country.name,
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          WeatherCard(country: country),
          BudgetCard(country: country),
        ],
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.icon, this.label, this.value);

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(icon, size: 20),
          const SizedBox(width: 12),
          Text('$label: ', style: const TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}
