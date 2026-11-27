import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/auth/presentation/pages/register_page.dart';
import 'package:mobile/features/auth/presentation/widgets/widgets.dart';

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
    testWidgets('renders all sign up fields, logo, terms and buttons', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());

      await tester.pumpWidget(buildTestWidget());

      // Form inputs — email, phone, firstName, lastName, password, confirmPassword + companyId removed
      expect(find.byType(TextFormField), findsAtLeast(4));
      expect(find.text('Enter Your Email'), findsOneWidget);
      expect(find.text('My Password'), findsOneWidget);
      expect(find.text('Confirm My Password'), findsOneWidget);

      // Terms agreement
      expect(find.byType(TermsAgreementCheckbox), findsOneWidget);
      expect(find.textContaining('terms & conditions'), findsOneWidget);
      expect(find.textContaining('privacy policy'), findsOneWidget);

      // Submit button and footer
      expect(find.text('Sign Up'), findsOneWidget);
      expect(find.text('Already have an account?'), findsOneWidget);
      expect(find.text('Sign in here'), findsOneWidget);
    });

    testWidgets('shows validation errors when passwords do not match', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());

      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(
        find.byKey(const Key('register_email_input')),
        'user@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_input')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_confirmation_input')),
        'differentpassword',
      );

      // Accept terms
      await tester.ensureVisible(
        find.byKey(const Key('register_terms_checkbox')),
      );
      await tester.tap(find.byKey(const Key('register_terms_checkbox')));
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const Key('register_submit_button')),
      );
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pump();

      expect(find.text('Passwords do not match'), findsOneWidget);
    });

    testWidgets('shows snackbar if terms are not accepted', (tester) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());

      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(
        find.byKey(const Key('register_first_name_input')),
        'John',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name_input')),
        'Doe',
      );
      await tester.enterText(
        find.byKey(const Key('register_email_input')),
        'user@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_input')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_confirmation_input')),
        'password123',
      );

      await tester.ensureVisible(
        find.byKey(const Key('register_submit_button')),
      );
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pump();

      expect(
        find.text(
          'Please agree with the terms & conditions and privacy policy',
        ),
        findsOneWidget,
      );
    });

    testWidgets('triggers register on AuthCubit when form is valid', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());
      when(
        () => mockAuthCubit.register(
          firstName: any(named: 'firstName'),
          lastName: any(named: 'lastName'),
          email: 'user@example.com',
          password: 'password123',
          passwordConfirmation: 'password123',
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(
        find.byKey(const Key('register_first_name_input')),
        'John',
      );
      await tester.enterText(
        find.byKey(const Key('register_last_name_input')),
        'Doe',
      );
      await tester.enterText(
        find.byKey(const Key('register_email_input')),
        'user@example.com',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_input')),
        'password123',
      );
      await tester.enterText(
        find.byKey(const Key('register_password_confirmation_input')),
        'password123',
      );

      // Agree to terms
      await tester.ensureVisible(
        find.byKey(const Key('register_terms_checkbox')),
      );
      await tester.tap(find.byKey(const Key('register_terms_checkbox')));
      await tester.pump();

      await tester.ensureVisible(
        find.byKey(const Key('register_submit_button')),
      );
      await tester.tap(find.byKey(const Key('register_submit_button')));
      await tester.pump();

      verify(
        () => mockAuthCubit.register(
          firstName: any(named: 'firstName'),
          lastName: any(named: 'lastName'),
          email: 'user@example.com',
          password: 'password123',
          passwordConfirmation: 'password123',
        ),
      ).called(1);
    });
  });
}
