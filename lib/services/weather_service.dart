import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'api_exception.dart';
import 'http_utils.dart';

/// Open-Meteo: no API key needed.
class WeatherService {
  WeatherService({HttpGet? get}) : _get = get ?? http.get;

  final HttpGet _get;

  Future<Forecast> fetch(double lat, double lng) async {
    try {
      final res = await _get(
        Uri.https('api.open-meteo.com', '/v1/forecast', {
          'latitude': '$lat',
          'longitude': '$lng',
          'current': 'temperature_2m,weather_code,wind_speed_10m',
          'daily': 'weather_code,temperature_2m_max,temperature_2m_min',
          'timezone': 'auto',
          'forecast_days': '5',
        }),
      ).timeout(const Duration(seconds: 10));

      checkStatus(res);
      return Forecast.fromJson(decodeJson(res) as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
