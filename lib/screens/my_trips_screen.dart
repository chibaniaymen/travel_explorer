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

/// Favorites + planned trips with countdown and packing checklist.
class MyTripsScreen extends StatelessWidget {
  const MyTripsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final countries = context.watch<CountriesProvider>();
    final favorites = context.watch<FavoritesProvider>();
    final trips = context.watch<TripsProvider>().trips;

    final favoriteCountries = [
      for (final code in favorites.all)
        if (countries.byCode(code) != null) countries.byCode(code)!,
    ]..sort((a, b) => a.name.compareTo(b.name));

    return Scaffold(
      appBar: AppBar(title: const Text('My trips')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const TripFormScreen()),
        ),
        icon: const Icon(Icons.add),
        label: const Text('Plan a trip'),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 96),
        children: [
          _Title('Favorites (${favoriteCountries.length})'),
          if (favoriteCountries.isEmpty)
            const _Empty('Tap the heart on a country to save it here.')
          else
            SizedBox(
              height: 96,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: favoriteCountries.length,
                itemBuilder: (context, i) =>
                    _FavoriteTile(country: favoriteCountries[i]),
              ),
            ),
          _Title('Planned trips (${trips.length})'),
          if (trips.isEmpty)
            const _Empty('No trip yet. Use "Plan a trip" to create one.')
          else
            for (final trip in trips)
              _TripCard(
                key: ValueKey(trip.id),
                trip: trip,
                country: countries.byCode(trip.countryCode),
              ),
        ],
      ),
    );
  }
}

class _Title extends StatelessWidget {
  const _Title(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Text(text, style: Theme.of(context).textTheme.titleMedium),
      );
}

class _Empty extends StatelessWidget {
  const _Empty(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Text(text),
      );
}

class _FavoriteTile extends StatelessWidget {
  const _FavoriteTile({required this.country});

  final Country country;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 84,
      child: InkWell(
        borderRadius: BorderRadius.circular(8),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => DetailScreen(country: country)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: FlagImage(url: country.flagUrl, width: 60, height: 40),
            ),
            const SizedBox(height: 6),
            Text(
              country.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

class _TripCard extends StatelessWidget {
  const _TripCard({super.key, required this.trip, required this.country});

  final Trip trip;
  final Country? country; // null while the countries are not loaded

  String _countdown(DateTime now) {
    switch (trip.phaseAt(now)) {
      case TripPhase.upcoming:
        final d = trip.daysUntil(now);
        return d == 1 ? 'Tomorrow' : 'In $d days';
      case TripPhase.ongoing:
        return 'Day ${trip.dayNumberAt(now)} of ${trip.totalDays}';
      case TripPhase.past:
        return 'Finished';
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final phase = trip.phaseAt(now);
    final scheme = Theme.of(context).colorScheme;
    final total = trip.checklist.length;
    final c = country;

    return Card(
      margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      child: ExpansionTile(
        shape: const Border(),
        collapsedShape: const Border(),
        leading: c == null
            ? const Icon(Icons.flight_takeoff)
            : ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: FlagImage(url: c.flagUrl, width: 40, height: 28),
              ),
        title: Text(trip.countryName),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${formatDate(trip.start)} → ${formatDate(trip.end)} · '
              '${trip.nights} night(s)',
            ),
            Text(
              _countdown(now),
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: switch (phase) {
                  TripPhase.ongoing => scheme.primary,
                  TripPhase.upcoming => scheme.secondary,
                  TripPhase.past => scheme.outline,
                },
              ),
            ),
          ],
        ),
        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
        expandedCrossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (trip.notes.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Text(trip.notes),
            ),
          if (total > 0) ...[
            Text('Checklist ${trip.doneCount}/$total',
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            LinearProgressIndicator(value: trip.doneCount / total),
          ],
          for (var i = 0; i < trip.checklist.length; i++)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: trip.checklist[i].done,
              title: Text(
                trip.checklist[i].title,
                style: trip.checklist[i].done
                    ? const TextStyle(decoration: TextDecoration.lineThrough)
                    : null,
              ),
              secondary: IconButton(
                tooltip: 'Remove',
                icon: const Icon(Icons.close, size: 18),
                onPressed: () =>
                    context.read<TripsProvider>().removeItem(trip.id, i),
              ),
              onChanged: (_) =>
                  context.read<TripsProvider>().toggleItem(trip.id, i),
            ),
          _AddItemField(tripId: trip.id),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Edit'),
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => TripFormScreen(trip: trip),
                  ),
                ),
              ),
              TextButton.icon(
                icon: const Icon(Icons.delete_outline),
                label: const Text('Delete'),
                onPressed: () => _confirmDelete(context),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context) async {
    final trips = context.read<TripsProvider>();
    final ok = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete this trip?'),
        content: Text('${trip.countryName}, ${formatDate(trip.start)}'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (ok == true) await trips.remove(trip.id);
  }
}

class _AddItemField extends StatefulWidget {
  const _AddItemField({required this.tripId});

  final String tripId;

  @override
  State<_AddItemField> createState() => _AddItemFieldState();
}

class _AddItemFieldState extends State<_AddItemField> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _add() {
    context.read<TripsProvider>().addItem(widget.tripId, _controller.text);
    _controller.clear();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: TextField(
        controller: _controller,
        textInputAction: TextInputAction.done,
        onSubmitted: (_) => _add(),
        decoration: InputDecoration(
          hintText: 'Add an item (sunscreen, tickets...)',
          isDense: true,
          border: const OutlineInputBorder(),
          suffixIcon: IconButton(
            tooltip: 'Add',
            icon: const Icon(Icons.add),
            onPressed: _add,
          ),
        ),
      ),
    );
  }
}
