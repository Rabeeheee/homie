import '../../domain/entities/device_status.dart';
import '../../domain/repositories/status_repository.dart';
import '../datasources/status_remote_datasource.dart';

class StatusRepositoryImpl implements StatusRepository {
  final StatusRemoteDataSource remoteDataSource;
  const StatusRepositoryImpl(this.remoteDataSource);

  @override
  Future<DeviceStatus> getStatus() async {
    return await remoteDataSource.getStatus();
  }
}
