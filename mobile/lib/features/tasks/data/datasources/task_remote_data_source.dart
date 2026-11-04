import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/tasks/data/models/task_dto.dart';

abstract class TaskRemoteDataSource {
  Future<List<TaskDto>> getTasks({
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

  Future<TaskDto> getTask(String id);

  Future<TaskDto> createTask({
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  });

  Future<TaskDto> updateTask({
    required String id,
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  });

  Future<TaskDto> updateTaskStatus({
    required String id,
    required String status,
  });

  Future<void> deleteTask(String id);
}

class TaskRemoteDataSourceImpl implements TaskRemoteDataSource {
  const TaskRemoteDataSourceImpl({required this.client});

  final ApiClient client;

  @override
  Future<List<TaskDto>> getTasks({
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
    final queryParameters = <String, dynamic>{
      'page': page,
      'per_page': perPage,
      if (search != null && search.isNotEmpty) 'search': search,
      if (status != null && status.isNotEmpty) 'status': status,
      if (priority != null && priority.isNotEmpty) 'priority': priority,
      if (projectId != null && projectId.isNotEmpty) 'project_id': projectId,
      'overdue': ?overdue,
      'sort': ?sort,
      'direction': ?direction,
    };

    final response = await client.send(
      (dio) => dio.get(ApiEndpoints.tasks, queryParameters: queryParameters),
    );

    final rawData = response.data;
    List<dynamic> items = [];
    if (rawData is Map<String, dynamic> && rawData['data'] is List) {
      items = rawData['data'] as List<dynamic>;
    } else if (rawData is List) {
      items = rawData;
    }

    return items
        .map((e) => TaskDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<TaskDto> getTask(String id) async {
    final response = await client.send((dio) => dio.get(ApiEndpoints.task(id)));

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return TaskDto.fromJson(data);
  }

  @override
  Future<TaskDto> createTask({
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  }) async {
    final response = await client.send(
      (dio) => dio.post(
        ApiEndpoints.tasks,
        data: {
          'title': title,
          'description': ?description,
          'project_id': ?projectId,
          'status': ?status,
          'priority': ?priority,
          'due_date': ?dueDate?.toIso8601String(),
        },
      ),
    );

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return TaskDto.fromJson(data);
  }

  @override
  Future<TaskDto> updateTask({
    required String id,
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  }) async {
    final response = await client.send(
      (dio) => dio.put(
        ApiEndpoints.task(id),
        data: {
          'title': title,
          'description': ?description,
          'project_id': projectId,
          'status': ?status,
          'priority': ?priority,
          'due_date': ?dueDate?.toIso8601String(),
        },
      ),
    );

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return TaskDto.fromJson(data);
  }

  @override
  Future<TaskDto> updateTaskStatus({
    required String id,
    required String status,
  }) async {
    final response = await client.send(
      (dio) => dio.patch(ApiEndpoints.taskStatus(id), data: {'status': status}),
    );

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return TaskDto.fromJson(data);
  }

  @override
  Future<void> deleteTask(String id) async {
    await client.send((dio) => dio.delete(ApiEndpoints.task(id)));
  }
}
