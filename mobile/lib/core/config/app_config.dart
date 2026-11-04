import 'dart:io';
import 'package:flutter/foundation.dart';

/// Application configuration and environment settings.
class AppConfig {
  const AppConfig({
    required this.apiBaseUrl,
    this.connectTimeout = const Duration(seconds: 15),
    this.receiveTimeout = const Duration(seconds: 15),
  });

  final String apiBaseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Default configuration resolved based on current platform and environment flags.
  factory AppConfig.fromEnvironment() {
    const customBaseUrl = String.fromEnvironment('API_BASE_URL');
    if (customBaseUrl.isNotEmpty) {
      return const AppConfig(apiBaseUrl: customBaseUrl);
    }

    // Determine platform-appropriate localhost default for local development.
    if (kIsWeb) {
      return const AppConfig(apiBaseUrl: 'http://localhost:8000/api/v1');
    }

    if (Platform.isAndroid) {
      // 10.0.2.2 points to host localhost in the Android emulator
      return const AppConfig(apiBaseUrl: 'http://10.0.2.2:8000/api/v1');
    }

    // Default for iOS simulator, macOS, desktop
    return const AppConfig(apiBaseUrl: 'http://localhost:8000/api/v1');
  }
}

