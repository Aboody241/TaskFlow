import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/features/auth/data/models/auth_response_dto.dart';
import 'package:mobile/features/auth/data/models/user_dto.dart';

void main() {
  group('UserDto & AuthResponseDto', () {
    test('UserDto parses JSON correctly and converts to UserEntity', () {
      final json = {
        'id': 'uuid-1234',
        'name': 'Abdullah',
        'email': 'user@example.com',
      };

      final dto = UserDto.fromJson(json);
      expect(dto.id, 'uuid-1234');
      expect(dto.name, 'Abdullah');
      expect(dto.email, 'user@example.com');

      final entity = dto.toEntity();
      expect(entity.id, 'uuid-1234');
      expect(entity.name, 'Abdullah');
      expect(entity.email, 'user@example.com');
    });

    test(
      'UserDto gracefully ignores extra server fields and handles missing fields',
      () {
        final jsonWithExtras = {
          'id': 'uuid-5678',
          'name': 'Sarah',
          'email': 'sarah@example.com',
          'email_verified_at': '2026-01-01T00:00:00Z',
          'avatar_url': 'https://example.com/avatar.png',
          'role': 'admin',
        };

        final dto = UserDto.fromJson(jsonWithExtras);
        expect(dto.id, 'uuid-5678');
        expect(dto.name, 'Sarah');
        expect(dto.email, 'sarah@example.com');

        final minimal = UserDto.fromJson({});
        expect(minimal.id, '');
        expect(minimal.name, '');
        expect(minimal.email, '');

        final json = dto.toJson();
        expect(json['id'], 'uuid-5678');
        expect(json['name'], 'Sarah');
        expect(json['email'], 'sarah@example.com');
        // first_name/last_name are included in the payload
        expect(json.containsKey('first_name'), isTrue);
        expect(json.containsKey('last_name'), isTrue);
      },
    );

    test('AuthResponseDto parses envelope correctly', () {
      final json = {
        'success': true,
        'message': 'Authenticated successfully',
        'data': {
          'user': {
            'id': 'uuid-1234',
            'name': 'Abdullah',
            'email': 'user@example.com',
          },
          'token': 'sanctum-plain-text-token',
        },
      };

      final dto = AuthResponseDto.fromJson(json);
      expect(dto.token, 'sanctum-plain-text-token');
      expect(dto.user.name, 'Abdullah');
      expect(dto.user.email, 'user@example.com');
    });
  });
}
