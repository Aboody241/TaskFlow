import 'dart:async';

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Plays a one-shot entrance transition (fade, optional offset slide, optional
/// scale, optional rotation) when first mounted, preserving child state across
/// rebuilds and honoring reduced-motion preferences.
class EntranceMotion extends StatefulWidget {
  const EntranceMotion({
    required this.child,
    this.delay = Duration.zero,
    this.duration = AppMotion.entrance,
    this.fade = true,
    this.slideOffset,
    this.initialScale,
    this.initialRotationTurns,
    this.scaleCurve = AppMotion.entranceScaleCurve,
    this.slideCurve = AppMotion.entranceSlideCurve,
    super.key,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final bool fade;
  final Offset? slideOffset;
  final double? initialScale;
  final double? initialRotationTurns;
  final Curve scaleCurve;
  final Curve slideCurve;

  @override
  State<EntranceMotion> createState() => _EntranceMotionState();
}

class _EntranceMotionState extends State<EntranceMotion>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  Timer? _delayTimer;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_initialized) return;
    _initialized = true;

    if (AppMotion.isReduced(context) || widget.duration == Duration.zero) {
      _controller.value = 1.0;
      return;
    }

    if (widget.delay == Duration.zero) {
      _controller.forward();
    } else {
      _delayTimer = Timer(widget.delay, () {
        if (mounted) {
          _controller.forward();
        }
      });
    }
  }

  @override
  void dispose() {
    _delayTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (AppMotion.isReduced(context)) {
      return widget.child;
    }

    return AnimatedBuilder(
      animation: _controller,
      child: widget.child,
      builder: (context, child) {
        final t = _controller.value;
        Widget current = child!;

        if (widget.initialRotationTurns != null) {
          final rotT = widget.scaleCurve.transform(t);
          final angleTurns = widget.initialRotationTurns! * (1.0 - rotT);
          current = Transform.rotate(
            angle: angleTurns * 2 * 3.141592653589793,
            child: current,
          );
        }

        if (widget.initialScale != null) {
          final scaleT = widget.scaleCurve.transform(t);
          final scale =
              widget.initialScale! + (1.0 - widget.initialScale!) * scaleT;
          current = Transform.scale(scale: scale, child: current);
        }

        if (widget.slideOffset != null) {
          final slideT = widget.slideCurve.transform(t);
          final dx = widget.slideOffset!.dx * (1.0 - slideT);
          final dy = widget.slideOffset!.dy * (1.0 - slideT);
          current = Transform.translate(offset: Offset(dx, dy), child: current);
        }

        if (widget.fade) {
          final opacity = AppMotion.opacityCurve.transform(t).clamp(0.0, 1.0);
          current = Opacity(opacity: opacity, child: current);
        }

        return current;
      },
    );
  }
}
