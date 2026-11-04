import 'package:mobile/features/projects/domain/entities/project_entity.dart';

abstract class ProjectRepository {
  Future<List<ProjectEntity>> getProjects({int page = 1, int perPage = 20});
  Future<ProjectEntity> getProject(String id);
  Future<ProjectEntity> createProject({
    required String name,
    String? description,
  });
  Future<ProjectEntity> updateProject({
    required String id,
    required String name,
    String? description,
  });
  Future<void> deleteProject({required String id, required String tasksAction});
}
