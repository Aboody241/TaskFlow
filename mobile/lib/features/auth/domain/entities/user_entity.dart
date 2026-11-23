import 'package:equatable/equatable.dart';

/// Domain representation of an authenticated user.
class UserEntity extends Equatable {
  const UserEntity({required this.id, required this.name, required this.email});

  final String id;
  final String name;
  final String email;

  UserEntity copyWith({String? id, String? name, String? email}) {
    return UserEntity(
      id: id ?? this.id,
      name: name ?? this.name,
      email: email ?? this.email,
    );
  }

  @override
  List<Object?> get props => [id, name, email];
}
