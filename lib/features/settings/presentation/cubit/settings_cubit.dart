import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/network/dio_client.dart';
import '../../data/datasources/settings_remote_datasource.dart';
import 'settings_state.dart';

class SettingsCubit extends Cubit<SettingsState> {
  final SettingsRemoteDataSource dataSource;

  SettingsCubit({required this.dataSource}) : super(const SettingsInitial());

  Future<void> syncTime() async {
    emit(const SettingsLoading());
    try {
      await dataSource.syncTime(DateTime.now());
      emit(const SettingsSuccess('Time synced successfully!'));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> saveWifi(String ssid, String password) async {
    emit(const SettingsLoading());
    try {
      await dataSource.saveWifi(ssid, password);
      emit(const SettingsSuccess('Wi-Fi credentials saved!'));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> sendMessage(String sender, String msg) async {
    emit(const SettingsLoading());
    try {
      await dataSource.sendMessage(sender, msg);
      emit(const SettingsSuccess('Message sent!'));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> sendAlert(String text) async {
    emit(const SettingsLoading());
    try {
      await dataSource.sendAlert(text);
      emit(const SettingsSuccess('Alert sent!'));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> updateCity(String city) async {
    emit(const SettingsLoading());
    try {
      await dataSource.updateCity(city);
      emit(SettingsSuccess('City updated to $city!'));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }

  Future<void> updateDeviceIp(String ip) async {
    emit(const SettingsLoading());
    try {
      await DioClient.instance.updateBaseUrl(ip);
      emit(const SettingsSuccess('Device IP updated!'));
    } catch (e) {
      emit(SettingsError(e.toString()));
    }
  }
}
