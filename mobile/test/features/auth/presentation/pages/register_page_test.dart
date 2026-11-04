import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/auth/presentation/pages/register_page.dart';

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
        child: const RegisterPage(),
      ),
    );
  }

  group('RegisterPage Widget Tests', () {
    testWidgets('renders register fields and checks password mismatch', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());

      await tester.pumpWidget(buildTestWidget());

      expect(find.text('Join TaskFlow'), findsOneWidget);
      expect(find.byType(TextFormField), findsNWidgets(4));

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Abdullah',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'user@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'password123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'differentpassword',
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('triggers register on AuthCubit when form is valid', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());
      when(
        () => mockAuthCubit.register(
          name: 'Abdullah',
          email: 'user@example.com',
          password: 'password123',
          passwordConfirmation: 'password123',
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(
        find.widgetWithText(TextFormField, 'Full Name'),
        'Abdullah',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Email Address'),
        'user@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Password'),
        'password123',
      );
      await tester.enterText(
        find.widgetWithText(TextFormField, 'Confirm Password'),
        'password123',
      );

      await tester.tap(find.widgetWithText(ElevatedButton, 'Create Account'));
      await tester.pump();

      verify(
        () => mockAuthCubit.register(
          name: 'Abdullah',
          email: 'user@example.com',
          password: 'password123',
          passwordConfirmation: 'password123',
        ),
      ).called(1);
    });
  });
}
