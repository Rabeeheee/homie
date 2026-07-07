import 'package:equatable/equatable.dart';

/// Reminder entity matching the ESP32 firmware Reminder struct.
/// Fields: active, hour, minute, day, month, year, note[48], fired
class Reminder extends Equatable {
  final int index;
  final String note;
  final int hour;
  final int minute;
  final int day;
  final int month;
  final int year;
  final bool fired;
  final bool active;

  const Reminder({
    required this.index,
    required this.note,
    required this.hour,
    required this.minute,
    required this.day,
    required this.month,
    required this.year,
    this.fired = false,
    this.active = true,
  });

  /// Formatted time string (e.g., "14:30")
  String get timeFormatted {
    final h = hour.toString().padLeft(2, '0');
    final m = minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  /// Formatted date string (e.g., "23/06/2026")
  String get dateFormatted {
    if (day == 0 || month == 0 || year == 0) return '';
    return '${day.toString().padLeft(2, '0')}/${month.toString().padLeft(2, '0')}/$year';
  }

  @override
  List<Object?> get props => [index, note, hour, minute, day, month, year, fired, active];
}
