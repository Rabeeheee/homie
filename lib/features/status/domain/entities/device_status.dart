import 'package:equatable/equatable.dart';

/// Domain entity representing the full device status snapshot.
/// Field names match the ESP32 firmware's handleStatus() JSON response.
class DeviceStatus extends Equatable {
  final int mode;
  final String modeName;
  final int mood;
  final String moodName;
  final double temperature;
  final double feelsLike;
  final int humidity;
  final String weatherMain;
  final String weatherDesc;
  final String city;
  final int memCount;
  final String wifiSSID;
  final String ipAddress;
  final bool buzzerOn;
  final bool wifiConnected;
  final bool timeSynced;
  final bool autoMode;

  const DeviceStatus({
    this.mode = 0,
    this.modeName = 'Emotion',
    this.mood = 0,
    this.moodName = 'Normal',
    this.temperature = 0.0,
    this.feelsLike = 0.0,
    this.humidity = 0,
    this.weatherMain = '',
    this.weatherDesc = '',
    this.city = '',
    this.memCount = 0,
    this.wifiSSID = '',
    this.ipAddress = '',
    this.buzzerOn = true,
    this.wifiConnected = false,
    this.timeSynced = false,
    this.autoMode = true,
  });

  @override
  List<Object?> get props => [
        mode, modeName, mood, moodName, temperature, feelsLike, humidity,
        weatherMain, weatherDesc, city, memCount, wifiSSID, ipAddress,
        buzzerOn, wifiConnected, timeSynced, autoMode,
      ];
}
