import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/constants/app_constants.dart';
import '../../domain/usecases/get_device_status.dart';
import 'status_event.dart';
import 'status_state.dart';

class StatusBloc extends Bloc<StatusEvent, StatusState> {
  final GetDeviceStatus getDeviceStatus;
  Timer? _pollingTimer;

  StatusBloc({required this.getDeviceStatus}) : super(const StatusInitial()) {
    on<FetchStatus>(_onFetch);
    on<StartStatusPolling>(_onStartPolling);
    on<StopStatusPolling>(_onStopPolling);
  }

  Future<void> _onFetch(FetchStatus event, Emitter<StatusState> emit) async {
    // Only emit loading on first fetch (initial state)
    if (state is StatusInitial) emit(const StatusLoading());
    try {
      final status = await getDeviceStatus();
      emit(StatusLoaded(status));
    } catch (e) {
      emit(StatusError(e.toString()));
    }
  }

  void _onStartPolling(StartStatusPolling event, Emitter<StatusState> emit) {
    _pollingTimer?.cancel();
    add(const FetchStatus());
    _pollingTimer = Timer.periodic(
      AppConstants.statusPollInterval,
      (_) => add(const FetchStatus()),
    );
  }

  void _onStopPolling(StopStatusPolling event, Emitter<StatusState> emit) {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}
