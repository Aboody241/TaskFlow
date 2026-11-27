import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Circular task completion checkbox with press-shrink, elastic green fill,
/// progressive checkmark stroke, and radial particle burst.
class TaskCompletionCheckbox extends StatelessWidget {
  const TaskCompletionCheckbox({
    required this.animation,
    required this.onTap,
    this.showParticles = false,
    this.inactiveBorderColor,
    this.size = 24.0,
    super.key,
  });

  /// Normalized 0.0 -> 1.0 completion animation progress.
  final Animation<double> animation;
  final VoidCallback? onTap;
  final bool showParticles;
  final Color? inactiveBorderColor;
  final double size;

  static final Animatable<double> _scaleTween = TweenSequence<double>([
    TweenSequenceItem<double>(
      tween: Tween<double>(
        begin: 1.0,
        end: AppMotion.checkPressScale,
      ).chain(CurveTween(curve: Curves.easeOut)),
      weight: 16.7, // 0ms -> 100ms
    ),
    TweenSequenceItem<double>(
      tween: Tween<double>(
        begin: AppMotion.checkPressScale,
        end: 1.0,
      ).chain(CurveTween(curve: AppMotion.celebrateCurve)),
      weight: 66.6, // 100ms -> 500ms
    ),
    TweenSequenceItem<double>(tween: ConstantTween<double>(1.0), weight: 16.7),
  ]);

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);
    final borderColorFallback = inactiveBorderColor ?? Colors.grey.shade400;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: size,
        height: size,
        child: RepaintBoundary(
          child: AnimatedBuilder(
            animation: animation,
            builder: (context, _) {
              final t = animation.value;
              final scale = reduced ? 1.0 : _scaleTween.transform(t);
              final fillProgress = reduced
                  ? (t >= 0.5 ? 1.0 : 0.0)
                  : const Interval(
                      0.167,
                      0.28,
                      curve: Curves.easeOut,
                    ).transform(t);
              final checkProgress = reduced
                  ? (t >= 0.5 ? 1.0 : 0.0)
                  : const Interval(
                      0.333,
                      0.72,
                      curve: Curves.easeOutCubic,
                    ).transform(t);
              final particleProgress = (!reduced && showParticles)
                  ? const Interval(
                      0.417,
                      1.0,
                      curve: Curves.easeOut,
                    ).transform(t)
                  : 0.0;

              final fillColor = Color.lerp(
                Colors.transparent,
                AppColors.statusCompleted,
                fillProgress,
              )!;
              final strokeColor = Color.lerp(
                borderColorFallback,
                AppColors.statusCompleted,
                fillProgress,
              )!;

              return Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  if (particleProgress > 0 && particleProgress < 1)
                    Positioned.fill(
                      child: CustomPaint(
                        painter: _BurstParticlesPainter(
                          progress: particleProgress,
                          color: AppColors.statusCompleted,
                        ),
                      ),
                    ),
                  Transform.scale(
                    scale: scale,
                    child: Container(
                      width: size,
                      height: size,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: fillColor,
                        border: Border.all(color: strokeColor, width: 2),
                      ),
                      child: checkProgress > 0
                          ? CustomPaint(
                              painter: _CheckmarkPainter(
                                progress: checkProgress,
                                color: Colors.white,
                              ),
                            )
                          : null,
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _CheckmarkPainter extends CustomPainter {
  const _CheckmarkPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0) return;

    final path = Path()
      ..moveTo(size.width * 0.25, size.height * 0.52)
      ..lineTo(size.width * 0.44, size.height * 0.70)
      ..lineTo(size.width * 0.76, size.height * 0.34);

    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    for (final metric in path.computeMetrics()) {
      final extract = metric.extractPath(0, metric.length * progress);
      canvas.drawPath(extract, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _CheckmarkPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}

class _BurstParticlesPainter extends CustomPainter {
  const _BurstParticlesPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  static const int _particleCount = 8;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final baseRadius = size.width / 2;
    final maxTravel = baseRadius + 14.0;
    final currentRadius = baseRadius + (maxTravel - baseRadius) * progress;
    final opacity = (1.0 - progress).clamp(0.0, 1.0);
    final particleRadius = 2.6 * (1.0 - progress * 0.5);

    final paint = Paint()
      ..color = color.withValues(alpha: opacity * 0.85)
      ..style = PaintingStyle.fill;

    for (var i = 0; i < _particleCount; i++) {
      final angle = (2 * math.pi / _particleCount) * i - math.pi / 2;
      final offset = Offset(
        center.dx + math.cos(angle) * currentRadius,
        center.dy + math.sin(angle) * currentRadius,
      );
      canvas.drawCircle(offset, particleRadius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _BurstParticlesPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.color != color;
  }
}
