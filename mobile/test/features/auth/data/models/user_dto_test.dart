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
