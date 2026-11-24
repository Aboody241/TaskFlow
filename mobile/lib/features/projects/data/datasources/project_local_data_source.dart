import 'package:mobile/core/storage/local_cache_service.dart';
import 'package:mobile/features/projects/data/models/project_dto.dart';

abstract class ProjectLocalDataSource {
  Future<List<ProjectDto>> getCachedProjects({String? userId});
  Future<void> cacheProjects(List<ProjectDto> projects, {String? userId});
  Future<void> clearProjectsCache({String? userId});
}

class ProjectLocalDataSourceImpl implements ProjectLocalDataSource {
  const ProjectLocalDataSourceImpl({required this.cacheService});

  final LocalCacheService cacheService;

  String _cacheKey(String? userId) =>
      'taskflow_cache_projects_${userId ?? "default"}';

  @override
  Future<List<ProjectDto>> getCachedProjects({String? userId}) async {
    final raw = cacheService.getJson(_cacheKey(userId));
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => ProjectDto.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return [];
  }

  @override
  Future<void> cacheProjects(
    List<ProjectDto> projects, {
    String? userId,
  }) async {
    final list = projects.map((p) => p.toCacheJson()).toList();
    await cacheService.saveJson(_cacheKey(userId), list);
  }

  @override
  Future<void> clearProjectsCache({String? userId}) async {
    await cacheService.remove(_cacheKey(userId));
  }
}
