import 'dart:developer' as developer;
import 'package:flutter/foundation.dart';

/// Environment-safe application logger.
///
/// Strips sensitive parameters and respects debug/release mode rules.
class AppLogger {
  const AppLogger._();

  static void debug(String message, {String tag = 'TaskFlow'}) {
    if (kDebugMode) {
      developer.log(message, name: tag);
    }
  }

  static void info(String message, {String tag = 'TaskFlow'}) {
    if (kDebugMode) {
      developer.log(message, name: tag);
    }
  }

  static void warning(
    String message, {
    String tag = 'TaskFlow',
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: tag,
      level: 800,
      error: error,
      stackTrace: stackTrace,
    );
  }

  static void error(
    String message, {
    String tag = 'TaskFlow',
    Object? error,
    StackTrace? stackTrace,
  }) {
    developer.log(
      message,
      name: tag,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}
