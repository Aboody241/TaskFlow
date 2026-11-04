import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/projects/data/models/project_dto.dart';

void main() {
  group('ProjectDto', () {
    test('parses JSON correctly with counts and percentage', () {
      final json = {
        'id': 'proj-123',
        'name': 'Architecture Engineering',
        'description': 'Flutter study project',
        'tasks_count': 10,
        'completed_tasks_count': 4,
        'completion_percentage': 40.0,
        'created_at': '2026-11-04T12:00:00.000Z',
        'updated_at': '2026-11-04T12:30:00.000Z',
      };

      final dto = ProjectDto.fromJson(json);
      expect(dto.id, 'proj-123');
      expect(dto.name, 'Architecture Engineering');
      expect(dto.tasksCount, 10);
      expect(dto.completedTasksCount, 4);
      expect(dto.completionPercentage, 40.0);

      final entity = dto.toEntity();
      expect(entity.id, 'proj-123');
      expect(entity.name, 'Architecture Engineering');
      expect(entity.completionPercentage, 40.0);
    });
  });
}
