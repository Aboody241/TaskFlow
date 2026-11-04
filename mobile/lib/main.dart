import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/storage/secure_storage_service.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/theme_cubit.dart';
import 'package:mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:mobile/features/projects/data/repositories/project_repository_impl.dart';
import 'package:mobile/features/projects/domain/repositories/project_repository.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:mobile/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final tokenStorage = SecureTokenStorage();
  final apiClient = ApiClient(config: config, tokenStorage: tokenStorage);

  // Auth setup
  final authRemoteDataSource = AuthRemoteDataSourceImpl(client: apiClient);
  final authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    tokenStorage: tokenStorage,
  );
  final authCubit = AuthCubit(repository: authRepository);

  // Projects setup
  final projectRemoteDataSource = ProjectRemoteDataSourceImpl(
    client: apiClient,
  );
  final projectRepository = ProjectRepositoryImpl(
    remoteDataSource: projectRemoteDataSource,
  );
  final projectsCubit = ProjectsCubit(repository: projectRepository);

  // Tasks setup
  final taskRemoteDataSource = TaskRemoteDataSourceImpl(client: apiClient);
  final taskRepository = TaskRepositoryImpl(
    remoteDataSource: taskRemoteDataSource,
  );
  final tasksCubit = TasksCubit(repository: taskRepository);

  // Restore session if token exists
  unawaited(authCubit.checkAuthStatus());

  final router = createAppRouter(
    authCubit: authCubit,
    authRepository: authRepository,
  );

  runApp(
    TaskFlowApp(
      router: router,
      authCubit: authCubit,
      authRepository: authRepository,
      projectsCubit: projectsCubit,
      projectRepository: projectRepository,
      tasksCubit: tasksCubit,
      taskRepository: taskRepository,
    ),
  );
}

class TaskFlowApp extends StatelessWidget {
  const TaskFlowApp({
    required this.router,
    required this.authCubit,
    required this.authRepository,
    required this.projectsCubit,
    required this.projectRepository,
    required this.tasksCubit,
    required this.taskRepository,
    super.key,
  });

  final GoRouter router;
  final AuthCubit authCubit;
  final AuthRepository authRepository;
  final ProjectsCubit projectsCubit;
  final ProjectRepository projectRepository;
  final TasksCubit tasksCubit;
  final TaskRepository taskRepository;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<ProjectRepository>.value(value: projectRepository),
        RepositoryProvider<TaskRepository>.value(value: taskRepository),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(create: (_) => ThemeCubit()),
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<ProjectsCubit>.value(value: projectsCubit),
          BlocProvider<TasksCubit>.value(value: tasksCubit),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp.router(
              title: 'TaskFlow',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
