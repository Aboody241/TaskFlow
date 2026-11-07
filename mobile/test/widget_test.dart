import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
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

void main() {
  late MockAuthCubit mockAuthCubit;
  late MockAuthRepository mockAuthRepository;
  late MockProjectsCubit mockProjectsCubit;
  late MockProjectRepository mockProjectRepository;
  late MockTasksCubit mockTasksCubit;
  late MockTaskRepository mockTaskRepository;

  setUp(() {
    mockAuthCubit = MockAuthCubit();
    mockAuthRepository = MockAuthRepository();
    mockProjectsCubit = MockProjectsCubit();
    mockProjectRepository = MockProjectRepository();
    mockTasksCubit = MockTasksCubit();
    mockTaskRepository = MockTaskRepository();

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
      ),
    ).thenAnswer((_) async {});
  });

  const testUser = UserEntity(
    id: 'user-1',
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
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Welcome to Workmate!'), findsOneWidget);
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
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Welcome to Workmate!'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    },
  );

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
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Productivity Overview'), findsOneWidget);

    // Navigate to Projects tab
    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();
    expect(find.text('No projects yet'), findsOneWidget);

    // Navigate to Tasks tab
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('No tasks found'), findsOneWidget);

    // Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Abdullah'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
  });
}
