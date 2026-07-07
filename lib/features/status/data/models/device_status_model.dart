import '../../domain/entities/device_status.dart';

/// Data model mapping the JSON from the ESP32's handleStatus() endpoint.
/// The firmware builds JSON like:
///   { "mode": 0, "modeName": "Emotion", "mood": 1, "moodName": "Happy",
///     "temp": 28.5, "feelsLike": 30.1, "humidity": 72, "weatherMain": "Clear",
///     "weatherDesc": "Clear sky", "city": "Malappuram", "memCount": 3,
///     "ssid": "MyWiFi", "ip": "192.168.1.10", "buzzer": true,
///     "wifiConnected": true, "timeSynced": true, "autoMode": true }
class DeviceStatusModel extends DeviceStatus {
  const DeviceStatusModel({
    super.mode,
    super.modeName,
    super.mood,
    super.moodName,
    super.temperature,
    super.feelsLike,
    super.humidity,
    super.weatherMain,
    super.weatherDesc,
    super.city,
    super.memCount,
    super.wifiSSID,
    super.ipAddress,
    super.buzzerOn,
    super.wifiConnected,
    super.timeSynced,
    super.autoMode,
  });

  factory DeviceStatusModel.fromJson(Map<String, dynamic> json) {
    return DeviceStatusModel(
      mode: _parseInt(json['mode']),
      modeName: json['modeName']?.toString() ?? _modeName(_parseInt(json['mode'])),
      mood: _parseInt(json['mood']),
      moodName: json['moodName']?.toString() ?? _moodName(_parseInt(json['mood'])),
      temperature: _parseDouble(json['temp'] ?? json['temperature']),
      feelsLike: _parseDouble(json['feelsLike']),
      humidity: _parseInt(json['humidity']),
      weatherMain: json['weatherMain']?.toString() ?? json['weather']?.toString() ?? '',
      weatherDesc: json['weatherDesc']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      memCount: _parseInt(json['memCount']),
      wifiSSID: json['ssid']?.toString() ?? json['wifi']?.toString() ?? '',
      ipAddress: json['ip']?.toString() ?? '',
      buzzerOn: json['buzzer'] == true || json['buzzer'] == 1 || json['buzzer'] == '1',
      wifiConnected: json['wifiConnected'] == true || json['wifiConnected'] == 1,
      timeSynced: json['timeSynced'] == true || json['timeSynced'] == 1,
      autoMode: json['autoMode'] == true || json['autoMode'] == 1,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    return double.tryParse(value.toString()) ?? 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    return int.tryParse(value.toString()) ?? 0;
  }

  // Fallback mode name resolution from integer index
  static const _modeNames = [
    'Emotion', 'Clock', 'Weather', 'World Clock', 'Forecast',
    'Game', 'Focus', 'Web Input', 'Web Alert', 'AI Chat',
  ];

  static String _modeName(int index) =>
      index >= 0 && index < _modeNames.length ? _modeNames[index] : 'Unknown';

  // Fallback mood name resolution from integer index
  static const _moodNames = [
    'Normal', 'Happy', 'Surprised', 'Sleepy', 'Angry', 'Sad',
    'Excited', 'Love', 'Suspicious', 'Wink', 'Laughing', 'Crying',
    'Shocked', 'Silly', 'Bored', 'Confused', 'Hungry', 'Tongue',
    'Annoyed', 'Determined', 'Smug', 'Worried', 'Yawn', 'Joyful',
    'Ecstatic', 'Devastated', 'Hopeful', 'Nervous', 'Relief',
    'Mischievous', 'Proud', 'Grumpy',
  ];

  static String _moodName(int index) =>
      index >= 0 && index < _moodNames.length ? _moodNames[index] : 'Normal';
}
