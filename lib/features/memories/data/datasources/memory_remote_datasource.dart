import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../domain/entities/memory.dart';

abstract class MemoryRemoteDataSource {
  Future<List<Memory>> getMemories();
  Future<void> deleteMemory(int index);
  Future<void> clearAllMemories();
}

class MemoryRemoteDataSourceImpl implements MemoryRemoteDataSource {
  final Dio dio;
  const MemoryRemoteDataSourceImpl(this.dio);

  @override
  Future<List<Memory>> getMemories() async {
    final response = await dio.get(ApiEndpoints.memories);
    if (response.statusCode == 200) {
      final data = response.data;
      // Firmware handleGetMemories() returns JSON array:
      // [{"key":"wifi password","value":"abc123"}, ...]
      // or possibly: {"memories":[...], "count": N}
      List<dynamic> list = [];
      if (data is List) {
        list = data;
      } else if (data is Map) {
        if (data.containsKey('memories')) {
          list = data['memories'] as List;
        }
      }
      return list.asMap().entries.map((e) {
        final item = e.value;
        if (item is Map<String, dynamic>) {
          return Memory(
            index: item['index'] ?? e.key,
            key: item['key']?.toString() ?? '',
            value: item['value']?.toString() ?? '',
            active: item['active'] != false,
          );
        }
        return Memory(index: e.key, key: item.toString(), value: '');
      }).toList();
    }
    return [];
  }

  @override
  Future<void> deleteMemory(int index) async {
    await dio.get(ApiEndpoints.deleteMemory, queryParameters: {'index': index});
  }

  @override
  Future<void> clearAllMemories() async {
    await dio.get(ApiEndpoints.clearMemories);
  }
}
