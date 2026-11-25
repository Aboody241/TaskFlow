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

    test('accepts custom parameters and environment flags', () {
      const config = AppConfig(
        apiBaseUrl: 'https://api.example.com/api/v1',
        environment: AppEnvironment.production,
        connectTimeout: Duration(seconds: 5),
        receiveTimeout: Duration(seconds: 10),
      );

      expect(config.apiBaseUrl, 'https://api.example.com/api/v1');
      expect(config.environment, AppEnvironment.production);
      expect(config.isProduction, isTrue);
      expect(config.usesHttps, isTrue);
      expect(config.connectTimeout, const Duration(seconds: 5));
      expect(config.receiveTimeout, const Duration(seconds: 10));
    });

    test('AppEnvironment.fromString parses environment strings safely', () {
      expect(
        AppEnvironment.fromString('production'),
        AppEnvironment.production,
      );
      expect(AppEnvironment.fromString('PROD'), AppEnvironment.production);
      expect(AppEnvironment.fromString('staging'), AppEnvironment.staging);
      expect(AppEnvironment.fromString('stage'), AppEnvironment.staging);
      expect(
        AppEnvironment.fromString('development'),
        AppEnvironment.development,
      );
      expect(AppEnvironment.fromString('unknown'), AppEnvironment.development);
    });
  });
}
