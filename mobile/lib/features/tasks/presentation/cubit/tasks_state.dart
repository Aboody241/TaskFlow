import 'package:equatable/equatable.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

abstract class TasksState extends Equatable {
  const TasksState();

  @override
  List<Object?> get props => [];
}

class TasksInitial extends TasksState {
  const TasksInitial();
}

class TasksLoading extends TasksState {
  const TasksLoading();
}

class TasksLoaded extends TasksState {
  const TasksLoaded({
    required this.tasks,
    this.filterStatus,
    this.filterPriority,
    this.filterProjectId,
    this.searchQuery,
  });

  final List<TaskEntity> tasks;
  final String? filterStatus;
  final String? filterPriority;
  final String? filterProjectId;
  final String? searchQuery;

  @override
  List<Object?> get props => [
    tasks,
    filterStatus,
    filterPriority,
    filterProjectId,
    searchQuery,
  ];
}

class TasksEmpty extends TasksState {
  const TasksEmpty({
    this.filterStatus,
    this.filterPriority,
    this.filterProjectId,
    this.searchQuery,
  });

  final String? filterStatus;
  final String? filterPriority;
  final String? filterProjectId;
  final String? searchQuery;

  @override
  List<Object?> get props => [
    filterStatus,
    filterPriority,
    filterProjectId,
    searchQuery,
  ];
}

class TasksError extends TasksState {
  const TasksError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
