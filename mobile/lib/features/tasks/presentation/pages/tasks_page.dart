import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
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

    _applyFilters();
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
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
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
                  Center(
                    child: Container(
                      width: 40,
                      height: 4,
                      margin: const EdgeInsets.only(bottom: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade300,
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                  ),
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
                            color: AppColors.textPrimary,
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
        _syncRelatedData();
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
        _syncRelatedData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task updated successfully')),
        );
      }
    }
  }

  Future<void> _confirmDelete(TaskEntity task) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      useRootNavigator: true,
      backgroundColor: AppColors.surfaceOf(context),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40,
                height: 4,
                margin: const EdgeInsets.only(bottom: 16),
                decoration: BoxDecoration(
                  color: AppColors.borderOf(sheetCtx),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: AppColors.isDark(sheetCtx)
                      ? const Color(0xFF451A1A)
                      : const Color(0xFFFEE4E2),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.delete_outline_rounded,
                  color: Color(0xFFD92D20),
                  size: 28,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Delete Task',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryOf(sheetCtx),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Are you sure you want to permanently delete "${task.title}"?',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondaryOf(sheetCtx),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(false),
                      style: OutlinedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        foregroundColor: AppColors.textPrimaryOf(sheetCtx),
                        side: BorderSide(color: AppColors.borderOf(sheetCtx)),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text('Cancel'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () => Navigator.of(sheetCtx).pop(true),
                      style: ElevatedButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                        backgroundColor: const Color(0xFFD92D20),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: const Text(
                        'Delete',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );

    if (confirmed == true && mounted) {
      final success = await context.read<TasksCubit>().deleteTask(task.id);
      if (success && mounted) {
        _syncRelatedData();
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Task deleted')));
      }
    }
  }

  void _syncRelatedData() {
    context.read<ProjectsCubit>().loadProjects();
    try {
      context.read<DashboardCubit>().loadDashboard();
    } catch (_) {
      // DashboardCubit may not be provided in isolated widget tests.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.isDark(context)
          ? AppColors.backgroundDark
          : const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              _selectedProjectId != null ? 'Project Tasks' : 'All Tasks',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimaryOf(context),
              ),
            ),
            BlocBuilder<TasksCubit, TasksState>(
              builder: (context, state) {
                if (state is TasksLoaded) {
                  final total = state.tasks.length;
                  final completed = state.tasks
                      .where((t) => t.isCompleted)
                      .length;
                  return Text(
                    '$total tasks · $completed completed',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: AppColors.textSecondaryOf(context),
                    ),
                  );
                }
                return Text(
                  'Manage and track your tasks',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.normal,
                    color: AppColors.textSecondaryOf(context),
                  ),
                );
              },
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: const Icon(
                Icons.sort_rounded,
                size: 20,
                color: AppColors.primary,
              ),
            ),
            tooltip: 'Sort Tasks',
            onPressed: _showSortBottomSheet,
          ),
          IconButton(
            icon: Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                shape: BoxShape.circle,
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Icon(
                Icons.refresh_rounded,
                size: 20,
                color: AppColors.textSecondaryOf(context),
              ),
            ),
            tooltip: 'Refresh',
            onPressed: _applyFilters,
          ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tasks_fab',
        onPressed: _openCreateDialog,
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 3,
        icon: const Icon(Icons.add_rounded),
        label: const Text(
          'New Task',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          // Search Bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.borderOf(context)),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.02),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: TextField(
                controller: _searchController,
                style: TextStyle(color: AppColors.textPrimaryOf(context)),
                decoration: InputDecoration(
                  hintText: 'Search tasks by title...',
                  hintStyle: TextStyle(
                    fontSize: 14,
                    color: Colors.grey.shade400,
                  ),
                  prefixIcon: const Icon(
                    Icons.search_rounded,
                    color: AppColors.primary,
                  ),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(
                            Icons.clear_rounded,
                            color: Colors.grey,
                          ),
                          onPressed: () {
                            _searchController.clear();
                            _applyFilters();
                          },
                        )
                      : null,
                  border: InputBorder.none,
                  enabledBorder: InputBorder.none,
                  focusedBorder: InputBorder.none,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                ),
                onChanged: _onSearchChanged,
                onSubmitted: (_) => _applyFilters(),
              ),
            ),
          ),

          // Primary Status Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 16.0,
              vertical: 4.0,
            ),
            child: Row(
              children: [
                _buildStatusTab(
                  label: 'All Status',
                  isSelected: _selectedStatus == null && _isOverdue == null,
                  onTap: () {
                    setState(() {
                      _selectedStatus = null;
                      _isOverdue = null;
                    });
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),
                _buildStatusTab(
                  label: 'To Do',
                  isSelected: _selectedStatus == 'todo',
                  onTap: () {
                    setState(() => _selectedStatus = 'todo');
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),
                _buildStatusTab(
                  label: 'In Progress',
                  isSelected: _selectedStatus == 'in_progress',
                  onTap: () {
                    setState(() => _selectedStatus = 'in_progress');
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),
                _buildStatusTab(
                  label: 'Completed',
                  isSelected: _selectedStatus == 'completed',
                  onTap: () {
                    setState(() => _selectedStatus = 'completed');
                    _applyFilters();
                  },
                ),
              ],
            ),
          ),

          // Secondary Filter Chips Row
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
                    avatar: const Icon(
                      Icons.filter_alt_off_rounded,
                      size: 14,
                      color: AppColors.primary,
                    ),
                    label: const Text(
                      'Reset',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primary,
                      ),
                    ),
                    onPressed: _clearAllFilters,
                    backgroundColor: AppColors.cardPurpleOf(context),
                    side: BorderSide.none,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],

                // Overdue Quick Filter
                FilterChip(
                  avatar: Icon(
                    Icons.warning_amber_rounded,
                    size: 15,
                    color: _isOverdue == true
                        ? Colors.red.shade700
                        : AppColors.textSecondaryOf(context),
                  ),
                  label: const Text('Overdue'),
                  selected: _isOverdue == true,
                  selectedColor: Colors.red.shade50,
                  checkmarkColor: Colors.red.shade700,
                  backgroundColor: AppColors.surfaceOf(context),
                  side: BorderSide(
                    color: _isOverdue == true
                        ? Colors.red.shade300
                        : AppColors.borderOf(context),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    color: _isOverdue == true
                        ? Colors.red.shade900
                        : AppColors.textSecondaryOf(context),
                    fontWeight: _isOverdue == true
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                  onSelected: (selected) {
                    setState(() => _isOverdue = selected ? true : null);
                    _applyFilters();
                  },
                ),
                const SizedBox(width: 8),

                // Priority Filter Chips
                FilterChip(
                  avatar: const CircleAvatar(
                    radius: 3.5,
                    backgroundColor: AppColors.priorityHigh,
                  ),
                  label: const Text('High Priority'),
                  selected: _selectedPriority == 'high',
                  selectedColor: const Color(0xFFFEF2F2),
                  checkmarkColor: AppColors.priorityHigh,
                  backgroundColor: AppColors.surfaceOf(context),
                  side: BorderSide(
                    color: _selectedPriority == 'high'
                        ? AppColors.priorityHigh.withValues(alpha: 0.5)
                        : AppColors.borderOf(context),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: _selectedPriority == 'high'
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: _selectedPriority == 'high'
                        ? AppColors.priorityHigh
                        : AppColors.textSecondaryOf(context),
                  ),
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
                    radius: 3.5,
                    backgroundColor: AppColors.priorityMedium,
                  ),
                  label: const Text('Medium Priority'),
                  selected: _selectedPriority == 'medium',
                  selectedColor: const Color(0xFFFFFBEB),
                  checkmarkColor: AppColors.priorityMedium,
                  backgroundColor: AppColors.surfaceOf(context),
                  side: BorderSide(
                    color: _selectedPriority == 'medium'
                        ? AppColors.priorityMedium.withValues(alpha: 0.5)
                        : AppColors.borderOf(context),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: _selectedPriority == 'medium'
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: _selectedPriority == 'medium'
                        ? AppColors.priorityMedium
                        : AppColors.textSecondaryOf(context),
                  ),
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
                    radius: 3.5,
                    backgroundColor: AppColors.priorityLow,
                  ),
                  label: const Text('Low Priority'),
                  selected: _selectedPriority == 'low',
                  selectedColor: const Color(0xFFF0F9FF),
                  checkmarkColor: AppColors.priorityLow,
                  backgroundColor: AppColors.surfaceOf(context),
                  side: BorderSide(
                    color: _selectedPriority == 'low'
                        ? AppColors.priorityLow.withValues(alpha: 0.5)
                        : AppColors.borderOf(context),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: _selectedPriority == 'low'
                        ? FontWeight.w700
                        : FontWeight.w500,
                    color: _selectedPriority == 'low'
                        ? AppColors.priorityLow
                        : AppColors.textSecondaryOf(context),
                  ),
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
                    avatar: const Icon(
                      Icons.folder_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    backgroundColor: AppColors.cardPurpleOf(context),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                    side: BorderSide.none,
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
              vertical: 4.0,
            ),
            child: Row(
              children: [
                InkWell(
                  onTap: _showSortBottomSheet,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4.0,
                      vertical: 2.0,
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _selectedSort.icon,
                          size: 13,
                          color: AppColors.textSecondary,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          'Sort: ${_selectedSort.label}',
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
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
                  return const Center(
                    child: CircularProgressIndicator(color: AppColors.primary),
                  );
                }

                if (state is TasksEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => _applyFilters(),
                    color: AppColors.primary,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        SizedBox(
                          height: MediaQuery.of(context).size.height * 0.45,
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32.0,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Container(
                                    width: 80,
                                    height: 80,
                                    decoration: BoxDecoration(
                                      color: AppColors.badgePurple,
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      _hasActiveFilters
                                          ? Icons.filter_list_off_rounded
                                          : Icons.task_alt_rounded,
                                      size: 40,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    _hasActiveFilters
                                        ? 'No matching tasks found'
                                        : 'No tasks found',
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _hasActiveFilters
                                        ? 'Try clearing or modifying your filter criteria'
                                        : 'Organize your day by creating your first task',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  if (_hasActiveFilters)
                                    OutlinedButton.icon(
                                      onPressed: _clearAllFilters,
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: AppColors.primary,
                                        side: const BorderSide(
                                          color: AppColors.primary,
                                        ),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.filter_alt_off_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Clear Filters'),
                                    )
                                  else
                                    ElevatedButton.icon(
                                      onPressed: _openCreateDialog,
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: AppColors.primary,
                                        foregroundColor: Colors.white,
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 24,
                                          vertical: 12,
                                        ),
                                      ),
                                      icon: const Icon(
                                        Icons.add_rounded,
                                        size: 18,
                                      ),
                                      label: const Text('Create Task'),
                                    ),
                                ],
                              ),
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
                    color: AppColors.primary,
                    child: Column(
                      children: [
                        if (state.isFromCache)
                          const OfflineBanner(
                            message:
                                'Offline Mode — Showing cached tasks (Read-only)',
                          ),
                        Expanded(
                          child: ListView.builder(
                            controller: _scrollController,
                            padding: const EdgeInsets.only(top: 4, bottom: 88),
                            itemCount:
                                tasks.length + (state.isLoadingMore ? 1 : 0),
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
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                );
                              }

                              final task = tasks[index];
                              return TaskTile(
                                task: task,
                                onStatusToggle: () async {
                                  await context
                                      .read<TasksCubit>()
                                      .toggleTaskStatus(task);
                                  if (mounted) {
                                    _syncRelatedData();
                                  }
                                },
                                onTap: () => _openEditDialog(task),
                                onDelete: () => _confirmDelete(task),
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

  Widget _buildStatusTab({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.primary : AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? AppColors.primary : AppColors.borderOf(context),
          ),
          boxShadow: isSelected
              ? [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.25),
                    blurRadius: 8,
                    offset: const Offset(0, 3),
                  ),
                ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : AppColors.textSecondaryOf(context),
          ),
        ),
      ),
    );
  }
}
