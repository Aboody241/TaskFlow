import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_state.dart';

class TasksCubit extends Cubit<TasksState> {
  TasksCubit({required this.repository}) : super(const TasksInitial());

  final TaskRepository repository;

  static const int _perPage = 20;

  String? _currentStatus;
  String? _currentPriority;
  String? _currentProjectId;
  String? _currentSearch;
  bool? _currentOverdue;
  String? _currentSort;
  String? _currentDirection;

  int _currentPage = 1;
  bool _hasReachedMax = false;
  bool _isLoadingMore = false;
  int _loadRequestId = 0;
  String? _lastCreatedTaskId;

  String? consumeLastCreatedTaskId() {
    final id = _lastCreatedTaskId;
    _lastCreatedTaskId = null;
    return id;
  }

  String? get currentStatus => _currentStatus;
  String? get currentPriority => _currentPriority;
  String? get currentProjectId => _currentProjectId;
  String? get currentSearch => _currentSearch;
  bool? get currentOverdue => _currentOverdue;
  String? get currentSort => _currentSort;
  String? get currentDirection => _currentDirection;
  int get currentPage => _currentPage;
  bool get hasReachedMax => _hasReachedMax;
  bool get isLoadingMore => _isLoadingMore;

  Future<void> loadTasks({
    String? status,
    String? priority,
    String? projectId,
    String? search,
    bool? overdue,
    String? sort,
    String? direction,
    bool clearStatus = false,
    bool clearPriority = false,
    bool clearProjectId = false,
    bool clearSearch = false,
    bool clearOverdue = false,
    bool clearSort = false,
  }) async {
    _currentStatus = clearStatus ? null : (status ?? _currentStatus);
    _currentPriority = clearPriority ? null : (priority ?? _currentPriority);
    _currentProjectId = clearProjectId
        ? null
        : (projectId ?? _currentProjectId);
    _currentSearch = clearSearch ? null : (search ?? _currentSearch);
    _currentOverdue = clearOverdue ? null : (overdue ?? _currentOverdue);
    _currentSort = clearSort ? null : (sort ?? _currentSort);
    _currentDirection = clearSort ? null : (direction ?? _currentDirection);

    _currentPage = 1;
    _hasReachedMax = false;
    _isLoadingMore = false;
    final requestId = ++_loadRequestId;

    emit(const TasksLoading());
    try {
      final tasks = await repository.getTasks(
        status: _currentStatus,
        priority: _currentPriority,
        projectId: _currentProjectId,
        search: _currentSearch,
        overdue: _currentOverdue,
        sort: _currentSort,
        direction: _currentDirection,
        page: _currentPage,
        perPage: _perPage,
      );

      if (requestId != _loadRequestId) return;

      if (tasks.isEmpty) {
        emit(
          TasksEmpty(
            filterStatus: _currentStatus,
            filterPriority: _currentPriority,
            filterProjectId: _currentProjectId,
            searchQuery: _currentSearch,
            isOverdue: _currentOverdue,
            sortBy: _currentSort,
            sortDirection: _currentDirection,
          ),
        );
      } else {
        if (tasks.length < _perPage) {
          _hasReachedMax = true;
        }
        final orderedTasks = _sortCompletedLast(tasks);
        final isFromCache = orderedTasks.any((t) => t.isFromCache);
        emit(
          TasksLoaded(
            tasks: orderedTasks,
            filterStatus: _currentStatus,
            filterPriority: _currentPriority,
            filterProjectId: _currentProjectId,
            searchQuery: _currentSearch,
            isOverdue: _currentOverdue,
            sortBy: _currentSort,
            sortDirection: _currentDirection,
            currentPage: _currentPage,
            hasReachedMax: _hasReachedMax,
            isLoadingMore: false,
            isFromCache: isFromCache,
          ),
        );
      }
    } on AppException catch (e) {
      if (requestId != _loadRequestId) return;
      emit(TasksError(e.message));
    } catch (e) {
      if (requestId != _loadRequestId) return;
      emit(TasksError('Failed to load tasks: ${e.toString()}'));
    }
  }

  Future<void> loadMoreTasks() async {
    if (_hasReachedMax || _isLoadingMore) return;
    if (state is! TasksLoaded) return;

    final currentState = state as TasksLoaded;
    _isLoadingMore = true;
    emit(currentState.copyWith(isLoadingMore: true));

    try {
      final nextPage = _currentPage + 1;
      final newTasks = await repository.getTasks(
        status: _currentStatus,
        priority: _currentPriority,
        projectId: _currentProjectId,
        search: _currentSearch,
        overdue: _currentOverdue,
        sort: _currentSort,
        direction: _currentDirection,
        page: nextPage,
        perPage: _perPage,
      );

      if (newTasks.isEmpty) {
        _hasReachedMax = true;
        emit(currentState.copyWith(isLoadingMore: false, hasReachedMax: true));
      } else {
        _currentPage = nextPage;
        if (newTasks.length < _perPage) {
          _hasReachedMax = true;
        }
        final updatedTasks = _sortCompletedLast([
          ...currentState.tasks,
          ...newTasks,
        ]);
        emit(
          currentState.copyWith(
            tasks: updatedTasks,
            currentPage: _currentPage,
            hasReachedMax: _hasReachedMax,
            isLoadingMore: false,
          ),
        );
      }
    } on AppException catch (e) {
      emit(currentState.copyWith(isLoadingMore: false));
      emit(TasksError(e.message));
    } catch (e) {
      emit(currentState.copyWith(isLoadingMore: false));
      emit(TasksError('Failed to load more tasks: ${e.toString()}'));
    } finally {
      _isLoadingMore = false;
    }
  }

  void clearFilters() {
    _currentStatus = null;
    _currentPriority = null;
    _currentProjectId = null;
    _currentSearch = null;
    _currentOverdue = null;
    _currentSort = null;
    _currentDirection = null;
    loadTasks(
      clearStatus: true,
      clearPriority: true,
      clearProjectId: true,
      clearSearch: true,
      clearOverdue: true,
      clearSort: true,
    );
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
      final created = await repository.createTask(
        title: title,
        description: description,
        projectId: projectId,
        status: status,
        priority: priority,
        dueDate: dueDate,
      );
      _lastCreatedTaskId = created.id;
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

  /// Persists a task status change immediately without triggering a full list
  /// reload, allowing in-progress completion animations to finish first.
  Future<bool> saveTaskStatusOnly({
    required String id,
    required String status,
  }) async {
    try {
      await repository.updateTaskStatus(id: id, status: status);
      return true;
    } on AppException catch (e) {
      emit(TasksError(e.message));
      return false;
    } catch (e) {
      emit(TasksError('Failed to update task status: ${e.toString()}'));
      return false;
    }
  }

  /// Updates a task's status in place inside [TasksLoaded] without reordering.
  void applyInPlaceTaskStatus({
    required String id,
    required TaskStatus status,
  }) {
    final current = state;
    if (current is! TasksLoaded) return;

    final updated = current.tasks
        .map((t) => t.id == id ? t.copyWith(status: status) : t)
        .toList();
    emit(current.copyWith(tasks: updated));
  }

  /// Finalizes sorting and status-filter removal after completion animations.
  void commitPendingTaskOrder() {
    final current = state;
    if (current is! TasksLoaded) return;

    var tasks = current.tasks;
    if (_currentStatus != null) {
      tasks = tasks.where((t) => t.status.value == _currentStatus).toList();
    }
    if (tasks.isEmpty) {
      emit(
        TasksEmpty(
          filterStatus: _currentStatus,
          filterPriority: _currentPriority,
          filterProjectId: _currentProjectId,
          searchQuery: _currentSearch,
          isOverdue: _currentOverdue,
          sortBy: _currentSort,
          sortDirection: _currentDirection,
          isFromCache: current.isFromCache,
        ),
      );
      return;
    }
    emit(current.copyWith(tasks: _sortCompletedLast(tasks)));
  }

  /// Removes a task immediately in place (used after delete exit animation).
  void removeTaskLocally(String id) {
    final current = state;
    if (current is! TasksLoaded) return;

    final remaining = current.tasks.where((t) => t.id != id).toList();
    if (remaining.isEmpty) {
      emit(
        TasksEmpty(
          filterStatus: _currentStatus,
          filterPriority: _currentPriority,
          filterProjectId: _currentProjectId,
          searchQuery: _currentSearch,
          isOverdue: _currentOverdue,
          sortBy: _currentSort,
          sortDirection: _currentDirection,
          isFromCache: current.isFromCache,
        ),
      );
      return;
    }
    emit(current.copyWith(tasks: remaining));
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

  /// Deletes a task remotely without emitting [TasksLoading], so the caller
  /// can run the exit animation and remove the row locally via
  /// [removeTaskLocally].
  Future<bool> deleteTaskOnly(String id) async {
    try {
      await repository.deleteTask(id);
      return true;
    } on AppException catch (e) {
      emit(TasksError(e.message));
      return false;
    } catch (e) {
      emit(TasksError('Failed to delete task: ${e.toString()}'));
      return false;
    }
  }

  /// Places incomplete tasks first and completed tasks at the bottom,
  /// preserving relative sort order within each group.
  static List<TaskEntity> _sortCompletedLast(List<TaskEntity> tasks) {
    final active = <TaskEntity>[];
    final completed = <TaskEntity>[];
    for (final task in tasks) {
      if (task.isCompleted) {
        completed.add(task);
      } else {
        active.add(task);
      }
    }
    return [...active, ...completed];
  }
}
