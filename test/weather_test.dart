import 'package:flutter_test/flutter_test.dart';
import 'package:travel_explorer/models/weather.dart';

void main() {
  test('weather codes are described', () {
    expect(describeWeatherCode(0), 'Clear sky');
    expect(describeWeatherCode(63), 'Rain');
    expect(describeWeatherCode(95), 'Thunderstorm');
    expect(describeWeatherCode(999), 'Thunderstorm'); // >= 95
    expect(describeWeatherCode(4), 'Unknown');
  });

  test('Forecast.fromJson reads the current weather and the days', () {
    final f = Forecast.fromJson({
      'current': {
        'temperature_2m': 21.4,
        'wind_speed_10m': 12,
        'weather_code': 2,
      },
      'daily': {
        'time': ['2026-12-11', '2026-12-12'],
        'weather_code': [2, 61],
        'temperature_2m_max': [22.0, 19.5],
        'temperature_2m_min': [12.0, 11.0],
      },
    });

    expect(f.current.temperature, 21.4);
    expect(f.current.windSpeed, 12.0);
    expect(f.current.description, 'Partly cloudy');
    expect(f.days.length, 2);
    expect(f.days.last.description, 'Rain');
    expect(f.days.first.max, 22.0);
  });

  test('a daily list shorter than the others does not crash', () {
    final f = Forecast.fromJson({
      'current': {
        'temperature_2m': 1,
        'wind_speed_10m': 1,
        'weather_code': 0,
      },
      'daily': {
        'time': ['2026-12-11', '2026-12-12'],
        'weather_code': [2],
        'temperature_2m_max': [22.0, 19.5],
        'temperature_2m_min': [12.0, 11.0],
      },
    });

    expect(f.days.length, 1);
  });

  test('no daily block = no days', () {
    final f = Forecast.fromJson({
      'current': {
        'temperature_2m': 1,
        'wind_speed_10m': 1,
        'weather_code': 0,
      },
    });
    expect(f.days, isEmpty);
  });
}
