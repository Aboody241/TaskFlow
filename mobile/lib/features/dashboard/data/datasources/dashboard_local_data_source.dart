import 'package:mobile/core/storage/local_cache_service.dart';
import 'package:mobile/features/dashboard/data/models/dashboard_dto.dart';

abstract class DashboardLocalDataSource {
  Future<DashboardDto?> getCachedDashboard({String? userId});
  Future<void> cacheDashboard(DashboardDto dashboard, {String? userId});
  Future<void> clearDashboardCache({String? userId});
}

class DashboardLocalDataSourceImpl implements DashboardLocalDataSource {
  const DashboardLocalDataSourceImpl({required this.cacheService});

  final LocalCacheService cacheService;

  String _cacheKey(String? userId) =>
      'taskflow_cache_dashboard_${userId ?? "default"}';

  @override
  Future<DashboardDto?> getCachedDashboard({String? userId}) async {
    final raw = cacheService.getJson(_cacheKey(userId));
    if (raw is Map) {
      return DashboardDto.fromJson(Map<String, dynamic>.from(raw));
    }
    return null;
  }

  @override
  Future<void> cacheDashboard(DashboardDto dashboard, {String? userId}) async {
    await cacheService.saveJson(_cacheKey(userId), dashboard.toJson());
  }

  @override
  Future<void> clearDashboardCache({String? userId}) async {
    await cacheService.remove(_cacheKey(userId));
  }
}
