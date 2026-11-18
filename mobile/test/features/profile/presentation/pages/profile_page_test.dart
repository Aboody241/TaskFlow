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
    testWidgets(
      'renders profile header, contact, account and settings sections',
      (tester) async {
        when(
          () => mockAuthCubit.state,
        ).thenReturn(const Authenticated(testUser));
        when(
          () => mockAuthCubit.stream,
        ).thenAnswer((_) => const Stream.empty());

        await tester.pumpWidget(buildTestableWidget());
        await tester.pumpAndSettle();

        // Header
        expect(find.text('My Profile'), findsOneWidget);
        expect(find.text('Tonald Drump'), findsOneWidget);
        expect(find.text('Junior Full Stack Developer'), findsOneWidget);

        // Contact
        expect(find.text('CONTACT'), findsOneWidget);
        expect(find.text('tonald@gmail.com'), findsOneWidget);
        expect(find.text('Taman Anggrek'), findsOneWidget);

        // Account
        expect(find.text('ACCOUNT'), findsOneWidget);
        expect(find.text('Personal Data'), findsOneWidget);
        expect(find.text('Office Assets'), findsOneWidget);
        expect(find.text('Payroll & Tax'), findsOneWidget);

        // Settings
        expect(find.text('SETTINGS'), findsOneWidget);
        expect(find.text('Change Password'), findsOneWidget);
        expect(find.text('Dark Mode'), findsOneWidget);
        expect(find.text('FAQ and Help'), findsOneWidget);
        expect(find.text('Logout'), findsOneWidget);
      },
    );

    testWidgets('tapping Logout triggers confirmation and calls logout', (
      tester,
    ) async {
      when(() => mockAuthCubit.state).thenReturn(const Authenticated(testUser));
      when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());
      when(() => mockAuthCubit.logout()).thenAnswer((_) async {});

      await tester.pumpWidget(buildTestableWidget());
      await tester.pumpAndSettle();

      // Scroll down to Logout and tap
      await tester.drag(find.byType(ListView), const Offset(0, -600));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Logout'));
      await tester.pumpAndSettle();

      expect(find.text('Log Out'), findsWidgets);
      expect(find.text('Are you sure you want to log out?'), findsOneWidget);

      // Tap confirmation
      await tester.tap(find.widgetWithText(TextButton, 'Log Out'));
      await tester.pumpAndSettle();

      verify(() => mockAuthCubit.logout()).called(1);
    });
  });
}
