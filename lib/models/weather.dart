// Pure Dart (no Flutter import): easy to unit test.
// The icons that go with the codes live in widgets/weather_icon.dart.

/// WMO weather code -> text.
String describeWeatherCode(int code) => switch (code) {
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

  String get description => describeWeatherCode(code);
}

/// One day of the forecast.
class DailyWeather {
  const DailyWeather({
    required this.date,
    required this.min,
    required this.max,
    required this.code,
  });

  final DateTime date;
  final double min;
  final double max;
  final int code;

  String get description => describeWeatherCode(code);
}

/// Current weather + the next days.
class Forecast {
  const Forecast({required this.current, required this.days});

  final Weather current;
  final List<DailyWeather> days;

  factory Forecast.fromJson(Map<String, dynamic> json) {
    final days = <DailyWeather>[];
    final daily = json['daily'];

    if (daily is Map) {
      final times = daily['time'] as List? ?? [];
      final codes = daily['weather_code'] as List? ?? [];
      final maxs = daily['temperature_2m_max'] as List? ?? [];
      final mins = daily['temperature_2m_min'] as List? ?? [];

      for (var i = 0; i < times.length; i++) {
        if (i >= codes.length || i >= maxs.length || i >= mins.length) break;
        days.add(DailyWeather(
          date: DateTime.parse(times[i] as String),
          code: (codes[i] as num).toInt(),
          max: (maxs[i] as num).toDouble(),
          min: (mins[i] as num).toDouble(),
        ));
      }
    }
    return Forecast(current: Weather.fromJson(json), days: days);
  }
}
