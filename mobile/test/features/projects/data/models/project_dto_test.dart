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

    test('handles missing optional fields and safe defaults', () {
      final json = {'id': 'proj-empty', 'name': 'Minimal Project'};

      final dto = ProjectDto.fromJson(json);
      expect(dto.id, 'proj-empty');
      expect(dto.name, 'Minimal Project');
      expect(dto.description, isNull);
      expect(dto.tasksCount, 0);
      expect(dto.completedTasksCount, 0);
      expect(dto.completionPercentage, 0.0);

      final entity = dto.toEntity(isFromCache: true);
      expect(entity.isFromCache, true);
      expect(entity.tasksCount, 0);
    });

    test('serializes to cache JSON and deserializes correctly', () {
      final dto = ProjectDto(
        id: 'proj-c1',
        name: 'Cached Proj',
        description: 'Cached description',
        tasksCount: 5,
        completedTasksCount: 2,
        completionPercentage: 40.0,
      );

      final cacheJson = dto.toCacheJson();
      expect(cacheJson['id'], 'proj-c1');
      expect(cacheJson['name'], 'Cached Proj');
      expect(cacheJson['tasks_count'], 5);

      final reconstructed = ProjectDto.fromJson(cacheJson);
      expect(reconstructed.id, dto.id);
      expect(reconstructed.name, dto.name);
      expect(reconstructed.completionPercentage, 40.0);
    });

    test(
      'toJson generates valid create/update payload without server-managed fields',
      () {
        final dto = ProjectDto(
          id: 'proj-new',
          name: 'New API Project',
          description: 'A great project',
          tasksCount: 99, // Should not be in toJson
        );

        final json = dto.toJson();
        expect(json['id'], 'proj-new');
        expect(json['name'], 'New API Project');
        expect(json['description'], 'A great project');
        expect(json.containsKey('tasks_count'), isFalse);
      },
    );
  });
}
