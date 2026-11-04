import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:mobile/features/projects/data/models/project_dto.dart';
import 'package:mobile/features/projects/data/repositories/project_repository_impl.dart';

class MockProjectRemoteDataSource extends Mock
    implements ProjectRemoteDataSource {}

void main() {
  late MockProjectRemoteDataSource mockRemoteDataSource;
  late ProjectRepositoryImpl repository;

  setUp(() {
    mockRemoteDataSource = MockProjectRemoteDataSource();
    repository = ProjectRepositoryImpl(remoteDataSource: mockRemoteDataSource);
  });

  const testProjectDto = ProjectDto(
    id: 'proj-1',
    name: 'Test Project',
    description: 'Test Description',
  );

  group('ProjectRepositoryImpl', () {
    test('getProjects returns mapped ProjectEntities', () async {
      when(
        () => mockRemoteDataSource.getProjects(page: 1, perPage: 20),
      ).thenAnswer((_) async => [testProjectDto]);

      final result = await repository.getProjects();

      expect(result.length, 1);
      expect(result.first.id, 'proj-1');
      expect(result.first.name, 'Test Project');
    });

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
