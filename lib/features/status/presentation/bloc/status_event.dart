import 'package:equatable/equatable.dart';

abstract class StatusEvent extends Equatable {
  const StatusEvent();
  @override
  List<Object?> get props => [];
}

class FetchStatus extends StatusEvent {
  const FetchStatus();
}

class StartStatusPolling extends StatusEvent {
  const StartStatusPolling();
}

class StopStatusPolling extends StatusEvent {
  const StopStatusPolling();
}
