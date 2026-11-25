import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/projects/domain/repositories/project_repository.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';

class ProjectsCubit extends Cubit<ProjectsState> {
  ProjectsCubit({required this.repository}) : super(const ProjectsInitial());

  final ProjectRepository repository;

  Future<void> loadProjects() async {
    emit(const ProjectsLoading());
    try {
      final projects = await repository.getProjects();
      if (projects.isEmpty) {
        emit(const ProjectsEmpty());
      } else {
        final isFromCache = projects.any((p) => p.isFromCache);
        emit(ProjectsLoaded(projects, isFromCache: isFromCache));
      }
    } on AppException catch (e) {
      emit(ProjectsError(e.message));
    } catch (e) {
      emit(ProjectsError('Failed to load projects: ${e.toString()}'));
    }
  }

  Future<bool> createProject({
    required String name,
    String? description,
  }) async {
    try {
      await repository.createProject(name: name, description: description);
      await loadProjects();
      return true;
    } on AppException catch (e) {
      emit(ProjectsError(e.message));
      return false;
    } catch (e) {
      emit(ProjectsError('Failed to create project: ${e.toString()}'));
      return false;
    }
  }

  Future<bool> updateProject({
    required String id,
    required String name,
    String? description,
  }) async {
    try {
      await repository.updateProject(
        id: id,
        name: name,
        description: description,
      );
      await loadProjects();
      return true;
    } on AppException catch (e) {
      emit(ProjectsError(e.message));
      return false;
    } catch (e) {
      emit(ProjectsError('Failed to update project: ${e.toString()}'));
      return false;
    }
  }

  Future<bool> deleteProject({
    required String id,
    required String tasksAction,
  }) async {
    try {
      await repository.deleteProject(id: id, tasksAction: tasksAction);
      await loadProjects();
      return true;
    } on AppException catch (e) {
      emit(ProjectsError(e.message));
      return false;
    } catch (e) {
      emit(ProjectsError('Failed to delete project: ${e.toString()}'));
      return false;
    }
  }
}
