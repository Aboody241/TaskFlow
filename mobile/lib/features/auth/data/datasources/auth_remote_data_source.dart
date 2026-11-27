import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/network/api_endpoints.dart';
import 'package:mobile/features/auth/data/models/auth_response_dto.dart';
import 'package:mobile/features/auth/data/models/user_dto.dart';

abstract class AuthRemoteDataSource {
  Future<AuthResponseDto> login({
    required String email,
    required String password,
  });

  Future<AuthResponseDto> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  });

  Future<UserDto> getMe();

  Future<UserDto> updateProfile({required String name});

  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  });

  Future<void> logout();

  Future<void> forgotPassword({required String email});
}

class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  const AuthRemoteDataSourceImpl({required this.client});

  final ApiClient client;

  @override
  Future<AuthResponseDto> login({
    required String email,
    required String password,
  }) async {
    final response = await client.send(
      (dio) => dio.post(
        ApiEndpoints.login,
        data: {'email': email, 'password': password},
      ),
    );

    return AuthResponseDto.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<AuthResponseDto> register({
    required String firstName,
    required String lastName,
    required String email,
    required String password,
    required String passwordConfirmation,
  }) async {
    final response = await client.send(
      (dio) => dio.post(
        ApiEndpoints.register,
        data: {
          'first_name': firstName,
          'last_name': lastName,
          'email': email,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      ),
    );

    return AuthResponseDto.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<UserDto> getMe() async {
    final response = await client.send((dio) => dio.get(ApiEndpoints.me));

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    final userJson = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : data;
    return UserDto.fromJson(userJson);
  }

  @override
  Future<UserDto> updateProfile({required String name}) async {
    final response = await client.send(
      (dio) => dio.patch(ApiEndpoints.me, data: {'name': name}),
    );

    final data =
        (response.data as Map<String, dynamic>)['data'] as Map<String, dynamic>;
    final userJson = data['user'] is Map<String, dynamic>
        ? data['user'] as Map<String, dynamic>
        : data;
    return UserDto.fromJson(userJson);
  }

  @override
  Future<void> changePassword({
    required String currentPassword,
    required String password,
    required String passwordConfirmation,
  }) async {
    await client.send(
      (dio) => dio.post(
        ApiEndpoints.changePassword,
        data: {
          'current_password': currentPassword,
          'password': password,
          'password_confirmation': passwordConfirmation,
        },
      ),
    );
  }

  @override
  Future<void> logout() async {
    await client.send((dio) => dio.post(ApiEndpoints.logout));
  }

  @override
  Future<void> forgotPassword({required String email}) async {
    await client.send(
      (dio) => dio.post(ApiEndpoints.forgotPassword, data: {'email': email}),
    );
  }
}
