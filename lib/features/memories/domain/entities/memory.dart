import 'package:equatable/equatable.dart';

/// Memory entity matching the ESP32 firmware Memory struct.
/// Each memory has an active flag, key (topic, 1-4 words), and value (fact, 1-15 words).
class Memory extends Equatable {
  final int index;
  final String key;
  final String value;
  final bool active;

  const Memory({
    required this.index,
    required this.key,
    required this.value,
    this.active = true,
  });

  @override
  List<Object?> get props => [index, key, value, active];
}
