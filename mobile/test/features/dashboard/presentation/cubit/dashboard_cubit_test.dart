import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';

class MockDashboardRepository extends Mock implements DashboardRepository {}

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockDashboardRepository mockDashboardRepository;
  late MockTaskRepository mockTaskRepository;

  setUp(() {
    mockDashboardRepository = MockDashboardRepository();
    mockTaskRepository = MockTaskRepository();
  });

  const testEntity = DashboardEntity(
    totalTasks: 5,
    completedTasks: 2,
    inProgressTasks: 2,
    todoTasks: 1,
    overdueTasks: 0,
    completionPercentage: 40.0,
    upcomingTasks: [],
  );

  const testTask = TaskEntity(
    id: 't-1',
    title: 'In progress task',
    status: TaskStatus.inProgress,
  );

  group('DashboardCubit', () {
    test('initial state is DashboardInitial', () {
      expect(
        DashboardCubit(
          dashboardRepository: mockDashboardRepository,
          taskRepository: mockTaskRepository,
        ).state,
        const DashboardInitial(),
      );
    });

    blocTest<DashboardCubit, DashboardState>(
      'emits [DashboardLoading, DashboardLoaded] on success',
      build: () {
        when(
          () => mockDashboardRepository.getDashboard(),
        ).thenAnswer((_) async => testEntity);
        when(
          () => mockTaskRepository.getTasks(status: 'in_progress'),
        ).thenAnswer((_) async => [testTask]);
        return DashboardCubit(
          dashboardRepository: mockDashboardRepository,
          taskRepository: mockTaskRepository,
        );
      },
      act: (cubit) => cubit.loadDashboard(),
      expect: () => [
        const DashboardLoading(),
        const DashboardLoaded(
          dashboard: testEntity,
          inProgressTasks: [testTask],
        ),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'emits [DashboardLoading, DashboardError] on NetworkException',
      build: () {
        when(
          () => mockDashboardRepository.getDashboard(),
        ).thenThrow(const NetworkException('No internet connection'));
        return DashboardCubit(
          dashboardRepository: mockDashboardRepository,
          taskRepository: mockTaskRepository,
        );
      },
      act: (cubit) => cubit.loadDashboard(),
      expect: () => [
        const DashboardLoading(),
        const DashboardError('No internet connection'),
      ],
    );

    blocTest<DashboardCubit, DashboardState>(
      'includes non-completed unassigned tasks in inProgressTasks without duplicates',
      build: () {
        const unassignedTodo = TaskEntity(
          id: 't-2',
          title: 'General unassigned task',
          status: TaskStatus.todo,
          projectId: null,
        );
        const unassignedDone = TaskEntity(
          id: 't-3',
          title: 'Completed unassigned task',
          status: TaskStatus.completed,
          projectId: null,
        );

        when(
          () => mockDashboardRepository.getDashboard(),
        ).thenAnswer((_) async => testEntity);
        when(
          () => mockTaskRepository.getTasks(status: 'in_progress'),
        ).thenAnswer((_) async => [testTask]);
        when(
          () => mockTaskRepository.getTasks(projectId: 'independent'),
        ).thenAnswer((_) async => [testTask, unassignedTodo, unassignedDone]);

        return DashboardCubit(
          dashboardRepository: mockDashboardRepository,
          taskRepository: mockTaskRepository,
        );
      },
      act: (cubit) => cubit.loadDashboard(),
      expect: () => [
        const DashboardLoading(),
        const DashboardLoaded(
          dashboard: testEntity,
          inProgressTasks: [
            testTask,
            TaskEntity(
              id: 't-2',
              title: 'General unassigned task',
              status: TaskStatus.todo,
              projectId: null,
            ),
          ],
        ),
      ],
    );
  });
}
