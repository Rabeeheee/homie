import 'package:get_it/get_it.dart';
import '../network/dio_client.dart';
// Status
import '../../features/status/data/datasources/status_remote_datasource.dart';
import '../../features/status/data/repositories/status_repository_impl.dart';
import '../../features/status/domain/repositories/status_repository.dart';
import '../../features/status/domain/usecases/get_device_status.dart';
import '../../features/status/presentation/bloc/status_bloc.dart';
// Chat
import '../../features/chat/data/datasources/chat_remote_datasource.dart';
import '../../features/chat/presentation/bloc/chat_bloc.dart';
// Memories
import '../../features/memories/data/datasources/memory_remote_datasource.dart';
import '../../features/memories/presentation/bloc/memory_bloc.dart';
// Reminders
import '../../features/reminders/data/datasources/reminder_remote_datasource.dart';
import '../../features/reminders/presentation/bloc/reminder_bloc.dart';
// Modes
import '../../features/modes/data/datasources/modes_remote_datasource.dart';
import '../../features/modes/presentation/cubit/modes_cubit.dart';
// Weather
import '../../features/weather/data/datasources/weather_remote_datasource.dart';
import '../../features/weather/presentation/bloc/weather_bloc.dart';
// Settings
import '../../features/settings/data/datasources/settings_remote_datasource.dart';
import '../../features/settings/presentation/cubit/settings_cubit.dart';

final sl = GetIt.instance;

Future<void> initDependencies() async {
  // ── Network ─────────────────────────────────────────────────────────────
  await DioClient.instance.init();
  sl.registerLazySingleton(() => DioClient.instance.dio);

  // ── Status ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton<StatusRemoteDataSource>(
    () => StatusRemoteDataSourceImpl(sl()),
  );
  sl.registerLazySingleton<StatusRepository>(
    () => StatusRepositoryImpl(sl()),
  );
  sl.registerLazySingleton(() => GetDeviceStatus(sl()));
  sl.registerFactory(() => StatusBloc(getDeviceStatus: sl()));

  // ── Chat ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ChatRemoteDataSource>(
    () => ChatRemoteDataSourceImpl(sl()),
  );
  sl.registerFactory(() => ChatBloc(dataSource: sl()));

  // ── Memories ─────────────────────────────────────────────────────────────
  sl.registerLazySingleton<MemoryRemoteDataSource>(
    () => MemoryRemoteDataSourceImpl(sl()),
  );
  sl.registerFactory(() => MemoryBloc(dataSource: sl()));

  // ── Reminders ────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ReminderRemoteDataSource>(
    () => ReminderRemoteDataSourceImpl(sl()),
  );
  sl.registerFactory(() => ReminderBloc(dataSource: sl()));

  // ── Modes ─────────────────────────────────────────────────────────────────
  sl.registerLazySingleton<ModesRemoteDataSource>(
    () => ModesRemoteDataSourceImpl(sl()),
  );
  sl.registerFactory(() => ModesCubit(dataSource: sl()));

  // ── Weather ───────────────────────────────────────────────────────────────
  sl.registerLazySingleton<WeatherRemoteDataSource>(
    () => WeatherRemoteDataSourceImpl(sl()),
  );
  sl.registerFactory(() => WeatherBloc(dataSource: sl()));

  // ── Settings ──────────────────────────────────────────────────────────────
  sl.registerLazySingleton<SettingsRemoteDataSource>(
    () => SettingsRemoteDataSourceImpl(sl()),
  );
  sl.registerFactory(() => SettingsCubit(dataSource: sl()));
}
