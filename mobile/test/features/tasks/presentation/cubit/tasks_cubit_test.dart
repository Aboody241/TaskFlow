import 'dart:async';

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

  const testTask2 = TaskEntity(
    id: 'task-2',
    title: 'Write Documentation',
    status: TaskStatus.inProgress,
    priority: TaskPriority.high,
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
        const TasksLoaded(tasks: [testTask], hasReachedMax: true),
      ],
    );

    blocTest<TasksCubit, TasksState>(
      'loadTasks passes combined search, filters, overdue, and sort parameters',
      build: () {
        when(
          () => mockRepository.getTasks(
            search: 'Flutter',
            status: 'todo',
            priority: 'high',
            projectId: 'proj-1',
            overdue: true,
            sort: 'due_date',
            direction: 'asc',
            page: 1,
            perPage: 20,
          ),
        ).thenAnswer((_) async => [testTask]);
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadTasks(
        search: 'Flutter',
        status: 'todo',
        priority: 'high',
        projectId: 'proj-1',
        overdue: true,
        sort: 'due_date',
        direction: 'asc',
      ),
      expect: () => [
        const TasksLoading(),
        const TasksLoaded(
          tasks: [testTask],
          searchQuery: 'Flutter',
          filterStatus: 'todo',
          filterPriority: 'high',
          filterProjectId: 'proj-1',
          isOverdue: true,
          sortBy: 'due_date',
          sortDirection: 'asc',
          hasReachedMax: true,
        ),
      ],
      verify: (_) {
        verify(
          () => mockRepository.getTasks(
            search: 'Flutter',
            status: 'todo',
            priority: 'high',
            projectId: 'proj-1',
            overdue: true,
            sort: 'due_date',
            direction: 'asc',
            page: 1,
            perPage: 20,
          ),
        ).called(1);
      },
    );

    blocTest<TasksCubit, TasksState>(
      'loadMoreTasks appends next page tasks and sets hasReachedMax when page is partial',
      build: () {
        when(
          () => mockRepository.getTasks(page: 1, perPage: 20),
        ).thenAnswer((_) async => List.generate(20, (i) => testTask));
        when(
          () => mockRepository.getTasks(page: 2, perPage: 20),
        ).thenAnswer((_) async => [testTask2]);
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) async {
        await cubit.loadTasks();
        await cubit.loadMoreTasks();
      },
      expect: () {
        final firstPage = List.generate(20, (i) => testTask);
        return [
          const TasksLoading(),
          TasksLoaded(tasks: firstPage, currentPage: 1, hasReachedMax: false),
          TasksLoaded(
            tasks: firstPage,
            currentPage: 1,
            hasReachedMax: false,
            isLoadingMore: true,
          ),
          TasksLoaded(
            tasks: [...firstPage, testTask2],
            currentPage: 2,
            hasReachedMax: true,
            isLoadingMore: false,
          ),
        ];
      },
    );

    blocTest<TasksCubit, TasksState>(
      'clearFilters resets all filter values and reloads',
      build: () {
        when(
          () => mockRepository.getTasks(),
        ).thenAnswer((_) async => [testTask]);
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) async {
        await cubit.loadTasks(
          search: 'query',
          status: 'todo',
          priority: 'low',
          overdue: true,
        );
        cubit.clearFilters();
      },
      verify: (_) {
        verify(() => mockRepository.getTasks()).called(1);
      },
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
        const TasksLoaded(tasks: [testTask], hasReachedMax: true),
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

    blocTest<TasksCubit, TasksState>(
      'loadTasks with clearStatus resets previous status filter to null',
      build: () {
        when(
          () => mockRepository.getTasks(status: 'completed'),
        ).thenAnswer((_) async => [testTask2]);
        when(
          () => mockRepository.getTasks(status: null),
        ).thenAnswer((_) async => [testTask, testTask2]);
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) async {
        await cubit.loadTasks(status: 'completed');
        await cubit.loadTasks(clearStatus: true);
      },
      expect: () => [
        const TasksLoading(),
        const TasksLoaded(
          tasks: [testTask2],
          filterStatus: 'completed',
          hasReachedMax: true,
        ),
        const TasksLoading(),
        const TasksLoaded(
          tasks: [testTask, testTask2],
          filterStatus: null,
          hasReachedMax: true,
        ),
      ],
    );

    test('ignores stale out-of-order loadTasks responses', () async {
      final slowTodoCompleter = Completer<List<TaskEntity>>();
      final fastAllCompleter = Completer<List<TaskEntity>>();

      when(
        () => mockRepository.getTasks(status: 'todo'),
      ).thenAnswer((_) => slowTodoCompleter.future);
      when(
        () => mockRepository.getTasks(status: null),
      ).thenAnswer((_) => fastAllCompleter.future);

      final cubit = TasksCubit(repository: mockRepository);

      final firstCall = cubit.loadTasks(status: 'todo');
      final secondCall = cubit.loadTasks(clearStatus: true);

      // Second (All Status) finishes first
      fastAllCompleter.complete([testTask, testTask2]);
      await secondCall;

      // First (stale To Do) finishes later — must not overwrite All Status
      slowTodoCompleter.complete([testTask]);
      await firstCall;

      expect(
        cubit.state,
        const TasksLoaded(
          tasks: [testTask, testTask2],
          filterStatus: null,
          hasReachedMax: true,
        ),
      );
      await cubit.close();
    });

    blocTest<TasksCubit, TasksState>(
      'places completed tasks at the bottom while preserving relative order',
      build: () {
        const completedTask = TaskEntity(
          id: 'task-done',
          title: 'Done task',
          status: TaskStatus.completed,
        );
        const activeTask2 = TaskEntity(
          id: 'task-3',
          title: 'Active task 2',
          status: TaskStatus.inProgress,
        );
        when(
          () => mockRepository.getTasks(),
        ).thenAnswer((_) async => [completedTask, testTask, activeTask2]);
        return TasksCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadTasks(),
      expect: () => const [
        TasksLoading(),
        TasksLoaded(
          tasks: [
            testTask,
            TaskEntity(
              id: 'task-3',
              title: 'Active task 2',
              status: TaskStatus.inProgress,
            ),
            TaskEntity(
              id: 'task-done',
              title: 'Done task',
              status: TaskStatus.completed,
            ),
          ],
          hasReachedMax: true,
        ),
      ],
    );
  });
}
