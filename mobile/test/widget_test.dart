import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/main.dart';

void main() {
  testWidgets('TaskFlowApp smoke test launches login screen by default', (
    WidgetTester tester,
  ) async {
    final router = createAppRouter();
    await tester.pumpWidget(TaskFlowApp(router: router));
    await tester.pumpAndSettle();

    expect(find.text('Welcome to TaskFlow'), findsOneWidget);
    expect(find.text('Sign In (Demo / Foundation)'), findsOneWidget);
  });

  testWidgets('TaskFlowApp shell navigation renders navigation destinations', (
    WidgetTester tester,
  ) async {
    final router = createAppRouter(initialLocation: AppRoutes.dashboard);
    await tester.pumpWidget(TaskFlowApp(router: router));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Projects'), findsOneWidget);
    expect(find.text('Tasks'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);

    // Tap on Projects destination
    await tester.tap(find.text('Projects'));
    await tester.pumpAndSettle();
    expect(
      find.text('Organize tasks into structured projects.'),
      findsOneWidget,
    );

    // Tap on Tasks destination
    await tester.tap(find.text('Tasks'));
    await tester.pumpAndSettle();
    expect(find.text('Manage daily priorities and deadlines.'), findsOneWidget);

    // Tap on Profile destination
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('User Settings'), findsOneWidget);
  });
}
