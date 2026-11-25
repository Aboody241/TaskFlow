import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/utils/app_logger.dart';
import 'package:mobile/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:mobile/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl({
    required this.remoteDataSource,
    this.localDataSource,
  });

  final TaskRemoteDataSource remoteDataSource;
  final TaskLocalDataSource? localDataSource;

  @override
  Future<List<TaskEntity>> getTasks({
    String? search,
    String? status,
    String? priority,
    String? projectId,
    bool? overdue,
    String? sort,
    String? direction,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final dtoList = await remoteDataSource.getTasks(
        search: search,
        status: status,
        priority: priority,
        projectId: projectId,
        overdue: overdue,
        sort: sort,
        direction: direction,
        page: page,
        perPage: perPage,
      );

      // Cache the default list of tasks (page 1, unfiltered)
      if (localDataSource != null &&
          page == 1 &&
          search == null &&
          status == null &&
          priority == null &&
          projectId == null &&
          overdue == null) {
        try {
          await localDataSource!.cacheTasks(dtoList);
        } catch (e, st) {
          AppLogger.warning(
            'Failed to cache tasks locally: $e',
            error: e,
            stackTrace: st,
          );
        }
      }

      return dtoList.map((dto) => dto.toEntity()).toList();
    } on NetworkException {
      if (localDataSource != null) {
        try {
          final cached = await localDataSource!.getCachedTasks();
          if (cached.isNotEmpty) {
            var filtered = cached;
            if (status != null) {
              filtered = filtered.where((t) => t.status == status).toList();
            }
            if (priority != null) {
              filtered = filtered.where((t) => t.priority == priority).toList();
            }
            if (projectId != null) {
              filtered = filtered
                  .where((t) => t.projectId == projectId)
                  .toList();
            }
            if (overdue == true) {
              filtered = filtered.where((t) => t.isOverdue).toList();
            }
            if (search != null && search.isNotEmpty) {
              filtered = filtered
                  .where(
                    (t) => t.title.toLowerCase().contains(search.toLowerCase()),
                  )
                  .toList();
            }
            return filtered
                .map((dto) => dto.toEntity(isFromCache: true))
                .toList();
          }
        } catch (e, st) {
          AppLogger.warning(
            'Failed to read cached tasks: $e',
            error: e,
            stackTrace: st,
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<TaskEntity> getTask(String id) async {
    try {
      final dto = await remoteDataSource.getTask(id);
      return dto.toEntity();
    } on NetworkException {
      if (localDataSource != null) {
        final cached = await localDataSource!.getCachedTasks();
        final match = cached.where((t) => t.id == id);
        if (match.isNotEmpty) {
          return match.first.toEntity(isFromCache: true);
        }
      }
      rethrow;
    }
  }

  @override
  Future<TaskEntity> createTask({
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  }) async {
    final dto = await remoteDataSource.createTask(
      title: title,
      description: description,
      projectId: projectId,
      status: status,
      priority: priority,
      dueDate: dueDate,
    );
    return dto.toEntity();
  }

  @override
  Future<TaskEntity> updateTask({
    required String id,
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  }) async {
    final dto = await remoteDataSource.updateTask(
      id: id,
      title: title,
      description: description,
      projectId: projectId,
      status: status,
      priority: priority,
      dueDate: dueDate,
    );
    return dto.toEntity();
  }

  @override
  Future<TaskEntity> updateTaskStatus({
    required String id,
    required String status,
  }) async {
    final dto = await remoteDataSource.updateTaskStatus(id: id, status: status);
    return dto.toEntity();
  }

  @override
  Future<void> deleteTask(String id) async {
    await remoteDataSource.deleteTask(id);
  }
}
