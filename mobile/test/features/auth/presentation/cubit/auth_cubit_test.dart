import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';

class MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  late MockAuthRepository mockRepository;

  setUp(() {
    mockRepository = MockAuthRepository();
  });

  const testUser = UserEntity(
    id: 'user-1',
    firstName: 'Abdullah',
    lastName: '',
    name: 'Abdullah',
    email: 'user@example.com',
  );

  group('AuthCubit', () {
    test('initial state is AuthInitial', () {
      expect(AuthCubit(repository: mockRepository).state, const AuthInitial());
    });

    blocTest<AuthCubit, AuthState>(
      'checkAuthStatus emits [AuthLoading, Unauthenticated] when hasToken is false',
      build: () {
        when(
          () => mockRepository.isAuthenticated(),
        ).thenAnswer((_) async => false);
        return AuthCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.checkAuthStatus(),
      expect: () => [const AuthLoading(), const Unauthenticated()],
    );

    blocTest<AuthCubit, AuthState>(
      'checkAuthStatus emits [AuthLoading, Authenticated] when hasToken is true and getMe succeeds',
      build: () {
        when(
          () => mockRepository.isAuthenticated(),
        ).thenAnswer((_) async => true);
        when(() => mockRepository.getMe()).thenAnswer((_) async => testUser);
        return AuthCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.checkAuthStatus(),
      expect: () => [const AuthLoading(), const Authenticated(testUser)],
    );

    blocTest<AuthCubit, AuthState>(
      'checkAuthStatus emits [AuthLoading, Unauthenticated] and calls logout on AuthException',
      build: () {
        when(
          () => mockRepository.isAuthenticated(),
        ).thenAnswer((_) async => true);
        when(
          () => mockRepository.getMe(),
        ).thenThrow(const AuthException('Token expired'));
        when(() => mockRepository.logout()).thenAnswer((_) async {});
        return AuthCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.checkAuthStatus(),
      expect: () => [const AuthLoading(), const Unauthenticated()],
      verify: (_) {
        verify(() => mockRepository.logout()).called(1);
      },
    );

    blocTest<AuthCubit, AuthState>(
      'login emits [AuthLoading, Authenticated] on success',
      build: () {
        when(
          () => mockRepository.login(
            email: 'user@example.com',
            password: 'password123',
          ),
        ).thenAnswer((_) async => testUser);
        return AuthCubit(repository: mockRepository);
      },
      act: (cubit) =>
          cubit.login(email: 'user@example.com', password: 'password123'),
      expect: () => [const AuthLoading(), const Authenticated(testUser)],
    );

    blocTest<AuthCubit, AuthState>(
      'login emits [AuthLoading, AuthError] with fieldErrors on ValidationException',
      build: () {
        when(
          () => mockRepository.login(email: 'invalid', password: '123'),
        ).thenThrow(
          const ValidationException(
            'Invalid username or password',
            fieldErrors: {
              'email': ['The email field must be a valid email address.'],
            },
          ),
        );
        return AuthCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.login(email: 'invalid', password: '123'),
      expect: () => [
        const AuthLoading(),
        const AuthError(
          'Invalid username or password',
          fieldErrors: {
            'email': ['The email field must be a valid email address.'],
          },
        ),
      ],
    );

    blocTest<AuthCubit, AuthState>(
      'register emits [AuthLoading, Authenticated] on success',
      build: () {
        when(
          () => mockRepository.register(
            firstName: 'Abdullah',
            lastName: '',
            email: 'user@example.com',
            password: 'password123',
            passwordConfirmation: 'password123',
          ),
        ).thenAnswer((_) async => testUser);
        return AuthCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.register(
        firstName: 'Abdullah',
        lastName: '',
        email: 'user@example.com',
        password: 'password123',
        passwordConfirmation: 'password123',
      ),
      expect: () => [const AuthLoading(), const Authenticated(testUser)],
    );

    blocTest<AuthCubit, AuthState>(
      'logout emits [AuthLoading, Unauthenticated]',
      build: () {
        when(() => mockRepository.logout()).thenAnswer((_) async {});
        return AuthCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.logout(),
      expect: () => [const AuthLoading(), const Unauthenticated()],
    );

    blocTest<AuthCubit, AuthState>(
      'updateDisplayName updates user via repository and emits Authenticated',
      seed: () => const Authenticated(testUser),
      build: () {
        when(
          () => mockRepository.updateProfile(name: 'New Name'),
        ).thenAnswer((_) async => testUser.copyWith(name: 'New Name'));
        return AuthCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.updateDisplayName('New Name'),
      expect: () => [Authenticated(testUser.copyWith(name: 'New Name'))],
      verify: (_) {
        verify(() => mockRepository.updateProfile(name: 'New Name')).called(1);
      },
    );

    test('changePassword delegates to repository', () async {
      when(
        () => mockRepository.changePassword(
          currentPassword: 'old-password',
          password: 'new-password123',
          passwordConfirmation: 'new-password123',
        ),
      ).thenAnswer((_) async {});

      final cubit = AuthCubit(repository: mockRepository);
      await cubit.changePassword(
        currentPassword: 'old-password',
        newPassword: 'new-password123',
        confirmPassword: 'new-password123',
      );

      verify(
        () => mockRepository.changePassword(
          currentPassword: 'old-password',
          password: 'new-password123',
          passwordConfirmation: 'new-password123',
        ),
      ).called(1);
      await cubit.close();
    });
  });
}
