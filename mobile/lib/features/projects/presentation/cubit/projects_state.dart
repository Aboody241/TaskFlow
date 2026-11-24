import 'package:equatable/equatable.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';

abstract class ProjectsState extends Equatable {
  const ProjectsState();

  @override
  List<Object?> get props => [];
}

class ProjectsInitial extends ProjectsState {
  const ProjectsInitial();
}

class ProjectsLoading extends ProjectsState {
  const ProjectsLoading();
}

class ProjectsLoaded extends ProjectsState {
  const ProjectsLoaded(this.projects, {this.isFromCache = false});

  final List<ProjectEntity> projects;
  final bool isFromCache;

  @override
  List<Object?> get props => [projects, isFromCache];
}

class ProjectsEmpty extends ProjectsState {
  const ProjectsEmpty({this.isFromCache = false});

  final bool isFromCache;

  @override
  List<Object?> get props => [isFromCache];
}

class ProjectsError extends ProjectsState {
  const ProjectsError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
