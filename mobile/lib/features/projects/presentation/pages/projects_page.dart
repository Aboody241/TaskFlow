import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/projects/presentation/widgets/delete_project_dialog.dart';
import 'package:mobile/features/projects/presentation/widgets/project_card.dart';
import 'package:mobile/features/projects/presentation/widgets/project_form_dialog.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/widgets/app_lottie_empty.dart';
import 'package:mobile/core/widgets/app_lottie_loader.dart';
import 'package:mobile/core/widgets/celebration_overlay.dart';
import 'package:mobile/core/widgets/offline_banner.dart';

class ProjectsPage extends StatefulWidget {
  const ProjectsPage({super.key});

  @override
  State<ProjectsPage> createState() => _ProjectsPageState();
}

class _ProjectsPageState extends State<ProjectsPage> {
  final Map<String, double> _lastProjectPercentages = {};
  int _celebrationTrigger = 0;

  @override
  void initState() {
    super.initState();
    final state = context.read<ProjectsCubit>().state;
    if (state is ProjectsLoaded) {
      for (final p in state.projects) {
        _lastProjectPercentages[p.id] = p.completionPercentage;
      }
    }
    context.read<ProjectsCubit>().loadProjects();
  }

  Future<void> _openCreateDialog() async {
    final result = await ProjectFormDialog.show(context);

    if (result != null && mounted) {
      final success = await context.read<ProjectsCubit>().createProject(
        name: result['name']!,
        description: result['description'],
      );
      if (success && mounted) {
        _syncRelatedData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project created successfully')),
        );
      }
    }
  }

  Future<void> _openEditDialog(ProjectEntity project) async {
    final result = await ProjectFormDialog.show(context, project: project);

    if (result != null && mounted) {
      final success = await context.read<ProjectsCubit>().updateProject(
        id: project.id,
        name: result['name']!,
        description: result['description'],
      );
      if (success && mounted) {
        _syncRelatedData(refreshTasks: true);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project updated successfully')),
        );
      }
    }
  }

  Future<void> _confirmDelete(ProjectEntity project) async {
    final tasksAction = await showDialog<String>(
      context: context,
      builder: (context) => DeleteProjectDialog(projectName: project.name),
    );

    if (tasksAction != null && mounted) {
      final success = await context.read<ProjectsCubit>().deleteProject(
        id: project.id,
        tasksAction: tasksAction,
      );
      if (success && mounted) {
        _syncRelatedData(refreshTasks: true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              tasksAction == 'keep'
                  ? 'Project deleted. Tasks preserved as independent.'
                  : 'Project and all its tasks were deleted.',
            ),
          ),
        );
      }
    }
  }

  void _syncRelatedData({bool refreshTasks = false}) {
    try {
      context.read<DashboardCubit>().loadDashboard();
    } catch (_) {}
    if (refreshTasks) {
      try {
        context.read<TasksCubit>().loadTasks();
      } catch (_) {}
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Projects'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => context.read<ProjectsCubit>().loadProjects(),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'projects_fab',
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Project'),
      ),
      body: Stack(
        children: [
          BlocConsumer<ProjectsCubit, ProjectsState>(
            listener: (context, state) {
              if (state is ProjectsLoaded) {
                var completedAProject = false;
                for (final project in state.projects) {
                  final prev = _lastProjectPercentages[project.id];
                  _lastProjectPercentages[project.id] =
                      project.completionPercentage;
                  if (project.tasksCount > 0 &&
                      prev != null &&
                      prev < 100 &&
                      project.completionPercentage >= 100) {
                    completedAProject = true;
                  }
                }
                if (completedAProject) {
                  setState(() => _celebrationTrigger++);
                }
              }

              if (state is ProjectsError) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.message),
                    backgroundColor: Theme.of(context).colorScheme.error,
                  ),
                );
              }
            },
            builder: (context, state) {
              if (state is ProjectsLoading) {
                return const Center(child: AppLottieLoader());
              }

              if (state is ProjectsEmpty) {
                return RefreshIndicator(
                  onRefresh: () => context.read<ProjectsCubit>().loadProjects(),
                  child: ListView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    children: [
                      SizedBox(
                        height: MediaQuery.of(context).size.height * 0.6,
                        child: Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const AppLottieEmpty(
                                size: 160,
                                fallbackIcon: Icons.folder_open,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                'No projects yet',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Create your first project to organize your tasks',
                                style: TextStyle(color: Colors.grey.shade600),
                              ),
                              const SizedBox(height: 24),
                              ElevatedButton.icon(
                                onPressed: _openCreateDialog,
                                icon: const Icon(Icons.add),
                                label: const Text('Create Project'),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              }

              if (state is ProjectsLoaded) {
                return RefreshIndicator(
                  onRefresh: () => context.read<ProjectsCubit>().loadProjects(),
                  child: Column(
                    children: [
                      if (state.isFromCache)
                        const OfflineBanner(
                          message:
                              'Offline Mode — Showing cached projects (Read-only)',
                        ),
                      Expanded(
                        child: ListView.builder(
                          padding: const EdgeInsets.only(top: 8, bottom: 88),
                          itemCount: state.projects.length,
                          itemBuilder: (context, index) {
                            final project = state.projects[index];
                            return ProjectCard(
                              project: project,
                              onTap: () {
                                // Navigate to tasks filtered by this project
                                context.push(
                                  '${AppRoutes.tasks}?projectId=${project.id}',
                                );
                              },
                              onEdit: () => _openEditDialog(project),
                              onDelete: () => _confirmDelete(project),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                );
              }

              return Center(
                child: ElevatedButton.icon(
                  onPressed: () => context.read<ProjectsCubit>().loadProjects(),
                  icon: const Icon(Icons.refresh),
                  label: const Text('Try Again'),
                ),
              );
            },
          ),
          CelebrationOverlay(trigger: _celebrationTrigger),
        ],
      ),
    );
  }
}
