import 'package:equatable/equatable.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

/// Domain entity representing dashboard overview statistics and upcoming tasks.
class DashboardEntity extends Equatable {
  const DashboardEntity({
    required this.totalTasks,
    required this.completedTasks,
    required this.inProgressTasks,
    required this.todoTasks,
    required this.overdueTasks,
    required this.completionPercentage,
    required this.upcomingTasks,
    this.isFromCache = false,
  });

  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int todoTasks;
  final int overdueTasks;
  final double completionPercentage;
  final List<TaskEntity> upcomingTasks;
  final bool isFromCache;

  DashboardEntity copyWith({
    int? totalTasks,
    int? completedTasks,
    int? inProgressTasks,
    int? todoTasks,
    int? overdueTasks,
    double? completionPercentage,
    List<TaskEntity>? upcomingTasks,
    bool? isFromCache,
  }) {
    return DashboardEntity(
      totalTasks: totalTasks ?? this.totalTasks,
      completedTasks: completedTasks ?? this.completedTasks,
      inProgressTasks: inProgressTasks ?? this.inProgressTasks,
      todoTasks: todoTasks ?? this.todoTasks,
      overdueTasks: overdueTasks ?? this.overdueTasks,
      completionPercentage: completionPercentage ?? this.completionPercentage,
      upcomingTasks: upcomingTasks ?? this.upcomingTasks,
      isFromCache: isFromCache ?? this.isFromCache,
    );
  }

  @override
  List<Object?> get props => [
    totalTasks,
    completedTasks,
    inProgressTasks,
    todoTasks,
    overdueTasks,
    completionPercentage,
    upcomingTasks,
    isFromCache,
  ];
}
