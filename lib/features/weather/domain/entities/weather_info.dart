import 'package:equatable/equatable.dart';

/// Forecast day matching firmware ForecastDay struct: { dayName, temp, iconType }
class ForecastDay extends Equatable {
  final String dayName;
  final int temp;
  final String iconType; // "Clear", "Rain", "Clouds", etc.

  const ForecastDay({
    required this.dayName,
    required this.temp,
    required this.iconType,
  });

  @override
  List<Object?> get props => [dayName, temp, iconType];
}

/// Weather info composed from the firmware's global variables:
/// temperature, feelsLike, humidity, weatherMain, weatherDesc, city, forecast[3]
class WeatherInfo extends Equatable {
  final String city;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final String weatherMain;  // "Clear", "Rain", "Clouds", "Drizzle"
  final String weatherDesc;  // "Clear sky", "Light rain", etc.
  final List<ForecastDay> forecast;  // 3-day forecast

  const WeatherInfo({
    required this.city,
    required this.temperature,
    required this.feelsLike,
    required this.humidity,
    required this.weatherMain,
    required this.weatherDesc,
    this.forecast = const [],
  });

  @override
  List<Object?> get props => [city, temperature, feelsLike, humidity, weatherMain, weatherDesc, forecast];
}
