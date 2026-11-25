import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/utils/app_logger.dart';
import 'package:mobile/features/projects/data/datasources/project_local_data_source.dart';
import 'package:mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/domain/repositories/project_repository.dart';

class ProjectRepositoryImpl implements ProjectRepository {
  const ProjectRepositoryImpl({
    required this.remoteDataSource,
    this.localDataSource,
  });

  final ProjectRemoteDataSource remoteDataSource;
  final ProjectLocalDataSource? localDataSource;

  @override
  Future<List<ProjectEntity>> getProjects({
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final dtoList = await remoteDataSource.getProjects(
        page: page,
        perPage: perPage,
      );
      if (localDataSource != null && page == 1) {
        try {
          await localDataSource!.cacheProjects(dtoList);
        } catch (e, st) {
          AppLogger.warning(
            'Failed to cache projects locally: $e',
            error: e,
            stackTrace: st,
          );
        }
      }
      return dtoList.map((dto) => dto.toEntity()).toList();
    } on NetworkException {
      if (localDataSource != null) {
        try {
          final cached = await localDataSource!.getCachedProjects();
          if (cached.isNotEmpty) {
            return cached
                .map((dto) => dto.toEntity(isFromCache: true))
                .toList();
          }
        } catch (e, st) {
          AppLogger.warning(
            'Failed to read cached projects: $e',
            error: e,
            stackTrace: st,
          );
        }
      }
      rethrow;
    }
  }

  @override
  Future<ProjectEntity> getProject(String id) async {
    try {
      final dto = await remoteDataSource.getProject(id);
      return dto.toEntity();
    } on NetworkException {
      if (localDataSource != null) {
        final cached = await localDataSource!.getCachedProjects();
        final match = cached.where((p) => p.id == id);
        if (match.isNotEmpty) {
          return match.first.toEntity(isFromCache: true);
        }
      }
      rethrow;
    }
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
