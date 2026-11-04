import 'package:mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/domain/repositories/project_repository.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  const ProjectRepositoryImpl({required this.remoteDataSource});

  final ProjectRemoteDataSource remoteDataSource;

  @override
  Future<List<ProjectEntity>> getProjects({
    int page = 1,
    int perPage = 20,
  }) async {
    final dtoList = await remoteDataSource.getProjects(
      page: page,
      perPage: perPage,
    );
    return dtoList.map((dto) => dto.toEntity()).toList();
  }

  @override
  Future<ProjectEntity> getProject(String id) async {
    final dto = await remoteDataSource.getProject(id);
    return dto.toEntity();
  }

  @override
  Future<ProjectEntity> createProject({
    required String name,
    String? description,
  }) async {
    final dto = await remoteDataSource.createProject(
      name: name,
      description: description,
    );
    return dto.toEntity();
  }

  @override
  Future<ProjectEntity> updateProject({
    required String id,
    required String name,
    String? description,
  }) async {
    final dto = await remoteDataSource.updateProject(
      id: id,
      name: name,
      description: description,
    );
    return dto.toEntity();
  }

  @override
  Future<void> deleteProject({
    required String id,
    required String tasksAction,
  }) async {
    await remoteDataSource.deleteProject(id: id, tasksAction: tasksAction);
  }
}
