import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/utils/app_logger.dart';

/// Contract for securely storing and retrieving authentication credentials.
abstract class TokenStorage {
  Future<String?> readToken();
  Future<void> saveToken(String token);
  Future<void> deleteToken();
  Future<bool> hasToken();
}

/// Implementation using [FlutterSecureStorage].
class SecureTokenStorage implements TokenStorage {
  SecureTokenStorage({FlutterSecureStorage? storage})
    : _storage =
          storage ??
          const FlutterSecureStorage(
            aOptions: AndroidOptions(resetOnError: true),
            iOptions: IOSOptions(
              accessibility: KeychainAccessibility.first_unlock,
            ),
          );

  final FlutterSecureStorage _storage;
  static const String _tokenKey = 'taskflow_sanctum_token';

  @override
  Future<String?> readToken() async {
    try {
      return await _storage.read(key: _tokenKey);
    } catch (e, st) {
      AppLogger.error('Failed to read secure token', error: e, stackTrace: st);
      throw const CacheException('Failed to read secure token.');
    }
  }

  @override
  Future<void> saveToken(String token) async {
    try {
      await _storage.write(key: _tokenKey, value: token);
    } catch (e, st) {
      AppLogger.error('Failed to write secure token', error: e, stackTrace: st);
      throw const CacheException('Failed to write secure token.');
    }
  }

  @override
  Future<void> deleteToken() async {
    try {
      await _storage.delete(key: _tokenKey);
    } catch (e, st) {
      AppLogger.error(
        'Failed to delete secure token',
        error: e,
        stackTrace: st,
      );
      throw const CacheException('Failed to delete secure token.');
    }
  }

  @override
  Future<bool> hasToken() async {
    final token = await readToken();
    return token != null && token.isNotEmpty;
  }
}
