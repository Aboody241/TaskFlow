import 'package:equatable/equatable.dart';

/// Domain representation of an authenticated user.
class UserEntity extends Equatable {
  const UserEntity({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.email,
  });

  final String id;
  final String firstName;
  final String lastName;
  final String name;
  final String email;

  UserEntity copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? name,
    String? email,
  }) {
    return UserEntity(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }

  @override
  List<Object?> get props => [id, firstName, lastName, name, email];
}
