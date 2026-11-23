import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/presentation/widgets/project_form_dialog.dart';

void main() {
  Widget buildTestableWidget(Widget child) {
    return MaterialApp(
      home: Scaffold(
        body: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () => showModalBottomSheet<Map<String, String?>>(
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

  group('ProjectFormDialog Widget Tests', () {
    testWidgets('renders create mode with title and empty fields', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestableWidget(const ProjectFormDialog()));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('New Project'), findsOneWidget);
      expect(
        find.text('Organize your tasks under this project'),
        findsOneWidget,
      );
      expect(find.text('Project Name *'), findsOneWidget);
      expect(find.text('Description (optional)'), findsOneWidget);
      expect(find.text('Create Project'), findsOneWidget);
    });

    testWidgets('renders edit mode with existing project data', (tester) async {
      const project = ProjectEntity(
        id: 'p-1',
        name: 'Mobile App Project',
        description: 'Building mobile app in Flutter',
      );

      await tester.pumpWidget(
        buildTestableWidget(const ProjectFormDialog(project: project)),
      );
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      expect(find.text('Edit Project'), findsOneWidget);
      expect(find.text('Mobile App Project'), findsOneWidget);
      expect(find.text('Building mobile app in Flutter'), findsOneWidget);
      expect(find.text('Save Changes'), findsOneWidget);
    });

    testWidgets('validates required project name', (tester) async {
      await tester.pumpWidget(buildTestableWidget(const ProjectFormDialog()));
      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      // Submit empty
      await tester.tap(find.text('Create Project'));
      await tester.pumpAndSettle();

      expect(find.text('Project name is required'), findsOneWidget);
    });

    testWidgets('submits trimmed values on valid form submission', (
      tester,
    ) async {
      Map<String, String?>? returnedResult;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => ElevatedButton(
                onPressed: () async {
                  returnedResult = await ProjectFormDialog.show(context);
                },
                child: const Text('Open'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open'));
      await tester.pumpAndSettle();

      await tester.enterText(
        find.widgetWithText(TextFormField, 'e.g. Mobile App Redesign'),
        '  New Redesign  ',
      );
      await tester.enterText(
        find.widgetWithText(
          TextFormField,
          'Add details, scope, or goals for this project',
        ),
        '  Scope of work  ',
      );

      await tester.tap(find.text('Create Project'));
      await tester.pumpAndSettle();

      expect(returnedResult, isNotNull);
      expect(returnedResult!['name'], 'New Redesign');
      expect(returnedResult!['description'], 'Scope of work');
    });
  });
}
