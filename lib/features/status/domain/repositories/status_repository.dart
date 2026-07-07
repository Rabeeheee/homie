import '../entities/device_status.dart';

/// Abstract repository interface for device status.
abstract class StatusRepository {
  Future<DeviceStatus> getStatus();
}
