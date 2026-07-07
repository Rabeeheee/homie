import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/datasources/modes_remote_datasource.dart';
import 'modes_state.dart';

class ModesCubit extends Cubit<ModesState> {
  final ModesRemoteDataSource dataSource;

  ModesCubit({required this.dataSource}) : super(const ModesInitial());

  Future<void> setMode(int index) async {
    emit(ModesActionLoading(activeMode: index, activeMood: state.activeMood));
    try {
      await dataSource.setMode(index);
      emit(ModesActionSuccess(activeMode: index, activeMood: state.activeMood));
    } catch (e) {
      emit(ModesActionError(
        message: e.toString(),
        activeMode: state.activeMode,
        activeMood: state.activeMood,
      ));
    }
  }

  Future<void> setMood(int index) async {
    emit(ModesActionLoading(activeMode: state.activeMode, activeMood: index));
    try {
      await dataSource.setMood(index);
      emit(ModesActionSuccess(activeMode: state.activeMode, activeMood: index));
    } catch (e) {
      emit(ModesActionError(
        message: e.toString(),
        activeMode: state.activeMode,
        activeMood: state.activeMood,
      ));
    }
  }

  Future<void> toggleBuzzer() async {
    try {
      await dataSource.toggleBuzzer();
    } catch (e) {
      emit(ModesActionError(
        message: e.toString(),
        activeMode: state.activeMode,
        activeMood: state.activeMood,
      ));
    }
  }
}
