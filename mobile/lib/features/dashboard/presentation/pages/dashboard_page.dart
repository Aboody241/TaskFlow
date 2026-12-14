import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/app_lottie_loader.dart';
import 'package:mobile/core/widgets/celebration_overlay.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_state.dart';
import 'package:mobile/features/dashboard/presentation/widgets/dashboard_hero_card.dart';
import 'package:mobile/features/dashboard/presentation/widgets/home_header.dart';
import 'package:mobile/features/dashboard/presentation/widgets/in_progress_section.dart';
import 'package:mobile/features/dashboard/presentation/widgets/task_groups_section.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_form_dialog.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  DashboardLoaded? _lastLoadedState;
  double? _lastObservedPercentage;
  final Map<String, double> _lastProjectPercentages = {};
  final Set<String> _optimisticDoneIds = {};
  int _celebrationTrigger = 0;
  int _projectCelebrationTrigger = 0;

  @override
  void initState() {
    super.initState();
    final current = context.read<DashboardCubit>().state;
    if (current is DashboardLoaded) {
      _lastLoadedState = current;
      _lastObservedPercentage = current.dashboard.completionPercentage;
    }
    final projectsState = context.read<ProjectsCubit>().state;
    if (projectsState is ProjectsLoaded) {
      for (final p in projectsState.projects) {
        _lastProjectPercentages[p.id] = p.completionPercentage;
      }
    }
    _refreshData();
  }

  Future<void> _refreshData() async {
    await Future.wait([
      context.read<DashboardCubit>().loadDashboard(),
      context.read<ProjectsCubit>().loadProjects(),
    ]);
  }

  Future<void> _markTaskDone(TaskEntity task) async {
    if (_optimisticDoneIds.contains(task.id)) return;
    final reduced = AppMotion.isReduced(context);
    setState(() => _optimisticDoneIds.add(task.id));

    try {
      await Future.wait([
        context.read<TasksCubit>().toggleTaskStatus(task),
        if (!reduced) Future<void>.delayed(const Duration(milliseconds: 620)),
      ]);
      if (mounted) {
        await _refreshData();
      }
    } finally {
      if (mounted) {
        setState(() => _optimisticDoneIds.remove(task.id));
      }
    }
  }

  Future<void> _openAddTask() async {
    final tasksCubit = context.read<TasksCubit>();

    final result = await TaskFormDialog.show(context, isQuickToday: true);
    if (result != null && mounted) {
      final success = await tasksCubit.createTask(
        title: result['title'] as String,
        description: result['description'] as String?,
        projectId: result['project_id'] as String?,
        status: result['status'] as String?,
        priority: result['priority'] as String?,
        dueDate: result['due_date'] as DateTime?,
      );
      if (success && mounted) {
        await _refreshData();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: BlocListener<ProjectsCubit, ProjectsState>(
        listenWhen: (_, current) => current is ProjectsLoaded,
        listener: (context, state) {
          if (state is ProjectsLoaded) {
            var completedAProject = false;
            for (final project in state.projects) {
              final prev = _lastProjectPercentages[project.id];
              _lastProjectPercentages[project.id] = project.completionPercentage;
              if (project.tasksCount > 0 &&
                  prev != null &&
                  prev < 100 &&
                  project.completionPercentage >= 100) {
                completedAProject = true;
              }
            }
            if (completedAProject) {
              setState(() => _projectCelebrationTrigger++);
            }
          }
        },
        child: Stack(
          children: [
            SafeArea(
              child: RefreshIndicator(
                onRefresh: _refreshData,
                color: AppColors.primary,
                child: BlocConsumer<DashboardCubit, DashboardState>(
                  listenWhen: (previous, current) => current is DashboardLoaded,
                  listener: (context, state) {
                    if (state is DashboardLoaded) {
                      final nextPct = state.dashboard.completionPercentage;
                      final prevPct = _lastObservedPercentage;
                      _lastLoadedState = state;
                      _lastObservedPercentage = nextPct;

                      // Fire celebration ONLY on a transition from <100% to >=100%,
                      // never on initial load of an already-completed day.
                      if (prevPct != null && prevPct < 100 && nextPct >= 100) {
                        setState(() => _celebrationTrigger++);
                      }
                    }
                  },
                  builder: (context, state) {
                    if ((state is DashboardLoading ||
                            state is DashboardInitial) &&
                        _lastLoadedState == null) {
                      return const Center(child: AppLottieLoader());
                    }

                    if (state is DashboardError && _lastLoadedState == null) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(24.0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(
                                Icons.error_outline_rounded,
                                size: 48,
                                color: AppColors.priorityHigh,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                state.message,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: _refreshData,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Retry'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    final loadedState = state is DashboardLoaded
                        ? state
                        : _lastLoadedState;

                    if (loadedState != null) {
                      return ListView(
                        key: const PageStorageKey<String>('dashboard_list'),
                        physics: const AlwaysScrollableScrollPhysics(),
                        padding: const EdgeInsets.fromLTRB(
                          20.0,
                          10.0,
                          20.0,
                          96.0,
                        ),
                        children: [
                          if (loadedState.isFromCache)
                            const OfflineBanner(
                              message:
                                  'Offline Mode — Showing cached summary (Read-only)',
                            ),
                          // Header Bar (Avatar, Greeting, Bell)
                          const HomeHeader(),
                          const SizedBox(height: 16),

                          // Hero Progress Card (Purple Gradient, Percentage gauge, View Task)
                          DashboardHeroCard(
                            completionPercentage:
                                loadedState.dashboard.completionPercentage,
                            celebrationTrigger: _celebrationTrigger,
                          ),
                          const SizedBox(height: 18),

                          // In Progress Section (Horizontal cards)
                          InProgressSection(
                            inProgressCount: loadedState.inProgressTasks.length,
                            tasks: _optimisticDoneIds.isEmpty
                                ? loadedState.inProgressTasks
                                : loadedState.inProgressTasks
                                      .map(
                                        (t) => _optimisticDoneIds.contains(t.id)
                                            ? t.copyWith(
                                                status: TaskStatus.completed,
                                              )
                                            : t,
                                      )
                                      .toList(),
                            onMarkDone: _markTaskDone,
                            onAddTask: _openAddTask,
                          ),
                          const SizedBox(height: 18),

                          // Task Groups Section (Vertical Project list)
                          BlocBuilder<ProjectsCubit, ProjectsState>(
                            builder: (context, projectsState) {
                              final projects = projectsState is ProjectsLoaded
                                  ? projectsState.projects
                                  : const <ProjectEntity>[];
                              return TaskGroupsSection(projects: projects);
                            },
                          ),
                        ],
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ),
            CelebrationOverlay(trigger: _projectCelebrationTrigger),
          ],
        ),
      ),
    );
  }
}
