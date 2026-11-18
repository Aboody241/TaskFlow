import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/pages/forgot_password_page.dart';
import 'package:mobile/features/auth/presentation/widgets/widgets.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthRepository = MockAuthRepository();
  });

  Widget buildTestWidget() {
    return MaterialApp(
      home: ForgotPasswordPage(
        authRepository: mockAuthRepository,
      ),
    );
  }

  group('ForgotPasswordPage Widget Tests', () {
    testWidgets('renders all widgets, lock badge, inputs and buttons', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      // Lock badge with lockicon.svg
      expect(find.byType(AuthLockBadge), findsOneWidget);

      // Header and subtitle
      expect(find.text('Forgot Password'), findsOneWidget);
      expect(
        find.text(
          'A verification code will be sent to your email to reset your password.',
        ),
        findsOneWidget,
      );

      // Email field and hint
      expect(find.byType(TextFormField), findsOneWidget);
      expect(find.text('My email'), findsOneWidget);

      // Button
      expect(find.text('Send Verification Code'), findsOneWidget);
    });

    testWidgets('shows validation errors when submitting invalid email', (
      tester,
    ) async {
      await tester.pumpWidget(buildTestWidget());

      // Empty submission
      await tester.tap(find.byKey(const Key('forgot_password_submit_button')));
      await tester.pump();
      expect(find.text('Email is required'), findsOneWidget);

      // Invalid email submission
      await tester.enterText(
        find.byKey(const Key('forgot_password_email_input')),
        'invalidemail',
      );
      await tester.tap(find.byKey(const Key('forgot_password_submit_button')));
      await tester.pump();
      expect(find.text('Please enter a valid email address'), findsOneWidget);
    });

    testWidgets(
      'submits valid email to authRepository and displays success message',
      (tester) async {
        when(
          () => mockAuthRepository.forgotPassword(
            email: 'user@example.com',
          ),
        ).thenAnswer((_) async {});

        await tester.pumpWidget(buildTestWidget());

        await tester.enterText(
          find.byKey(const Key('forgot_password_email_input')),
          'user@example.com',
        );

        await tester.tap(
          find.byKey(const Key('forgot_password_submit_button')),
        );
        await tester.pump();

        verify(
          () => mockAuthRepository.forgotPassword(
            email: 'user@example.com',
          ),
        ).called(1);

        expect(find.byType(SnackBar), findsOneWidget);
        expect(
          find.text('A verification code has been sent to your email.'),
          findsOneWidget,
        );
      },
    );

    testWidgets('displays error message when repository throws AppException', (
      tester,
    ) async {
      when(
        () => mockAuthRepository.forgotPassword(
          email: 'unknown@example.com',
        ),
      ).thenThrow(const NotFoundException('User not found'));

      await tester.pumpWidget(buildTestWidget());

      await tester.enterText(
        find.byKey(const Key('forgot_password_email_input')),
        'unknown@example.com',
      );

      await tester.tap(
        find.byKey(const Key('forgot_password_submit_button')),
      );
      await tester.pump();

      expect(find.text('User not found'), findsWidgets);
    });
  });
}

