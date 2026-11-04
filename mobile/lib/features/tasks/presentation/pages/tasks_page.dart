import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_state.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_form_dialog.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_tile.dart';

class TasksPage extends StatefulWidget {
  const TasksPage({this.initialProjectId, super.key});

  final String? initialProjectId;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _searchController = TextEditingController();
  String? _selectedStatus;
  String? _selectedPriority;
  late String? _selectedProjectId;

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.initialProjectId;
    context.read<TasksCubit>().loadTasks(
      projectId: _selectedProjectId,
      status: _selectedStatus,
      priority: _selectedPriority,
    );
    context.read<ProjectsCubit>().loadProjects();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onFilterChanged() {
    context.read<TasksCubit>().loadTasks(
      status: _selectedStatus,
      priority: _selectedPriority,
      projectId: _selectedProjectId,
      search: _searchController.text.trim().isEmpty
          ? null
          : _searchController.text.trim(),
    );
  }

  Future<void> _openCreateDialog() async {
    final projectsState = context.read<ProjectsCubit>().state;
    final projects = projectsState is ProjectsLoaded
        ? projectsState.projects
        : null;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => TaskFormDialog(
        initialProjectId: _selectedProjectId,
        projects: projects ?? [],
      ),
    );

    if (result != null && mounted) {
      final success = await context.read<TasksCubit>().createTask(
        title: result['title'] as String,
        description: result['description'] as String?,
        projectId: result['project_id'] as String?,
        status: result['status'] as String?,
        priority: result['priority'] as String?,
        dueDate: result['due_date'] as DateTime?,
      );
      if (success && mounted) {
        // Also refresh projects so task counts update
        context.read<ProjectsCubit>().loadProjects();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task created successfully')),
        );
      }
    }
  }

  Future<void> _openEditDialog(TaskEntity task) async {
    final projectsState = context.read<ProjectsCubit>().state;
    final projects = projectsState is ProjectsLoaded
        ? projectsState.projects
        : null;

    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) =>
          TaskFormDialog(task: task, projects: projects ?? []),
    );

    if (result != null && mounted) {
      final success = await context.read<TasksCubit>().updateTask(
        id: task.id,
        title: result['title'] as String,
        description: result['description'] as String?,
        projectId: result['project_id'] as String?,
        status: result['status'] as String?,
        priority: result['priority'] as String?,
        dueDate: result['due_date'] as DateTime?,
      );
      if (success && mounted) {
        context.read<ProjectsCubit>().loadProjects();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task updated successfully')),
        );
      }
    }
  }

  Future<void> _confirmDelete(TaskEntity task) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Task'),
        content: Text(
          'Are you sure you want to permanently delete "${task.title}"?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context.read<TasksCubit>().deleteTask(task.id);
      if (success && mounted) {
        context.read<ProjectsCubit>().loadProjects();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Task deleted')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_selectedProjectId != null ? 'Project Tasks' : 'All Tasks'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _onFilterChanged,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Task'),
      ),
      body: Column(
        children: [
          // Search & Filter header
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 8.0,
            ),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search tasks...',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          _onFilterChanged();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              onSubmitted: (_) => _onFilterChanged(),
            ),
          ),
          // Status Filters
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              children: [
                FilterChip(
                  label: const Text('All Status'),
                  selected: _selectedStatus == null,
                  onSelected: (selected) {
                    setState(() => _selectedStatus = null);
                    _onFilterChanged();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('To Do'),
                  selected: _selectedStatus == 'todo',
                  onSelected: (selected) {
                    setState(() => _selectedStatus = selected ? 'todo' : null);
                    _onFilterChanged();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('In Progress'),
                  selected: _selectedStatus == 'in_progress',
                  onSelected: (selected) {
                    setState(
                      () => _selectedStatus = selected ? 'in_progress' : null,
                    );
                    _onFilterChanged();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('Completed'),
                  selected: _selectedStatus == 'completed',
                  onSelected: (selected) {
                    setState(
                      () => _selectedStatus = selected ? 'completed' : null,
                    );
                    _onFilterChanged();
                  },
                ),
                if (_selectedProjectId != null) ...[
                  const SizedBox(width: 8),
                  InputChip(
                    label: const Text('Clear Project Filter'),
                    avatar: const Icon(Icons.close, size: 16),
                    onPressed: () {
                      setState(() => _selectedProjectId = null);
                      _onFilterChanged();
                    },
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: BlocConsumer<TasksCubit, TasksState>(
              listener: (context, state) {
                if (state is TasksError) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(state.message),
                      backgroundColor: Theme.of(context).colorScheme.error,
                    ),
                  );
                }
              },
              builder: (context, state) {
                if (state is TasksLoading) {
                  return const Center(child: CircularProgressIndicator());
                }

                if (state is TasksEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => _onFilterChanged(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.5,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.check_circle_outline,
                                  size: 72,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                const Text(
                                  'No tasks found',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Tap the button below to add your first task',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 24),
                                ElevatedButton.icon(
                                  onPressed: _openCreateDialog,
                                  icon: const Icon(Icons.add),
                                  label: const Text('Create Task'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                }

                if (state is TasksLoaded) {
                  return RefreshIndicator(
                    onRefresh: () async => _onFilterChanged(),
                    child: ListView.builder(
                      padding: const EdgeInsets.only(top: 8, bottom: 88),
                      itemCount: state.tasks.length,
                      itemBuilder: (context, index) {
                        final task = state.tasks[index];
                        return TaskTile(
                          task: task,
                          onStatusToggle: () {
                            context.read<TasksCubit>().toggleTaskStatus(task);
                            context.read<ProjectsCubit>().loadProjects();
                          },
                          onTap: () => _openEditDialog(task),
                          onDelete: () => _confirmDelete(task),
                        );
                      },
                    ),
                  );
                }

                return Center(
                  child: ElevatedButton.icon(
                    onPressed: _onFilterChanged,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
