import 'package:flutter/material.dart';

import '../models/country.dart';
import '../models/weather.dart';
import '../services/api_exception.dart';
import '../services/weather_service.dart';
import 'error_view.dart';

/// Second API chained from the country's coordinates (DH-05).
/// The Future is created ONCE (initState), never in build().
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.country});

  final Country country;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  final _service = WeatherService();
  Future<Weather>? _future;

  @override
  void initState() {
    super.initState();
    _start();
  }

  void _start() {
    final lat = widget.country.lat;
    final lng = widget.country.lng;
    if (lat != null && lng != null) {
      _future = _service.fetch(lat, lng);
    }
  }

  @override
  Widget build(BuildContext context) {
    final future = _future;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Weather now', style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            if (future == null)
              const Text('No coordinates available for this country.')
            else
              FutureBuilder<Weather>(
                future: future,
                builder: (context, snapshot) {
                  if (snapshot.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snapshot.hasError) {
                    final e = ApiException.from(snapshot.error!);
                    return ErrorView(
                      message: e.message,
                      onRetry: e.canRetry ? () => setState(_start) : null,
                    );
                  }
                  final w = snapshot.data!;
                  return Row(
                    children: [
                      Icon(w.icon, size: 48),
                      const SizedBox(width: 16),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${w.temperature.toStringAsFixed(1)} °C',
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          Text(w.description),
                          Text('Wind ${w.windSpeed.toStringAsFixed(1)} km/h'),
                        ],
                      ),
                    ],
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}
