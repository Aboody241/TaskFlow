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

    test(
      'handles null due_date, missing optional fields, and default fallbacks',
      () {
        final json = {
          'id': 'task-minimal',
          'title': 'Minimal Task',
          'status': 'unknown_status',
          'priority': 'unknown_priority',
          'due_date': null,
        };

        final dto = TaskDto.fromJson(json);
        expect(dto.id, 'task-minimal');
        expect(dto.title, 'Minimal Task');
        expect(dto.description, isNull);
        expect(dto.projectId, isNull);
        expect(dto.dueDate, isNull);
        expect(dto.isOverdue, false);
        expect(dto.project, isNull);

        final entity = dto.toEntity(isFromCache: true);
        expect(entity.status, TaskStatus.todo); // fallback
        expect(entity.priority, TaskPriority.medium); // fallback
        expect(entity.dueDate, isNull);
        expect(entity.isFromCache, true);
      },
    );

    test('serializes to cache JSON and deserializes accurately', () {
      final dto = TaskDto(
        id: 'task-cache-1',
        title: 'Cache Serialization Task',
        description: 'Testing cache',
        status: 'in_progress',
        priority: 'high',
        dueDate: DateTime.parse('2026-11-20T10:00:00.000Z'),
        isOverdue: true,
      );

      final cacheJson = dto.toCacheJson();
      expect(cacheJson['id'], 'task-cache-1');
      expect(cacheJson['title'], 'Cache Serialization Task');
      expect(cacheJson['status'], 'in_progress');
      expect(cacheJson['priority'], 'high');
      expect(cacheJson['is_overdue'], true);

      final fromCacheDto = TaskDto.fromJson(cacheJson);
      expect(fromCacheDto.id, dto.id);
      expect(fromCacheDto.title, dto.title);
      expect(fromCacheDto.dueDate, dto.dueDate);
      expect(fromCacheDto.isOverdue, true);
    });

    test('toJson generates standard API request payload', () {
      final dto = TaskDto(
        id: 'task-new',
        title: 'New API Task',
        projectId: 'proj-1',
        description: 'New Description',
        status: 'todo',
        priority: 'low',
        dueDate: DateTime.parse('2026-12-01T00:00:00.000Z'),
      );

      final json = dto.toJson();
      expect(json['id'], 'task-new');
      expect(json['title'], 'New API Task');
      expect(json['project_id'], 'proj-1');
      expect(json['description'], 'New Description');
      expect(json['status'], 'todo');
      expect(json['priority'], 'low');
      expect(json['due_date'], '2026-12-01T00:00:00.000Z');
    });
  });
}
