import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_form_dialog.dart';

void main() {
  final sampleProjects = [
    const ProjectEntity(id: 'p-1', name: 'Design System'),
    const ProjectEntity(id: 'p-2', name: 'Backend API'),
  ];

  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showModalBottomSheet<Map<String, dynamic>>(
              context: context,
              isScrollControlled: true,
              builder: (_) => child,
            ),
            child: const Text('Open'),
          ),
        ),
      ),
    );
  }

  group('TaskFormDialog Widget Tests', () {
    testWidgets('renders create mode with title, priority chips, and fields', (
      tester,
    ) async {
      await tester.pumpWidget(
        buildTestableWidget(TaskFormDialog(projects: sampleProjects)),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('New Task'), findsOneWidget);
      expect(
        find.text('Set title, project, priority, and deadline'),
        findsOneWidget,
      );
      expect(find.text('Task Title *'), findsOneWidget);
      expect(find.text('Priority'), findsOneWidget);
      expect(find.text('Low'), findsOneWidget);
      expect(find.text('Medium'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);
      expect(find.text('Deadline'), findsOneWidget);
      expect(find.text('Create Task'), findsOneWidget);
    });

    testWidgets(
      'renders edit mode with status selector and existing task data',
      (tester) async {
        final task = TaskEntity(
          id: 't-1',
          title: 'Build UI Component',
          description: 'Implement task modal',
          priority: TaskPriority.high,
          status: TaskStatus.inProgress,
          projectId: 'p-1',
          dueDate: DateTime(2026, 12, 1),
        );

        await tester.pumpWidget(
          buildTestableWidget(
            TaskFormDialog(task: task, projects: sampleProjects),
          ),
        );
        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text('Edit Task'), findsOneWidget);
        expect(find.text('Build UI Component'), findsOneWidget);
        expect(find.text('Implement task modal'), findsOneWidget);
        expect(find.text('Status'), findsOneWidget);
        expect(find.text('In Progress'), findsWidgets);
        expect(find.text('Save Changes'), findsOneWidget);
      },
    );

    testWidgets('validates required title field', (tester) async {
      await tester.pumpWidget(
        buildTestableWidget(TaskFormDialog(projects: sampleProjects)),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      final submitFinder = find.text('Create Task');
      await tester.ensureVisible(submitFinder);
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      expect(find.text('Title is required'), findsOneWidget);
    });

    testWidgets('submits selected priority and title', (tester) async {
      Map<String, dynamic>? returnedResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  returnedResult = await TaskFormDialog.show(
                    context,
                    projects: sampleProjects,
                  );
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Enter Title
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'e.g. Implement user authentication',
        ),
        'Refined Task Title',
      );

      // Select High Priority
      final highFinder = find.text('High');
      await tester.ensureVisible(highFinder);
      await tester.tap(highFinder);
      await tester.pumpAndSettle();

      // Submit
      final submitFinder = find.text('Create Task');
      await tester.ensureVisible(submitFinder);
      await tester.tap(submitFinder);
      await tester.pumpAndSettle();

      expect(returnedResult, isNotNull);
      expect(returnedResult!['title'], 'Refined Task Title');
      expect(returnedResult!['priority'], 'high');
      expect(returnedResult!['status'], 'todo');
    });

    testWidgets(
      'quick today mode hides project association, priority, and deadline',
      (tester) async {
        Map<String, dynamic>? returnedResult;

        await tester.pumpWidget(
          MaterialApp(
            home: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () async {
                    returnedResult = await TaskFormDialog.show(
                      context,
                      isQuickToday: true,
                    );
                  },
                  child: const Text('Open'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Open'));
        await tester.pumpAndSettle();

        expect(find.text("Add Today's Task"), findsOneWidget);
        expect(find.text('Task Title *'), findsOneWidget);
        expect(find.text('Description (optional)'), findsOneWidget);
        expect(find.text('Project Association'), findsNothing);
        expect(find.text('Priority'), findsNothing);
        expect(find.text('Deadline'), findsNothing);

        await tester.enterText(
          find.widgetWithText(
            TextFormField,
            'e.g. Implement user authentication',
          ),
          'Today Quick Task',
        );
        await tester.tap(find.text('Create Task'));
        await tester.pumpAndSettle();

        expect(returnedResult, isNotNull);
        expect(returnedResult!['title'], 'Today Quick Task');
        expect(returnedResult!['project_id'], isNull);
        expect(returnedResult!['due_date'], isNull);
        expect(returnedResult!['status'], 'in_progress');
      },
    );
  });
}
