import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';

import '../constants.dart';
import '../models/forecast_model.dart';
import '../models/weather_model.dart';
import '../services/weather_service.dart';
import '../widgets/forecast_tile.dart';
import '../widgets/stat_card.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();
  final WeatherService _weatherService = WeatherService();

  WeatherModel? _weather;
  List<ForecastItem> _fourDayForecast = [];
  bool _isLoading = false;
  String? _errorText;
  String _lastRequestedCity = 'New York';
  int _requestToken = 0;

  @override
  void initState() {
    super.initState();
    _searchController.text = 'New York';
    _fetchWeatherForCity(_searchController.text);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchWeatherForCity(String city) async {
    final normalizedCity = city.trim();
    if (normalizedCity.isEmpty) {
      return;
    }

    if (_isLoading &&
        normalizedCity.toLowerCase() == _lastRequestedCity.toLowerCase()) {
      return;
    }

    final requestToken = ++_requestToken;

    setState(() {
      _isLoading = true;
      _errorText = null;
    });

    try {
      final results = await Future.wait<dynamic>([
        _weatherService.fetchCurrentWeather(normalizedCity),
        _weatherService.fetchForecast(normalizedCity),
      ]);
      final weather = results[0] as WeatherModel;
      final forecast = results[1] as ForecastModel;

      if (!mounted || requestToken != _requestToken) {
        return;
      }

      setState(() {
        _lastRequestedCity = normalizedCity;
        _weather = weather;
        _fourDayForecast = forecast.toFourDaySummary(DateTime.now());
      });
    } catch (error) {
      if (!mounted || requestToken != _requestToken) {
        return;
      }

      final message = error.toString().replaceFirst('Exception: ', '');
      setState(() {
        _errorText = message.contains('SocketException')
            ? 'No internet connection. Please try again.'
            : message;
        _weather = null;
        _fourDayForecast = [];
      });
    } finally {
      if (mounted && requestToken == _requestToken) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  void _retryFetch() {
    final city = _searchController.text.trim();
    _fetchWeatherForCity(city.isEmpty ? _lastRequestedCity : city);
  }

  Color _resolveBackgroundColor(String? condition) {
    final key = (condition ?? '').toLowerCase();
    if (key.contains('rain') ||
        key.contains('drizzle') ||
        key.contains('thunder')) {
      return AppConstants.rainyColor;
    }
    if (key.contains('cloud') || key.contains('mist') || key.contains('fog')) {
      return AppConstants.cloudyColor;
    }
    return AppConstants.sunnyColor;
  }

  String _buildDailySummary(WeatherModel weather) {
    final feels = weather.feelsLike.round();
    final humidity = weather.humidity;
    final condition = weather.condition.toLowerCase();
    String comfortText;

    if (humidity >= 75) {
      comfortText = 'air feels heavy and humid';
    } else if (humidity <= 35) {
      comfortText = 'air feels dry and crisp';
    } else {
      comfortText = 'air feels fairly balanced';
    }

    return 'Today in ${weather.city}, it feels like $feels°C with $humidity% humidity. Under ${condition.isEmpty ? 'current conditions' : condition} skies, the $comfortText.';
  }

  @override
  Widget build(BuildContext context) {
    final themeText = GoogleFonts.dmSansTextTheme(Theme.of(context).textTheme);
    final background = _resolveBackgroundColor(_weather?.condition);

    return Theme(
      data: Theme.of(context).copyWith(textTheme: themeText),
      child: Scaffold(
        body: AnimatedContainer(
          duration: const Duration(milliseconds: 850),
          curve: Curves.easeInOut,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                background,
                Color.alphaBlend(
                  Colors.black.withValues(alpha: 0.33),
                  background,
                ),
              ],
            ),
          ),
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  _buildSearchBar(),
                  const SizedBox(height: 14),
                  Expanded(
                    child: _isLoading
                        ? const Center(
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          )
                        : _errorText != null
                        ? _buildErrorState()
                        : _weather == null
                        ? _buildEmptyState()
                        : _buildWeatherContent(_weather!),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.black.withValues(alpha: 0.2),
            borderRadius: BorderRadius.circular(22),
          ),
          child: TextField(
            controller: _searchController,
            textInputAction: TextInputAction.search,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
            cursorColor: Colors.white,
            onSubmitted: _fetchWeatherForCity,
            decoration: InputDecoration(
              hintText: 'Search city...',
              hintStyle: const TextStyle(color: Colors.white70),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 18,
                vertical: 15,
              ),
              suffixIcon: IconButton(
                icon: const Icon(Icons.search, color: Colors.white),
                onPressed: () => _fetchWeatherForCity(_searchController.text),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildWeatherContent(WeatherModel weather) {
    final dateText = DateFormat('EEEE, MMM d').format(weather.timestamp);

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 4),
          Text(
            weather.city,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            dateText,
            style: const TextStyle(color: Colors.white70, fontSize: 15),
          ),
          const SizedBox(height: 12),
          Text(
            '${weather.temperature.round()}°',
            style: const TextStyle(
              color: Colors.white,
              height: 0.95,
              fontSize: 108,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            weather.condition,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 26,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppConstants.darkCards.withValues(alpha: 0.58),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _buildDailySummary(weather),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                height: 1.45,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: StatCard(
                  title: 'Wind',
                  value: '${weather.windSpeed.toStringAsFixed(1)} m/s',
                  icon: Icons.air,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  title: 'Humidity',
                  value: '${weather.humidity}%',
                  icon: Icons.water_drop,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  title: 'Visibility',
                  value: '${(weather.visibility / 1000).toStringAsFixed(1)} km',
                  icon: Icons.visibility,
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          const Text(
            '4-Day Forecast',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 148,
            child: _fourDayForecast.isEmpty
                ? const Center(
                    child: Text(
                      'Forecast unavailable',
                      style: TextStyle(color: Colors.white70),
                    ),
                  )
                : ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _fourDayForecast.length,
                    itemBuilder: (context, index) {
                      final item = _fourDayForecast[index];
                      return ForecastTile(
                        date: item.date,
                        iconCode: item.iconCode,
                        temperature: item.temperature,
                      );
                    },
                  ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: AppConstants.darkCards.withValues(alpha: 0.58),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.white, size: 32),
            const SizedBox(height: 8),
            Text(
              _errorText ?? 'Something went wrong.',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: _retryFetch,
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: Colors.black,
              ),
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return const Center(
      child: Text(
        'Search for a city to view weather details.',
        textAlign: TextAlign.center,
        style: TextStyle(
          color: Colors.white,
          fontSize: 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
