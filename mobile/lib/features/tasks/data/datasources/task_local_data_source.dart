import 'package:mobile/core/storage/local_cache_service.dart';
import 'package:mobile/features/tasks/data/models/task_dto.dart';

abstract class TaskLocalDataSource {
  Future<List<TaskDto>> getCachedTasks({String? userId});
  Future<void> cacheTasks(List<TaskDto> tasks, {String? userId});
  Future<void> clearTasksCache({String? userId});
}

class TaskLocalDataSourceImpl implements TaskLocalDataSource {
  const TaskLocalDataSourceImpl({required this.cacheService});

  final LocalCacheService cacheService;

  String _cacheKey(String? userId) =>
      'taskflow_cache_tasks_${userId ?? "default"}';

  @override
  Future<List<TaskDto>> getCachedTasks({String? userId}) async {
    final raw = cacheService.getJson(_cacheKey(userId));
    if (raw is List) {
      return raw
          .whereType<Map>()
          .map((item) => TaskDto.fromJson(Map<String, dynamic>.from(item)))
          .toList();
    }
    return [];
  }

  @override
  Future<void> cacheTasks(List<TaskDto> tasks, {String? userId}) async {
    final list = tasks.map((t) => t.toCacheJson()).toList();
    await cacheService.saveJson(_cacheKey(userId), list);
  }

  @override
  Future<void> clearTasksCache({String? userId}) async {
    await cacheService.remove(_cacheKey(userId));
  }
}
