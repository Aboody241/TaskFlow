import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/theme/theme_cubit.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/features/profile/presentation/pages/profile_page.dart';

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class MockThemeCubit extends MockCubit<ThemeMode> implements ThemeCubit {}

void main() {
  late MockAuthCubit mockAuthCubit;
  late MockThemeCubit mockThemeCubit;

  setUp(() {
    mockAuthCubit = MockAuthCubit();
    mockThemeCubit = MockThemeCubit();

    when(() => mockThemeCubit.state).thenReturn(ThemeMode.light);
    when(() => mockThemeCubit.stream).thenAnswer((_) => const Stream.empty());
  });

  const testUser = UserEntity(
    id: 'u-1',
    firstName: 'Tonald',
    lastName: 'Drump',
    name: 'Tonald Drump',
    email: 'tonald@gmail.com',
  );

  Widget buildTestableWidget() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: mockAuthCubit),
        BlocProvider<ThemeCubit>.value(value: mockThemeCubit),
      ],
      child: const MaterialApp(home: ProfilePage()),
    );
  }

  group('ProfilePage', () {
    testWidgets('renders profile header, account and settings sections', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Authenticated(testUser));
      when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      // Header
      expect(find.text('My Profile'), findsOneWidget);
      expect(find.text('Tonald Drump'), findsOneWidget);

      // Account
      expect(find.text('ACCOUNT'), findsOneWidget);
      expect(find.text('Personal Data'), findsOneWidget);
      expect(find.text('tonald@gmail.com'), findsOneWidget);

      // Settings
      expect(find.text('SETTINGS'), findsOneWidget);
      expect(find.text('Change Password'), findsOneWidget);
      expect(find.text('Dark Mode'), findsOneWidget);
      expect(find.text('FAQ and Help'), findsOneWidget);
      expect(find.text('Logout'), findsOneWidget);
    });

    testWidgets('tapping Personal Data allows editing display name', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Authenticated(testUser));
      when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => mockAuthCubit.updateDisplayName('Abdullah New'),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Personal Data'));
      await tester.pumpAndSettle();

      expect(
        find.text('View account information and edit display name'),
        findsOneWidget,
      );
      expect(find.text('Display Name'), findsOneWidget);

      // Change name and tap save
      await tester.enterText(find.byType(TextFormField).first, 'Abdullah New');
      await tester.tap(find.text('Save Changes'));
      await tester.pumpAndSettle();

      verify(() => mockAuthCubit.updateDisplayName('Abdullah New')).called(1);
    });

    testWidgets('tapping Change Password submits to AuthCubit', (tester) async {
      when(() => mockAuthCubit.state).thenReturn(const Authenticated(testUser));
      when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());
      when(
        () => mockAuthCubit.changePassword(
          currentPassword: 'old-password',
          newPassword: 'new-password123',
          confirmPassword: 'new-password123',
        ),
      ).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      await tester.tap(find.text('Change Password'));
      await tester.pumpAndSettle();

      final fields = find.byType(TextFormField);
      await tester.enterText(fields.at(0), 'old-password');
      await tester.enterText(fields.at(1), 'new-password123');
      await tester.enterText(fields.at(2), 'new-password123');

      await tester.tap(find.text('Update Password'));
      await tester.pumpAndSettle();

      verify(
        () => mockAuthCubit.changePassword(
          currentPassword: 'old-password',
          newPassword: 'new-password123',
          confirmPassword: 'new-password123',
        ),
      ).called(1);
      expect(find.text('Password updated successfully'), findsOneWidget);
    });

    testWidgets('tapping Logout triggers confirmation and calls logout', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Authenticated(testUser));
      when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => mockAuthCubit.logout()).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      // Scroll down to Logout and tap
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Log Out'), findsWidgets);
      expect(
        find.text('Are you sure you want to log out of TaskFlow?'),
        findsOneWidget,
      );

      // Tap confirmation
      await tester.tap(find.widgetWithText(ElevatedButton, 'Log Out'));
      await tester.pumpAndSettle();

      verify(() => mockAuthCubit.logout()).called(1);
    });
  });
}
