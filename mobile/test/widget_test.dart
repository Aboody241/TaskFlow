import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:mobile/features/projects/domain/repositories/project_repository.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_state.dart';
import 'package:mobile/main.dart';

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class MockAuthRepository extends Mock implements AuthRepository {}

class MockProjectsCubit extends MockCubit<ProjectsState>
    implements ProjectsCubit {}

class MockProjectRepository extends Mock implements ProjectRepository {}

class MockTasksCubit extends MockCubit<TasksState> implements TasksCubit {}

class MockTaskRepository extends Mock implements TaskRepository {}

class MockDashboardCubit extends MockCubit<DashboardState>
    implements DashboardCubit {}

class MockDashboardRepository extends Mock implements DashboardRepository {}

void main() {
  late MockAuthCubit mockAuthCubit;
  late MockAuthRepository mockAuthRepository;
  late MockProjectsCubit mockProjectsCubit;
  late MockProjectRepository mockProjectRepository;
  late MockTasksCubit mockTasksCubit;
  late MockTaskRepository mockTaskRepository;
  late MockDashboardCubit mockDashboardCubit;
  late MockDashboardRepository mockDashboardRepository;

  setUp(() {
    mockAuthCubit = MockAuthCubit();
    mockAuthRepository = MockAuthRepository();
    mockProjectsCubit = MockProjectsCubit();
    mockProjectRepository = MockProjectRepository();
    mockTasksCubit = MockTasksCubit();
    mockTaskRepository = MockTaskRepository();
    mockDashboardCubit = MockDashboardCubit();
    mockDashboardRepository = MockDashboardRepository();

    when(() => mockProjectsCubit.state).thenReturn(const ProjectsEmpty());
    when(
      () => mockProjectsCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockProjectsCubit.loadProjects()).thenAnswer((_) async {});

    when(() => mockTasksCubit.state).thenReturn(const TasksEmpty());
    when(() => mockTasksCubit.stream).thenAnswer((_) => const Stream.empty());
    when(
      () => mockTasksCubit.loadTasks(
        status: any(named: 'status'),
        priority: any(named: 'priority'),
        projectId: any(named: 'projectId'),
        search: any(named: 'search'),
        overdue: any(named: 'overdue'),
        sort: any(named: 'sort'),
        direction: any(named: 'direction'),
        clearStatus: any(named: 'clearStatus'),
        clearPriority: any(named: 'clearPriority'),
        clearProjectId: any(named: 'clearProjectId'),
        clearSearch: any(named: 'clearSearch'),
        clearOverdue: any(named: 'clearOverdue'),
        clearSort: any(named: 'clearSort'),
      ),
    ).thenAnswer((_) async {});

    const dummyDashboard = DashboardEntity(
      totalTasks: 5,
      completedTasks: 3,
      inProgressTasks: 2,
      todoTasks: 0,
      overdueTasks: 0,
      completionPercentage: 60.0,
      upcomingTasks: [],
    );

    when(() => mockDashboardCubit.state).thenReturn(
      const DashboardLoaded(dashboard: dummyDashboard, inProgressTasks: []),
    );
    when(
      () => mockDashboardCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockDashboardCubit.loadDashboard()).thenAnswer((_) async {});
  });

  const testUser = UserEntity(
    id: 'user-1',
    firstName: 'Abdullah',
    lastName: '',
    name: 'Abdullah',
    email: 'user@example.com',
  );

  testWidgets('Unauthenticated user starts on Onboarding screen by default', (
    WidgetTester tester,
  ) async {
    when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());
    when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());

    final router = createAppRouter(
      authCubit: mockAuthCubit,
      authRepository: mockAuthRepository,
    );

    await tester.pumpWidget(
      TaskFlowApp(
        router: router,
        authCubit: mockAuthCubit,
        authRepository: mockAuthRepository,
        projectsCubit: mockProjectsCubit,
        projectRepository: mockProjectRepository,
        tasksCubit: mockTasksCubit,
        taskRepository: mockTaskRepository,
        dashboardCubit: mockDashboardCubit,
        dashboardRepository: mockDashboardRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to TaskFlow!'), findsOneWidget);
    expect(find.text('Next'), findsOneWidget);
    expect(find.text('Skip'), findsOneWidget);
  });

  testWidgets(
    'Unauthenticated user is redirected to Login page when navigating to protected route',
    (WidgetTester tester) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());
      when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());

      final router = createAppRouter(
        authCubit: mockAuthCubit,
        authRepository: mockAuthRepository,
        initialLocation: AppRoutes.dashboard,
      );

      await tester.pumpWidget(
        TaskFlowApp(
          router: router,
          authCubit: mockAuthCubit,
          authRepository: mockAuthRepository,
          projectsCubit: mockProjectsCubit,
          projectRepository: mockProjectRepository,
          tasksCubit: mockTasksCubit,
          taskRepository: mockTaskRepository,
          dashboardCubit: mockDashboardCubit,
          dashboardRepository: mockDashboardRepository,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Sign in to my account'), findsOneWidget);
      expect(find.text('Sign Up Here'), findsOneWidget);
    },
  );

  testWidgets('Authenticated user reaches Dashboard and can navigate tabs', (
    WidgetTester tester,
  ) async {
    when(() => mockAuthCubit.state).thenReturn(const Authenticated(testUser));
    when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());

    final router = createAppRouter(
      authCubit: mockAuthCubit,
      authRepository: mockAuthRepository,
      initialLocation: AppRoutes.dashboard,
    );

    await tester.pumpWidget(
      TaskFlowApp(
        router: router,
        authCubit: mockAuthCubit,
        authRepository: mockAuthRepository,
        projectsCubit: mockProjectsCubit,
        projectRepository: mockProjectRepository,
        tasksCubit: mockTasksCubit,
        taskRepository: mockTaskRepository,
        dashboardCubit: mockDashboardCubit,
        dashboardRepository: mockDashboardRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(BottomAppBar), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(BottomAppBar),
        matching: find.text('Home'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(BottomAppBar),
        matching: find.text('Profile'),
      ),
      findsOneWidget,
    );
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
    expect(find.text('Hello!'), findsOneWidget);
    expect(find.text("Your today's task\nalmost done!"), findsOneWidget);

    // Navigate to Tasks from Home hero button and return
    await tester.tap(find.text('View Task'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks found'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Hello!'), findsOneWidget);

    // Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Abdullah'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.text('Logout'), findsOneWidget);
  });
}
