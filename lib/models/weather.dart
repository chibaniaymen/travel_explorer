import 'package:flutter/material.dart';

/// Current weather from Open-Meteo.
class Weather {
  const Weather({
    required this.temperature,
    required this.windSpeed,
    required this.code,
  });

  final double temperature; // °C
  final double windSpeed; // km/h
  final int code; // WMO weather code

  factory Weather.fromJson(Map<String, dynamic> json) {
    final current = json['current'] as Map<String, dynamic>;
    return Weather(
      temperature: (current['temperature_2m'] as num).toDouble(),
      windSpeed: (current['wind_speed_10m'] as num).toDouble(),
      code: (current['weather_code'] as num).toInt(),
    );
  }

  String get description => switch (code) {
        0 => 'Clear sky',
        1 => 'Mainly clear',
        2 => 'Partly cloudy',
        3 => 'Overcast',
        45 || 48 => 'Fog',
        >= 51 && <= 57 => 'Drizzle',
        >= 61 && <= 67 => 'Rain',
        >= 71 && <= 77 => 'Snow',
        >= 80 && <= 82 => 'Rain showers',
        85 || 86 => 'Snow showers',
        >= 95 => 'Thunderstorm',
        _ => 'Unknown',
      };

  IconData get icon => switch (code) {
        0 || 1 => Icons.wb_sunny,
        2 || 3 => Icons.wb_cloudy,
        45 || 48 => Icons.blur_on,
        >= 51 && <= 67 => Icons.grain,
        >= 71 && <= 77 => Icons.ac_unit,
        >= 80 && <= 86 => Icons.grain,
        >= 95 => Icons.flash_on,
        _ => Icons.cloud,
      };
}
