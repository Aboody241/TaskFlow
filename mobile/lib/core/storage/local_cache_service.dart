import 'dart:convert';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/core/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Contract for local key-value and JSON caching.
abstract class LocalCacheService {
  Future<void> saveString(String key, String value);
  String? getString(String key);
  Future<void> saveJson(String key, dynamic jsonValue);
  dynamic getJson(String key);
  Future<void> remove(String key);
  Future<void> clearAll();
}

/// SharedPreferences-backed local caching implementation.
class SharedPreferencesLocalCacheService implements LocalCacheService {
  SharedPreferencesLocalCacheService({this.preferences});

  final SharedPreferences? preferences;
  SharedPreferences? _internalPreferences;

  Future<SharedPreferences> _getPrefs() async {
    if (preferences != null) return preferences!;
    if (_internalPreferences != null) return _internalPreferences!;
    _internalPreferences = await SharedPreferences.getInstance();
    return _internalPreferences!;
  }

  @override
  Future<void> saveString(String key, String value) async {
    try {
      final prefs = await _getPrefs();
      await prefs.setString(key, value);
    } catch (e, st) {
      AppLogger.error(
        'Failed to save string to cache for key: $key',
        error: e,
        stackTrace: st,
      );
      throw CacheException('Failed to write to local cache: $e');
    }
  }

  @override
  String? getString(String key) {
    return preferences?.getString(key) ?? _internalPreferences?.getString(key);
  }

  @override
  Future<void> saveJson(String key, dynamic jsonValue) async {
    try {
      final encoded = jsonEncode(jsonValue);
      await saveString(key, encoded);
    } on CacheException {
      rethrow;
    } catch (e, st) {
      AppLogger.error(
        'Failed to save json to cache for key: $key',
        error: e,
        stackTrace: st,
      );
      throw CacheException('Failed to encode json to local cache: $e');
    }
  }

  @override
  dynamic getJson(String key) {
    try {
      final raw = getString(key);
      if (raw == null || raw.isEmpty) return null;
      return jsonDecode(raw);
    } catch (e, st) {
      AppLogger.error(
        'Failed to read json from cache for key: $key',
        error: e,
        stackTrace: st,
      );
      return null;
    }
  }

  @override
  Future<void> remove(String key) async {
    try {
      final prefs = await _getPrefs();
      await prefs.remove(key);
    } catch (e, st) {
      AppLogger.error(
        'Failed to remove cache key: $key',
        error: e,
        stackTrace: st,
      );
    }
  }

  @override
  Future<void> clearAll() async {
    try {
      final prefs = await _getPrefs();
      // Remove only taskflow cache keys
      final keys = prefs.getKeys().where(
        (k) => k.startsWith('taskflow_cache_'),
      );
      for (final key in keys) {
        await prefs.remove(key);
      }
    } catch (e, st) {
      AppLogger.error('Failed to clear cache keys', error: e, stackTrace: st);
    }
  }
}
