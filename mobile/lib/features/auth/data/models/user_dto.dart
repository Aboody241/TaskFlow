import 'package:mobile/features/auth/domain/entities/user_entity.dart';

/// Data Transfer Object for User payload from API.
class UserDto {
  const UserDto({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  factory UserDto.fromJson(Map<String, dynamic> json) {
    return UserDto(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'name': name, 'email': email};
  }

  UserEntity toEntity() {
    return UserEntity(id: id, name: name, email: email);
  }
}
