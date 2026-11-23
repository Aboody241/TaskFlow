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
    this.isOverdue,
    this.sortBy,
    this.sortDirection,
    this.currentPage = 1,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  final List<TaskEntity> tasks;
  final String? filterStatus;
  final String? filterPriority;
  final String? filterProjectId;
  final String? searchQuery;
  final bool? isOverdue;
  final String? sortBy;
  final String? sortDirection;
  final int currentPage;
  final bool hasReachedMax;
  final bool isLoadingMore;

  TasksLoaded copyWith({
    List<TaskEntity>? tasks,
    String? filterStatus,
    String? filterPriority,
    String? filterProjectId,
    String? searchQuery,
    bool? isOverdue,
    String? sortBy,
    String? sortDirection,
    int? currentPage,
    bool? hasReachedMax,
    bool? isLoadingMore,
    bool clearStatus = false,
    bool clearPriority = false,
    bool clearProjectId = false,
    bool clearSearch = false,
    bool clearOverdue = false,
    bool clearSort = false,
  }) {
    return TasksLoaded(
      tasks: tasks ?? this.tasks,
      filterStatus: clearStatus ? null : (filterStatus ?? this.filterStatus),
      filterPriority: clearPriority
          ? null
          : (filterPriority ?? this.filterPriority),
      filterProjectId: clearProjectId
          ? null
          : (filterProjectId ?? this.filterProjectId),
      searchQuery: clearSearch ? null : (searchQuery ?? this.searchQuery),
      isOverdue: clearOverdue ? null : (isOverdue ?? this.isOverdue),
      sortBy: clearSort ? null : (sortBy ?? this.sortBy),
      sortDirection: clearSort ? null : (sortDirection ?? this.sortDirection),
      currentPage: currentPage ?? this.currentPage,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }

  @override
  List<Object?> get props => [
    tasks,
    filterStatus,
    filterPriority,
    filterProjectId,
    searchQuery,
    isOverdue,
    sortBy,
    sortDirection,
    currentPage,
    hasReachedMax,
    isLoadingMore,
  ];
}

class TasksEmpty extends TasksState {
  const TasksEmpty({
    this.filterStatus,
    this.filterPriority,
    this.filterProjectId,
    this.searchQuery,
    this.isOverdue,
    this.sortBy,
    this.sortDirection,
  });

  final String? filterStatus;
  final String? filterPriority;
  final String? filterProjectId;
  final String? searchQuery;
  final bool? isOverdue;
  final String? sortBy;
  final String? sortDirection;

  @override
  List<Object?> get props => [
    filterStatus,
    filterPriority,
    filterProjectId,
    searchQuery,
    isOverdue,
    sortBy,
    sortDirection,
  ];
}

class TasksError extends TasksState {
  const TasksError(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}
