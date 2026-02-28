import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class ForecastTile extends StatelessWidget {
  const ForecastTile({
    required this.date,
    required this.iconCode,
    required this.temperature,
    super.key,
  });

  final DateTime date;
  final String iconCode;
  final double temperature;

  @override
  Widget build(BuildContext context) {
    final day = DateFormat('EEE').format(date);

    return Container(
      width: 108,
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.22),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            day,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 10),
          Image.network(
            'https://openweathermap.org/img/wn/$iconCode@2x.png',
            width: 44,
            height: 44,
            errorBuilder: (context, error, stackTrace) {
              return const Icon(Icons.cloud, color: Colors.white, size: 34);
            },
          ),
          const SizedBox(height: 8),
          Text(
            '${temperature.round()}°',
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 18,
            ),
          ),
        ],
      ),
    );
  }
}
