import 'dart:io';
import 'package:flutter/foundation.dart';

/// Supported deployment environments configured at build time via `--dart-define`.
enum AppEnvironment {
  development,
  staging,
  production;

  static AppEnvironment fromString(String value) {
    switch (value.toLowerCase().trim()) {
      case 'production':
      case 'prod':
        return AppEnvironment.production;
      case 'staging':
      case 'stage':
        return AppEnvironment.staging;
      case 'development':
      case 'dev':
      default:
        return AppEnvironment.development;
    }
  }
}

/// Application configuration and environment settings.
///
/// All environment-specific values are injected at build time using
/// `--dart-define` (e.g., `APP_ENV`, `API_BASE_URL`) without embedding secrets.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.environment = AppEnvironment.development,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
  });

  final String apiBaseUrl;
  final AppEnvironment environment;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  bool get isProduction => environment == AppEnvironment.production;
  bool get usesHttps => apiBaseUrl.toLowerCase().startsWith('https://');

  /// Default configuration resolved based on current platform and `--dart-define` flags.
  factory AppConfig.fromEnvironment() {
    const rawEnv = String.fromEnvironment(
      'APP_ENV',
      defaultValue: 'development',
    );
    final env = AppEnvironment.fromString(rawEnv);

    const customBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (customBaseUrl.isNotEmpty) {
      return AppConfig(apiBaseUrl: customBaseUrl, environment: env);
    }

    // Determine platform-appropriate localhost default for local development.
    if (kIsWeb) {
      return AppConfig(
        apiBaseUrl: 'http://localhost:8000/api/v1',
        environment: env,
      );
    }

    if (Platform.isAndroid) {
      // 10.0.2.2 points to host localhost in the Android emulator
      return AppConfig(
        apiBaseUrl: 'http://10.0.2.2:8000/api/v1',
        environment: env,
      );
    }

    // Default for iOS simulator, macOS, desktop
    return AppConfig(
      apiBaseUrl: 'http://localhost:8000/api/v1',
      environment: env,
    );
  }
}
