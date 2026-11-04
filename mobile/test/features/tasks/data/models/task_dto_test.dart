import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/tasks/data/models/task_dto.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

void main() {
  group('TaskDto', () {
    test('parses JSON correctly with status, priority, and date', () {
      final json = {
        'id': 'task-123',
        'project_id': 'proj-1',
        'title': 'Test Task',
        'description': 'Description here',
        'status': 'in_progress',
        'priority': 'high',
        'due_date': '2026-11-04T18:00:00.000Z',
        'is_overdue': false,
        'project': {'id': 'proj-1', 'name': 'Parent Project'},
      };

      final dto = TaskDto.fromJson(json);
      expect(dto.id, 'task-123');
      expect(dto.title, 'Test Task');
      expect(dto.status, 'in_progress');
      expect(dto.priority, 'high');
      expect(dto.isOverdue, false);
      expect(dto.project?.name, 'Parent Project');

      final entity = dto.toEntity();
      expect(entity.status, TaskStatus.inProgress);
      expect(entity.priority, TaskPriority.high);
      expect(entity.isCompleted, false);
      expect(entity.project?.name, 'Parent Project');
    });
  });
}
