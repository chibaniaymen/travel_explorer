import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/trip.dart';
import '../providers/countries_provider.dart';
import '../providers/favorites_provider.dart';
import '../providers/trips_provider.dart';
import '../utils/format.dart';
import '../widgets/flag_image.dart';
import 'detail_screen.dart';
import 'trip_form_screen.dart';

/// Favorites + planned trips. Both tabs read providers directly: toggle a
/// heart on Detail or Explore and this screen is already up to date (SM-03).
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('My Trips'),
          bottom: const TabBar(
            tabs: [
              Tab(icon: Icon(Icons.favorite), text: 'Favorites'),
              Tab(icon: Icon(Icons.flight_takeoff), text: 'Planned trips'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [_FavoritesTab(), _TripsTab()],
        ),
      ),
    );
  }
}

class _FavoritesTab extends StatelessWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context) {
    final codes = context.watch<FavoritesProvider>().all;
    final countries = context.watch<CountriesProvider>();

    if (codes.isEmpty) {
      return const Center(child: Text('No favorites yet'));
    }
    return ListView(
      children: [
        for (final code in codes)
          _FavoriteTile(code: code, country: countries.byCode(code)),
      ],
    );
  }
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.code, required this.country});

  final String code;
  final Country? country; // null if the list is not loaded (offline)

  @override
  Widget build(BuildContext context) {
    final c = country;
    return ListTile(
      leading: SizedBox(
        width: 48,
        height: 32,
        child: c == null
            ? const Icon(Icons.flag_outlined)
            : FlagImage(url: c.flagUrl),
      ),
      title: Text(c?.name ?? code),
      subtitle: c == null ? null : Text(c.capital ?? 'N/A'),
      trailing: IconButton(
        icon: const Icon(Icons.favorite),
        color: Colors.red,
        onPressed: () => context.read<FavoritesProvider>().toggle(code),
      ),
      onTap: c == null
          ? null
          : () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => DetailScreen(country: c)),
              ),
    );
  }
}

class _TripsTab extends StatelessWidget {
  const _TripsTab();

  @override
  Widget build(BuildContext context) {
    final trips = context.watch<TripsProvider>().trips;

    if (trips.isEmpty) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            'No trips planned yet.\nOpen a country and tap "Plan a trip".',
            textAlign: TextAlign.center,
          ),
        ),
      );
    }
    return ListView(
      children: [for (final t in trips) _TripTile(trip: t)],
    );
  }
}

class _TripTile extends StatelessWidget {
  const _TripTile({required this.trip});

  final Trip trip;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        leading: const Icon(Icons.flight_takeoff),
        title: Text(trip.countryName),
        subtitle: Text(
          '${formatDate(trip.start)} → ${formatDate(trip.end)}'
          '${trip.notes.isEmpty ? '' : '\n${trip.notes}'}',
        ),
        isThreeLine: trip.notes.isNotEmpty,
        trailing: IconButton(
          tooltip: 'Delete trip',
          icon: const Icon(Icons.delete_outline),
          onPressed: () => context.read<TripsProvider>().remove(trip.id),
        ),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => TripFormScreen(
              countryCode: trip.countryCode,
              countryName: trip.countryName,
              trip: trip,
            ),
          ),
        ),
      ),
    );
  }
}
