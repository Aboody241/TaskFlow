import 'dart:async';

import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/theme/theme_cubit.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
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
}
