import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_state.dart';
import 'package:mobile/features/tasks/presentation/pages/tasks_page.dart';

class MockTasksCubit extends Mock implements TasksCubit {}

class MockProjectsCubit extends Mock implements ProjectsCubit {}

void main() {
  late MockTasksCubit mockTasksCubit;
  late MockProjectsCubit mockProjectsCubit;

  setUp(() {
    mockTasksCubit = MockTasksCubit();
    mockProjectsCubit = MockProjectsCubit();

    when(() => mockTasksCubit.state).thenReturn(const TasksLoaded(tasks: []));
    when(() => mockTasksCubit.stream).thenAnswer((_) => const Stream.empty());
    when(() => mockProjectsCubit.state).thenReturn(const ProjectsLoaded([]));
    when(
      () => mockProjectsCubit.stream,
    ).thenAnswer((_) => const Stream.empty());
    when(() => mockProjectsCubit.loadProjects()).thenAnswer((_) async {});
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
  });

  const testTask = TaskEntity(
    id: 'task-1',
    title: 'Study Flutter Architecture',
    status: TaskStatus.todo,
    priority: TaskPriority.high,
  );

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: MultiBlocProvider(
        providers: [
          BlocProvider<TasksCubit>.value(value: mockTasksCubit),
          BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
        ],
        child: const TasksPage(),
      ),
    );
  }

  group('TasksPage Widget Tests', () {
    testWidgets('renders search field, filter chips, and action buttons', (
      tester,
    ) async {
      when(
        () => mockTasksCubit.loadTasks(
          projectId: any(named: 'projectId'),
          status: any(named: 'status'),
          priority: any(named: 'priority'),
          overdue: any(named: 'overdue'),
          sort: any(named: 'sort'),
          direction: any(named: 'direction'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('All Tasks'), findsOneWidget);
      expect(find.byType(TextField), findsOneWidget);
      expect(find.text('Search tasks by title...'), findsOneWidget);
      expect(find.text('Overdue'), findsOneWidget);
      expect(find.text('All Status'), findsOneWidget);
      expect(find.text('To Do'), findsOneWidget);
      expect(find.text('In Progress'), findsOneWidget);
      expect(find.text('Completed'), findsOneWidget);
      expect(find.text('High Priority'), findsOneWidget);
      expect(find.text('Medium Priority'), findsOneWidget);
      expect(find.text('Low Priority'), findsOneWidget);
      expect(find.byIcon(Icons.sort_rounded), findsOneWidget);
      expect(find.text('New Task'), findsOneWidget);
    });

    testWidgets('renders task list when TasksLoaded has items', (tester) async {
      when(
        () => mockTasksCubit.state,
      ).thenReturn(const TasksLoaded(tasks: [testTask]));
      when(
        () => mockTasksCubit.loadTasks(
          projectId: any(named: 'projectId'),
          status: any(named: 'status'),
          priority: any(named: 'priority'),
          overdue: any(named: 'overdue'),
          sort: any(named: 'sort'),
          direction: any(named: 'direction'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('Study Flutter Architecture'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);
    });

    testWidgets('tapping Overdue chip triggers loadTasks with overdue filter', (
      tester,
    ) async {
      when(
        () => mockTasksCubit.loadTasks(
          projectId: any(named: 'projectId'),
          status: any(named: 'status'),
          priority: any(named: 'priority'),
          overdue: any(named: 'overdue'),
          sort: any(named: 'sort'),
          direction: any(named: 'direction'),
          search: any(named: 'search'),
          clearStatus: any(named: 'clearStatus'),
          clearPriority: any(named: 'clearPriority'),
          clearProjectId: any(named: 'clearProjectId'),
          clearOverdue: any(named: 'clearOverdue'),
          clearSearch: any(named: 'clearSearch'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      final overdueChip = find.text('Overdue');
      expect(overdueChip, findsOneWidget);
      await tester.tap(overdueChip);
      await tester.pumpAndSettle();

      verify(
        () => mockTasksCubit.loadTasks(
          status: null,
          priority: null,
          projectId: null,
          overdue: true,
          sort: 'created_at',
          direction: 'desc',
          search: null,
          clearStatus: true,
          clearPriority: true,
          clearProjectId: true,
          clearOverdue: false,
          clearSearch: true,
        ),
      ).called(1);
    });

    testWidgets('tapping sort button opens bottom sheet with sort options', (
      tester,
    ) async {
      when(
        () => mockTasksCubit.loadTasks(
          projectId: any(named: 'projectId'),
          status: any(named: 'status'),
          priority: any(named: 'priority'),
          overdue: any(named: 'overdue'),
          sort: any(named: 'sort'),
          direction: any(named: 'direction'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      await tester.tap(find.byIcon(Icons.sort_rounded));
      await tester.pumpAndSettle();

      expect(find.text('Sort Tasks'), findsOneWidget);
      expect(find.text('Newest Created'), findsOneWidget);
      expect(find.text('Oldest Created'), findsOneWidget);
      expect(find.text('Due Date (Nearest)'), findsOneWidget);
      expect(find.text('Priority (High → Low)'), findsOneWidget);
    });

    testWidgets('renders empty state when TasksEmpty is emitted', (
      tester,
    ) async {
      when(() => mockTasksCubit.state).thenReturn(const TasksEmpty());
      when(
        () => mockTasksCubit.loadTasks(
          projectId: any(named: 'projectId'),
          status: any(named: 'status'),
          priority: any(named: 'priority'),
          overdue: any(named: 'overdue'),
          sort: any(named: 'sort'),
          direction: any(named: 'direction'),
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('No tasks found'), findsOneWidget);
      expect(find.text('Create Task'), findsOneWidget);
    });

    testWidgets(
      'renders OfflineBanner when TasksLoaded has isFromCache: true',
      (tester) async {
        when(
          () => mockTasksCubit.state,
        ).thenReturn(const TasksLoaded(tasks: [testTask], isFromCache: true));
        when(
          () => mockTasksCubit.loadTasks(
            projectId: any(named: 'projectId'),
            status: any(named: 'status'),
            priority: any(named: 'priority'),
            overdue: any(named: 'overdue'),
            sort: any(named: 'sort'),
            direction: any(named: 'direction'),
          ),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        expect(
          find.text('Offline Mode — Showing cached tasks (Read-only)'),
          findsOneWidget,
        );
      },
    );

    testWidgets(
      'displays project name in header and filter chip when opened for a project',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            home: MultiBlocProvider(
              providers: [
                BlocProvider<TasksCubit>.value(value: mockTasksCubit),
                BlocProvider<ProjectsCubit>.value(value: mockProjectsCubit),
              ],
              child: const TasksPage(
                initialProjectId: 'proj-42',
                initialProjectName: 'Mobile Redesign',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Mobile Redesign'), findsNWidgets(2));
        expect(find.text('Project Tasks'), findsNothing);
        expect(find.byIcon(Icons.refresh_rounded), findsNothing);
        expect(find.byIcon(Icons.settings_outlined), findsOneWidget);

        await tester.tap(find.byIcon(Icons.settings_outlined));
        await tester.pumpAndSettle();

        expect(find.text('Project Settings'), findsOneWidget);
        expect(find.text('Edit / Rename Project'), findsOneWidget);
        expect(find.text('Delete Project'), findsOneWidget);
      },
    );
  });
}
