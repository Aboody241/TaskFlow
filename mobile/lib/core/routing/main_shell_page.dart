import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/core/widgets/tap_scale.dart';
import 'package:mobile/features/dashboard/presentation/cubit/dashboard_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_cubit.dart';
import 'package:mobile/features/projects/presentation/cubit/projects_state.dart';
import 'package:mobile/features/projects/presentation/widgets/project_form_dialog.dart';
import 'package:mobile/features/tasks/presentation/cubit/tasks_cubit.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_form_dialog.dart';

/// Navigation shell providing the persistent bottom navigation bar with a curved
/// center floating action button matching the home mockup design.
class MainShellPage extends StatefulWidget {
  const MainShellPage({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  State<MainShellPage> createState() => _MainShellPageState();
}

class _MainShellPageState extends State<MainShellPage> {
  bool _isCreateSheetOpen = false;

  void _onDestinationSelected(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  Future<void> _showCreateSheet(BuildContext context) async {
    if (_isCreateSheetOpen) return;
    setState(() => _isCreateSheetOpen = true);

    try {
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
                  decoration: BoxDecoration(
                    color: AppColors.borderOf(sheetCtx),
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'Create New',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimaryOf(sheetCtx),
                  ),
                ),
                const SizedBox(height: 18),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.badgePurple,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.check_circle_outline_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: const Text(
                    'New Task',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  subtitle: const Text(
                    'Add a task with status, priority, and due date',
                    style: TextStyle(fontSize: 13),
                  ),
                  onTap: () async {
                    Navigator.of(sheetCtx).pop();
                    await _openCreateTask(context);
                  },
                ),
                const SizedBox(height: 8),
                ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  leading: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFE4E6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.work_outline_rounded,
                      color: Color(0xFFE11D48),
                    ),
                  ),
                  title: const Text(
                    'New Project',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  subtitle: const Text(
                    'Group tasks together under a named project',
                    style: TextStyle(fontSize: 13),
                  ),
                  onTap: () async {
                    Navigator.of(sheetCtx).pop();
                    await _openCreateProject(context);
                  },
                ),
                const SizedBox(height: 12),
              ],
            ),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isCreateSheetOpen = false);
      }
    }
  }

  Future<void> _openCreateTask(BuildContext context) async {
    final projectsCubit = context.read<ProjectsCubit>();
    final tasksCubit = context.read<TasksCubit>();
    final dashboardCubit = context.read<DashboardCubit>();

    final projectsState = projectsCubit.state;
    final projects = projectsState is ProjectsLoaded
        ? projectsState.projects
        : null;

    final result = await TaskFormDialog.show(context, projects: projects ?? []);

    if (result != null && context.mounted) {
      final success = await tasksCubit.createTask(
        title: result['title'] as String,
        description: result['description'] as String?,
        projectId: result['project_id'] as String?,
        status: result['status'] as String?,
        priority: result['priority'] as String?,
        dueDate: result['due_date'] != null
            ? DateTime.tryParse(result['due_date'].toString())
            : null,
      );

      if (success && context.mounted) {
        projectsCubit.loadProjects();
        dashboardCubit.loadDashboard();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Task created successfully')),
        );
      }
    }
  }

  Future<void> _openCreateProject(BuildContext context) async {
    final projectsCubit = context.read<ProjectsCubit>();
    final dashboardCubit = context.read<DashboardCubit>();

    final result = await ProjectFormDialog.show(context);

    if (result != null && context.mounted) {
      final success = await projectsCubit.createProject(
        name: result['name']!,
        description: result['description'],
      );

      if (success && context.mounted) {
        dashboardCubit.loadDashboard();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Project created successfully')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentIndex = widget.navigationShell.currentIndex;

    return Scaffold(
      body: widget.navigationShell,
      floatingActionButton: EntranceMotion(
        delay: const Duration(milliseconds: 900),
        fade: false,
        initialScale: 0.0,
        initialRotationTurns: -0.25,
        scaleCurve: AppMotion.entranceScaleCurve,
        child: TapScale(
          child: Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                colors: [Color(0xFF5F33E1), Color(0xFF7A5AF8)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.38),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: RawMaterialButton(
              shape: const CircleBorder(),
              elevation: 0,
              onPressed: () => _showCreateSheet(context),
              child: AnimatedRotation(
                turns: _isCreateSheetOpen ? 0.125 : 0.0,
                duration: AppMotion.durationOf(context, AppMotion.fast),
                curve: AppMotion.entranceScaleCurve,
                child: const Icon(
                  Icons.add_rounded,
                  color: Colors.white,
                  size: 32,
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: BottomAppBar(
        elevation: 8,
        notchMargin: 8,
        shape: const CircularNotchedRectangle(),
        color: AppColors.surfaceOf(context),
        surfaceTintColor: Colors.transparent,
        clipBehavior: Clip.antiAlias,
        child: SizedBox(
          height: 60,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavIcon(
                icon: Icons.home_rounded,
                label: 'Home',
                isSelected: currentIndex == 0,
                onTap: () => _onDestinationSelected(0),
              ),
              const SizedBox(width: 48), // Space for centered FAB
              _NavIcon(
                icon: Icons.person_outline_rounded,
                label: 'Profile',
                isSelected: currentIndex == 1,
                onTap: () => _onDestinationSelected(1),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavIcon extends StatefulWidget {
  const _NavIcon({
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  @override
  State<_NavIcon> createState() => _NavIconState();
}

class _NavIconState extends State<_NavIcon>
    with SingleTickerProviderStateMixin {
  late final AnimationController _bounceController;
  late final Animation<double> _bounceScale;

  @override
  void initState() {
    super.initState();
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    );
    _bounceScale = TweenSequence<double>([
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1.0,
          end: AppMotion.navSelectedScale,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: AppMotion.navSelectedScale,
          end: 1.0,
        ).chain(CurveTween(curve: AppMotion.entranceScaleCurve)),
        weight: 55,
      ),
    ]).animate(_bounceController);
  }

  @override
  void didUpdateWidget(covariant _NavIcon oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!oldWidget.isSelected &&
        widget.isSelected &&
        !AppMotion.isReduced(context)) {
      _bounceController.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _bounceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final targetColor = widget.isSelected
        ? const Color.fromARGB(255, 126, 84, 251)
        : Colors.grey.shade400;
    final reduced = AppMotion.isReduced(context);

    return InkWell(
      onTap: widget.onTap,
      borderRadius: BorderRadius.circular(16),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: TweenAnimationBuilder<Color?>(
          tween: ColorTween(end: targetColor),
          duration: AppMotion.durationOf(context, AppMotion.fast),
          curve: AppMotion.opacityCurve,
          builder: (context, color, _) {
            final effectiveColor = color ?? targetColor;
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ScaleTransition(
                  scale: reduced
                      ? const AlwaysStoppedAnimation<double>(1.0)
                      : _bounceScale,
                  child: Icon(widget.icon, color: effectiveColor, size: 24),
                ),
                const SizedBox(height: 2),
                Text(
                  widget.label,
                  style: TextStyle(
                    color: effectiveColor,
                    fontSize: 10,
                    fontWeight: widget.isSelected
                        ? FontWeight.w700
                        : FontWeight.w500,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
