import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/projects/data/models/project_dto.dart';

abstract class ProjectRemoteDataSource {
  Future<List<ProjectDto>> getProjects({int page = 1, int perPage = 20});
  Future<ProjectDto> getProject(String id);
  Future<ProjectDto> createProject({required String name, String? description});
  Future<ProjectDto> updateProject({
    required String id,
    required String name,
    String? description,
  });
  Future<void> deleteProject({required String id, required String tasksAction});
}

class ProjectRemoteDataSourceImpl implements ProjectRemoteDataSource {
  const ProjectRemoteDataSourceImpl({required this.client});

  final ApiClient client;

  @override
  Future<List<ProjectDto>> getProjects({int page = 1, int perPage = 20}) async {
    final response = await client.send(
      (dio) => dio.get(
        ApiEndpoints.projects,
        queryParameters: {'page': page, 'per_page': perPage},
      ),
    );

    final rawData = response.data;
    List<dynamic> items = [];
    if (rawData is Map<String, dynamic> && rawData['data'] is List) {
      items = rawData['data'] as List<dynamic>;
    } else if (rawData is List) {
      items = rawData;
    }

    return items
        .map((e) => ProjectDto.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<ProjectDto> getProject(String id) async {
    final response = await client.send(
      (dio) => dio.get(ApiEndpoints.project(id)),
    );

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return ProjectDto.fromJson(data);
  }

  @override
  Future<ProjectDto> createProject({
    required String name,
    String? description,
  }) async {
    final response = await client.send(
      (dio) => dio.post(
        ApiEndpoints.projects,
        data: {'name': name, 'description': ?description},
      ),
    );

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return ProjectDto.fromJson(data);
  }

  @override
  Future<ProjectDto> updateProject({
    required String id,
    required String name,
    String? description,
  }) async {
    final response = await client.send(
      (dio) => dio.put(
        ApiEndpoints.project(id),
        data: {'name': name, 'description': ?description},
      ),
    );

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    return ProjectDto.fromJson(data);
  }

  @override
  Future<void> deleteProject({
    required String id,
    required String tasksAction,
  }) async {
    await client.send(
      (dio) => dio.delete(
        ApiEndpoints.project(id),
        data: {'tasks_action': tasksAction},
      ),
    );
  }
}
