import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';
import 'package:mobile/main.dart';

class MockAuthCubit extends MockCubit<AuthState> implements AuthCubit {}

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthCubit mockAuthCubit;
  late MockAuthRepository mockAuthRepository;

  setUp(() {
    mockAuthCubit = MockAuthCubit();
    mockAuthRepository = MockAuthRepository();
  });

  const testUser = UserEntity(
    id: 'user-1',
    name: 'Abdullah',
    email: 'user@example.com',
  );

  testWidgets('Unauthenticated user is redirected to Login page', (
    WidgetTester tester,
  ) async {
    when(() => mockAuthCubit.state).thenReturn(const Unauthenticated());
    when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());

    final router = createAppRouter(
      authCubit: mockAuthCubit,
      authRepository: mockAuthRepository,
      initialLocation: AppRoutes.dashboard,
    );

    await tester.pumpWidget(
      TaskFlowApp(
        router: router,
        authCubit: mockAuthCubit,
        authRepository: mockAuthRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('TaskFlow'), findsOneWidget);
    expect(find.text('Sign In'), findsOneWidget);
  });

  testWidgets('Authenticated user reaches Dashboard and can navigate tabs', (
    WidgetTester tester,
  ) async {
    when(() => mockAuthCubit.state).thenReturn(const Authenticated(testUser));
    when(() => mockAuthCubit.stream).thenAnswer((_) => const Stream.empty());

    final router = createAppRouter(
      authCubit: mockAuthCubit,
      authRepository: mockAuthRepository,
      initialLocation: AppRoutes.dashboard,
    );

    await tester.pumpWidget(
      TaskFlowApp(
        router: router,
        authCubit: mockAuthCubit,
        authRepository: mockAuthRepository,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
    expect(find.text('Productivity Overview'), findsOneWidget);

    // Navigate to Profile tab
    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();

    expect(find.text('Abdullah'), findsOneWidget);
    expect(find.text('user@example.com'), findsOneWidget);
    expect(find.text('Log Out'), findsOneWidget);
  });
}
