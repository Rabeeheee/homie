import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';

abstract class ModesRemoteDataSource {
  Future<void> setMode(int index);
  Future<void> setMood(int index);
  Future<void> toggleBuzzer();
}

class ModesRemoteDataSourceImpl implements ModesRemoteDataSource {
  final Dio dio;
  const ModesRemoteDataSourceImpl(this.dio);

  @override
  Future<void> setMode(int index) async {
    await dio.get(ApiEndpoints.mode, queryParameters: {'value': index});
  }

  @override
  Future<void> setMood(int index) async {
    await dio.get(ApiEndpoints.mood, queryParameters: {'value': index});
  }

  @override
  Future<void> toggleBuzzer() async {
    await dio.get(ApiEndpoints.buzzer);
  }
}
