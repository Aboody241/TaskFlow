import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/dashboard/data/datasources/dashboard_local_data_source.dart';
import 'package:mobile/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl({
    required this.remoteDataSource,
    this.localDataSource,
  });

  final DashboardRemoteDataSource remoteDataSource;
  final DashboardLocalDataSource? localDataSource;

  @override
  Future<DashboardEntity> getDashboard() async {
    try {
      final dto = await remoteDataSource.getDashboard();
      if (localDataSource != null) {
        await localDataSource!.cacheDashboard(dto);
      }
      return dto.toEntity();
    } on NetworkException {
      if (localDataSource != null) {
        final cached = await localDataSource!.getCachedDashboard();
        if (cached != null) {
          return cached.toEntity(isFromCache: true);
        }
      }
      rethrow;
    }
  }
}
