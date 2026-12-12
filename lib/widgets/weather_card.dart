import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/country.dart';
import '../models/status.dart';
import '../models/weather.dart';
import '../providers/detail_provider.dart';
import '../utils/format.dart';
import 'error_view.dart';
import 'section_card.dart';
import 'weather_icon.dart';

/// Current weather + 5-day forecast (Open-Meteo, chained from the
/// country's coordinates).
class WeatherCard extends StatefulWidget {
  const WeatherCard({super.key, required this.country});

  final Country country;

  @override
  State<WeatherCard> createState() => _WeatherCardState();
}

class _WeatherCardState extends State<WeatherCard> {
  @override
  void initState() {
    super.initState();
    // safe: DetailProvider does not notify before its first await
    context.read<DetailProvider>().loadWeather(widget.country);
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<DetailProvider>().weatherFor(widget.country.code);

    final Widget body;
    switch (state.status) {
      case Status.loading:
        body = const Padding(
          padding: EdgeInsets.all(16),
          child: Center(child: CircularProgressIndicator()),
        );
      case Status.error:
        final error = state.error;
        body = ErrorView(
          message: error?.message ?? 'Weather unavailable',
          onRetry: (error?.canRetry ?? false)
              ? () => context
                  .read<DetailProvider>()
                  .loadWeather(widget.country, force: true)
              : null,
        );
      case Status.done:
        body = _Forecast(forecast: state.data!);
    }

    return SectionCard(
      title: 'Weather in ${widget.country.capital ?? widget.country.name}',
      icon: Icons.wb_sunny_outlined,
      child: body,
    );
  }
}

class _Forecast extends StatelessWidget {
  const _Forecast({required this.forecast});

  final Forecast forecast;

  @override
  Widget build(BuildContext context) {
    final now = forecast.current;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(weatherIcon(now.code), size: 44),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${now.temperature.round()}°C',
                    style: textTheme.headlineMedium),
                Text('${now.description} · wind ${now.windSpeed.round()} km/h'),
              ],
            ),
          ],
        ),
        if (forecast.days.isNotEmpty) ...[
          const Divider(height: 24),
          Row(
            children: [
              for (final day in forecast.days)
                Expanded(
                  child: Column(
                    children: [
                      Text(weekdayShort(day.date), style: textTheme.labelMedium),
                      const SizedBox(height: 4),
                      Tooltip(
                        message: day.description,
                        child: Icon(weatherIcon(day.code), size: 24),
                      ),
                      const SizedBox(height: 4),
                      Text('${day.max.round()}°', style: textTheme.labelLarge),
                      Text('${day.min.round()}°', style: textTheme.bodySmall),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
