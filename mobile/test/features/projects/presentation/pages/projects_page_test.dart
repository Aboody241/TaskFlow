import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/widgets/app_lottie_loader.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/projects/presentation/pages/projects_page.dart';
import 'package:mobile/features/projects/presentation/widgets/project_card.dart';

class MockProjectsCubit extends MockCubit<ProjectsState>
    implements ProjectsCubit {}

void main() {
  late MockProjectsCubit mockProjectsCubit;

  setUp(() {
    mockProjectsCubit = MockProjectsCubit();
    when(() => mockProjectsCubit.loadProjects()).thenAnswer((_) async {});
  });

  const testProject = ProjectEntity(
    id: 'proj-1',
    name: 'Mobile App Redesign',
    description: 'Redesigning taskflow mobile UX',
    tasksCount: 12,
    completedTasksCount: 6,
    completionPercentage: 50.0,
  );

  Widget createWidgetUnderTest() {
    return MaterialApp(
      home: BlocProvider<ProjectsCubit>.value(
        value: mockProjectsCubit,
        child: const ProjectsPage(),
      ),
    );
  }

  group('ProjectsPage Widget Tests', () {
    testWidgets('renders loading indicator when ProjectsLoading', (
      tester,
    ) async {
      when(() => mockProjectsCubit.state).thenReturn(const ProjectsLoading());
      when(
        () => mockProjectsCubit.stream,
      ).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(createWidgetUnderTest());

      expect(find.byType(AppLottieLoader), findsOneWidget);
    });

    testWidgets(
      'renders empty state illustration and action when ProjectsEmpty',
      (tester) async {
        when(() => mockProjectsCubit.state).thenReturn(const ProjectsEmpty());
        when(
          () => mockProjectsCubit.stream,
        ).thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        expect(find.text('No projects yet'), findsOneWidget);
        expect(
          find.text('Create your first project to organize your tasks'),
          findsOneWidget,
        );
        expect(find.text('Create Project'), findsOneWidget);
      },
    );

    testWidgets('renders project card list when ProjectsLoaded', (
      tester,
    ) async {
      when(
        () => mockProjectsCubit.state,
      ).thenReturn(const ProjectsLoaded([testProject]));
      when(
        () => mockProjectsCubit.stream,
      ).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.byType(ProjectCard), findsOneWidget);
      expect(find.text('Mobile App Redesign'), findsOneWidget);
      expect(find.text('Redesigning taskflow mobile UX'), findsOneWidget);
      expect(find.byType(OfflineBanner), findsNothing);
    });

    testWidgets(
      'renders OfflineBanner when ProjectsLoaded has isFromCache true',
      (tester) async {
        when(
          () => mockProjectsCubit.state,
        ).thenReturn(const ProjectsLoaded([testProject], isFromCache: true));
        when(
          () => mockProjectsCubit.stream,
        ).thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(createWidgetUnderTest());
        await tester.pumpAndSettle();

        expect(find.byType(OfflineBanner), findsOneWidget);
        expect(
          find.text('Offline Mode — Showing cached projects (Read-only)'),
          findsOneWidget,
        );
      },
    );

    testWidgets('renders error message and Try Again button on error state', (
      tester,
    ) async {
      // Custom state outside loaded/empty/loading shows Try Again button
      when(() => mockProjectsCubit.state).thenReturn(const ProjectsInitial());
      when(
        () => mockProjectsCubit.stream,
      ).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      final tryAgainButton = find.text('Try Again');
      expect(tryAgainButton, findsOneWidget);

      await tester.tap(tryAgainButton);
      await tester.pump();

      verify(
        () => mockProjectsCubit.loadProjects(),
      ).called(2); // initState + tap
    });

    testWidgets('renders FAB to create new project', (tester) async {
      when(() => mockProjectsCubit.state).thenReturn(const ProjectsEmpty());
      when(
        () => mockProjectsCubit.stream,
      ).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(createWidgetUnderTest());
      await tester.pumpAndSettle();

      expect(find.text('New Project'), findsOneWidget);
      expect(find.byIcon(Icons.add), findsWidgets);
    });
  });
}
