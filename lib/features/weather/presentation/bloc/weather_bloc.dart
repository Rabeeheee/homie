import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/weather_remote_datasource.dart';
import 'weather_event.dart';
import 'weather_state.dart';

class WeatherBloc extends Bloc<WeatherEvent, WeatherState> {
  final WeatherRemoteDataSource dataSource;

  WeatherBloc({required this.dataSource}) : super(const WeatherInitial()) {
    on<LoadWeather>(_onLoad);
    on<UpdateWeatherCity>(_onUpdateCity);
    on<SyncTimeWeather>(_onSync);
  }

  Future<void> _onLoad(LoadWeather event, Emitter<WeatherState> emit) async {
    emit(const WeatherLoading());
    try {
      final weather = await dataSource.getWeather();
      emit(WeatherLoaded(weather));
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onUpdateCity(UpdateWeatherCity event, Emitter<WeatherState> emit) async {
    try {
      await dataSource.updateCity(event.city);
      add(const LoadWeather());
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }

  Future<void> _onSync(SyncTimeWeather event, Emitter<WeatherState> emit) async {
    try {
      await dataSource.syncTimeWeather();
      add(const LoadWeather());
    } catch (e) {
      emit(WeatherError(e.toString()));
    }
  }
}
