import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';

abstract class SettingsRemoteDataSource {
  Future<void> syncTime(DateTime dt);
  Future<void> saveWifi(String ssid, String password);
  Future<void> sendMessage(String sender, String msg);
  Future<void> sendAlert(String text);
  Future<void> updateCity(String city);
}

class SettingsRemoteDataSourceImpl implements SettingsRemoteDataSource {
  final Dio dio;
  const SettingsRemoteDataSourceImpl(this.dio);

  @override
  Future<void> syncTime(DateTime dt) async {
    await dio.get(
      ApiEndpoints.mobileTime,
      queryParameters: {
        'hour': dt.hour,
        'min': dt.minute,
        'sec': dt.second,
        'day': dt.day,
        'month': dt.month,
        'year': dt.year,
      },
    );
  }

  @override
  Future<void> saveWifi(String ssid, String password) async {
    await dio.get(
      ApiEndpoints.saveWifi,
      queryParameters: {'ssid': ssid, 'pass': password},
    );
  }

  @override
  Future<void> sendMessage(String sender, String msg) async {
    await dio.get(
      ApiEndpoints.message,
      queryParameters: {'sender': sender, 'msg': msg},
    );
  }

  @override
  Future<void> sendAlert(String text) async {
    await dio.get(
      ApiEndpoints.alert,
      queryParameters: {'text': text},
    );
  }

  @override
  Future<void> updateCity(String city) async {
    await dio.get(ApiEndpoints.city, queryParameters: {'name': city});
  }
}
