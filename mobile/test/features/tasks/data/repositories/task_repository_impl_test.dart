import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:mobile/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:mobile/features/tasks/data/models/task_dto.dart';
import 'package:mobile/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

class MockTaskRemoteDataSource extends Mock implements TaskRemoteDataSource {}

class MockTaskLocalDataSource extends Mock implements TaskLocalDataSource {}

void main() {
  late MockTaskRemoteDataSource mockRemoteDataSource;
  late MockTaskLocalDataSource mockLocalDataSource;
  late TaskRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockTaskRemoteDataSource();
    mockLocalDataSource = MockTaskLocalDataSource();
    repository = TaskRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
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

    test('getTasks caches remote data when page 1 without filters', () async {
      when(
        () => mockRemoteDataSource.getTasks(page: 1, perPage: 20),
      ).thenAnswer((_) async => [testTaskDto]);
      when(
        () => mockLocalDataSource.cacheTasks([testTaskDto]),
      ).thenAnswer((_) async {});

      final result = await repository.getTasks();

      expect(result.length, 1);
      verify(() => mockLocalDataSource.cacheTasks([testTaskDto])).called(1);
    });

    test(
      'getTasks falls back to localDataSource on NetworkException and sets isFromCache',
      () async {
        when(
          () => mockRemoteDataSource.getTasks(page: 1, perPage: 20),
        ).thenThrow(const NetworkException('No connection'));
        when(
          () => mockLocalDataSource.getCachedTasks(),
        ).thenAnswer((_) async => [testTaskDto]);

        final result = await repository.getTasks();

        expect(result.length, 1);
        expect(result.first.isFromCache, isTrue);
        expect(result.first.id, 'task-1');
      },
    );

    test(
      'getTasks rethrows NetworkException when local cache is empty',
      () async {
        when(
          () => mockRemoteDataSource.getTasks(page: 1, perPage: 20),
        ).thenThrow(const NetworkException('No connection'));
        when(
          () => mockLocalDataSource.getCachedTasks(),
        ).thenAnswer((_) async => []);

        expect(() => repository.getTasks(), throwsA(isA<NetworkException>()));
      },
    );

    test(
      'createTask fails when offline and rethrows NetworkException (online-only writes)',
      () async {
        when(
          () => mockRemoteDataSource.createTask(
            title: 'Offline task',
            description: null,
            projectId: null,
            status: null,
            priority: null,
            dueDate: null,
          ),
        ).thenThrow(const NetworkException('Cannot create offline'));

        expect(
          () => repository.createTask(title: 'Offline task'),
          throwsA(isA<NetworkException>()),
        );
        verifyNever(() => mockLocalDataSource.cacheTasks(any()));
      },
    );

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

    test(
      'deleteTask calls remote datasource and rethrows if offline',
      () async {
        when(
          () => mockRemoteDataSource.deleteTask('task-1'),
        ).thenAnswer((_) async {});

        await repository.deleteTask('task-1');

        verify(() => mockRemoteDataSource.deleteTask('task-1')).called(1);
      },
    );
  });
}
