import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Animated circular progress ring built with [TweenAnimationBuilder] and
/// [CustomPainter], wrapped in a [RepaintBoundary] and honoring reduced motion.
class AnimatedProgressRing extends StatefulWidget {
  const AnimatedProgressRing({
    required this.percentage,
    required this.size,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColor,
    this.delay = Duration.zero,
    this.duration = AppMotion.progress,
    this.centerBuilder,
    super.key,
  });

  /// Percentage value from 0 to 100.
  final double percentage;
  final double size;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;
  final Duration delay;
  final Duration duration;
  final Widget Function(BuildContext context, double animatedPercentage)?
  centerBuilder;

  @override
  State<AnimatedProgressRing> createState() => _AnimatedProgressRingState();
}

class _AnimatedProgressRingState extends State<AnimatedProgressRing> {
  Timer? _delayTimer;
  late bool _started;

  @override
  void initState() {
    super.initState();
    _started = widget.delay == Duration.zero;
    if (!_started) {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) {
          setState(() => _started = true);
        }
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);
    final clampedTarget = widget.percentage.clamp(0.0, 100.0);
    final effectiveTarget = (reduced || _started) ? clampedTarget : 0.0;
    final effectiveDuration = reduced ? Duration.zero : widget.duration;

    return RepaintBoundary(
      child: SizedBox(
        width: widget.size,
        height: widget.size,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0.0, end: effectiveTarget),
          duration: effectiveDuration,
          curve: AppMotion.progressCurve,
          builder: (context, value, _) {
            final fraction = (value / 100.0).clamp(0.0, 1.0);
            return Stack(
              alignment: Alignment.center,
              children: [
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: _ProgressRingPainter(
                    progress: fraction,
                    strokeWidth: widget.strokeWidth,
                    trackColor: widget.trackColor,
                    progressColor: widget.progressColor,
                  ),
                ),
                if (widget.centerBuilder != null)
                  widget.centerBuilder!(context, value),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _ProgressRingPainter extends CustomPainter {
  const _ProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.trackColor,
    required this.progressColor,
  });

  final double progress;
  final double strokeWidth;
  final Color trackColor;
  final Color progressColor;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final trackPaint = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    canvas.drawCircle(center, radius, trackPaint);

    if (progress <= 0) return;

    final progressPaint = Paint()
      ..color = progressColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    final rect = Rect.fromCircle(center: center, radius: radius);
    const startAngle = -math.pi / 2;
    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(rect, startAngle, sweepAngle, false, progressPaint);
  }

  @override
  bool shouldRepaint(covariant _ProgressRingPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.progressColor != progressColor;
  }
}
