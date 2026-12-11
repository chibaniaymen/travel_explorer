import 'package:http/http.dart' as http;

import '../models/weather.dart';
import 'api_exception.dart';
import 'http_utils.dart';

/// Open-Meteo: no API key needed.
class WeatherService {
  Future<Weather> fetch(double lat, double lng) async {
    try {
      final res = await http.get(
        Uri.https('api.open-meteo.com', '/v1/forecast', {
          'latitude': '$lat',
          'longitude': '$lng',
          'current': 'temperature_2m,weather_code,wind_speed_10m',
        }),
      ).timeout(const Duration(seconds: 10));

      checkStatus(res);
      return Weather.fromJson(decodeJson(res) as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.from(e);
    }
  }
}
