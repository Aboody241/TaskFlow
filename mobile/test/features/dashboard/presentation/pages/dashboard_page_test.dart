import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/widgets/app_lottie_loader.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:mobile/features/dashboard/presentation/pages/dashboard_page.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

class MockDashboardCubit extends MockCubit<DashboardState>
    implements DashboardCubit {}

class MockProjectsCubit extends MockCubit<ProjectsState>
    implements ProjectsCubit {}

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

void main() {
  late MockDashboardCubit mockDashboardCubit;
  late MockProjectsCubit mockProjectsCubit;
  late MockAuthCubit mockAuthCubit;

  setUp(() {
    mockDashboardCubit = MockDashboardCubit();
    mockProjectsCubit = MockProjectsCubit();
    mockAuthCubit = MockAuthCubit();

    when(() => mockAuthCubit.state).thenReturn(
      const Authenticated(
        UserEntity(
          id: 'u-1',
          firstName: 'Livia',
          lastName: 'Vaccaro',
          name: 'Livia Vaccaro',
          email: 'livia@example.com',
        ),
      ),
    );
    when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());

    when(() => mockProjectsCubit.state).thenReturn(
      const ProjectsLoaded([
        ProjectEntity(
          id: 'p-1',
          name: 'Office Project',
          tasksCount: 23,
          completionPercentage: 70.0,
        ),
      ]),
    );
    when(
      () => mockProjectsCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockProjectsCubit.loadProjects()).thenAnswer((_) async {});
  });

  Widget buildTestableWidget() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: mockAuthCubit),
        BlocProvider<DashboardCubit>.value(value: mockDashboardCubit),
        BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
      ],
      child: const MaterialApp(home: DashboardPage()),
    );
  }

  group('DashboardPage', () {
    testWidgets('renders loading indicator when DashboardLoading', (
      tester,
    ) async {
      when(() => mockDashboardCubit.state).thenReturn(const DashboardLoading());
      when(
        () => mockDashboardCubit.stream,
      ).thenAnswer((_) => const Stream.empty());
      when(() => mockDashboardCubit.loadDashboard()).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestableWidget());

      expect(find.byType(AppLottieLoader), findsOneWidget);
    });

    testWidgets(
      'renders all sections and hero card matching design when loaded',
      (tester) async {
        const dashboard = DashboardEntity(
          totalTasks: 10,
          completedTasks: 8,
          inProgressTasks: 2,
          todoTasks: 0,
          overdueTasks: 0,
          completionPercentage: 85.0,
          upcomingTasks: [],
        );

        const inProgressTask = TaskEntity(
          id: 't-1',
          title: 'Grocery shopping app design',
          status: TaskStatus.inProgress,
          priority: TaskPriority.high,
        );

        when(() => mockDashboardCubit.state).thenReturn(
          const DashboardLoaded(
            dashboard: dashboard,
            inProgressTasks: [inProgressTask],
          ),
        );
        when(
          () => mockDashboardCubit.stream,
        ).thenAnswer((_) => const Stream.empty());
        when(() => mockDashboardCubit.loadDashboard()).thenAnswer((_) async {});

        await tester.pumpWidget(buildTestableWidget());
        await tester.pumpAndSettle();

        // Header
        expect(find.text('Hello!'), findsOneWidget);
        expect(find.text('Livia Vaccaro'), findsOneWidget);

        // Hero Card
        expect(find.text("Your today's task\nalmost done!"), findsOneWidget);
        expect(find.text('85%'), findsOneWidget);
        expect(find.text('View Task'), findsOneWidget);

        // In Progress Section
        expect(find.text('In Progress'), findsOneWidget);
        expect(find.text('Grocery shopping app design'), findsOneWidget);

        // Task Groups Section
        expect(find.text('Task Groups'), findsOneWidget);
        expect(find.text('Office Project'), findsOneWidget);
        expect(find.text('23 Tasks'), findsOneWidget);
        expect(find.text('70%'), findsOneWidget);
      },
    );

    testWidgets('renders error message and retry button on DashboardError', (
      tester,
    ) async {
      when(
        () => mockDashboardCubit.state,
      ).thenReturn(const DashboardError('Connection timeout'));
      when(
        () => mockDashboardCubit.stream,
      ).thenAnswer((_) => const Stream.empty());
      when(() => mockDashboardCubit.loadDashboard()).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      expect(find.text('Connection timeout'), findsOneWidget);
      expect(find.text('Retry'), findsOneWidget);
    });

    testWidgets(
      'renders OfflineBanner when DashboardLoaded has isFromCache: true',
      (tester) async {
        const dashboard = DashboardEntity(
          totalTasks: 5,
          completedTasks: 3,
          inProgressTasks: 1,
          todoTasks: 1,
          overdueTasks: 0,
          completionPercentage: 60.0,
          upcomingTasks: [],
        );

        when(() => mockDashboardCubit.state).thenReturn(
          const DashboardLoaded(
            dashboard: dashboard,
            inProgressTasks: [],
            isFromCache: true,
          ),
        );
        when(
          () => mockDashboardCubit.stream,
        ).thenAnswer((_) => const Stream.empty());
        when(() => mockDashboardCubit.loadDashboard()).thenAnswer((_) async {});

        await tester.pumpWidget(buildTestableWidget());
        await tester.pumpAndSettle();

        expect(
          find.text('Offline Mode — Showing cached summary (Read-only)'),
          findsOneWidget,
        );
      },
    );
  });
}
