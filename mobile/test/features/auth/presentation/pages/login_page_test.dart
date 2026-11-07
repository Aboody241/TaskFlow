import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/auth/presentation/pages/login_page.dart';

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

void main() {
  late MockAuthCubit mockAuthCubit;

  setUp(() {
    mockAuthCubit = MockAuthCubit();
  });

  Widget buildTestWidget() {
    return MaterialApp(
      home: BlocProvider<AuthCubit>.value(
        value: mockAuthCubit,
        child: const LoginPage(),
      ),
    );
  }

  group('LoginPage Widget Tests', () {
    testWidgets('renders all login fields, titles and buttons', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Sign In'), findsNWidgets(2)); // Header + Button
      expect(find.text('Sign in to my account'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(2));
      expect(find.text('My Email'), findsOneWidget);
      expect(find.text('My Password'), findsOneWidget);
      expect(find.text('Remember Me'), findsOneWidget);
      expect(find.text('Forgot Password'), findsOneWidget);
      expect(find.text('Sign in With Employee ID'), findsOneWidget);
      expect(find.text('Sign in With Phone'), findsOneWidget);
      expect(find.text('Sign Up Here'), findsOneWidget);
    });

    testWidgets('shows validation errors when submitting empty form', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());

      await tester.pumpWidget(buildTestWidget());
      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      expect(find.text('Email is required'), findsOneWidget);
      expect(find.text('Password is required'), findsOneWidget);
    });

    testWidgets('triggers login on AuthCubit when form is valid', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());
      when(
        () => mockAuthCubit.login(
          email: 'user@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(
        find.byKey(const Key('login_email_input')),
        'user@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('login_password_input')),
        'password123',
      );

      await tester.tap(find.byKey(const Key('login_submit_button')));
      await tester.pump();

      verify(
        () => mockAuthCubit.login(
          email: 'user@example.com',
          password: 'password123',
        ),
      ).called(1);
    });

    testWidgets('toggles remember me checkbox state', (tester) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());

      await tester.pumpWidget(buildTestWidget());

      // Initial state is checked
      expect(find.byIcon(Icons.check), findsOneWidget);

      await tester.tap(find.byKey(const Key('login_remember_me')));
      await tester.pump();

      // Now unchecked
      expect(find.byIcon(Icons.check), findsNothing);
    });
  });
}
