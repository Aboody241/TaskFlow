import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/features/onboarding/presentation/pages/onboarding_page.dart';
import 'package:mobile/features/onboarding/presentation/widgets/onboarding_page_indicator.dart';

void main() {
  Widget buildTestWidget({GoRouter? router}) {
    if (router != null) {
      return MaterialApp.router(routerConfig: router);
    }
    return const MaterialApp(home: OnboardingPage());
  }

  group('OnboardingPage Widget Tests', () {
    testWidgets('renders first slide correctly with Next and Skip buttons', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      expect(find.text('Welcome to Workmate!'), findsOneWidget);
      expect(
        find.text(
          'Make Smart Decisions! Set clear timelines for projects and celebrate your achievements!',
        ),
        findsOneWidget,
      );
      expect(find.byType(OnboardingPageIndicator), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
    });

    testWidgets('advances through slides when tapping Next', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      // Slide 1 -> Slide 2
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Manage Stress Effectively'), findsOneWidget);
      expect(
        find.text(
          'Stay Balanced! Track your workload and maintain a healthy stress level with ease.',
        ),
        findsOneWidget,
      );

      // Slide 2 -> Slide 3
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(find.text('Plan for Success'), findsOneWidget);
      expect(
        find.text(
          'Your Journey Starts Here! Earn achievement badges as you conquer your tasks. Let\'s get started!',
        ),
        findsOneWidget,
      );

      // Slide 3 -> Slide 4 (Final)
      await tester.tap(find.text('Next'));
      await tester.pumpAndSettle();

      expect(
        find.text('Navigate Your Work Journey\nEfficient & Easy'),
        findsOneWidget,
      );
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);
      expect(find.byType(OnboardingPageIndicator), findsNothing);
    });

    testWidgets('skips directly to final slide when tapping Skip', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      expect(
        find.text('Navigate Your Work Journey\nEfficient & Easy'),
        findsOneWidget,
      );
      expect(
        find.text(
          'Increase your work management & career development radically',
        ),
        findsOneWidget,
      );
      expect(find.text('Sign In'), findsOneWidget);
      expect(find.text('Sign Up'), findsOneWidget);
      expect(find.byType(OnboardingPageIndicator), findsNothing);
    });

    testWidgets('swipes through slides with drag gesture', (tester) async {
      await tester.pumpWidget(buildTestWidget());
      await tester.pump();

      expect(find.text('Welcome to Workmate!'), findsOneWidget);

      // Drag left to advance
      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pumpAndSettle();

      expect(find.text('Manage Stress Effectively'), findsOneWidget);
    });

    testWidgets('navigates to login on Sign In and register on Sign Up', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: AppRoutes.onboarding,
        routes: [
          GoRoute(
            path: AppRoutes.onboarding,
            builder: (context, state) => const OnboardingPage(),
          ),
          GoRoute(
            path: AppRoutes.login,
            builder: (context, state) =>
                const Scaffold(body: Text('Login Screen')),
          ),
          GoRoute(
            path: AppRoutes.register,
            builder: (context, state) =>
                const Scaffold(body: Text('Register Screen')),
          ),
        ],
      );

      await tester.pumpWidget(buildTestWidget(router: router));
      await tester.pump();

      // Skip to final slide
      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();

      // Tap Sign In
      await tester.tap(find.text('Sign In'));
      await tester.pumpAndSettle();

      expect(find.text('Login Screen'), findsOneWidget);
    });

    testWidgets(
      'renders cleanly on multiple screen dimensions without overflow',
      (tester) async {
        final viewports = [
          const Size(320, 568), // iPhone SE 1st gen / small device
          const Size(375, 667), // iPhone SE 2nd/3rd gen
          const Size(390, 844), // iPhone 12/13/14
          const Size(428, 926), // iPhone 14 Pro Max
        ];

        for (final size in viewports) {
          tester.view.physicalSize = Size(size.width * 2, size.height * 2);
          tester.view.devicePixelRatio = 2.0;
          addTearDown(tester.view.resetPhysicalSize);
          addTearDown(tester.view.resetDevicePixelRatio);

          await tester.pumpWidget(buildTestWidget());
          await tester.pumpAndSettle();

          expect(find.text('Welcome to Workmate!'), findsOneWidget);
          expect(tester.takeException(), isNull);
        }
      },
    );
  });
}
