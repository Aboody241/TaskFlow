import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/app_colors.dart';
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

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  @override
  void initState() {
    super.initState();
    _refreshData();
  }

  Future<void> _refreshData() async {
    await Future.wait([
      context.read<DashboardCubit>().loadDashboard(),
      context.read<ProjectsCubit>().loadProjects(),
    ]);
  }

  Future<void> _markTaskDone(TaskEntity task) async {
    await context.read<TasksCubit>().toggleTaskStatus(task);
    if (mounted) {
      await _refreshData();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _refreshData,
          color: AppColors.primary,
          child: BlocBuilder<DashboardCubit, DashboardState>(
            builder: (context, state) {
              if (state is DashboardLoading || state is DashboardInitial) {
                return const Center(
                  child: CircularProgressIndicator(color: AppColors.primary),
                );
              }

              if (state is DashboardError) {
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

              if (state is DashboardLoaded) {
                return ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20.0,
                    vertical: 16.0,
                  ),
                  children: [
                    if (state.isFromCache)
                      const OfflineBanner(
                        message:
                            'Offline Mode — Showing cached summary (Read-only)',
                      ),
                    // Header Bar (Avatar, Greeting, Bell)
                    const HomeHeader(),
                    const SizedBox(height: 22),

                    // Hero Progress Card (Purple Gradient, Percentage gauge, View Task)
                    DashboardHeroCard(
                      completionPercentage:
                          state.dashboard.completionPercentage,
                    ),
                    const SizedBox(height: 26),

                    // In Progress Section (Horizontal cards)
                    InProgressSection(
                      inProgressCount: state.inProgressTasks.length,
                      tasks: state.inProgressTasks,
                      onMarkDone: _markTaskDone,
                    ),
                    const SizedBox(height: 26),

                    // Task Groups Section (Vertical Project list)
                    BlocBuilder<ProjectsCubit, ProjectsState>(
                      builder: (context, projectsState) {
                        final projects = projectsState is ProjectsLoaded
                            ? projectsState.projects
                            : const <ProjectEntity>[];
                        return TaskGroupsSection(projects: projects);
                      },
                    ),
                    const SizedBox(height: 32),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
        ),
      ),
    );
  }
}
