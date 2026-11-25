import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/dashboard/data/datasources/dashboard_local_data_source.dart';
import 'package:mobile/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:mobile/features/dashboard/data/models/dashboard_dto.dart';
import 'package:mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';

class MockDashboardRemoteDataSource extends Mock
    implements DashboardRemoteDataSource {}

class MockDashboardLocalDataSource extends Mock
    implements DashboardLocalDataSource {}

void main() {
  late MockDashboardRemoteDataSource mockRemoteDataSource;
  late MockDashboardLocalDataSource mockLocalDataSource;
  late DashboardRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockDashboardRemoteDataSource();
    mockLocalDataSource = MockDashboardLocalDataSource();
    repository = DashboardRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  const testDashboardDto = DashboardDto(
    totalTasks: 10,
    completedTasks: 5,
    inProgressTasks: 3,
    todoTasks: 2,
    overdueTasks: 1,
    completionPercentage: 50.0,
    upcomingTasks: [],
  );

  group('DashboardRepositoryImpl', () {
    test('getDashboard returns entity and caches to localDataSource', () async {
      when(
        () => mockRemoteDataSource.getDashboard(),
      ).thenAnswer((_) async => testDashboardDto);
      when(
        () => mockLocalDataSource.cacheDashboard(testDashboardDto),
      ).thenAnswer((_) async {});

      final result = await repository.getDashboard();

      expect(result.totalTasks, 10);
      expect(result.completionPercentage, 50.0);
      verify(
        () => mockLocalDataSource.cacheDashboard(testDashboardDto),
      ).called(1);
    });

    test(
      'getDashboard falls back to localDataSource on NetworkException and sets isFromCache',
      () async {
        when(
          () => mockRemoteDataSource.getDashboard(),
        ).thenThrow(const NetworkException('Offline'));
        when(
          () => mockLocalDataSource.getCachedDashboard(),
        ).thenAnswer((_) async => testDashboardDto);

        final result = await repository.getDashboard();

        expect(result.totalTasks, 10);
        expect(result.isFromCache, isTrue);
      },
    );

    test('getDashboard rethrows NetworkException when cache is null', () async {
      when(
        () => mockRemoteDataSource.getDashboard(),
      ).thenThrow(const NetworkException('Offline'));
      when(
        () => mockLocalDataSource.getCachedDashboard(),
      ).thenAnswer((_) async => null);

      expect(() => repository.getDashboard(), throwsA(isA<NetworkException>()));
    });
  });
}
