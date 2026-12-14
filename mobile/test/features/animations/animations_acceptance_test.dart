import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/theme/theme_cubit.dart';
import 'package:mobile/core/widgets/app_lottie_empty.dart';
import 'package:mobile/core/widgets/app_lottie_loader.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/auth/presentation/pages/login_page.dart';
import 'package:mobile/features/auth/presentation/pages/register_page.dart';
import 'package:mobile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/projects/presentation/pages/projects_page.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/pages/tasks_page.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_completion_checkbox.dart';

class MockDashboardCubit extends MockCubit<DashboardState>
    implements DashboardCubit {}

class MockProjectsCubit extends MockCubit<ProjectsState>
    implements ProjectsCubit {}

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class MockThemeCubit extends MockCubit<ThemeMode> implements ThemeCubit {}

class MockTaskRepository extends Mock implements TaskRepository {}

void main() {
  late MockDashboardCubit mockDashboardCubit;
  late MockProjectsCubit mockProjectsCubit;
  late MockAuthCubit mockAuthCubit;
  late MockThemeCubit mockThemeCubit;
  late MockTaskRepository mockTaskRepository;

  const testUser = UserEntity(
    id: 'u-1',
    firstName: 'Livia',
    lastName: 'Vaccaro',
    name: 'Livia Vaccaro',
    email: 'livia@example.com',
  );

  setUp(() {
    mockDashboardCubit = MockDashboardCubit();
    mockProjectsCubit = MockProjectsCubit();
    mockAuthCubit = MockAuthCubit();
    mockThemeCubit = MockThemeCubit();
    mockTaskRepository = MockTaskRepository();

    when(() => mockAuthCubit.state).thenReturn(const Authenticated(testUser));
    when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());

    when(() => mockProjectsCubit.state).thenReturn(const ProjectsLoaded([]));
    when(
      () => mockProjectsCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockProjectsCubit.loadProjects()).thenAnswer((_) async {});

    when(() => mockThemeCubit.state).thenReturn(ThemeMode.light);
    when(() => mockThemeCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockDashboardCubit.loadDashboard()).thenAnswer((_) async {});
  });

  group('Home 100% completion & reduced motion', () {
    testWidgets(
      'shows done title immediately when loaded at 100% without celebration checkmark',
      (tester) async {
        const doneDashboard = DashboardEntity(
          totalTasks: 4,
          completedTasks: 4,
          inProgressTasks: 0,
          todoTasks: 0,
          overdueTasks: 0,
          completionPercentage: 100.0,
          upcomingTasks: [],
        );

        when(
          () => mockDashboardCubit.state,
        ).thenReturn(const DashboardLoaded(dashboard: doneDashboard));
        when(
          () => mockDashboardCubit.stream,
        ).thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>.value(value: mockAuthCubit),
              BlocProvider<DashboardCubit>.value(value: mockDashboardCubit),
              BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
            ],
            child: const MaterialApp(home: DashboardPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text("Your today's task all done! 🎉"), findsOneWidget);
        expect(find.text('100%'), findsOneWidget);
        expect(find.byIcon(Icons.check_rounded), findsNothing);
      },
    );

    testWidgets(
      'celebrates once when completion transitions from <100% to 100%',
      (tester) async {
        final controller = StreamController<DashboardState>.broadcast();
        const initialDashboard = DashboardEntity(
          totalTasks: 4,
          completedTasks: 3,
          inProgressTasks: 1,
          todoTasks: 0,
          overdueTasks: 0,
          completionPercentage: 75.0,
          upcomingTasks: [],
        );
        const completedDashboard = DashboardEntity(
          totalTasks: 4,
          completedTasks: 4,
          inProgressTasks: 0,
          todoTasks: 0,
          overdueTasks: 0,
          completionPercentage: 100.0,
          upcomingTasks: [],
        );

        var currentState = const DashboardLoaded(dashboard: initialDashboard);
        when(() => mockDashboardCubit.state).thenAnswer((_) => currentState);
        when(
          () => mockDashboardCubit.stream,
        ).thenAnswer((_) => controller.stream);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>.value(value: mockAuthCubit),
              BlocProvider<DashboardCubit>.value(value: mockDashboardCubit),
              BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
            ],
            child: const MaterialApp(home: DashboardPage()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text("Your today's task\nalmost done!"), findsOneWidget);

        currentState = const DashboardLoaded(dashboard: completedDashboard);
        controller.add(currentState);
        await tester.pump();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));

        // Checkmark appears during the 1s celebration hold.
        expect(find.text("Your today's task all done! 🎉"), findsOneWidget);
        expect(find.byIcon(Icons.check_rounded), findsOneWidget);

        // After 1s hold + confetti cleanup, checkmark swaps back to 100%.
        await tester.pump(const Duration(milliseconds: 1200));
        await tester.pump(const Duration(milliseconds: 800));
        await tester.pumpAndSettle();
        expect(find.text('100%'), findsOneWidget);
        expect(find.byIcon(Icons.check_rounded), findsNothing);

        await controller.close();
      },
    );

    testWidgets('renders immediately under reduced motion', (tester) async {
      const doneDashboard = DashboardEntity(
        totalTasks: 4,
        completedTasks: 4,
        inProgressTasks: 0,
        todoTasks: 0,
        overdueTasks: 0,
        completionPercentage: 100.0,
        upcomingTasks: [],
      );
      when(
        () => mockDashboardCubit.state,
      ).thenReturn(const DashboardLoaded(dashboard: doneDashboard));
      when(
        () => mockDashboardCubit.stream,
      ).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>.value(value: mockAuthCubit),
              BlocProvider<DashboardCubit>.value(value: mockDashboardCubit),
              BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
            ],
            child: const MaterialApp(home: DashboardPage()),
          ),
        ),
      );
      await tester.pump();

      expect(find.text("Your today's task all done! 🎉"), findsOneWidget);
      expect(find.text('100%'), findsOneWidget);
    });
  });

  group('Project Tasks animations & RTL/multiline support', () {
    testWidgets(
      'completing task saves immediately, keeps card until animation finishes, and supports RTL/multiline',
      (tester) async {
        const rtlTask = TaskEntity(
          id: 't-rtl',
          title: 'مراجعة تصميم واجهة المستخدم للوحة التحكم الرئيسية بالكامل',
          status: TaskStatus.todo,
          priority: TaskPriority.high,
        );
        const secondTask = TaskEntity(
          id: 't-2',
          title: 'Second active task',
          status: TaskStatus.todo,
          priority: TaskPriority.low,
        );

        when(
          () => mockTaskRepository.getTasks(
            search: any(named: 'search'),
            status: any(named: 'status'),
            priority: any(named: 'priority'),
            projectId: any(named: 'projectId'),
            overdue: any(named: 'overdue'),
            sort: any(named: 'sort'),
            direction: any(named: 'direction'),
            page: any(named: 'page'),
            perPage: any(named: 'perPage'),
          ),
        ).thenAnswer((_) async => [rtlTask, secondTask]);

        when(
          () => mockTaskRepository.updateTaskStatus(
            id: 't-rtl',
            status: 'completed',
          ),
        ).thenAnswer(
          (_) async => rtlTask.copyWith(status: TaskStatus.completed),
        );

        final tasksCubit = TasksCubit(repository: mockTaskRepository);

        await tester.pumpWidget(
          MaterialApp(
            home: MultiBlocProvider(
              providers: [
                BlocProvider<TasksCubit>.value(value: tasksCubit),
                BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
              ],
              child: const TasksPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('0 completed'), findsOneWidget);

        // Tap completion checkbox on first task.
        await tester.tap(find.byType(TaskCompletionCheckbox).first);
        await tester.pump();

        // Data save was NOT delayed.
        verify(
          () => mockTaskRepository.updateTaskStatus(
            id: 't-rtl',
            status: 'completed',
          ),
        ).called(1);

        // At 200ms, task card is still in its original slot (top) while animating.
        await tester.pump(const Duration(milliseconds: 200));
        final firstTopBefore = tester.getTopLeft(find.text(rtlTask.title)).dy;
        final secondTopBefore = tester
            .getTopLeft(find.text(secondTask.title))
            .dy;
        expect(firstTopBefore, lessThan(secondTopBefore));

        // Settle through 620ms commit; counter flips and completed task moves below.
        await tester.pumpAndSettle();
        expect(find.text('1 completed'), findsOneWidget);
        final firstTopAfter = tester.getTopLeft(find.text(rtlTask.title)).dy;
        final secondTopAfter = tester
            .getTopLeft(find.text(secondTask.title))
            .dy;
        expect(firstTopAfter, greaterThan(secondTopAfter));

        await tasksCubit.close();
      },
    );
  });

  group('Profile reduced motion & SliverPersistentHeader', () {
    testWidgets(
      'renders immediately under reduced motion and toggles dark mode',
      (tester) async {
        when(() => mockThemeCubit.toggleTheme()).thenReturn(null);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(disableAnimations: true),
            child: MultiBlocProvider(
              providers: [
                BlocProvider<AuthCubit>.value(value: mockAuthCubit),
                BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
              ],
              child: const MaterialApp(home: ProfilePage()),
            ),
          ),
        );
        await tester.pump();

        expect(find.text('My Profile'), findsOneWidget);
        expect(find.text('Livia Vaccaro'), findsOneWidget);
        expect(find.byType(SliverPersistentHeader), findsOneWidget);

        await tester.drag(find.byType(CustomScrollView), const Offset(0, -400));
        await tester.pump();

        await tester.tap(find.byType(Switch));
        await tester.pump();
        verify(() => mockThemeCubit.toggleTheme()).called(1);
      },
    );
  });

  group('Lottie animations (loading, empty, project celebration)', () {
    testWidgets('uses loadin.json for loading and emptystatus.json for empty states', (
      tester,
    ) async {
      when(() => mockProjectsCubit.state).thenReturn(const ProjectsLoading());
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<ProjectsCubit>.value(
            value: mockProjectsCubit,
            child: const ProjectsPage(),
          ),
        ),
      );
      expect(find.byType(AppLottieLoader), findsOneWidget);

      when(() => mockProjectsCubit.state).thenReturn(const ProjectsEmpty());
      await tester.pumpWidget(
        MaterialApp(
          home: BlocProvider<ProjectsCubit>.value(
            value: mockProjectsCubit,
            child: const ProjectsPage(key: ValueKey('empty_projects')),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(AppLottieEmpty), findsOneWidget);
    });

    testWidgets(
      'plays balloon confetti Lottie when all tasks in a project finish',
      (tester) async {
        final projectsController = StreamController<ProjectsState>.broadcast();
        const incompleteProject = ProjectEntity(
          id: 'p-1',
          name: 'Launch',
          tasksCount: 3,
          completedTasksCount: 2,
          completionPercentage: 66.7,
        );
        const completedProject = ProjectEntity(
          id: 'p-1',
          name: 'Launch',
          tasksCount: 3,
          completedTasksCount: 3,
          completionPercentage: 100.0,
        );

        var current = const ProjectsLoaded([incompleteProject]);
        when(() => mockProjectsCubit.state).thenAnswer((_) => current);
        when(
          () => mockProjectsCubit.stream,
        ).thenAnswer((_) => projectsController.stream);

        await tester.pumpWidget(
          MaterialApp(
            home: BlocProvider<ProjectsCubit>.value(
              value: mockProjectsCubit,
              child: const ProjectsPage(),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.byType(Lottie), findsNothing);

        current = const ProjectsLoaded([completedProject]);
        projectsController.add(current);
        await tester.pump();
        await tester.pump();

        expect(find.byType(Lottie), findsOneWidget);

        await tester.pumpAndSettle();
        expect(find.byType(Lottie), findsNothing);

        await projectsController.close();
      },
    );

    testWidgets(
      'InProgressSection generates a new empty slot when all 3 slots are filled',
      (tester) async {
        const tasks = [
          TaskEntity(id: '1', title: 'Task 1', status: TaskStatus.inProgress),
          TaskEntity(id: '2', title: 'Task 2', status: TaskStatus.inProgress),
          TaskEntity(id: '3', title: 'Task 3', status: TaskStatus.inProgress),
        ];
        const dash = DashboardEntity(
          totalTasks: 3,
          completedTasks: 0,
          inProgressTasks: 3,
          todoTasks: 0,
          overdueTasks: 0,
          completionPercentage: 0,
          upcomingTasks: [],
        );

        when(() => mockDashboardCubit.state).thenReturn(
          const DashboardLoaded(dashboard: dash, inProgressTasks: tasks),
        );
        when(
          () => mockDashboardCubit.stream,
        ).thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>.value(value: mockAuthCubit),
              BlocProvider<DashboardCubit>.value(value: mockDashboardCubit),
              BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
            ],
            child: const MaterialApp(home: DashboardPage()),
          ),
        );
        await tester.pumpAndSettle();

        // Scroll horizontal list to reveal the 4th generated empty slot.
        await tester.drag(
          find.byType(ListView).at(1),
          const Offset(-400, 0),
        );
        await tester.pumpAndSettle();

        expect(find.text("Add today's tasks"), findsOneWidget);
      },
    );

    testWidgets(
      'InProgressSection plays check-done animation and waits before refreshing',
      (tester) async {
        const task = TaskEntity(
          id: 't-home-1',
          title: 'Home In Progress Task',
          status: TaskStatus.inProgress,
        );
        const dash = DashboardEntity(
          totalTasks: 1,
          completedTasks: 0,
          inProgressTasks: 1,
          todoTasks: 0,
          overdueTasks: 0,
          completionPercentage: 0,
          upcomingTasks: [],
        );

        when(() => mockDashboardCubit.state).thenReturn(
          const DashboardLoaded(dashboard: dash, inProgressTasks: [task]),
        );
        when(
          () => mockDashboardCubit.stream,
        ).thenAnswer((_) => const Stream.empty());
        when(
          () => mockTaskRepository.updateTaskStatus(
            id: 't-home-1',
            status: 'completed',
          ),
        ).thenAnswer((_) async => task.copyWith(status: TaskStatus.completed));
        when(
          () => mockTaskRepository.getTasks(
            search: any(named: 'search'),
            status: any(named: 'status'),
            priority: any(named: 'priority'),
            projectId: any(named: 'projectId'),
            overdue: any(named: 'overdue'),
            sort: any(named: 'sort'),
            direction: any(named: 'direction'),
            page: any(named: 'page'),
            perPage: any(named: 'perPage'),
          ),
        ).thenAnswer((_) async => []);

        final tasksCubit = TasksCubit(repository: mockTaskRepository);

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<AuthCubit>.value(value: mockAuthCubit),
              BlocProvider<DashboardCubit>.value(value: mockDashboardCubit),
              BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
              BlocProvider<TasksCubit>.value(value: tasksCubit),
            ],
            child: const MaterialApp(home: DashboardPage()),
          ),
        );
        await tester.pumpAndSettle();

        // Only initState loadDashboard call so far.
        verify(() => mockDashboardCubit.loadDashboard()).called(1);

        await tester.tap(find.byType(TaskCompletionCheckbox).first);
        await tester.pump(const Duration(milliseconds: 200));

        // Data save runs immediately, but dashboard refresh waits for animation.
        verify(
          () => mockTaskRepository.updateTaskStatus(
            id: 't-home-1',
            status: 'completed',
          ),
        ).called(1);
        verifyNever(() => mockDashboardCubit.loadDashboard());

        await tester.pumpAndSettle();
        verify(() => mockDashboardCubit.loadDashboard()).called(1);

        await tasksCubit.close();
      },
    );
  });

  group('Phase 8-10 Onboarding & Auth Motion & UI', () {
    testWidgets('Onboarding settles cleanly under reduced motion', (
      tester,
    ) async {
      await tester.pumpWidget(
        const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: MaterialApp(home: OnboardingPage()),
        ),
      );
      final settledFrames = await tester.pumpAndSettle();

      expect(settledFrames, 1);
      expect(find.byType(PageView), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });

    testWidgets(
      'RegisterPage shows live password match check and Egyptian phone hint',
      (tester) async {
        when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());
        when(
          () => mockAuthCubit.stream,
        ).thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(
          BlocProvider<AuthCubit>.value(
            value: mockAuthCubit,
            child: const MaterialApp(home: RegisterPage()),
          ),
        );
        await tester.pumpAndSettle();

        // Egyptian phone hint updated in Phase 10
        expect(find.text('+20 100 123 4567'), findsOneWidget);
        expect(find.byIcon(Icons.check_circle_rounded), findsNothing);

        await tester.enterText(
          find.byKey(const Key('register_password_input')),
          'Password123!',
        );
        await tester.enterText(
          find.byKey(const Key('register_password_confirmation_input')),
          'Password123!',
        );
        await tester.pumpAndSettle();

        expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
      },
    );

    testWidgets(
      'LoginPage and RegisterPage have no overflow with keyboard on small viewport',
      (tester) async {
        when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());
        when(
          () => mockAuthCubit.stream,
        ).thenAnswer((_) => const Stream.empty());

        tester.view.physicalSize = const Size(320, 568);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.resetPhysicalSize);
        addTearDown(tester.view.resetDevicePixelRatio);

        await tester.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(
              size: Size(320, 568),
              viewInsets: EdgeInsets.only(bottom: 280),
            ),
            child: BlocProvider<AuthCubit>.value(
              value: mockAuthCubit,
              child: const MaterialApp(home: LoginPage()),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);

        // Submit empty form to exercise submit-only shake without crash.
        await tester.ensureVisible(
          find.byKey(const Key('login_submit_button')),
        );
        await tester.tap(find.byKey(const Key('login_submit_button')));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
