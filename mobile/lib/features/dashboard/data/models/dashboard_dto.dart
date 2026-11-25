import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/tasks/data/models/task_dto.dart';

class DashboardDto {
  const DashboardDto({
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
  final List<TaskDto> upcomingTasks;

  factory DashboardDto.fromJson(Map<String, dynamic> json) {
    return DashboardDto(
      totalTasks: (json['total_tasks'] as num?)?.toInt() ?? 0,
      completedTasks: (json['completed_tasks'] as num?)?.toInt() ?? 0,
      inProgressTasks: (json['in_progress_tasks'] as num?)?.toInt() ?? 0,
      todoTasks: (json['todo_tasks'] as num?)?.toInt() ?? 0,
      overdueTasks: (json['overdue_tasks'] as num?)?.toInt() ?? 0,
      completionPercentage:
          (json['completion_percentage'] as num?)?.toDouble() ?? 0.0,
      upcomingTasks:
          (json['upcoming_tasks'] as List<dynamic>?)
              ?.whereType<Map>()
              .map((item) => TaskDto.fromJson(Map<String, dynamic>.from(item)))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'total_tasks': totalTasks,
      'completed_tasks': completedTasks,
      'in_progress_tasks': inProgressTasks,
      'todo_tasks': todoTasks,
      'overdue_tasks': overdueTasks,
      'completion_percentage': completionPercentage,
      'upcoming_tasks': upcomingTasks.map((t) => t.toCacheJson()).toList(),
    };
  }

  DashboardEntity toEntity({bool isFromCache = false}) {
    return DashboardEntity(
      totalTasks: totalTasks,
      completedTasks: completedTasks,
      inProgressTasks: inProgressTasks,
      todoTasks: todoTasks,
      overdueTasks: overdueTasks,
      completionPercentage: completionPercentage,
      upcomingTasks: upcomingTasks
          .map((t) => t.toEntity(isFromCache: isFromCache))
          .toList(),
      isFromCache: isFromCache,
    );
  }
}
