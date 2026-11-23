import 'package:mobile/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  const DashboardRepositoryImpl({required this.remoteDataSource});

  final DashboardRemoteDataSource remoteDataSource;

  @override
  Future<DashboardEntity> getDashboard() async {
    final dto = await remoteDataSource.getDashboard();
    return dto.toEntity();
  }
}
