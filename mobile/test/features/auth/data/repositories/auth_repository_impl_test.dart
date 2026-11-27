import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/storage/local_cache_service.dart';
import 'package:mobile/core/storage/secure_storage_service.dart';
import 'package:mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mobile/features/auth/data/models/auth_response_dto.dart';
import 'package:mobile/features/auth/data/models/user_dto.dart';
import 'package:mobile/features/auth/data/repositories/auth_repository_impl.dart';

class MockAuthRemoteDataSource extends Mock implements AuthRemoteDataSource {}

class MockTokenStorage extends Mock implements TokenStorage {}

class MockLocalCacheService extends Mock implements LocalCacheService {}

void main() {
  late MockAuthRemoteDataSource mockRemoteDataSource;
  late MockTokenStorage mockTokenStorage;
  late MockLocalCacheService mockLocalCacheService;
  late AuthRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockAuthRemoteDataSource();
    mockTokenStorage = MockTokenStorage();
    mockLocalCacheService = MockLocalCacheService();
    repository = AuthRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      tokenStorage: mockTokenStorage,
      localCacheService: mockLocalCacheService,
    );
  });

  const testUserDto = UserDto(
    id: 'user-1',
    firstName: 'Abdullah',
    lastName: '',
    name: 'Abdullah',
    email: 'user@example.com',
  );

  const testAuthResponse = AuthResponseDto(
    user: testUserDto,
    token: 'test-sanctum-token',
  );

  group('AuthRepositoryImpl', () {
    test('login saves token and returns UserEntity', () async {
      when(
        () => mockRemoteDataSource.login(
          email: 'user@example.com',
          password: 'password123',
        ),
      ).thenAnswer((_) async => testAuthResponse);

      when(
        () => mockTokenStorage.saveToken('test-sanctum-token'),
      ).thenAnswer((_) async {});

      final result = await repository.login(
        email: 'user@example.com',
        password: 'password123',
      );

      expect(result.id, 'user-1');
      verify(() => mockTokenStorage.saveToken('test-sanctum-token')).called(1);
    });

    test('register saves token and returns UserEntity', () async {
      when(
        () => mockRemoteDataSource.register(
          firstName: 'Abdullah',
          lastName: '',
          email: 'user@example.com',
          password: 'password123',
          passwordConfirmation: 'password123',
        ),
      ).thenAnswer((_) async => testAuthResponse);

      when(
        () => mockTokenStorage.saveToken('test-sanctum-token'),
      ).thenAnswer((_) async {});

      final result = await repository.register(
        firstName: 'Abdullah',
        lastName: '',
        email: 'user@example.com',
        password: 'password123',
        passwordConfirmation: 'password123',
      );

      expect(result.id, 'user-1');
      verify(() => mockTokenStorage.saveToken('test-sanctum-token')).called(1);
    });

    test(
      'logout clears secure token and invalidates local cache even if remote call throws',
      () async {
        when(
          () => mockRemoteDataSource.logout(),
        ).thenThrow(Exception('Network error'));
        when(() => mockTokenStorage.deleteToken()).thenAnswer((_) async {});
        when(() => mockLocalCacheService.clearAll()).thenAnswer((_) async {});

        await repository.logout();

        verify(() => mockTokenStorage.deleteToken()).called(1);
        verify(() => mockLocalCacheService.clearAll()).called(1);
      },
    );

    test('getMe returns UserEntity', () async {
      when(
        () => mockRemoteDataSource.getMe(),
      ).thenAnswer((_) async => testUserDto);

      final result = await repository.getMe();

      expect(result.id, 'user-1');
      verify(() => mockRemoteDataSource.getMe()).called(1);
    });

    test(
      'updateProfile delegates to remote data source and returns entity',
      () async {
        const updatedDto = UserDto(
          id: 'user-1',
          firstName: 'Updated',
          lastName: 'Name',
          name: 'Updated Name',
          email: 'user@example.com',
        );
        when(
          () => mockRemoteDataSource.updateProfile(name: 'Updated Name'),
        ).thenAnswer((_) async => updatedDto);

        final result = await repository.updateProfile(name: 'Updated Name');

        expect(result.name, 'Updated Name');
        verify(
          () => mockRemoteDataSource.updateProfile(name: 'Updated Name'),
        ).called(1);
      },
    );

    test('changePassword delegates to remote data source', () async {
      when(
        () => mockRemoteDataSource.changePassword(
          currentPassword: 'old-password',
          password: 'new-password123',
          passwordConfirmation: 'new-password123',
        ),
      ).thenAnswer((_) async {});

      await repository.changePassword(
        currentPassword: 'old-password',
        password: 'new-password123',
        passwordConfirmation: 'new-password123',
      );

      verify(
        () => mockRemoteDataSource.changePassword(
          currentPassword: 'old-password',
          password: 'new-password123',
          passwordConfirmation: 'new-password123',
        ),
      ).called(1);
    });

    test('isAuthenticated delegates to token storage', () async {
      when(() => mockTokenStorage.hasToken()).thenAnswer((_) async => true);

      final result = await repository.isAuthenticated();

      expect(result, isTrue);
      verify(() => mockTokenStorage.hasToken()).called(1);
    });
  });
}
