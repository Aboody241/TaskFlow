import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/dashboard/data/models/dashboard_dto.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

void main() {
  group('DashboardDto', () {
    test('parses JSON correctly and converts to entity', () {
      final json = {
        'total_tasks': 12,
        'completed_tasks': 8,
        'in_progress_tasks': 3,
        'todo_tasks': 1,
        'overdue_tasks': 0,
        'completion_percentage': 66.67,
        'upcoming_tasks': [
          {
            'id': 'task-1',
            'title': 'Test Upcoming Task',
            'status': 'in_progress',
            'priority': 'high',
          },
        ],
      };

      final dto = DashboardDto.fromJson(json);
      expect(dto.totalTasks, 12);
      expect(dto.completedTasks, 8);
      expect(dto.inProgressTasks, 3);
      expect(dto.todoTasks, 1);
      expect(dto.overdueTasks, 0);
      expect(dto.completionPercentage, 66.67);
      expect(dto.upcomingTasks.length, 1);
      expect(dto.upcomingTasks.first.title, 'Test Upcoming Task');

      final entity = dto.toEntity();
      expect(entity.totalTasks, 12);
      expect(entity.completedTasks, 8);
      expect(entity.inProgressTasks, 3);
      expect(entity.completionPercentage, 66.67);
      expect(entity.upcomingTasks.first.status, TaskStatus.inProgress);
    });

    test('handles empty or null fields with safe defaults', () {
      final dto = DashboardDto.fromJson(const {});
      expect(dto.totalTasks, 0);
      expect(dto.completedTasks, 0);
      expect(dto.inProgressTasks, 0);
      expect(dto.todoTasks, 0);
      expect(dto.overdueTasks, 0);
      expect(dto.completionPercentage, 0.0);
      expect(dto.upcomingTasks, isEmpty);
    });
  });
}
