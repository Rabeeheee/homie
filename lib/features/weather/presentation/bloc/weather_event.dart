import 'package:equatable/equatable.dart';

abstract class WeatherEvent extends Equatable {
  const WeatherEvent();
  @override
  List<Object?> get props => [];
}

class LoadWeather extends WeatherEvent {
  const LoadWeather();
}

class UpdateWeatherCity extends WeatherEvent {
  final String city;
  const UpdateWeatherCity(this.city);
  @override
  List<Object?> get props => [city];
}

class SyncTimeWeather extends WeatherEvent {
  const SyncTimeWeather();
}
