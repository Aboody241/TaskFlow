import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/core/storage/local_cache_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferencesLocalCacheService cacheService;

  setUp(() async {
    SharedPreferences.setMockInitialValues({
      'taskflow_cache_tasks_default': '[{"id":"1","title":"Task 1"}]',
      'other_key': 'preserve_me',
    });
    final prefs = await SharedPreferences.getInstance();
    cacheService = SharedPreferencesLocalCacheService(preferences: prefs);
  });

  group('SharedPreferencesLocalCacheService', () {
    test('getJson returns parsed JSON data', () {
      final json = cacheService.getJson('taskflow_cache_tasks_default');

      expect(json, isA<List>());
      expect((json as List).first['title'], 'Task 1');
    });

    test('saveJson encodes and persists data', () async {
      await cacheService.saveJson('taskflow_cache_projects_default', [
        {'id': 'p1', 'name': 'Project 1'},
      ]);

      final json = cacheService.getJson('taskflow_cache_projects_default');
      expect(json, isA<List>());
      expect((json as List).first['name'], 'Project 1');
    });

    test('clearAll removes only taskflow cache keys', () async {
      await cacheService.clearAll();

      expect(cacheService.getJson('taskflow_cache_tasks_default'), isNull);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('other_key'), 'preserve_me');
    });
  });
}
