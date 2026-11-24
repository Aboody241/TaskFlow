import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:mobile/core/errors/exceptions.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/domain/repositories/project_repository.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';

class MockProjectRepository extends Mock implements ProjectRepository {}

void main() {
  late MockProjectRepository mockRepository;

  setUp(() {
    mockRepository = MockProjectRepository();
  });

  const testProject = ProjectEntity(id: 'proj-1', name: 'Test Project');

  group('ProjectsCubit', () {
    test('initial state is ProjectsInitial', () {
      expect(
        ProjectsCubit(repository: mockRepository).state,
        const ProjectsInitial(),
      );
    });

    blocTest<ProjectsCubit, ProjectsState>(
      'loadProjects emits [ProjectsLoading, ProjectsEmpty] when repository returns empty list',
      build: () {
        when(() => mockRepository.getProjects()).thenAnswer((_) async => []);
        return ProjectsCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadProjects(),
      expect: () => [const ProjectsLoading(), const ProjectsEmpty()],
    );

    blocTest<ProjectsCubit, ProjectsState>(
      'loadProjects emits [ProjectsLoading, ProjectsLoaded] when repository returns items',
      build: () {
        when(
          () => mockRepository.getProjects(),
        ).thenAnswer((_) async => [testProject]);
        return ProjectsCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadProjects(),
      expect: () => [
        const ProjectsLoading(),
        const ProjectsLoaded([testProject]),
      ],
    );

    blocTest<ProjectsCubit, ProjectsState>(
      'loadProjects emits [ProjectsLoading, ProjectsError] on ServerException',
      build: () {
        when(
          () => mockRepository.getProjects(),
        ).thenThrow(const ServerException('Server error'));
        return ProjectsCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.loadProjects(),
      expect: () => [
        const ProjectsLoading(),
        const ProjectsError('Server error'),
      ],
    );

    blocTest<ProjectsCubit, ProjectsState>(
      'deleteProject calls repository with tasksAction and reloads',
      build: () {
        when(
          () => mockRepository.deleteProject(id: 'proj-1', tasksAction: 'keep'),
        ).thenAnswer((_) async {});
        when(() => mockRepository.getProjects()).thenAnswer((_) async => []);
        return ProjectsCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.deleteProject(id: 'proj-1', tasksAction: 'keep'),
      expect: () => [const ProjectsLoading(), const ProjectsEmpty()],
      verify: (_) {
        verify(
          () => mockRepository.deleteProject(id: 'proj-1', tasksAction: 'keep'),
        ).called(1);
      },
    );

    blocTest<ProjectsCubit, ProjectsState>(
      'createProject calls repository and reloads on success',
      build: () {
        when(
          () => mockRepository.createProject(
            name: 'New App',
            description: 'New Description',
          ),
        ).thenAnswer((_) async => testProject);
        when(
          () => mockRepository.getProjects(),
        ).thenAnswer((_) async => [testProject]);
        return ProjectsCubit(repository: mockRepository);
      },
      act: (cubit) =>
          cubit.createProject(name: 'New App', description: 'New Description'),
      expect: () => [
        const ProjectsLoading(),
        const ProjectsLoaded([testProject]),
      ],
      verify: (_) {
        verify(
          () => mockRepository.createProject(
            name: 'New App',
            description: 'New Description',
          ),
        ).called(1);
      },
    );

    blocTest<ProjectsCubit, ProjectsState>(
      'updateProject calls repository and reloads on success',
      build: () {
        when(
          () => mockRepository.updateProject(
            id: 'proj-1',
            name: 'Updated App',
            description: 'Updated Description',
          ),
        ).thenAnswer((_) async => testProject);
        when(
          () => mockRepository.getProjects(),
        ).thenAnswer((_) async => [testProject]);
        return ProjectsCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.updateProject(
        id: 'proj-1',
        name: 'Updated App',
        description: 'Updated Description',
      ),
      expect: () => [
        const ProjectsLoading(),
        const ProjectsLoaded([testProject]),
      ],
      verify: (_) {
        verify(
          () => mockRepository.updateProject(
            id: 'proj-1',
            name: 'Updated App',
            description: 'Updated Description',
          ),
        ).called(1);
      },
    );

    blocTest<ProjectsCubit, ProjectsState>(
      'createProject emits ProjectsError when repository throws AppException',
      build: () {
        when(
          () =>
              mockRepository.createProject(name: 'Fail App', description: null),
        ).thenThrow(const ValidationException('Name is required'));
        return ProjectsCubit(repository: mockRepository);
      },
      act: (cubit) => cubit.createProject(name: 'Fail App'),
      expect: () => [const ProjectsError('Name is required')],
    );
  });
}
