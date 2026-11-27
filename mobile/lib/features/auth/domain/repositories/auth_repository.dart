import 'package:mobile/features/auth/domain/entities/user_entity.dart';

/// Contract defining authentication operations.
abstract class AuthRepository {
  Future<UserEntity> login({required String email, required String password});

  Future<UserEntity> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  });

  Future<UserEntity> getMe();

  Future<UserEntity> updateProfile({required String name});

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  });

  Future<void> logout();

  Future<void> forgotPassword({required String email});

  Future<bool> isAuthenticated();
}
