import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('creates default configuration with platform fallback', () {
      final config = AppConfig.fromEnvironment();
      expect(config.apiBaseUrl, isNotEmpty);
      expect(config.apiBaseUrl, contains('/api/v1'));
      expect(config.connectTimeout, const Duration(seconds: 15));
      expect(config.receiveTimeout, const Duration(seconds: 15));
    });

    test('accepts custom parameters', () {
      const config = AppConfig(
        apiBaseUrl: 'https://api.example.com/api/v1',
        connectTimeout: Duration(seconds: 5),
        receiveTimeout: Duration(seconds: 10),
      );

      expect(config.apiBaseUrl, 'https://api.example.com/api/v1');
      expect(config.connectTimeout, const Duration(seconds: 5));
      expect(config.receiveTimeout, const Duration(seconds: 10));
    });
  });
}

