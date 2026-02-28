import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../core/config/app_config.dart';
import '../models/forecast_model.dart';
import '../models/weather_model.dart';

class WeatherService {
  static const Duration _requestTimeout = Duration(seconds: 10);

  Future<WeatherModel> fetchCurrentWeather(String city) async {
    final uri = _buildUri('weather', city);
    final response = await _sendRequest(uri, 'weather');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return WeatherModel.fromJson(data);
    }
    if (response.statusCode == 404) {
      throw Exception('City not found. Try another city name.');
    }
    throw Exception('Unable to fetch weather right now.');
  }

  Future<ForecastModel> fetchForecast(String city) async {
    final uri = _buildUri('forecast', city);
    final response = await _sendRequest(uri, 'forecast');
    if (response.statusCode == 200) {
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return ForecastModel.fromJson(data);
    }
    if (response.statusCode == 404) {
      throw Exception('City not found. Try another city name.');
    }
    throw Exception('Unable to fetch forecast right now.');
  }

  Uri _buildUri(String endpoint, String city) {
    if (!AppConfig.hasApiKey) {
      throw Exception(
        'Missing OPENWEATHER_API_KEY. Run with --dart-define=OPENWEATHER_API_KEY=your_key',
      );
    }

    final baseUri = Uri.parse('${AppConfig.openWeatherBaseUrl}/$endpoint');
    return baseUri.replace(
      queryParameters: {
        'q': city,
        'appid': AppConfig.openWeatherApiKey,
        'units': 'metric',
      },
    );
  }

  Future<http.Response> _sendRequest(Uri uri, String resource) async {
    try {
      return await http.get(uri).timeout(_requestTimeout);
    } on TimeoutException {
      throw Exception('Request timed out after 10 seconds. Please try again.');
    } on SocketException {
      throw Exception('No internet connection. Please try again.');
    } catch (_) {
      throw Exception('Unable to fetch $resource right now.');
    }
  }
}
