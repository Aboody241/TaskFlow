import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/animated_count_text.dart';
import 'package:mobile/core/widgets/app_lottie_empty.dart';
import 'package:mobile/core/widgets/app_lottie_loader.dart';
import 'package:mobile/core/widgets/celebration_overlay.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/core/widgets/offline_banner.dart';
import 'package:mobile/core/widgets/tap_scale.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/projects/presentation/widgets/delete_project_dialog.dart';
import 'package:mobile/features/projects/presentation/widgets/project_form_dialog.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_state.dart';
import 'package:mobile/features/tasks/presentation/widgets/animated_task_list.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_form_dialog.dart';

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
  const TasksPage({
    this.initialProjectId,
    this.initialProjectName,
    super.key,
  });

  final String? initialProjectId;
  final String? initialProjectName;

  @override
  State<TasksPage> createState() => _TasksPageState();
}

class _TasksPageState extends State<TasksPage> with TickerProviderStateMixin {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  final _scrollController = ScrollController();
  Timer? _searchDebounce;

  late final AnimationController _searchBounceController;
  late final AnimationController _resetShakeController;

  // Keys for scrolling selected filter chips into view.
  final _statusAllKey = GlobalKey();
  final _statusTodoKey = GlobalKey();
  final _statusInProgressKey = GlobalKey();
  final _statusCompletedKey = GlobalKey();
  final _overdueChipKey = GlobalKey();
  final _priorityHighKey = GlobalKey();
  final _priorityMediumKey = GlobalKey();
  final _priorityLowKey = GlobalKey();

  // Optimistic completion + rapid-tap synchronization state.
  final Map<String, TaskStatus> _optimisticStatuses = {};
  final Map<String, int> _tapGenerations = {};
  final Map<String, Future<void>> _statusSaveChains = {};
  final Map<String, Timer> _counterUpdateTimers = {};
  final Map<String, Timer> _postCompletionTimers = {};

  TasksLoaded? _lastLoadedState;
  String? _highlightedTaskId;
  Timer? _highlightTimer;
  bool _isSearchFocused = false;
  bool _isFabExtended = true;
  bool _hasLoadedOnce = false;
  final Map<String, double> _lastProjectPercentages = {};
  bool? _wasProjectViewAllDone;
  int _projectCelebrationTrigger = 0;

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
    _searchFocusNode.addListener(_onSearchFocusChanged);

    final projectsState = context.read<ProjectsCubit>().state;
    if (projectsState is ProjectsLoaded) {
      for (final p in projectsState.projects) {
        _lastProjectPercentages[p.id] = p.completionPercentage;
      }
    }

    _searchBounceController = AnimationController(
      vsync: this,
      duration: AppMotion.entrance,
    );
    _resetShakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 280),
    );

    _applyFilters();
    context.read<ProjectsCubit>().loadProjects();
  }

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _highlightTimer?.cancel();
    for (final timer in _counterUpdateTimers.values) {
      timer.cancel();
    }
    for (final timer in _postCompletionTimers.values) {
      timer.cancel();
    }
    _searchFocusNode.removeListener(_onSearchFocusChanged);
    _searchFocusNode.dispose();
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchBounceController.dispose();
    _resetShakeController.dispose();
    super.dispose();
  }

  void _onSearchFocusChanged() {
    final focused = _searchFocusNode.hasFocus;
    if (focused == _isSearchFocused) return;
    setState(() => _isSearchFocused = focused);
    if (focused && !AppMotion.isReduced(context)) {
      _searchBounceController.forward(from: 0);
    }
  }

  void _onScroll() {
    if (_scrollController.hasClients) {
      final direction = _scrollController.position.userScrollDirection;
      if (direction == ScrollDirection.reverse && _isFabExtended) {
        setState(() => _isFabExtended = false);
      } else if (direction == ScrollDirection.forward && !_isFabExtended) {
        setState(() => _isFabExtended = true);
      }

      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        context.read<TasksCubit>().loadMoreTasks();
      }
    }
  }

  void _scrollChipIntoView(GlobalKey key) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final ctx = key.currentContext;
      if (ctx == null || !mounted) return;
      Scrollable.ensureVisible(
        ctx,
        duration: AppMotion.durationOf(context, AppMotion.fast),
        curve: AppMotion.entranceSlideCurve,
        alignment: 0.5,
      );
    });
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
    if (!AppMotion.isReduced(context)) {
      _resetShakeController.forward(from: 0);
    }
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

  void _handleTaskToggle(TaskEntity task) {
    final tasksCubit = context.read<TasksCubit>();
    final currentStatus = _optimisticStatuses[task.id] ?? task.status;
    final targetStatus = currentStatus == TaskStatus.completed
        ? TaskStatus.todo
        : TaskStatus.completed;
    final isCompleting = targetStatus == TaskStatus.completed;

    final gen = (_tapGenerations[task.id] ?? 0) + 1;
    _tapGenerations[task.id] = gen;
    _counterUpdateTimers[task.id]?.cancel();
    _postCompletionTimers[task.id]?.cancel();

    setState(() {
      _optimisticStatuses[task.id] = targetStatus;
    });

    final reduced = AppMotion.isReduced(context);

    // Save immediately without waiting for the animation. Serialize per task ID
    // so rapid taps never resolve out of order.
    final prevChain = _statusSaveChains[task.id] ?? Future<void>.value();
    final saveFuture = prevChain.then((_) async {
      if (!mounted) return;
      final ok = await tasksCubit.saveTaskStatusOnly(
        id: task.id,
        status: targetStatus.value,
      );
      if (!ok && mounted && _tapGenerations[task.id] == gen) {
        _counterUpdateTimers[task.id]?.cancel();
        _postCompletionTimers[task.id]?.cancel();
        setState(() => _optimisticStatuses.remove(task.id));
        await tasksCubit.loadTasks();
      }
    });
    _statusSaveChains[task.id] = saveFuture;

    // Flip "N completed" counter at 500ms on complete (or 200ms on undo).
    final counterDelay = reduced
        ? Duration.zero
        : Duration(milliseconds: isCompleting ? 500 : 200);
    _counterUpdateTimers[task.id] = Timer(counterDelay, () {
      if (!mounted || _tapGenerations[task.id] != gen) return;
      tasksCubit.applyInPlaceTaskStatus(id: task.id, status: targetStatus);
    });

    // Wait for completion animation (600ms) or undo reverse (250ms) before
    // moving or filtering the card out.
    final commitDelay = reduced
        ? Duration.zero
        : Duration(milliseconds: isCompleting ? 620 : 270);
    _postCompletionTimers[task.id] = Timer(commitDelay, () async {
      await saveFuture;
      if (!mounted || _tapGenerations[task.id] != gen) return;
      setState(() => _optimisticStatuses.remove(task.id));
      tasksCubit.applyInPlaceTaskStatus(id: task.id, status: targetStatus);
      tasksCubit.commitPendingTaskOrder();
      _syncRelatedData();
    });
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
                        Text(
                          'Sort Tasks',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textPrimaryOf(bottomSheetContext),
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
                            : AppColors.textSecondaryOf(bottomSheetContext),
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
    final tasksCubit = context.read<TasksCubit>();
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
      final success = await tasksCubit.createTask(
        title: result['title'] as String,
        description: result['description'] as String?,
        projectId: result['project_id'] as String?,
        status: result['status'] as String?,
        priority: result['priority'] as String?,
        dueDate: result['due_date'] as DateTime?,
      );
      if (success && mounted) {
        final createdId = tasksCubit.consumeLastCreatedTaskId();
        if (createdId != null) {
          _triggerCreatedHighlight(createdId);
        }
        _syncRelatedData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task created successfully')),
        );
      }
    }
  }

  void _triggerCreatedHighlight(String taskId) {
    _highlightTimer?.cancel();
    setState(() => _highlightedTaskId = taskId);
    _highlightTimer = Timer(
      AppMotion.durationOf(context, AppMotion.createdHighlight),
      () {
        if (mounted) {
          setState(() => _highlightedTaskId = null);
        }
      },
    );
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
      final tasksCubit = context.read<TasksCubit>();
      final success = await tasksCubit.deleteTaskOnly(task.id);
      if (success && mounted) {
        tasksCubit.removeTaskLocally(task.id);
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

  List<TaskEntity> _withOptimisticStatuses(List<TaskEntity> tasks) {
    if (_optimisticStatuses.isEmpty) return tasks;
    return tasks.map((task) {
      final override = _optimisticStatuses[task.id];
      return override != null ? task.copyWith(status: override) : task;
    }).toList();
  }

  ProjectEntity? _resolveProjectEntity(BuildContext context, {bool listen = true}) {
    final projectId = _selectedProjectId;
    if (projectId == null) return null;

    final projectsState = listen
        ? context.watch<ProjectsCubit>().state
        : context.read<ProjectsCubit>().state;
    if (projectsState is ProjectsLoaded) {
      for (final project in projectsState.projects) {
        if (project.id == projectId) {
          return project;
        }
      }
    }
    if (widget.initialProjectName != null &&
        widget.initialProjectName!.trim().isNotEmpty) {
      return ProjectEntity(id: projectId, name: widget.initialProjectName!);
    }
    return ProjectEntity(id: projectId, name: 'Project');
  }

  String? _resolveProjectName(BuildContext context) {
    final project = _resolveProjectEntity(context);
    if (project == null) return null;
    if (project.name.trim().isNotEmpty && project.name != 'Project') {
      return project.name;
    }
    return null;
  }

  Future<void> _showProjectSettingsSheet() async {
    final project = _resolveProjectEntity(context, listen: false);
    if (project == null) return;

    await showModalBottomSheet<void>(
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
              Text(
                'Project Settings',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryOf(sheetCtx),
                ),
              ),
              const SizedBox(height: 14),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: AppColors.badgePurpleOf(sheetCtx),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                  ),
                ),
                title: const Text(
                  'Edit / Rename Project',
                  style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                ),
                subtitle: const Text(
                  'Update project name or description',
                  style: TextStyle(fontSize: 12.5),
                ),
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  await _editCurrentProject(project);
                },
              ),
              const SizedBox(height: 6),
              ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 4,
                ),
                leading: Container(
                  width: 42,
                  height: 42,
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEE4E2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.delete_outline_rounded,
                    color: Color(0xFFD92D20),
                  ),
                ),
                title: const Text(
                  'Delete Project',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                    color: Color(0xFFD92D20),
                  ),
                ),
                subtitle: const Text(
                  'Remove this project and manage its tasks',
                  style: TextStyle(fontSize: 12.5),
                ),
                onTap: () async {
                  Navigator.of(sheetCtx).pop();
                  await _deleteCurrentProject(project);
                },
              ),
              const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _editCurrentProject(ProjectEntity project) async {
    final result = await ProjectFormDialog.show(context, project: project);
    if (result != null && mounted) {
      final success = await context.read<ProjectsCubit>().updateProject(
        id: project.id,
        name: result['name']!,
        description: result['description'],
      );
      if (success && mounted) {
        _syncRelatedData();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project updated successfully')),
        );
      }
    }
  }

  Future<void> _deleteCurrentProject(ProjectEntity project) async {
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
        try {
          context.read<DashboardCubit>().loadDashboard();
        } catch (_) {}
        Navigator.of(context).pop();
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

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final reduced = AppMotion.isReduced(context);
    final projectName = _resolveProjectName(context);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.backgroundDark
          : const Color(0xFFF8F9FE),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        systemOverlayStyle: isDark
            ? SystemUiOverlayStyle.light
            : SystemUiOverlayStyle.dark,
        title: EntranceMotion(
          duration: AppMotion.entrance,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _selectedProjectId != null
                    ? (projectName ?? 'Project Tasks')
                    : 'All Tasks',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
              BlocBuilder<TasksCubit, TasksState>(
                builder: (context, state) {
                  final loaded = state is TasksLoaded
                      ? state
                      : _lastLoadedState;
                  if (loaded != null && state is! TasksEmpty) {
                    final total = loaded.tasks.length;
                    final completed = loaded.tasks
                        .where((t) => t.isCompleted)
                        .length;
                    final subtitleStyle = TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.normal,
                      color: AppColors.textSecondaryOf(context),
                    );
                    return Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('$total tasks · ', style: subtitleStyle),
                        AnimatedCountText(
                          count: completed,
                          suffix: ' completed',
                          style: subtitleStyle,
                        ),
                      ],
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
        ),
        actions: [
          TapScale(
            child: IconButton(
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
          ),
          if (_selectedProjectId != null)
            TapScale(
              child: IconButton(
                icon: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceOf(context),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.borderOf(context)),
                  ),
                  child: Icon(
                    Icons.settings_outlined,
                    size: 20,
                    color: AppColors.textSecondaryOf(context),
                  ),
                ),
                tooltip: 'Project Settings',
                onPressed: _showProjectSettingsSheet,
              ),
            ),
          const SizedBox(width: 8),
        ],
      ),
      floatingActionButton: BlocBuilder<TasksCubit, TasksState>(
        builder: (context, state) {
          if (state is TasksEmpty && !_hasActiveFilters) {
            return const SizedBox.shrink();
          }
          return TapScale(
            child: FloatingActionButton.extended(
              heroTag: 'tasks_fab',
              onPressed: _openCreateDialog,
              isExtended: _isFabExtended,
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 3,
              icon: const Icon(Icons.add_rounded),
              label: const Text(
                'New Task',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
            ),
          );
        },
      ),
      body: BlocListener<ProjectsCubit, ProjectsState>(
        listenWhen: (_, current) => current is ProjectsLoaded,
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
                // Skip if TasksLoaded already celebrated the current project view.
                if (_selectedProjectId != project.id ||
                    _wasProjectViewAllDone != true) {
                  completedAProject = true;
                }
              }
            }
            if (completedAProject) {
              setState(() => _projectCelebrationTrigger++);
            }
          }
        },
        child: Stack(
          children: [
            Column(
              children: [
          // Search Bar
          EntranceMotion(
            delay: const Duration(milliseconds: 80),
            slideOffset: const Offset(0, 10),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: AnimatedContainer(
                duration: AppMotion.durationOf(context, AppMotion.fast),
                curve: AppMotion.opacityCurve,
                decoration: BoxDecoration(
                  color: AppColors.surfaceOf(context),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: _isSearchFocused
                        ? AppColors.primary
                        : AppColors.borderOf(context),
                    width: _isSearchFocused ? 1.5 : 1.0,
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: _isSearchFocused
                          ? AppColors.primary.withValues(alpha: 0.1)
                          : Colors.black.withValues(alpha: 0.02),
                      blurRadius: _isSearchFocused ? 12 : 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: TextField(
                  controller: _searchController,
                  focusNode: _searchFocusNode,
                  style: TextStyle(color: AppColors.textPrimaryOf(context)),
                  decoration: InputDecoration(
                    hintText: 'Search tasks by title...',
                    hintStyle: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade400,
                    ),
                    prefixIcon: AnimatedBuilder(
                      animation: _searchBounceController,
                      builder: (context, child) {
                        final t = _searchBounceController.value;
                        final scale = (t == 0 || t == 1 || reduced)
                            ? 1.0
                            : 1.0 + 0.22 * math.sin(t * math.pi);
                        return Transform.scale(scale: scale, child: child);
                      },
                      child: const Icon(
                        Icons.search_rounded,
                        color: AppColors.primary,
                      ),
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
          ),

          // Primary Status Tabs
          EntranceMotion(
            delay: const Duration(milliseconds: 140),
            slideOffset: const Offset(28, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 4.0,
              ),
              child: Row(
                children: [
                  _buildStatusTab(
                    chipKey: _statusAllKey,
                    label: 'All Status',
                    isSelected: _selectedStatus == null && _isOverdue == null,
                    onTap: () {
                      setState(() {
                        _selectedStatus = null;
                        _isOverdue = null;
                      });
                      _scrollChipIntoView(_statusAllKey);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatusTab(
                    chipKey: _statusTodoKey,
                    label: 'To Do',
                    isSelected: _selectedStatus == 'todo',
                    onTap: () {
                      setState(() => _selectedStatus = 'todo');
                      _scrollChipIntoView(_statusTodoKey);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatusTab(
                    chipKey: _statusInProgressKey,
                    label: 'In Progress',
                    isSelected: _selectedStatus == 'in_progress',
                    onTap: () {
                      setState(() => _selectedStatus = 'in_progress');
                      _scrollChipIntoView(_statusInProgressKey);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(width: 8),
                  _buildStatusTab(
                    chipKey: _statusCompletedKey,
                    label: 'Completed',
                    isSelected: _selectedStatus == 'completed',
                    onTap: () {
                      setState(() => _selectedStatus = 'completed');
                      _scrollChipIntoView(_statusCompletedKey);
                      _applyFilters();
                    },
                  ),
                ],
              ),
            ),
          ),

          // Secondary Filter Chips Row
          EntranceMotion(
            delay: const Duration(milliseconds: 200),
            slideOffset: const Offset(28, 0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(
                horizontal: 16.0,
                vertical: 4.0,
              ),
              child: Row(
                children: [
                  // Reset / Clear button if filters applied
                  AnimatedSize(
                    duration: AppMotion.durationOf(context, AppMotion.fast),
                    curve: AppMotion.entranceSlideCurve,
                    child: _hasActiveFilters
                        ? Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ActionChip(
                              avatar: AnimatedBuilder(
                                animation: _resetShakeController,
                                builder: (context, child) {
                                  final dx =
                                      math.sin(
                                        _resetShakeController.value *
                                            math.pi *
                                            4,
                                      ) *
                                      3.5;
                                  return Transform.translate(
                                    offset: Offset(dx, 0),
                                    child: child,
                                  );
                                },
                                child: const Icon(
                                  Icons.filter_alt_off_rounded,
                                  size: 14,
                                  color: AppColors.primary,
                                ),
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
                          )
                        : const SizedBox.shrink(),
                  ),

                  // Overdue Quick Filter
                  _buildAnimatedFilterChip(
                    chipKey: _overdueChipKey,
                    label: 'Overdue',
                    isSelected: _isOverdue == true,
                    selectedBg: Colors.red.shade50,
                    selectedBorder: Colors.red.shade300,
                    selectedTextColor: Colors.red.shade900,
                    leading: Icon(
                      Icons.warning_amber_rounded,
                      size: 15,
                      color: _isOverdue == true
                          ? Colors.red.shade700
                          : AppColors.textSecondaryOf(context),
                    ),
                    onTap: () {
                      final next = _isOverdue != true;
                      setState(() => _isOverdue = next ? true : null);
                      _scrollChipIntoView(_overdueChipKey);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(width: 8),

                  // Priority Filter Chips
                  _buildAnimatedFilterChip(
                    chipKey: _priorityHighKey,
                    label: 'High Priority',
                    isSelected: _selectedPriority == 'high',
                    selectedBg: const Color(0xFFFEF2F2),
                    selectedBorder: AppColors.priorityHigh.withValues(
                      alpha: 0.5,
                    ),
                    selectedTextColor: AppColors.priorityHigh,
                    leading: const CircleAvatar(
                      radius: 3.5,
                      backgroundColor: AppColors.priorityHigh,
                    ),
                    onTap: () {
                      final next = _selectedPriority != 'high';
                      setState(() => _selectedPriority = next ? 'high' : null);
                      _scrollChipIntoView(_priorityHighKey);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(width: 8),

                  _buildAnimatedFilterChip(
                    chipKey: _priorityMediumKey,
                    label: 'Medium Priority',
                    isSelected: _selectedPriority == 'medium',
                    selectedBg: const Color(0xFFFFFBEB),
                    selectedBorder: AppColors.priorityMedium.withValues(
                      alpha: 0.5,
                    ),
                    selectedTextColor: AppColors.priorityMedium,
                    leading: const CircleAvatar(
                      radius: 3.5,
                      backgroundColor: AppColors.priorityMedium,
                    ),
                    onTap: () {
                      final next = _selectedPriority != 'medium';
                      setState(
                        () => _selectedPriority = next ? 'medium' : null,
                      );
                      _scrollChipIntoView(_priorityMediumKey);
                      _applyFilters();
                    },
                  ),
                  const SizedBox(width: 8),

                  _buildAnimatedFilterChip(
                    chipKey: _priorityLowKey,
                    label: 'Low Priority',
                    isSelected: _selectedPriority == 'low',
                    selectedBg: const Color(0xFFF0F9FF),
                    selectedBorder: AppColors.priorityLow.withValues(
                      alpha: 0.5,
                    ),
                    selectedTextColor: AppColors.priorityLow,
                    leading: const CircleAvatar(
                      radius: 3.5,
                      backgroundColor: AppColors.priorityLow,
                    ),
                    onTap: () {
                      final next = _selectedPriority != 'low';
                      setState(() => _selectedPriority = next ? 'low' : null);
                      _scrollChipIntoView(_priorityLowKey);
                      _applyFilters();
                    },
                  ),

                  // Project Chip
                  if (_selectedProjectId != null) ...[
                    const SizedBox(width: 8),
                    InputChip(
                      label: Text(projectName ?? 'Project Filter'),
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
                if (state is TasksLoaded) {
                  _lastLoadedState = state;
                  _hasLoadedOnce = true;

                  if (_selectedProjectId != null &&
                      _selectedStatus == null &&
                      _selectedPriority == null &&
                      _isOverdue == null &&
                      _searchController.text.trim().isEmpty) {
                    final allDone =
                        state.tasks.isNotEmpty &&
                        state.tasks.every((t) => t.isCompleted);
                    final prevAllDone = _wasProjectViewAllDone;
                    _wasProjectViewAllDone = allDone;
                    if (prevAllDone == false && allDone) {
                      setState(() => _projectCelebrationTrigger++);
                    }
                  }
                } else if (state is TasksEmpty) {
                  _lastLoadedState = null;
                  _hasLoadedOnce = true;
                  _wasProjectViewAllDone = null;
                }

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
                if (state is TasksLoading && _lastLoadedState == null) {
                  return const Center(child: AppLottieLoader());
                }

                if (state is TasksEmpty) {
                  return RefreshIndicator(
                    onRefresh: () async => _applyFilters(),
                    color: AppColors.primary,
                    child: ListView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(
                            minHeight: MediaQuery.of(context).size.height * 0.45,
                          ),
                          child: Center(
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 32.0,
                                vertical: 16.0,
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  AppLottieEmpty(
                                    size: 130,
                                    fallbackIcon: _hasActiveFilters
                                        ? Icons.filter_list_off_rounded
                                        : Icons.task_alt_rounded,
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    _hasActiveFilters
                                        ? 'No matching tasks found'
                                        : 'No tasks found',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      color: AppColors.textPrimaryOf(context),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _hasActiveFilters
                                        ? 'Try clearing or modifying your filter criteria'
                                        : 'Organize your day by creating your first task',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(
                                      fontSize: 14,
                                      color: AppColors.textSecondaryOf(context),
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

                final loadedState = state is TasksLoaded
                    ? state
                    : (state is TasksLoading ? _lastLoadedState : null);

                if (loadedState != null) {
                  final tasks = _withOptimisticStatuses(loadedState.tasks);
                  return RefreshIndicator(
                    onRefresh: () async => _applyFilters(),
                    color: AppColors.primary,
                    child: Column(
                      children: [
                        if (loadedState.isFromCache)
                          const OfflineBanner(
                            message:
                                'Offline Mode — Showing cached tasks (Read-only)',
                          ),
                        Expanded(
                          child: AnimatedTaskList(
                            tasks: tasks,
                            scrollController: _scrollController,
                            isLoadingMore: loadedState.isLoadingMore,
                            highlightedTaskId: _highlightedTaskId,
                            animateInitialEntrance: !_hasLoadedOnce,
                            onStatusToggle: _handleTaskToggle,
                            onTap: _openEditDialog,
                            onDelete: _confirmDelete,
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
            CelebrationOverlay(trigger: _projectCelebrationTrigger),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusTab({
    required GlobalKey chipKey,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: chipKey,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.durationOf(context, AppMotion.fast),
        curve: AppMotion.opacityCurve,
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

  Widget _buildAnimatedFilterChip({
    required GlobalKey chipKey,
    required String label,
    required bool isSelected,
    required Color selectedBg,
    required Color selectedBorder,
    required Color selectedTextColor,
    required Widget leading,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      key: chipKey,
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.durationOf(context, AppMotion.fast),
        curve: AppMotion.opacityCurve,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected ? selectedBg : AppColors.surfaceOf(context),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? selectedBorder : AppColors.borderOf(context),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            leading,
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                color: isSelected
                    ? selectedTextColor
                    : AppColors.textSecondaryOf(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
