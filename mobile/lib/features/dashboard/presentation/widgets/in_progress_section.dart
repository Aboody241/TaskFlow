import 'dart:math' as math;
import 'dart:ui' show PathMetric;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/animated_count_text.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/core/widgets/tap_scale.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';
import 'package:mobile/features/tasks/presentation/widgets/animated_strikethrough_text.dart';
import 'package:mobile/features/tasks/presentation/widgets/task_completion_checkbox.dart';

class InProgressSection extends StatelessWidget {
  const InProgressSection({
    required this.inProgressCount,
    required this.tasks,
    this.onMarkDone,
    this.onAddTask,
    super.key,
  });

  final int inProgressCount;
  final List<TaskEntity> tasks;
  final ValueChanged<TaskEntity>? onMarkDone;
  final VoidCallback? onAddTask;

  static const int _minSlots = 3;
  static const double _cardWidth = 144.0;
  static const double _cardHeight = 112.0;

  static const List<Color> _accentColors = [
    Color(0xFF2563EB),
    Color(0xFFF97316),
    Color(0xFF7C3AED),
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = AppColors.isDark(context);
    final cardColors = [
      AppColors.cardBlueOf(context),
      AppColors.cardPeachOf(context),
      AppColors.cardPurpleOf(context),
    ];
    final slotCount = math.max(_minSlots, tasks.length + 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Section Header (550ms: title fades, badge pops)
        Row(
          children: [
            EntranceMotion(
              delay: const Duration(milliseconds: 550),
              child: Text(
                'In Progress',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimaryOf(context),
                ),
              ),
            ),
            const SizedBox(width: 8),
            EntranceMotion(
              delay: const Duration(milliseconds: 590),
              initialScale: 0.5,
              scaleCurve: AppMotion.entranceScaleCurve,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: AppColors.badgePurpleOf(context),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: AnimatedCountText(
                  count: inProgressCount,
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
        SizedBox(
          height: _cardHeight,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            clipBehavior: Clip.none,
            itemCount: slotCount,
            separatorBuilder: (_, _) => const SizedBox(width: 14),
            itemBuilder: (context, index) {
              final bgColor = cardColors[index % cardColors.length];
              final accentColor = _accentColors[index % _accentColors.length];
              final hasTask = index < tasks.length;

              return EntranceMotion(
                delay: AppMotion.staggerDelay(
                  context,
                  index,
                  base: const Duration(milliseconds: 620),
                ),
                slideOffset: const Offset(0, 18),
                child: AnimatedSwitcher(
                  duration: AppMotion.durationOf(context, AppMotion.medium),
                  switchInCurve: AppMotion.entranceScaleCurve,
                  switchOutCurve: AppMotion.opacityCurve,
                  child: hasTask
                      ? _InProgressTaskCard(
                          key: ValueKey<String>('task_${tasks[index].id}'),
                          task: tasks[index],
                          width: _cardWidth,
                          height: _cardHeight,
                          bgColor: bgColor,
                          accentColor: accentColor,
                          onMarkDone: onMarkDone,
                        )
                      : _InProgressEmptySlotCard(
                          key: ValueKey<String>('empty_slot_$index'),
                          width: _cardWidth,
                          height: _cardHeight,
                          bgColor: bgColor,
                          accentColor: accentColor,
                          isDark: isDark,
                          onTap: onAddTask ?? () => context.push(AppRoutes.tasks),
                        ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _InProgressTaskCard extends StatefulWidget {
  const _InProgressTaskCard({
    required this.task,
    required this.width,
    required this.height,
    required this.bgColor,
    required this.accentColor,
    this.onMarkDone,
    super.key,
  });

  final TaskEntity task;
  final double width;
  final double height;
  final Color bgColor;
  final Color accentColor;
  final ValueChanged<TaskEntity>? onMarkDone;

  @override
  State<_InProgressTaskCard> createState() => _InProgressTaskCardState();
}

class _InProgressTaskCardState extends State<_InProgressTaskCard>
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
  void didUpdateWidget(covariant _InProgressTaskCard oldWidget) {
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

  @override
  Widget build(BuildContext context) {
    final task = widget.task;
    final reduced = AppMotion.isReduced(context);

    return TapScale(
      child: InkWell(
        onTap: () => context.push(AppRoutes.tasks),
        borderRadius: BorderRadius.circular(20),
        child: AnimatedContainer(
          duration: AppMotion.durationOf(context, AppMotion.medium),
          curve: AppMotion.opacityCurve,
          width: widget.width,
          height: widget.height,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: task.isCompleted
                ? Color.lerp(
                    widget.bgColor,
                    AppColors.statusCompleted.withValues(alpha: 0.14),
                    0.45,
                  )
                : widget.bgColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: task.isCompleted
                  ? AppColors.statusCompleted.withValues(alpha: 0.45)
                  : Colors.transparent,
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.03),
                blurRadius: 10,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              // Animated strikethrough task title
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
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryOf(context),
                      height: 1.25,
                    ),
                  );
                },
              ),
              // Project subtitle + Bottom-right animated check button
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: task.project != null
                        ? Text(
                            task.project!.name,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSecondaryOf(context),
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          )
                        : const SizedBox.shrink(),
                  ),
                  const SizedBox(width: 6),
                  TaskCompletionCheckbox(
                    animation: _completionController,
                    showParticles: _showParticles,
                    inactiveBorderColor: widget.accentColor,
                    onTap: widget.onMarkDone != null
                        ? () => widget.onMarkDone!(task)
                        : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InProgressEmptySlotCard extends StatelessWidget {
  const _InProgressEmptySlotCard({
    required this.width,
    required this.height,
    required this.bgColor,
    required this.accentColor,
    required this.isDark,
    required this.onTap,
    super.key,
  });

  final double width;
  final double height;
  final Color bgColor;
  final Color accentColor;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dashColor = accentColor.withValues(alpha: isDark ? 0.55 : 0.38);

    return TapScale(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: CustomPaint(
          foregroundPainter: _DashedRRectPainter(
            radius: 20,
            color: dashColor,
            strokeWidth: 1.4,
            dashLength: 5.0,
            gapLength: 4.0,
          ),
          child: Container(
            width: width,
            height: height,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
            decoration: BoxDecoration(
              color: bgColor,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accentColor.withValues(alpha: isDark ? 0.22 : 0.12),
                  ),
                  child: Icon(Icons.add_rounded, size: 26, color: accentColor),
                ),
                const SizedBox(height: 10),
                Text(
                  "Add today's tasks",
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textPrimaryOf(context),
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

class _DashedRRectPainter extends CustomPainter {
  const _DashedRRectPainter({
    required this.radius,
    required this.color,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  final double radius;
  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    for (final PathMetric metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = (distance + dashLength).clamp(0.0, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance += dashLength + gapLength;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedRRectPainter oldDelegate) {
    return oldDelegate.radius != radius ||
        oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dashLength != dashLength ||
        oldDelegate.gapLength != gapLength;
  }
}
