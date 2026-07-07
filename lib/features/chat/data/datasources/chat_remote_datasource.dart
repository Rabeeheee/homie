import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../models/ai_status_model.dart';

abstract class ChatRemoteDataSource {
  Future<void> sendMessage(String message);
  Future<AiStatusModel> getAiStatus();
}

class ChatRemoteDataSourceImpl implements ChatRemoteDataSource {
  final Dio dio;
  const ChatRemoteDataSourceImpl(this.dio);

  @override
  Future<void> sendMessage(String message) async {
    await dio.get(
      ApiEndpoints.aiChat,
      queryParameters: {'msg': message},
    );
  }

  @override
  Future<AiStatusModel> getAiStatus() async {
    final response = await dio.get(ApiEndpoints.aiStatus);
    if (response.statusCode == 200) {
      final data = response.data;
      if (data is Map<String, dynamic>) {
        return AiStatusModel.fromJson(data);
      }
    }
    throw Exception('Failed to get AI status');
  }
}
