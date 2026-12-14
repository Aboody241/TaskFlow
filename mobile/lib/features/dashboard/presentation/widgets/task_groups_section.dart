import 'package:animations/animations.dart';
import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/animated_count_text.dart';
import 'package:mobile/core/widgets/animated_progress_ring.dart';
import 'package:mobile/core/widgets/app_lottie_empty.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/core/widgets/tap_scale.dart';
import 'package:mobile/features/projects/domain/entities/project_entity.dart';
import 'package:mobile/features/tasks/presentation/pages/tasks_page.dart';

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
            EntranceMotion(
              delay: const Duration(milliseconds: 660),
              child: Text(
                'Task Groups',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ),
            const SizedBox(width: 8),
            EntranceMotion(
              delay: const Duration(milliseconds: 700),
              initialScale: 0.5,
              scaleCurve: AppMotion.entranceScaleCurve,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.badgePurpleOf(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AnimatedCountText(
                  count: projects.length,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (projects.isEmpty)
          EntranceMotion(
            delay: const Duration(milliseconds: 700),
            slideOffset: const Offset(0, 18),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
              decoration: BoxDecoration(
                color: AppColors.surfaceOf(context),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: AppColors.borderOf(context)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const AppLottieEmpty(
                    size: 120,
                    fallbackIcon: Icons.folder_open_rounded,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'No task groups yet',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 17,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Create your first project to organize tasks into groups.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 12.5,
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                ],
              ),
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
              final cardDelay = AppMotion.staggerDelay(
                context,
                index,
                base: const Duration(milliseconds: 700),
              );

              return EntranceMotion(
                key: ValueKey<String>('group_${project.id}'),
                delay: cardDelay,
                slideOffset: const Offset(0, 20),
                child: OpenContainer<void>(
                  useRootNavigator: true,
                  transitionType: ContainerTransitionType.fadeThrough,
                  transitionDuration: AppMotion.durationOf(
                    context,
                    const Duration(milliseconds: 450),
                  ),
                  closedElevation: 0,
                  openElevation: 0,
                  closedColor: AppColors.surfaceOf(context),
                  openColor: AppColors.isDark(context)
                      ? AppColors.backgroundDark
                      : const Color(0xFFF8F9FE),
                  closedShape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                    side: BorderSide(color: AppColors.borderOf(context)),
                  ),
                  openBuilder: (context, _) => TasksPage(
                    initialProjectId: project.id,
                    initialProjectName: project.name,
                  ),
                  closedBuilder: (context, openContainer) => TapScale(
                    child: InkWell(
                      onTap: openContainer,
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 14,
                        ),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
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
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w700,
                                      color: AppColors.textPrimaryOf(context),
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${project.tasksCount} Tasks',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: AppColors.textSecondaryOf(context),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            // Circular Mini Progress Ring
                            AnimatedProgressRing(
                              percentage: percentage,
                              size: 44,
                              strokeWidth: 3.5,
                              delay: cardDelay,
                              trackColor: AppColors.borderOf(context),
                              progressColor: theme.ringColor,
                              centerBuilder: (context, animatedValue) {
                                final targetInt = percentage.toInt();
                                final displayInt =
                                    (animatedValue - percentage).abs() < 0.25
                                    ? targetInt
                                    : animatedValue.round().clamp(0, 100);
                                return Text(
                                  '$displayInt%',
                                  style: TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w800,
                                    color: AppColors.textPrimaryOf(context),
                                  ),
                                );
                              },
                            ),
                          ],
                        ),
                      ),
                    ),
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
