class ForecastModel {
  ForecastModel({required this.items});

  final List<ForecastItem> items;

  factory ForecastModel.fromJson(Map<String, dynamic> json) {
    final list = json['list'] as List<dynamic>? ?? [];
    final parsed = list
        .map((entry) => ForecastItem.fromJson(entry as Map<String, dynamic>))
        .toList();

    return ForecastModel(items: parsed);
  }

  List<ForecastItem> toFourDaySummary(DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    final filtered = items.where((item) {
      final date = DateTime(item.date.year, item.date.month, item.date.day);
      return date.isAfter(today);
    }).toList();

    final Map<String, List<ForecastItem>> groupedByDate = {};
    for (final item in filtered) {
      final key = '${item.date.year}-${item.date.month}-${item.date.day}';
      groupedByDate.putIfAbsent(key, () => []).add(item);
    }

    final summary = <ForecastItem>[];
    for (final dayItems in groupedByDate.values) {
      dayItems.sort(
        (a, b) => (a.date.hour - 12).abs().compareTo((b.date.hour - 12).abs()),
      );
      summary.add(dayItems.first);
      if (summary.length == 4) {
        break;
      }
    }
    return summary;
  }
}

class ForecastItem {
  ForecastItem({
    required this.date,
    required this.temperature,
    required this.iconCode,
  });

  final DateTime date;
  final double temperature;
  final String iconCode;

  factory ForecastItem.fromJson(Map<String, dynamic> json) {
    final main = json['main'] as Map<String, dynamic>? ?? {};
    final weatherList = json['weather'] as List<dynamic>? ?? [];
    final weather = weatherList.isNotEmpty
        ? weatherList.first as Map<String, dynamic>
        : <String, dynamic>{};

    return ForecastItem(
      date: DateTime.fromMillisecondsSinceEpoch(
        ((json['dt'] as num?)?.toInt() ?? 0) * 1000,
      ),
      temperature: (main['temp'] as num?)?.toDouble() ?? 0,
      iconCode: weather['icon'] as String? ?? '01d',
    );
  }
}
