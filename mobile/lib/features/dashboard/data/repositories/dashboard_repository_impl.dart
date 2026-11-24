import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/utils/app_logger.dart';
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
        try {
          await localDataSource!.cacheDashboard(dto);
        } catch (e, st) {
          AppLogger.warning(
            'Failed to cache dashboard locally: $e',
            error: e,
            stackTrace: st,
          );
        }
      }
      return dto.toEntity();
    } on NetworkException {
      if (localDataSource != null) {
        try {
          final cached = await localDataSource!.getCachedDashboard();
          if (cached != null) {
            return cached.toEntity(isFromCache: true);
          }
        } catch (e, st) {
          AppLogger.warning(
            'Failed to read cached dashboard: $e',
            error: e,
            stackTrace: st,
          );
        }
      }
      rethrow;
    }
  }
}
