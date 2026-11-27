import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/storage/local_cache_service.dart';
import 'package:mobile/core/storage/secure_storage_service.dart';
import 'package:mobile/core/utils/app_logger.dart';
import 'package:mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mobile/features/auth/domain/entities/user_entity.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl({
    required this.remoteDataSource,
    required this.tokenStorage,
    this.localCacheService,
  });

  final AuthRemoteDataSource remoteDataSource;
  final TokenStorage tokenStorage;
  final LocalCacheService? localCacheService;

  @override
  Future<UserEntity> login({
    required String email,
    required String password,
  }) async {
    final response = await remoteDataSource.login(
      email: email,
      password: password,
    );
    if (response.token.isNotEmpty) {
      await tokenStorage.saveToken(response.token);
    }
    return response.user.toEntity();
  }

  @override
  Future<UserEntity> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await remoteDataSource.register(
      firstName: firstName,
      lastName: lastName,
      email: email,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    if (response.token.isNotEmpty) {
      await tokenStorage.saveToken(response.token);
    }
    return response.user.toEntity();
  }

  @override
  Future<UserEntity> getMe() async {
    final userDto = await remoteDataSource.getMe();
    return userDto.toEntity();
  }

  @override
  Future<UserEntity> updateProfile({required String name}) async {
    final userDto = await remoteDataSource.updateProfile(name: name);
    return userDto.toEntity();
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await remoteDataSource.changePassword(
      currentPassword: currentPassword,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
  }

  @override
  Future<void> logout() async {
    try {
      await remoteDataSource.logout();
    } catch (e) {
      // Even if network or server revocation fails, local session must always be cleared
      AppLogger.warning(
        'Remote logout failed, clearing local credentials anyway: $e',
      );
    } finally {
      await tokenStorage.deleteToken();
      await localCacheService?.clearAll();
    }
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    await remoteDataSource.forgotPassword(email: email);
  }

  @override
  Future<bool> isAuthenticated() async {
    try {
      return await tokenStorage.hasToken();
    } on CacheException {
      return false;
    }
  }
}
