import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/animated_count_text.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/core/widgets/tap_scale.dart';
import 'package:mobile/features/tasks/domain/entities/task_entity.dart';

class InProgressSection extends StatelessWidget {
  const InProgressSection({
    required this.inProgressCount,
    required this.tasks,
    this.onMarkDone,
    super.key,
  });

  final int inProgressCount;
  final List<TaskEntity> tasks;
  final ValueChanged<TaskEntity>? onMarkDone;

  static const List<Color> _accentColors = [
    Color(0xFF2563EB),
    Color(0xFFF97316),
    Color(0xFF7C3AED),
  ];

  @override
  Widget build(BuildContext context) {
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
        const SizedBox(height: 14),
        // Smooth transition between empty state and first task card
        AnimatedSize(
          duration: AppMotion.durationOf(context, AppMotion.entrance),
          curve: AppMotion.entranceSlideCurve,
          alignment: Alignment.topCenter,
          child: AnimatedSwitcher(
            duration: AppMotion.durationOf(context, AppMotion.medium),
            switchInCurve: AppMotion.opacityCurve,
            switchOutCurve: AppMotion.opacityCurve,
            child: tasks.isEmpty
                ? const _InProgressEmptyCard(key: ValueKey<String>('empty'))
                : SizedBox(
                    key: const ValueKey<String>('list'),
                    height: 120,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      clipBehavior: Clip.none,
                      itemCount: tasks.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 14),
                      itemBuilder: (context, index) {
                        final task = tasks[index];
                        final cardColors = [
                          AppColors.cardBlueOf(context),
                          AppColors.cardPeachOf(context),
                          AppColors.cardPurpleOf(context),
                        ];
                        final bgColor = cardColors[index % cardColors.length];
                        final accentColor =
                            _accentColors[index % _accentColors.length];

                        return EntranceMotion(
                          delay: AppMotion.staggerDelay(
                            context,
                            index,
                            base: const Duration(milliseconds: 620),
                          ),
                          slideOffset: const Offset(20, 0),
                          child: TapScale(
                            child: InkWell(
                              onTap: () => context.push(AppRoutes.tasks),
                              borderRadius: BorderRadius.circular(20),
                              child: Container(
                                width: 220,
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: bgColor,
                                  borderRadius: BorderRadius.circular(20),
                                  boxShadow: [
                                    BoxShadow(
                                      color: Colors.black.withValues(
                                        alpha: 0.03,
                                      ),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    ),
                                  ],
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    // Category & Circular Check Button
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Expanded(
                                          child: Text(
                                            task.project?.name ??
                                                'General Task',
                                            style: TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w500,
                                              color: AppColors.textSecondaryOf(
                                                context,
                                              ),
                                            ),
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        TapScale(
                                          scale: AppMotion.checkPressScale,
                                          child: GestureDetector(
                                            onTap: onMarkDone != null
                                                ? () => onMarkDone!(task)
                                                : null,
                                            child: AnimatedContainer(
                                              duration: AppMotion.durationOf(
                                                context,
                                                AppMotion.fast,
                                              ),
                                              width: 24,
                                              height: 24,
                                              decoration: BoxDecoration(
                                                shape: BoxShape.circle,
                                                color: task.isCompleted
                                                    ? AppColors.statusCompleted
                                                    : Colors.transparent,
                                                border: Border.all(
                                                  color: task.isCompleted
                                                      ? AppColors
                                                            .statusCompleted
                                                      : accentColor,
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
                                      ],
                                    ),
                                    // Title
                                    Text(
                                      task.title,
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimaryOf(context),
                                        height: 1.25,
                                      ),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
          ),
        ),
      ],
    );
  }
}

class _InProgressEmptyCard extends StatefulWidget {
  const _InProgressEmptyCard({super.key});

  @override
  State<_InProgressEmptyCard> createState() => _InProgressEmptyCardState();
}

class _InProgressEmptyCardState extends State<_InProgressEmptyCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseController;
  late final Animation<double> _pulseScale;
  Timer? _pulseTimer;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 520),
    );
    _pulseScale = TweenSequence<double>([
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1.0,
          end: 1.18,
        ).chain(CurveTween(curve: Curves.easeOut)),
        weight: 45,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1.18,
          end: 1.0,
        ).chain(CurveTween(curve: AppMotion.entranceScaleCurve)),
        weight: 55,
      ),
    ]).animate(_pulseController);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;
    if (AppMotion.isReduced(context)) return;

    _pulseTimer = Timer(const Duration(milliseconds: 780), () {
      if (mounted) {
        _pulseController.forward();
      }
    });
  }

  @override
  void dispose() {
    _pulseTimer?.cancel();
    _pulseController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);

    return EntranceMotion(
      delay: const Duration(milliseconds: 620),
      slideOffset: const Offset(0, 20),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.cardBlueOf(context),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            ScaleTransition(
              scale: reduced
                  ? const AlwaysStoppedAnimation<double>(1.0)
                  : _pulseScale,
              child: const Icon(
                Icons.info_outline,
                color: Color(0xFF2563EB),
                size: 28,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'No active in-progress tasks',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.textPrimaryOf(context),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Start a task from your to-do list to track it here.',
                    style: TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondaryOf(context),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
