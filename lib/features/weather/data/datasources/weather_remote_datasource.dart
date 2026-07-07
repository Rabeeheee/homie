import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../domain/entities/weather_info.dart';

abstract class WeatherRemoteDataSource {
  Future<WeatherInfo> getWeather();
  Future<void> updateCity(String city);
  Future<void> syncTimeWeather();
}

class WeatherRemoteDataSourceImpl implements WeatherRemoteDataSource {
  final Dio dio;
  const WeatherRemoteDataSourceImpl(this.dio);

  @override
  Future<WeatherInfo> getWeather() async {
    // Weather data comes from the /status endpoint
    final response = await dio.get(ApiEndpoints.status);
    if (response.statusCode == 200) {
      final data = response.data as Map<String, dynamic>;
      
      final tempRaw = data['weatherTemp'] ?? data['temp'] ?? 0.0;
      final feelsLikeRaw = data['feelsLike'] ?? 0.0;
      final humidityRaw = data['humidity'] ?? 0;
      
      final double temperature = (tempRaw is num) ? tempRaw.toDouble() : double.tryParse(tempRaw.toString()) ?? 0.0;
      final double feelsLike = (feelsLikeRaw is num) ? feelsLikeRaw.toDouble() : double.tryParse(feelsLikeRaw.toString()) ?? 0.0;
      final int humidity = (humidityRaw is num) ? humidityRaw.toInt() : int.tryParse(humidityRaw.toString()) ?? 0;
      
      final forecast = _parseForecast(data['forecast']);
      return WeatherInfo(
        city: data['city']?.toString() ?? '',
        temperature: temperature,
        feelsLike: feelsLike,
        humidity: humidity,
        weatherMain: data['weatherMain']?.toString() ?? data['weather']?.toString() ?? '',
        weatherDesc: data['weatherDesc']?.toString() ?? '',
        forecast: forecast,
      );
    }
    throw Exception('Failed to fetch weather');
  }

  List<ForecastDay> _parseForecast(dynamic raw) {
    if (raw == null) return [];
    if (raw is! List) return [];
    return raw.map((item) {
      if (item is Map<String, dynamic>) {
        final tempRaw = item['temp'] ?? 0;
        final int temp = (tempRaw is num) ? tempRaw.toInt() : int.tryParse(tempRaw.toString()) ?? 0;
        return ForecastDay(
          dayName: item['dayName']?.toString() ?? item['day']?.toString() ?? '',
          temp: temp,
          iconType: item['iconType']?.toString() ?? item['desc']?.toString() ?? item['weatherMain']?.toString() ?? 'Clear',
        );
      }
      return const ForecastDay(dayName: '', temp: 0, iconType: 'Clear');
    }).toList();
  }

  @override
  Future<void> updateCity(String city) async {
    await dio.get(ApiEndpoints.city, queryParameters: {'name': city});
  }

  @override
  Future<void> syncTimeWeather() async {
    await dio.get(ApiEndpoints.syncTimeWeather);
  }
}
