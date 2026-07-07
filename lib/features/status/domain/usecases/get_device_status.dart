import '../entities/device_status.dart';
import '../repositories/status_repository.dart';

/// Use case: fetch current device status.
class GetDeviceStatus {
  final StatusRepository repository;
  const GetDeviceStatus(this.repository);

  Future<DeviceStatus> call() => repository.getStatus();
}
