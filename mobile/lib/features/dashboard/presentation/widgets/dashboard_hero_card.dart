import 'dart:async';
import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile/core/routing/app_router.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/animated_progress_ring.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';
import 'package:mobile/core/widgets/tap_scale.dart';

class DashboardHeroCard extends StatefulWidget {
  const DashboardHeroCard({
    required this.completionPercentage,
    this.celebrationTrigger = 0,
    super.key,
  });

  final double completionPercentage;

  /// Incremented by the parent [BlocListener] only when completion transitions
  /// from < 100% to >= 100% (never on initial load).
  final int celebrationTrigger;

  @override
  State<DashboardHeroCard> createState() => _DashboardHeroCardState();
}

class _DashboardHeroCardState extends State<DashboardHeroCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _celebrateScaleController;
  late final ConfettiController _confettiController;
  late final Animation<double> _ringPulseScale;
  Timer? _celebrateDelayTimer;
  Timer? _checkmarkHoldTimer;
  Timer? _confettiStopTimer;
  bool _showCheckmark = false;
  bool _isConfettiActive = false;

  @override
  void initState() {
    super.initState();
    _celebrateScaleController = AnimationController(
      vsync: this,
      duration: AppMotion.celebrateDay,
    );
    _ringPulseScale = TweenSequence<double>([
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: 1.0,
          end: AppMotion.celebrateRingPeakScale,
        ).chain(CurveTween(curve: Curves.easeOutCubic)),
        weight: 22,
      ),
      TweenSequenceItem<double>(
        tween: Tween<double>(
          begin: AppMotion.celebrateRingPeakScale,
          end: 1.0,
        ).chain(CurveTween(curve: AppMotion.celebrateCurve)),
        weight: 78,
      ),
    ]).animate(_celebrateScaleController);

    _confettiController = ConfettiController(
      duration: const Duration(milliseconds: 700),
    );
  }

  @override
  void didUpdateWidget(covariant DashboardHeroCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.celebrationTrigger > oldWidget.celebrationTrigger) {
      _runDayCompletionCelebration();
    }
  }

  void _runDayCompletionCelebration() {
    if (AppMotion.isReduced(context)) return;

    _celebrateDelayTimer?.cancel();
    _checkmarkHoldTimer?.cancel();
    _confettiStopTimer?.cancel();

    // Let the progress ring close to 100%, then bounce, swap to checkmark,
    // burst confetti, and trigger medium haptic feedback.
    _celebrateDelayTimer = Timer(const Duration(milliseconds: 360), () {
      if (!mounted) return;
      HapticFeedback.mediumImpact();
      _celebrateScaleController.forward(from: 0);
      setState(() {
        _showCheckmark = true;
        _isConfettiActive = true;
      });
      _confettiController.play();

      _checkmarkHoldTimer = Timer(AppMotion.checkmarkSwapHold, () {
        if (mounted) {
          setState(() => _showCheckmark = false);
        }
      });

      _confettiStopTimer = Timer(const Duration(milliseconds: 1600), () {
        if (mounted) {
          _confettiController.stop(clearAllParticles: true);
          setState(() => _isConfettiActive = false);
        }
      });
    });
  }

  @override
  void dispose() {
    _celebrateDelayTimer?.cancel();
    _checkmarkHoldTimer?.cancel();
    _confettiStopTimer?.cancel();
    _celebrateScaleController.dispose();
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isAllDone = widget.completionPercentage >= 100;
    final titleText = isAllDone
        ? "Your today's task all done! 🎉"
        : "Your today's task\nalmost done!";
    final reduced = AppMotion.isReduced(context);

    return EntranceMotion(
      delay: const Duration(milliseconds: 200),
      slideOffset: const Offset(0, AppMotion.heroSlidePx),
      initialScale: AppMotion.heroInitialScale,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 18.0),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(28.0),
          gradient: const LinearGradient(
            colors: [Color(0xFF5338E8), Color(0xFF6B4EF9)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          boxShadow: [
            BoxShadow(
              color: const Color(0xFF5338E8).withValues(alpha: 0.35),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedSwitcher(
                    duration: AppMotion.durationOf(context, AppMotion.medium),
                    switchInCurve: AppMotion.opacityCurve,
                    switchOutCurve: AppMotion.opacityCurve,
                    transitionBuilder: (child, animation) => FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0, 0.15),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    ),
                    child: Align(
                      key: ValueKey<bool>(isAllDone),
                      alignment: Alignment.centerLeft,
                      child: Text(
                        titleText,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.w700,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  TapScale(
                    child: ElevatedButton(
                      onPressed: () => context.push(AppRoutes.tasks),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color.fromARGB(
                          255,
                          248,
                          247,
                          250,
                        ),
                        foregroundColor: const Color(0xFF5338E8),
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 22,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                      ),
                      child: const Text(
                        'View Task',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 36),
            // Circular progress gauge + confetti burst
            Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                if (!reduced && _isConfettiActive)
                  RepaintBoundary(
                    child: ConfettiWidget(
                      confettiController: _confettiController,
                      blastDirectionality: BlastDirectionality.explosive,
                      shouldLoop: false,
                      emissionFrequency: 0.45,
                      numberOfParticles: 12,
                      maxBlastForce: 10,
                      minBlastForce: 4,
                      gravity: 0.25,
                      particleDrag: 0.06,
                      blastDirection: -math.pi / 2,
                      colors: const [
                        Colors.white,
                        Color(0xFFFDE047),
                        Color(0xFF4ADE80),
                        Color(0xFF38BDF8),
                        Color(0xFFF472B6),
                      ],
                    ),
                  ),
                ScaleTransition(
                  scale: reduced
                      ? const AlwaysStoppedAnimation<double>(1.0)
                      : _ringPulseScale,
                  child: AnimatedProgressRing(
                    percentage: widget.completionPercentage,
                    size: 86,
                    strokeWidth: 7,
                    delay: const Duration(milliseconds: 450),
                    trackColor: Colors.white.withValues(alpha: 0.25),
                    progressColor: Colors.white,
                    centerBuilder: (context, animatedValue) {
                      final targetInt = widget.completionPercentage
                          .clamp(0.0, 100.0)
                          .toInt();
                      final displayInt =
                          (animatedValue - widget.completionPercentage).abs() <
                              0.25
                          ? targetInt
                          : animatedValue.round().clamp(0, 100);

                      return AnimatedSwitcher(
                        duration: AppMotion.durationOf(context, AppMotion.fast),
                        transitionBuilder: (child, anim) => ScaleTransition(
                          scale: anim,
                          child: FadeTransition(opacity: anim, child: child),
                        ),
                        child: _showCheckmark && !reduced
                            ? const Icon(
                                Icons.check_rounded,
                                key: ValueKey<String>('done_check'),
                                color: Colors.white,
                                size: 32,
                              )
                            : Text(
                                '$displayInt%',
                                key: const ValueKey<String>('pct_text'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
