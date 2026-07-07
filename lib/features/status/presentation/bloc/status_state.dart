import 'package:equatable/equatable.dart';
import '../../domain/entities/device_status.dart';

abstract class StatusState extends Equatable {
  const StatusState();
  @override
  List<Object?> get props => [];
}

class StatusInitial extends StatusState {
  const StatusInitial();
}

class StatusLoading extends StatusState {
  const StatusLoading();
}

class StatusLoaded extends StatusState {
  final DeviceStatus status;
  const StatusLoaded(this.status);
  @override
  List<Object?> get props => [status];
}

class StatusError extends StatusState {
  final String message;
  const StatusError(this.message);
  @override
  List<Object?> get props => [message];
}
