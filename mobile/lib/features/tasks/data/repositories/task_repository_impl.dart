import 'package:mobile/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';

class TaskRepositoryImpl implements TaskRepository {
  const TaskRepositoryImpl({required this.remoteDataSource});

  final TaskRemoteDataSource remoteDataSource;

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
    return dtoList.map((dto) => dto.toEntity()).toList();
  }

  @override
  Future<TaskEntity> getTask(String id) async {
    final dto = await remoteDataSource.getTask(id);
    return dto.toEntity();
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
