import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_state.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_form_dialog.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_tile.dart';

enum TaskSortOption {
  newest('created_at', 'desc', 'Newest Created', Icons.schedule_rounded),
  oldest('created_at', 'asc', 'Oldest Created', Icons.history_rounded),
  dueDateAsc(
    'due_date',
    'asc',
    'Due Date (Nearest)',
    Icons.event_available_rounded,
  ),
  dueDateDesc(
    'due_date',
    'desc',
    'Due Date (Furthest)',
    Icons.event_busy_rounded,
  ),
  priorityHigh(
    'priority',
    'desc',
    'Priority (High → Low)',
    Icons.arrow_upward_rounded,
  ),
  priorityLow(
    'priority',
    'asc',
    'Priority (Low → High)',
    Icons.arrow_downward_rounded,
  );

  const TaskSortOption(this.field, this.direction, this.label, this.icon);

  final String field;
  final String direction;
  final String label;
  final IconData icon;
}

class TasksPage extends StatefulWidget {
  const TasksPage({this.initialProjectId, super.key});

  final String? initialProjectId;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> {
  final _searchController = TextEditingController();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  String? _selectedStatus;
  String? _selectedPriority;
  late String? _selectedProjectId;
  bool? _isOverdue;
  TaskSortOption _selectedSort = TaskSortOption.newest;

  @override
  void initState() {
    super.initState();
    _selectedProjectId = widget.initialProjectId;
    _scrollController.addListener(_onScroll);

    context.read<TasksCubit>().loadTasks(
      projectId: _selectedProjectId,
      status: _selectedStatus,
      priority: _selectedPriority,
      overdue: _isOverdue,
      sort: _selectedSort.field,
      direction: _selectedSort.direction,
    );
    context.read<ProjectsCubit>().loadProjects();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      context.read<TasksCubit>().loadMoreTasks();
    }
  }

  void _onSearchChanged(String query) {
    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 350), () {
      _applyFilters();
    });
  }

  void _applyFilters() {
    final query = _searchController.text.trim();
    context.read<TasksCubit>().loadTasks(
      status: _selectedStatus,
      priority: _selectedPriority,
      projectId: _selectedProjectId,
      overdue: _isOverdue,
      sort: _selectedSort.field,
      direction: _selectedSort.direction,
      search: query.isEmpty ? null : query,
      clearStatus: _selectedStatus == null,
      clearPriority: _selectedPriority == null,
      clearProjectId: _selectedProjectId == null,
      clearOverdue: _isOverdue == null,
      clearSearch: query.isEmpty,
    );
  }

  void _clearAllFilters() {
    setState(() {
      _searchController.clear();
      _selectedStatus = null;
      _selectedPriority = null;
      _selectedProjectId = null;
      _isOverdue = null;
      _selectedSort = TaskSortOption.newest;
    });
    context.read<TasksCubit>().clearFilters();
  }

  bool get _hasActiveFilters {
    return _searchController.text.isNotEmpty ||
        _selectedStatus != null ||
        _selectedPriority != null ||
        _selectedProjectId != null ||
        _isOverdue != null ||
        _selectedSort != TaskSortOption.newest;
  }

  void _showSortBottomSheet() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (bottomSheetContext) {
        return SafeArea(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(bottomSheetContext).size.height * 0.75,
            ),
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: 16.0),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20.0,
                      vertical: 8.0,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          'Sort Tasks',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () =>
                              Navigator.of(bottomSheetContext).pop(),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  ...TaskSortOption.values.map((option) {
                    final isSelected = _selectedSort == option;
                    return ListTile(
                      leading: Icon(
                        option.icon,
                        color: isSelected
                            ? AppColors.primary
                            : AppColors.textSecondary,
                      ),
                      title: Text(
                        option.label,
                        style: TextStyle(
                          fontWeight: isSelected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: isSelected ? AppColors.primary : null,
                        ),
                      ),
                      trailing: isSelected
                          ? const Icon(
                              Icons.check_rounded,
                              color: AppColors.primary,
                            )
                          : null,
                      onTap: () {
                        Navigator.of(bottomSheetContext).pop();
                        if (_selectedSort != option) {
                          setState(() => _selectedSort = option);
                          _applyFilters();
                        }
                      },
                    );
                  }),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _openCreateDialog() async {
    final projectsState = context.read<ProjectsCubit>().state;
    final projects = projectsState is ProjectsLoaded
        ? projectsState.projects
        : null;

    final result = await TaskFormDialog.show(
      context,
      initialProjectId: _selectedProjectId,
      projects: projects ?? [],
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

    final result = await TaskFormDialog.show(
      context,
      task: task,
      projects: projects ?? [],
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
            icon: const Icon(Icons.sort_rounded),
            tooltip: 'Sort Tasks',
            onPressed: _showSortBottomSheet,
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: _applyFilters,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreateDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('New Task'),
      ),
      body: Column(
        children: [
          // Search & Filter header
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Search tasks by title...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear_rounded),
                        onPressed: () {
                          _searchController.clear();
                          _applyFilters();
                        },
                      )
                    : null,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey.shade300),
                ),
              ),
              onChanged: _onSearchChanged,
              onSubmitted: (_) => _applyFilters(),
            ),
          ),

          // Filters Row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 4.0,
            ),
            child: Row(
              children: [
                // Reset / Clear button if filters applied
                if (_hasActiveFilters) ...[
                  ActionChip(
                    avatar: const Icon(Icons.filter_alt_off_rounded, size: 16),
                    label: const Text('Reset'),
                    onPressed: _clearAllFilters,
                    backgroundColor: Colors.grey.shade200,
                  ),
                  const SizedBox(width: 8),
                ],

                // Overdue Quick Filter
                FilterChip(
                  avatar: Icon(
                    Icons.warning_amber_rounded,
                    size: 16,
                    color: _isOverdue == true
                        ? Colors.red.shade700
                        : Colors.grey.shade600,
                  ),
                  label: const Text('Overdue'),
                  selected: _isOverdue == true,
                  selectedColor: Colors.red.shade50,
                  checkmarkColor: Colors.red.shade700,
                  labelStyle: TextStyle(
                    color: _isOverdue == true ? Colors.red.shade900 : null,
                    fontWeight: _isOverdue == true
                        ? FontWeight.w600
                        : FontWeight.normal,
                  ),
                  onSelected: (selected) {
                    setState(() => _isOverdue = selected ? true : null);
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),

                // Status Chips
                FilterChip(
                  label: const Text('All Status'),
                  selected: _selectedStatus == null && _isOverdue == null,
                  onSelected: (selected) {
                    setState(() {
                      _selectedStatus = null;
                      _isOverdue = null;
                    });
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  label: const Text('To Do'),
                  selected: _selectedStatus == 'todo',
                  onSelected: (selected) {
                    setState(() => _selectedStatus = selected ? 'todo' : null);
                    _applyFilters();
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
                    _applyFilters();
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
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),

                // Priority Chips
                FilterChip(
                  avatar: const CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.priorityHigh,
                  ),
                  label: const Text('High Priority'),
                  selected: _selectedPriority == 'high',
                  onSelected: (selected) {
                    setState(
                      () => _selectedPriority = selected ? 'high' : null,
                    );
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.priorityMedium,
                  ),
                  label: const Text('Medium Priority'),
                  selected: _selectedPriority == 'medium',
                  onSelected: (selected) {
                    setState(
                      () => _selectedPriority = selected ? 'medium' : null,
                    );
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),
                FilterChip(
                  avatar: const CircleAvatar(
                    radius: 4,
                    backgroundColor: AppColors.priorityLow,
                  ),
                  label: const Text('Low Priority'),
                  selected: _selectedPriority == 'low',
                  onSelected: (selected) {
                    setState(() => _selectedPriority = selected ? 'low' : null);
                    _applyFilters();
                  },
                ),

                // Project Chip
                if (_selectedProjectId != null) ...[
                  const SizedBox(width: 8),
                  InputChip(
                    label: const Text('Project Filter'),
                    avatar: const Icon(Icons.folder_outlined, size: 16),
                    onDeleted: () {
                      setState(() => _selectedProjectId = null);
                      _applyFilters();
                    },
                  ),
                ],
              ],
            ),
          ),

          // Active Sort Pill
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 2.0,
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: _showSortBottomSheet,
                  borderRadius: BorderRadius.circular(6),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 2.0,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selectedSort.icon,
                          size: 14,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Sort: ${_selectedSort.label}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 4),

          // Task List Body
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
                    onRefresh: () async => _applyFilters(),
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.45,
                          child: Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  _hasActiveFilters
                                      ? Icons.filter_list_off_rounded
                                      : Icons.check_circle_outline_rounded,
                                  size: 64,
                                  color: Colors.grey.shade400,
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  _hasActiveFilters
                                      ? 'No tasks match current filters'
                                      : 'No tasks found',
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _hasActiveFilters
                                      ? 'Try adjusting your search or filters'
                                      : 'Tap the button below to add your first task',
                                  style: TextStyle(color: Colors.grey.shade600),
                                ),
                                const SizedBox(height: 20),
                                if (_hasActiveFilters)
                                  OutlinedButton.icon(
                                    onPressed: _clearAllFilters,
                                    icon: const Icon(
                                      Icons.filter_alt_off_rounded,
                                    ),
                                    label: const Text('Clear Filters'),
                                  )
                                else
                                  ElevatedButton.icon(
                                    onPressed: _openCreateDialog,
                                    icon: const Icon(Icons.add_rounded),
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
                  final tasks = state.tasks;
                  return RefreshIndicator(
                    onRefresh: () async => _applyFilters(),
                    child: ListView.builder(
                      controller: _scrollController,
                      padding: const EdgeInsets.only(top: 4, bottom: 88),
                      itemCount: tasks.length + (state.isLoadingMore ? 1 : 0),
                      itemBuilder: (context, index) {
                        if (index == tasks.length) {
                          return const Padding(
                            padding: EdgeInsets.symmetric(vertical: 16.0),
                            child: Center(
                              child: SizedBox(
                                width: 24,
                                height: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              ),
                            ),
                          );
                        }

                        final task = tasks[index];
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
                    onPressed: _applyFilters,
                    icon: const Icon(Icons.refresh_rounded),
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
