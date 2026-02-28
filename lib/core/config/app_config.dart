class AppConfig {
  static const String openWeatherBaseUrl =
      'https://api.openweathermap.org/data/2.5';

  static const String openWeatherApiKey = String.fromEnvironment(
    'OPENWEATHER_API_KEY',
    defaultValue: '',
  );

  static bool get hasApiKey => openWeatherApiKey.trim().isNotEmpty;
}
