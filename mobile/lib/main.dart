import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/config/app_config.dart';
import 'package:mobile/core/network/api_client.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/storage/local_cache_service.dart';
import 'package:mobile/core/storage/secure_storage_service.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/theme/app_theme.dart';
import 'package:mobile/core/theme/theme_cubit.dart';
import 'package:mobile/core/utils/app_logger.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:mobile/features/auth/data/datasources/auth_remote_data_source.dart';
import 'package:mobile/features/auth/data/repositories/auth_repository_impl.dart';
import 'package:mobile/features/auth/domain/repositories/auth_repository.dart';
import 'package:mobile/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:mobile/features/dashboard/data/datasources/dashboard_local_data_source.dart';
import 'package:mobile/features/dashboard/data/datasources/dashboard_remote_data_source.dart';
import 'package:mobile/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:mobile/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/projects/data/datasources/project_local_data_source.dart';
import 'package:mobile/features/projects/data/datasources/project_remote_data_source.dart';
import 'package:mobile/features/projects/data/repositories/project_repository_impl.dart';
import 'package:mobile/features/projects/domain/repositories/project_repository.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/tasks/data/datasources/task_local_data_source.dart';
import 'package:mobile/features/tasks/data/datasources/task_remote_data_source.dart';
import 'package:mobile/features/tasks/data/repositories/task_repository_impl.dart';
import 'package:mobile/features/tasks/domain/repositories/task_repository.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final config = AppConfig.fromEnvironment();
  final tokenStorage = SecureTokenStorage();

  SharedPreferences? prefs;
  try {
    prefs = await SharedPreferences.getInstance();
  } catch (e, st) {
    AppLogger.warning(
      'Failed to initialize SharedPreferences in main: $e',
      error: e,
      stackTrace: st,
    );
  }
  final localCacheService = SharedPreferencesLocalCacheService(
    preferences: prefs,
  );
  final apiClient = ApiClient(config: config, tokenStorage: tokenStorage);

  // Auth setup
  final authRemoteDataSource = AuthRemoteDataSourceImpl(client: apiClient);
  final authRepository = AuthRepositoryImpl(
    remoteDataSource: authRemoteDataSource,
    tokenStorage: tokenStorage,
    localCacheService: localCacheService,
  );
  final authCubit = AuthCubit(repository: authRepository);

  // Projects setup
  final projectRemoteDataSource = ProjectRemoteDataSourceImpl(
    client: apiClient,
  );
  final projectLocalDataSource = ProjectLocalDataSourceImpl(
    cacheService: localCacheService,
  );
  final projectRepository = ProjectRepositoryImpl(
    remoteDataSource: projectRemoteDataSource,
    localDataSource: projectLocalDataSource,
  );
  final projectsCubit = ProjectsCubit(repository: projectRepository);

  // Tasks setup
  final taskRemoteDataSource = TaskRemoteDataSourceImpl(client: apiClient);
  final taskLocalDataSource = TaskLocalDataSourceImpl(
    cacheService: localCacheService,
  );
  final taskRepository = TaskRepositoryImpl(
    remoteDataSource: taskRemoteDataSource,
    localDataSource: taskLocalDataSource,
  );
  final tasksCubit = TasksCubit(repository: taskRepository);

  // Dashboard setup
  final dashboardRemoteDataSource = DashboardRemoteDataSourceImpl(
    client: apiClient,
  );
  final dashboardLocalDataSource = DashboardLocalDataSourceImpl(
    cacheService: localCacheService,
  );
  final dashboardRepository = DashboardRepositoryImpl(
    remoteDataSource: dashboardRemoteDataSource,
    localDataSource: dashboardLocalDataSource,
  );
  final dashboardCubit = DashboardCubit(
    dashboardRepository: dashboardRepository,
    taskRepository: taskRepository,
  );

  // Determine initial route from local token storage to avoid onboarding flash
  final hasToken = await authRepository.isAuthenticated();

  // Restore session in the background
  unawaited(authCubit.checkAuthStatus());

  final router = createAppRouter(
    authCubit: authCubit,
    authRepository: authRepository,
    initialLocation: hasToken ? AppRoutes.dashboard : AppRoutes.onboarding,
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
      dashboardCubit: dashboardCubit,
      dashboardRepository: dashboardRepository,
      preferences: prefs,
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
    required this.dashboardCubit,
    required this.dashboardRepository,
    this.preferences,
    super.key,
  });

  final GoRouter router;
  final AuthCubit authCubit;
  final AuthRepository authRepository;
  final ProjectsCubit projectsCubit;
  final ProjectRepository projectRepository;
  final TasksCubit tasksCubit;
  final TaskRepository taskRepository;
  final DashboardCubit dashboardCubit;
  final DashboardRepository dashboardRepository;
  final SharedPreferences? preferences;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(value: authRepository),
        RepositoryProvider<ProjectRepository>.value(value: projectRepository),
        RepositoryProvider<TaskRepository>.value(value: taskRepository),
        RepositoryProvider<DashboardRepository>.value(
          value: dashboardRepository,
        ),
      ],
      child: MultiBlocProvider(
        providers: [
          BlocProvider<ThemeCubit>(
            create: (_) => ThemeCubit(preferences: preferences),
          ),
          BlocProvider<AuthCubit>.value(value: authCubit),
          BlocProvider<ProjectsCubit>.value(value: projectsCubit),
          BlocProvider<TasksCubit>.value(value: tasksCubit),
          BlocProvider<DashboardCubit>.value(value: dashboardCubit),
        ],
        child: BlocBuilder<ThemeCubit, ThemeMode>(
          builder: (context, themeMode) {
            return MaterialApp.router(
              title: 'TaskFlow',
              debugShowCheckedModeBanner: false,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              themeMode: themeMode,
              themeAnimationDuration: AppMotion.themeReveal,
              themeAnimationCurve: AppMotion.progressCurve,
              routerConfig: router,
            );
          },
        ),
      ),
    );
  }
}
