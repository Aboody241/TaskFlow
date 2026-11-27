import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

class TaskTile extends StatelessWidget {
  const TaskTile({
    required this.task,
    required this.onStatusToggle,
    required this.onTap,
    required this.onDelete,
    super.key,
  });

  final TaskEntity task;
  final VoidCallback onStatusToggle;
  final VoidCallback onTap;
  final VoidCallback onDelete;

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
    final dateFormat = DateFormat('MMM d, yyyy');
    final priorityColor = _getPriorityColor(task.priority);
    final priorityBg = _getPriorityBg(task.priority);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceOf(context),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: task.isOverdue
              ? AppColors.priorityHigh.withValues(alpha: 0.3)
              : AppColors.borderOf(context),
          width: task.isOverdue ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          onTap: onTap,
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
                      child: GestureDetector(
                        onTap: onStatusToggle,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: task.isCompleted
                                ? AppColors.statusCompleted
                                : Colors.transparent,
                            border: Border.all(
                              color: task.isCompleted
                                  ? AppColors.statusCompleted
                                  : Colors.grey.shade400,
                              width: 2,
                            ),
                          ),
                          child: task.isCompleted
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                      ),
                    ),

                    // Title
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            task.title,
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              decoration: task.isCompleted
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: task.isCompleted
                                  ? Colors.grey.shade400
                                  : AppColors.textPrimaryOf(context),
                              height: 1.3,
                            ),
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
                      onPressed: onDelete,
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

                      // Status Badge (if in progress or completed)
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
    );
  }
}
