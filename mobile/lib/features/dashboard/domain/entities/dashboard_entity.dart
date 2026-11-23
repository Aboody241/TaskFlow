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
  });

  final int totalTasks;
  final int completedTasks;
  final int inProgressTasks;
  final int todoTasks;
  final int overdueTasks;
  final double completionPercentage;
  final List<TaskEntity> upcomingTasks;

  @override
  List<Object?> get props => [
    totalTasks,
    completedTasks,
    inProgressTasks,
    todoTasks,
    overdueTasks,
    completionPercentage,
    upcomingTasks,
  ];
}
