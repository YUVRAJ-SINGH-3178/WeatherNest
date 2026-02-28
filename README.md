# WeatherNest

WeatherNest is a Flutter weather app that shows current weather and a 4-day forecast using OpenWeather APIs.

## Features

- City search for live weather
- Current conditions (temperature, humidity, wind, visibility)
- 4-day forecast summary
- Responsive UI across Android, iOS, web, Windows, macOS, and Linux

## Project Structure

- `lib/models`: API response models
- `lib/services`: data-fetching services
- `lib/screens`: app screens
- `lib/widgets`: reusable UI widgets
- `lib/core/config`: runtime configuration

## Secure API Key Setup

This project does **not** hardcode API keys.

Run with a dart-define:

```bash
flutter run --dart-define=OPENWEATHER_API_KEY=your_openweather_key
```

For release builds:

```bash
flutter build apk --dart-define=OPENWEATHER_API_KEY=your_openweather_key
flutter build web --dart-define=OPENWEATHER_API_KEY=your_openweather_key
```

## Development

```bash
flutter pub get
flutter analyze
```
