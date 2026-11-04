import 'package:mobile/features/auth/data/models/user_dto.dart';

/// Data Transfer Object for register and login success response envelope.
class AuthResponseDto {
  const AuthResponseDto({required this.user, required this.token});

  final UserDto user;
  final String token;

  factory AuthResponseDto.fromJson(Map<String, dynamic> json) {
    final data = json['data'] as Map<String, dynamic>? ?? json;
    final userMap = data['user'] as Map<String, dynamic>? ?? {};
    final token = data['token'] as String? ?? '';

    return AuthResponseDto(user: UserDto.fromJson(userMap), token: token);
  }
}
