class WeatherModel {
  WeatherModel({
    required this.city,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.windSpeed,
    required this.visibility,
    required this.condition,
    required this.iconCode,
    required this.timestamp,
  });

  final String city;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final double windSpeed;
  final int visibility;
  final String condition;
  final String iconCode;
  final DateTime timestamp;

  factory WeatherModel.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = (json['weather'] as List<dynamic>? ?? []);
    final weather = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};

    return WeatherModel(
      city: json['name'] as String? ?? 'Unknown',
      temperature: (main['temp'] as num?)?.toDouble() ?? 0,
      feelsLike: (main['feels_like'] as num?)?.toDouble() ?? 0,
      humidity: (main['humidity'] as num?)?.toInt() ?? 0,
      windSpeed:
          ((json['wind'] as Map<String, dynamic>?)?['speed'] as num?)
              ?.toDouble() ??
          0,
      visibility: (json['visibility'] as num?)?.toInt() ?? 0,
      condition: weather['main'] as String? ?? 'Clear',
      iconCode: weather['icon'] as String? ?? '01d',
      timestamp: DateTime.fromMillisecondsSinceEpoch(
        ((json['dt'] as num?)?.toInt() ?? 0) * 1000,
      ),
    );
  }
}
