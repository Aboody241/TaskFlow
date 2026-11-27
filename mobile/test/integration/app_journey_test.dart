import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/domain/repositories/project_repository.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/main.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

class MockProjectRepository extends Mock implements ProjectRepository {}

class MockTaskRepository extends Mock implements TaskRepository {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;
  late MockProjectRepository mockProjectRepository;
  late MockTaskRepository mockTaskRepository;
  late MockDashboardRepository mockDashboardRepository;

  late AuthCubit authCubit;
  late ProjectsCubit projectsCubit;
  late TasksCubit tasksCubit;
  late DashboardCubit dashboardCubit;

  const testUser = UserEntity(
    id: 'user-42',
    firstName: 'Ada',
    lastName: 'Lovelace',
    name: 'Ada Lovelace',
    email: 'ada@example.com',
  );

  const testProject = ProjectEntity(
    id: 'proj-1',
    name: 'Compiler Engine',
    description: 'Analytical Engine software',
    tasksCount: 5,
    completedTasksCount: 2,
    completionPercentage: 40.0,
  );

  const testTask = TaskEntity(
    id: 'task-1',
    title: 'Write First Algorithm',
    description: 'Bernoulli numbers computation',
    status: TaskStatus.inProgress,
    priority: TaskPriority.high,
  );

  const testDashboard = DashboardEntity(
    totalTasks: 5,
    completedTasks: 2,
    inProgressTasks: 1,
    todoTasks: 2,
    overdueTasks: 0,
    completionPercentage: 40.0,
    upcomingTasks: [testTask],
  );

  setUp(() {
    mockAuthRepository = MockAuthRepository();
    mockProjectRepository = MockProjectRepository();
    mockTaskRepository = MockTaskRepository();
    mockDashboardRepository = MockDashboardRepository();

    authCubit = AuthCubit(repository: mockAuthRepository);
    projectsCubit = ProjectsCubit(repository: mockProjectRepository);
    tasksCubit = TasksCubit(repository: mockTaskRepository);
    dashboardCubit = DashboardCubit(
      dashboardRepository: mockDashboardRepository,
      taskRepository: mockTaskRepository,
    );

    when(
      () => mockProjectRepository.getProjects(),
    ).thenAnswer((_) async => [testProject]);
    when(
      () => mockTaskRepository.getTasks(
        status: any(named: 'status'),
        priority: any(named: 'priority'),
        projectId: any(named: 'projectId'),
        search: any(named: 'search'),
        overdue: any(named: 'overdue'),
        sort: any(named: 'sort'),
        direction: any(named: 'direction'),
        page: any(named: 'page'),
        perPage: any(named: 'perPage'),
      ),
    ).thenAnswer((_) async => [testTask]);
    when(
      () => mockDashboardRepository.getDashboard(),
    ).thenAnswer((_) async => testDashboard);
  });

  tearDown(() {
    authCubit.close();
    projectsCubit.close();
    tasksCubit.close();
    dashboardCubit.close();
  });

  Widget createTestApp(String initialLocation) {
    final router = createAppRouter(
      authCubit: authCubit,
      authRepository: mockAuthRepository,
      initialLocation: initialLocation,
    );

    return TaskFlowApp(
      router: router,
      authCubit: authCubit,
      authRepository: mockAuthRepository,
      projectsCubit: projectsCubit,
      projectRepository: mockProjectRepository,
      tasksCubit: tasksCubit,
      taskRepository: mockTaskRepository,
      dashboardCubit: dashboardCubit,
      dashboardRepository: mockDashboardRepository,
    );
  }

  group('Full Application Journey Integration Tests', () {
    testWidgets(
      'Journey: Unauthenticated redirect -> Login -> Dashboard -> Tab Navigation -> Logout redirect',
      (WidgetTester tester) async {
        when(
          () => mockAuthRepository.login(
            email: 'ada@example.com',
            password: 'Password123!',
          ),
        ).thenAnswer((_) async => testUser);
        when(() => mockAuthRepository.logout()).thenAnswer((_) async {});

        when(
          () => mockAuthRepository.isAuthenticated(),
        ).thenAnswer((_) async => false);
        await authCubit.checkAuthStatus();

        // 1. App starts trying to reach protected dashboard while unauthenticated
        await tester.pumpWidget(createTestApp(AppRoutes.dashboard));
        await tester.pumpAndSettle();

        // Redirected to Login
        expect(find.text('Sign in to my account'), findsOneWidget);
        expect(find.byType(TextFormField), findsNWidgets(2));

        // 2. Fill login form and submit
        await tester.enterText(
          find.byType(TextFormField).at(0),
          'ada@example.com',
        );
        await tester.enterText(
          find.byType(TextFormField).at(1),
          'Password123!',
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Sign In'));
        await tester.pumpAndSettle();

        // 3. Arrived at Dashboard (Projects & Tasks are on Home, not navbar)
        expect(find.text('Hello!'), findsOneWidget);
        expect(find.text('Ada Lovelace'), findsOneWidget);
        expect(find.text("Your today's task\nalmost done!"), findsOneWidget);
        expect(find.text('Compiler Engine'), findsOneWidget);
        expect(
          find.descendant(
            of: find.byType(BottomAppBar),
            matching: find.text('Projects'),
          ),
          findsNothing,
        );
        expect(
          find.descendant(
            of: find.byType(BottomAppBar),
            matching: find.text('Tasks'),
          ),
          findsNothing,
        );

        // 4. Navigate to Tasks from Home -> back to Home
        await tester.tap(find.text('View Task'));
        await tester.pumpAndSettle();
        expect(find.text('Write First Algorithm'), findsOneWidget);
        expect(find.text('All Tasks'), findsOneWidget);

        await tester.pageBack();
        await tester.pumpAndSettle();
        expect(find.text('Hello!'), findsOneWidget);

        // 5. Tab Navigation: Profile
        await tester.tap(find.text('Profile'));
        await tester.pumpAndSettle();
        expect(find.text('Ada Lovelace'), findsOneWidget);
        expect(find.text('ada@example.com'), findsOneWidget);
        expect(find.text('Logout'), findsOneWidget);

        // 7. Logout flow with confirmation sheet -> Redirects to Login
        await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Logout'));
        await tester.pumpAndSettle();

        expect(
          find.text('Are you sure you want to log out of TaskFlow?'),
          findsOneWidget,
        );
        await tester.tap(find.widgetWithText(ElevatedButton, 'Log Out'));
        await tester.pumpAndSettle();

        expect(find.text('Sign in to my account'), findsOneWidget);
      },
    );

    testWidgets(
      'Journey: Offline cache fallback displays read-only indicator on Tasks page',
      (WidgetTester tester) async {
        // Authenticate directly
        authCubit.emit(const Authenticated(testUser));

        // Setup task returning isFromCache = true
        const cachedTask = TaskEntity(
          id: 'task-c1',
          title: 'Cached Offline Task',
          status: TaskStatus.todo,
          priority: TaskPriority.medium,
          isFromCache: true,
        );

        when(
          () => mockTaskRepository.getTasks(
            status: any(named: 'status'),
            priority: any(named: 'priority'),
            projectId: any(named: 'projectId'),
            search: any(named: 'search'),
            overdue: any(named: 'overdue'),
            sort: any(named: 'sort'),
            direction: any(named: 'direction'),
            page: any(named: 'page'),
            perPage: any(named: 'perPage'),
          ),
        ).thenAnswer((_) async => [cachedTask]);

        await tester.pumpWidget(createTestApp(AppRoutes.tasks));
        await tester.pumpAndSettle();

        // Verify tasks page loaded cached task and displays offline banner
        expect(find.text('Cached Offline Task'), findsOneWidget);
        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(
          find.text('Offline Mode — Showing cached tasks (Read-only)'),
          findsOneWidget,
        );
      },
    );
  });
}
