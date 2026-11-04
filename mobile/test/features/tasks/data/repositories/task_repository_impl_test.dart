import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:mobile/features/tasks/data/models/task_dto.dart';
import 'package:mobile/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

class MockTaskRemoteDataSource extends Mock implements TaskRemoteDataSource {}

void main() {
  late MockTaskRemoteDataSource mockRemoteDataSource;
  late TaskRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockTaskRemoteDataSource();
    repository = TaskRepositoryImpl(remoteDataSource: mockRemoteDataSource);
  });

  const testTaskDto = TaskDto(
    id: 'task-1',
    title: 'Study Flutter Architecture',
    status: 'todo',
    priority: 'medium',
  );

  group('TaskRepositoryImpl', () {
    test('getTasks passes query parameters and returns entities', () async {
      when(
        () => mockRemoteDataSource.getTasks(
          search: 'Flutter',
          status: 'todo',
          priority: null,
          projectId: null,
          overdue: null,
          sort: null,
          direction: null,
          page: 1,
          perPage: 20,
        ),
      ).thenAnswer((_) async => [testTaskDto]);

      final result = await repository.getTasks(
        search: 'Flutter',
        status: 'todo',
      );

      expect(result.length, 1);
      expect(result.first.id, 'task-1');
      expect(result.first.title, 'Study Flutter Architecture');
    });

    test('createTask sends fields and returns entity', () async {
      when(
        () => mockRemoteDataSource.createTask(
          title: 'Study Flutter Architecture',
          description: null,
          projectId: null,
          status: null,
          priority: null,
          dueDate: null,
        ),
      ).thenAnswer((_) async => testTaskDto);

      final result = await repository.createTask(
        title: 'Study Flutter Architecture',
      );

      expect(result.id, 'task-1');
      expect(result.status, TaskStatus.todo);
    });

    test('updateTaskStatus sends status update and returns entity', () async {
      const updatedDto = TaskDto(
        id: 'task-1',
        title: 'Study Flutter Architecture',
        status: 'completed',
        priority: 'medium',
      );

      when(
        () => mockRemoteDataSource.updateTaskStatus(
          id: 'task-1',
          status: 'completed',
        ),
      ).thenAnswer((_) async => updatedDto);

      final result = await repository.updateTaskStatus(
        id: 'task-1',
        status: 'completed',
      );

      expect(result.status, TaskStatus.completed);
      expect(result.isCompleted, true);
    });

    test('deleteTask calls remote datasource', () async {
      when(
        () => mockRemoteDataSource.deleteTask('task-1'),
      ).thenAnswer((_) async {});

      await repository.deleteTask('task-1');

      verify(() => mockRemoteDataSource.deleteTask('task-1')).called(1);
    });
  });
}
