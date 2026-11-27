import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_state.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit({required this.repository}) : super(const AuthInitial());

  final AuthRepository repository;

  /// Check whether an existing session is saved and still valid against `/auth/me`.
  Future<void> checkAuthStatus() async {
    emit(const AuthLoading());
    try {
      final hasToken = await repository.isAuthenticated();
      if (!hasToken) {
        emit(const Unauthenticated());
        return;
      }

      final user = await repository.getMe();
      emit(Authenticated(user));
    } on AuthException {
      await repository.logout();
      emit(const Unauthenticated());
    } on AppException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Failed to restore session: ${e.toString()}'));
    }
  }

  /// Login with email and password.
  Future<void> login({required String email, required String password}) async {
    emit(const AuthLoading());
    try {
      final user = await repository.login(email: email, password: password);
      emit(Authenticated(user));
    } on ValidationException catch (e) {
      emit(AuthError(e.message, fieldErrors: e.fieldErrors));
    } on AppException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Login failed: ${e.toString()}'));
    }
  }

  /// Register a new account.
  Future<void> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    emit(const AuthLoading());
    try {
      final user = await repository.register(
        firstName: firstName,
        lastName: lastName,
        email: email,
        password: password,
        passwordConfirmation: passwordConfirmation,
      );
      emit(Authenticated(user));
    } on ValidationException catch (e) {
      emit(AuthError(e.message, fieldErrors: e.fieldErrors));
    } on AppException catch (e) {
      emit(AuthError(e.message));
    } catch (e) {
      emit(AuthError('Registration failed: ${e.toString()}'));
    }
  }

  /// Update current user display name on the server and refresh state.
  Future<void> updateDisplayName(String newName) async {
    final updatedUser = await repository.updateProfile(name: newName);
    if (state is Authenticated) {
      emit(Authenticated(updatedUser));
    }
  }

  /// Change the authenticated user's password on the server.
  Future<void> changePassword({
    required String currentPassword,
    required String newPassword,
    required String confirmPassword,
  }) async {
    await repository.changePassword(
      currentPassword: currentPassword,
      password: newPassword,
      passwordConfirmation: confirmPassword,
    );
  }

  /// Revoke credentials and log out.
  Future<void> logout() async {
    emit(const AuthLoading());
    try {
      await repository.logout();
    } finally {
      emit(const Unauthenticated());
    }
  }
}
