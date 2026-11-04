import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_state.dart';

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockTaskRepository mockRepository;

  setUp(() {
    mockRepository = MockTaskRepository();
  });

  const testTask = TaskEntity(
    id: 'task-1',
    title: 'Study Flutter Architecture',
    status: TaskStatus.todo,
    priority: TaskPriority.medium,
  );

  group('TasksCubit', () {
    test('initial state is TasksInitial', () {
      expect(
        TasksCubit(repository: mockRepository).state,
        const TasksInitial(),
      );
    });

    blocTest<TasksCubit, TasksState>(
      'loadTasks emits [TasksLoading, TasksEmpty] when repository returns empty list',
      build: () {
        when(() => mockRepository.getTasks()).thenAnswer((_) async => []);
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadTasks(),
      expect: () => [const TasksLoading(), const TasksEmpty()],
    );

    blocTest<TasksCubit, TasksState>(
      'loadTasks emits [TasksLoading, TasksLoaded] when tasks are returned',
      build: () {
        when(
          () => mockRepository.getTasks(),
        ).thenAnswer((_) async => [testTask]);
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadTasks(),
      expect: () => [
        const TasksLoading(),
        const TasksLoaded(tasks: [testTask]),
      ],
    );

    blocTest<TasksCubit, TasksState>(
      'loadTasks emits [TasksLoading, TasksError] on ServerException',
      build: () {
        when(
          () => mockRepository.getTasks(),
        ).thenThrow(const ServerException('Failed to fetch tasks'));
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadTasks(),
      expect: () => [
        const TasksLoading(),
        const TasksError('Failed to fetch tasks'),
      ],
    );

    blocTest<TasksCubit, TasksState>(
      'toggleTaskStatus toggles between todo and completed and reloads',
      build: () {
        when(
          () => mockRepository.updateTaskStatus(
            id: 'task-1',
            status: 'completed',
          ),
        ).thenAnswer((_) async => testTask);
        when(
          () => mockRepository.getTasks(),
        ).thenAnswer((_) async => [testTask]);
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.toggleTaskStatus(testTask),
      expect: () => [
        const TasksLoading(),
        const TasksLoaded(tasks: [testTask]),
      ],
      verify: (_) {
        verify(
          () => mockRepository.updateTaskStatus(
            id: 'task-1',
            status: 'completed',
          ),
        ).called(1);
      },
    );
  });
}
