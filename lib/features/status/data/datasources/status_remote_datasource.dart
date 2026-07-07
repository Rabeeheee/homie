import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/device_status_model.dart';

abstract class StatusRemoteDataSource {
  Future<DeviceStatusModel> getStatus();
}

class StatusRemoteDataSourceImpl implements StatusRemoteDataSource {
  final Dio dio;
  const StatusRemoteDataSourceImpl(this.dio);

  @override
  Future<DeviceStatusModel> getStatus() async {
    final response = await dio.get(ApiEndpoints.status);
    if (response.statusCode == 200) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return DeviceStatusModel.fromJson(data);
      }
      throw Exception('Invalid status response format');
    }
    throw Exception('Failed to fetch status: ${response.statusCode}');
  }
}
