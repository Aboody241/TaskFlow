import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/projects/data/datasources/project_local_data_source.dart';
import 'package:mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:mobile/features/projects/data/models/project_dto.dart';
import 'package:mobile/features/projects/data/repositories/project_repository_impl.dart';

class MockProjectRemoteDataSource extends Mock
    implements ProjectRemoteDataSource {}

class MockProjectLocalDataSource extends Mock
    implements ProjectLocalDataSource {}

void main() {
  late MockProjectRemoteDataSource mockRemoteDataSource;
  late MockProjectLocalDataSource mockLocalDataSource;
  late ProjectRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockProjectRemoteDataSource();
    mockLocalDataSource = MockProjectLocalDataSource();
    repository = ProjectRepositoryImpl(
      remoteDataSource: mockRemoteDataSource,
      localDataSource: mockLocalDataSource,
    );
  });

  const testProjectDto = ProjectDto(
    id: 'proj-1',
    name: 'Test Project',
    description: 'Test Description',
  );

  group('ProjectRepositoryImpl', () {
    test(
      'getProjects returns mapped ProjectEntities and caches page 1',
      () async {
        when(
          () => mockRemoteDataSource.getProjects(page: 1, perPage: 20),
        ).thenAnswer((_) async => [testProjectDto]);
        when(
          () => mockLocalDataSource.cacheProjects([testProjectDto]),
        ).thenAnswer((_) async {});

        final result = await repository.getProjects();

        expect(result.length, 1);
        expect(result.first.id, 'proj-1');
        expect(result.first.name, 'Test Project');
        verify(
          () => mockLocalDataSource.cacheProjects([testProjectDto]),
        ).called(1);
      },
    );

    test(
      'getProjects falls back to localDataSource on NetworkException and sets isFromCache',
      () async {
        when(
          () => mockRemoteDataSource.getProjects(page: 1, perPage: 20),
        ).thenThrow(const NetworkException('No connection'));
        when(
          () => mockLocalDataSource.getCachedProjects(),
        ).thenAnswer((_) async => [testProjectDto]);

        final result = await repository.getProjects();

        expect(result.length, 1);
        expect(result.first.isFromCache, isTrue);
        expect(result.first.id, 'proj-1');
      },
    );

    test(
      'getProjects rethrows NetworkException when local cache is empty',
      () async {
        when(
          () => mockRemoteDataSource.getProjects(page: 1, perPage: 20),
        ).thenThrow(const NetworkException('No connection'));
        when(
          () => mockLocalDataSource.getCachedProjects(),
        ).thenAnswer((_) async => []);

        expect(
          () => repository.getProjects(),
          throwsA(isA<NetworkException>()),
        );
      },
    );

    test('createProject passes parameters and returns entity', () async {
      when(
        () => mockRemoteDataSource.createProject(
          name: 'New Project',
          description: 'Desc',
        ),
      ).thenAnswer((_) async => testProjectDto);

      final result = await repository.createProject(
        name: 'New Project',
        description: 'Desc',
      );

      expect(result.id, 'proj-1');
      verify(
        () => mockRemoteDataSource.createProject(
          name: 'New Project',
          description: 'Desc',
        ),
      ).called(1);
    });

    test('deleteProject forwards tasksAction', () async {
      when(
        () => mockRemoteDataSource.deleteProject(
          id: 'proj-1',
          tasksAction: 'keep',
        ),
      ).thenAnswer((_) async {});

      await repository.deleteProject(id: 'proj-1', tasksAction: 'keep');

      verify(
        () => mockRemoteDataSource.deleteProject(
          id: 'proj-1',
          tasksAction: 'keep',
        ),
      ).called(1);
    });
  });
}
