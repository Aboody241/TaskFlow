import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';

class TaskGroupsSection extends StatelessWidget {
  const TaskGroupsSection({required this.projects, super.key});

  final List<ProjectEntity> projects;

  static const List<_ProjectTheme> _themes = [
    _ProjectTheme(
      icon: Icons.work_outline_rounded,
      iconColor: Color(0xFFE11D48),
      bgColor: Color(0xFFFFE4E6),
      ringColor: Color(0xFFF43F5E),
    ),
    _ProjectTheme(
      icon: Icons.person_outline_rounded,
      iconColor: Color(0xFF6D28D9),
      bgColor: Color(0xFFEDE9FE),
      ringColor: Color(0xFF8B5CF6),
    ),
    _ProjectTheme(
      icon: Icons.menu_book_rounded,
      iconColor: Color(0xFFEA580C),
      bgColor: Color(0xFFFFEDD5),
      ringColor: Color(0xFFF97316),
    ),
    _ProjectTheme(
      icon: Icons.laptop_mac_rounded,
      iconColor: Color(0xFF0284C7),
      bgColor: Color(0xFFE0F2FE),
      ringColor: Color(0xFF0EA5E9),
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header
        Row(
          children: [
            const Text(
              'Task Groups',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: AppColors.badgePurple,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '${projects.length}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primary,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        if (projects.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: Colors.grey.shade200),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.folder_open_rounded,
                  color: Colors.grey.shade400,
                  size: 28,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'No task groups yet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Create your first project to organize tasks into groups.',
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade600,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          )
        else
          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: projects.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final project = projects[index];
              final theme = _themes[index % _themes.length];
              final percentage = project.completionPercentage.clamp(0.0, 100.0);

              return InkWell(
                onTap: () =>
                    context.push('${AppRoutes.tasks}?projectId=${project.id}'),
                borderRadius: BorderRadius.circular(18),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: Colors.grey.shade200),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.02),
                        blurRadius: 8,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    children: [
                      // Project Category Icon
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: theme.bgColor,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Icon(
                          theme.icon,
                          color: theme.iconColor,
                          size: 22,
                        ),
                      ),
                      const SizedBox(width: 14),
                      // Project Name & Task Count
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              project.name,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${project.tasksCount} Tasks',
                              style: TextStyle(
                                fontSize: 13,
                                color: Colors.grey.shade600,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      // Circular Mini Progress Ring
                      SizedBox(
                        width: 44,
                        height: 44,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            SizedBox(
                              width: 44,
                              height: 44,
                              child: CircularProgressIndicator(
                                value: percentage / 100,
                                strokeWidth: 3.5,
                                strokeCap: StrokeCap.round,
                                backgroundColor: Colors.grey.shade100,
                                valueColor: AlwaysStoppedAnimation<Color>(
                                  theme.ringColor,
                                ),
                              ),
                            ),
                            Text(
                              '${percentage.toInt()}%',
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
      ],
    );
  }
}

class _ProjectTheme {
  const _ProjectTheme({
    required this.icon,
    required this.iconColor,
    required this.bgColor,
    required this.ringColor,
  });

  final IconData icon;
  final Color iconColor;
  final Color bgColor;
  final Color ringColor;
}
