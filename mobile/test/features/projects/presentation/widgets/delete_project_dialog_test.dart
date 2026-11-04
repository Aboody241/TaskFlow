import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/projects/presentation/widgets/delete_project_dialog.dart';

void main() {
  testWidgets('DeleteProjectDialog defaults to keep tasks (Option B)', (
    tester,
  ) async {
    String? selectedAction;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              selectedAction = await showDialog<String>(
                context: context,
                builder: (context) =>
                    const DeleteProjectDialog(projectName: 'My Project'),
              );
            },
            child: const Text('Open Dialog'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    expect(find.text('Delete "My Project"?'), findsOneWidget);
    expect(find.text('Keep tasks (Option B)'), findsOneWidget);
    expect(find.text('Delete tasks (Option A)'), findsOneWidget);

    // Tap Delete button directly -> should return 'keep'
    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Project'));
    await tester.pumpAndSettle();

    expect(selectedAction, 'keep');
  });

  testWidgets('DeleteProjectDialog allows choosing Option A (delete tasks)', (
    tester,
  ) async {
    String? selectedAction;

    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => ElevatedButton(
            onPressed: () async {
              selectedAction = await showDialog<String>(
                context: context,
                builder: (context) =>
                    const DeleteProjectDialog(projectName: 'My Project'),
              );
            },
            child: const Text('Open Dialog'),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open Dialog'));
    await tester.pumpAndSettle();

    // Select Option A
    await tester.tap(find.text('Delete tasks (Option A)'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ElevatedButton, 'Delete Project'));
    await tester.pumpAndSettle();

    expect(selectedAction, 'delete');
  });
}
