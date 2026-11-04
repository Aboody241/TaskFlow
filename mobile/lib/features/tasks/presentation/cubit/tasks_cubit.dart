import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_state.dart';

class TasksCubit extends Cubit<TasksState> {
  TasksCubit({required this.repository}) : super(const TasksInitial());

  final TaskRepository repository;

  String? _currentStatus;
  String? _currentPriority;
  String? _currentProjectId;
  String? _currentSearch;

  Future<void> loadTasks({
    String? status,
    String? priority,
    String? projectId,
    String? search,
  }) async {
    _currentStatus = status ?? _currentStatus;
    _currentPriority = priority ?? _currentPriority;
    _currentProjectId = projectId ?? _currentProjectId;
    _currentSearch = search ?? _currentSearch;

    emit(const TasksLoading());
    try {
      final tasks = await repository.getTasks(
        status: _currentStatus,
        priority: _currentPriority,
        projectId: _currentProjectId,
        search: _currentSearch,
      );

      if (tasks.isEmpty) {
        emit(
          TasksEmpty(
            filterStatus: _currentStatus,
            filterPriority: _currentPriority,
            filterProjectId: _currentProjectId,
            searchQuery: _currentSearch,
          ),
        );
      } else {
        emit(
          TasksLoaded(
            tasks: tasks,
            filterStatus: _currentStatus,
            filterPriority: _currentPriority,
            filterProjectId: _currentProjectId,
            searchQuery: _currentSearch,
          ),
        );
      }
    } on AppException catch (e) {
      emit(TasksError(e.message));
    } catch (e) {
      emit(TasksError('Failed to load tasks: ${e.toString()}'));
    }
  }

  void clearFilters() {
    _currentStatus = null;
    _currentPriority = null;
    _currentProjectId = null;
    _currentSearch = null;
    loadTasks();
  }

  Future<bool> createTask({
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  }) async {
    try {
      await repository.createTask(
        title: title,
        description: description,
        projectId: projectId,
        status: status,
        priority: priority,
        dueDate: dueDate,
      );
      await loadTasks();
      return true;
    } on AppException catch (e) {
      emit(TasksError(e.message));
      return false;
    } catch (e) {
      emit(TasksError('Failed to create task: ${e.toString()}'));
      return false;
    }
  }

  Future<bool> updateTask({
    required String id,
    required String title,
    String? description,
    String? projectId,
    String? status,
    String? priority,
    DateTime? dueDate,
  }) async {
    try {
      await repository.updateTask(
        id: id,
        title: title,
        description: description,
        projectId: projectId,
        status: status,
        priority: priority,
        dueDate: dueDate,
      );
      await loadTasks();
      return true;
    } on AppException catch (e) {
      emit(TasksError(e.message));
      return false;
    } catch (e) {
      emit(TasksError('Failed to update task: ${e.toString()}'));
      return false;
    }
  }

  Future<void> toggleTaskStatus(TaskEntity task) async {
    final newStatus = task.isCompleted ? 'todo' : 'completed';
    try {
      await repository.updateTaskStatus(id: task.id, status: newStatus);
      await loadTasks();
    } on AppException catch (e) {
      emit(TasksError(e.message));
    } catch (e) {
      emit(TasksError('Failed to update task status: ${e.toString()}'));
    }
  }

  Future<bool> deleteTask(String id) async {
    try {
      await repository.deleteTask(id);
      await loadTasks();
      return true;
    } on AppException catch (e) {
      emit(TasksError(e.message));
      return false;
    } catch (e) {
      emit(TasksError('Failed to delete task: ${e.toString()}'));
      return false;
    }
  }
}
