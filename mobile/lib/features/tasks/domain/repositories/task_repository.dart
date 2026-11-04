import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

abstract class TaskRepository {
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
  });

  Future<TaskEntity> getTask(String id);

  Future<TaskEntity> createTask({
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  });

  Future<TaskEntity> updateTask({
    required String id,
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  });

  Future<TaskEntity> updateTaskStatus({
    required String id,
    required String status,
  });

  Future<void> deleteTask(String id);
}
