import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/tap_scale.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/widgets/animated_strikethrough_text.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_completion_checkbox.dart';

class TaskTile extends StatefulWidget {
  const TaskTile({
    required this.task,
    required this.onStatusToggle,
    required this.onTap,
    required this.onDelete,
    this.isHighlighted = false,
    super.key,
  });

  final TaskEntity task;
  final VoidCallback onStatusToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;
  final bool isHighlighted;

  @override
  State<TaskTile> createState() => _TaskTileState();
}

class _TaskTileState extends State<TaskTile>
    with SingleTickerProviderStateMixin {
  late final AnimationController _completionController;
  late bool _lastCompleted;
  bool _showParticles = false;

  @override
  void initState() {
    super.initState();
    _lastCompleted = widget.task.isCompleted;
    _completionController = AnimationController(
      vsync: this,
      duration: AppMotion.celebrateTask,
      reverseDuration: AppMotion.undoComplete,
      value: _lastCompleted ? 1.0 : 0.0,
    );
  }

  @override
  void didUpdateWidget(covariant TaskTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    final isNowCompleted = widget.task.isCompleted;
    if (oldWidget.task.id != widget.task.id) {
      _lastCompleted = isNowCompleted;
      _showParticles = false;
      _completionController.value = isNowCompleted ? 1.0 : 0.0;
      return;
    }

    if (isNowCompleted != _lastCompleted) {
      _lastCompleted = isNowCompleted;
      if (AppMotion.isReduced(context)) {
        _showParticles = false;
        _completionController.value = isNowCompleted ? 1.0 : 0.0;
        return;
      }

      if (isNowCompleted) {
        HapticFeedback.lightImpact();
        _showParticles = true;
        _completionController.forward();
      } else {
        _showParticles = false;
        _completionController.reverse();
      }
    }
  }

  @override
  void dispose() {
    _completionController.dispose();
    super.dispose();
  }

  Color _getPriorityColor(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return AppColors.priorityHigh;
      case TaskPriority.medium:
        return AppColors.priorityMedium;
      case TaskPriority.low:
        return AppColors.priorityLow;
    }
  }

  Color _getPriorityBg(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return const Color(0xFFFEF2F2);
      case TaskPriority.medium:
        return const Color(0xFFFFFBEB);
      case TaskPriority.low:
        return const Color(0xFFF0F9FF);
    }
  }

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final dateFormat = DateFormat('MMM d, yyyy');
    final priorityColor = _getPriorityColor(task.priority);
    final priorityBg = _getPriorityBg(task.priority);
    final reduced = AppMotion.isReduced(context);

    final baseBorderColor = task.isOverdue
        ? AppColors.priorityHigh.withValues(alpha: 0.3)
        : AppColors.borderOf(context);
    final baseBgColor = AppColors.surfaceOf(context);

    return TapScale(
      child: AnimatedContainer(
        duration: AppMotion.durationOf(context, AppMotion.medium),
        curve: AppMotion.opacityCurve,
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        decoration: BoxDecoration(
          color: widget.isHighlighted
              ? Color.lerp(baseBgColor, AppColors.badgePurpleOf(context), 0.55)
              : baseBgColor,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: widget.isHighlighted ? AppColors.primary : baseBorderColor,
            width: widget.isHighlighted || task.isOverdue ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: widget.isHighlighted
                  ? AppColors.primary.withValues(alpha: 0.16)
                  : Colors.black.withValues(alpha: 0.03),
              blurRadius: widget.isHighlighted ? 14 : 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(16),
          child: InkWell(
            onTap: widget.onTap,
            borderRadius: BorderRadius.circular(16),
            child: Padding(
              padding: const EdgeInsets.all(14.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title and Checkbox row
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Custom circular completion toggle
                      Padding(
                        padding: const EdgeInsets.only(top: 2.0, right: 12.0),
                        child: TaskCompletionCheckbox(
                          animation: _completionController,
                          showParticles: _showParticles,
                          onTap: widget.onStatusToggle,
                        ),
                      ),

                      // Title
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            AnimatedBuilder(
                              animation: _completionController,
                              builder: (context, _) {
                                final strikeProgress = reduced
                                    ? (task.isCompleted ? 1.0 : 0.0)
                                    : const Interval(
                                        0.583,
                                        0.917,
                                        curve: Curves.easeOutCubic,
                                      ).transform(_completionController.value);

                                return AnimatedStrikethroughText(
                                  text: task.title,
                                  progress: strikeProgress,
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.textPrimaryOf(context),
                                    height: 1.3,
                                  ),
                                );
                              },
                            ),
                            if (task.description != null &&
                                task.description!.trim().isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(
                                task.description!.trim(),
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 13,
                                  color: AppColors.textSecondaryOf(
                                    context,
                                  ).withValues(alpha: 0.85),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      // Delete action icon
                      IconButton(
                        icon: Icon(
                          Icons.delete_outline_rounded,
                          size: 20,
                          color: Colors.grey.shade400,
                        ),
                        splashRadius: 20,
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                        onPressed: widget.onDelete,
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  // Metadata Tags Row
                  Padding(
                    padding: const EdgeInsets.only(left: 36.0),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        // Priority Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: priorityBg,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: priorityColor.withValues(alpha: 0.3),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              CircleAvatar(
                                radius: 3.5,
                                backgroundColor: priorityColor,
                              ),
                              const SizedBox(width: 5),
                              Text(
                                task.priority.label,
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: priorityColor,
                                ),
                              ),
                            ],
                          ),
                        ),

                        // Status Badge (if in progress)
                        if (task.status == TaskStatus.inProgress)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFFFFBEB),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: AppColors.statusInProgress.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: const Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.timelapse_rounded,
                                  size: 12,
                                  color: AppColors.statusInProgress,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'In Progress',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: AppColors.statusInProgress,
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Project association chip
                        if (task.project != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.cardPurple,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.folder_outlined,
                                  size: 12,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 4),
                                ConstrainedBox(
                                  constraints: const BoxConstraints(
                                    maxWidth: 120,
                                  ),
                                  child: Text(
                                    task.project!.name,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: AppColors.primary,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),

                        // Due Date Badge
                        if (task.dueDate != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: task.isOverdue
                                  ? const Color(0xFFFEF2F2)
                                  : const Color(0xFFF1F5F9),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: task.isOverdue
                                    ? AppColors.priorityHigh.withValues(
                                        alpha: 0.3,
                                      )
                                    : Colors.grey.shade300,
                              ),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  task.isOverdue
                                      ? Icons.warning_amber_rounded
                                      : Icons.calendar_today_outlined,
                                  size: 12,
                                  color: task.isOverdue
                                      ? AppColors.priorityHigh
                                      : AppColors.textSecondary,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '${dateFormat.format(task.dueDate!)}${task.isOverdue ? ' (Overdue)' : ''}',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: task.isOverdue
                                        ? AppColors.priorityHigh
                                        : AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
