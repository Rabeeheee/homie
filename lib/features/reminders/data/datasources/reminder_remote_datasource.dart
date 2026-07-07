import 'package:dio/dio.dart';
import '../../../../core/constants/api_endpoints.dart';
import '../../domain/entities/reminder.dart';

abstract class ReminderRemoteDataSource {
  Future<List<Reminder>> getReminders();
  Future<void> deleteReminder(int index);
}

class ReminderRemoteDataSourceImpl implements ReminderRemoteDataSource {
  final Dio dio;
  const ReminderRemoteDataSourceImpl(this.dio);

  @override
  Future<List<Reminder>> getReminders() async {
    final response = await dio.get(ApiEndpoints.reminders);
    if (response.statusCode == 200) {
      final data = response.data;
      // Firmware handleGetReminders() returns JSON array:
      // [{"index":0,"note":"drink water","hour":20,"minute":0,
      //   "day":23,"month":6,"year":2026,"fired":false}, ...]
      // or possibly: {"reminders":[...]}
      List<dynamic> list = [];
      if (data is List) {
        list = data;
      } else if (data is Map && data.containsKey('reminders')) {
        list = data['reminders'] as List;
      }
      return list.asMap().entries.map((e) {
        final item = e.value;
        if (item is Map<String, dynamic>) {
          return Reminder(
            index: item['index'] ?? e.key,
            note: item['note']?.toString() ?? item['text']?.toString() ?? '',
            hour: _parseInt(item['hour']),
            minute: _parseInt(item['minute'] ?? item['min']),
            day: _parseInt(item['day']),
            month: _parseInt(item['month']),
            year: _parseInt(item['year']),
            fired: item['fired'] == true || item['fired'] == 1,
            active: item['active'] != false,
          );
        }
        return Reminder(
          index: e.key,
          note: item.toString(),
          hour: 0, minute: 0, day: 0, month: 0, year: 0,
        );
      }).toList();
    }
    return [];
  }

  @override
  Future<void> deleteReminder(int index) async {
    await dio.get(ApiEndpoints.deleteReminder, queryParameters: {'index': index});
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }
}
