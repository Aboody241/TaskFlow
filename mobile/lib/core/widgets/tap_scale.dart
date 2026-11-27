import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Adds a tactile press-down scale (0.96) and spring release without
/// interfering with child [InkWell] or button gesture recognizers.
class TapScale extends StatefulWidget {
  const TapScale({
    required this.child,
    this.scale = AppMotion.tapScale,
    this.enabled = true,
    super.key,
  });

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<TapScale> createState() => _TapScaleState();
}

class _TapScaleState extends State<TapScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: AppMotion.tapPress,
      reverseDuration: AppMotion.tapRelease,
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: widget.scale).animate(
      CurvedAnimation(
        parent: _controller,
        curve: AppMotion.tapPressCurve,
        reverseCurve: AppMotion.tapReleaseCurve,
      ),
    );
  }

  @override
  void didUpdateWidget(covariant TapScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.scale != widget.scale) {
      _scaleAnimation = Tween<double>(begin: 1.0, end: widget.scale).animate(
        CurvedAnimation(
          parent: _controller,
          curve: AppMotion.tapPressCurve,
          reverseCurve: AppMotion.tapReleaseCurve,
        ),
      );
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onPointerDown(PointerDownEvent _) {
    if (!widget.enabled || AppMotion.isReduced(context)) return;
    _controller.forward();
  }

  void _onPointerUpOrCancel() {
    if (_controller.value > 0) {
      _controller.reverse();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!widget.enabled) return widget.child;

    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: _onPointerDown,
      onPointerUp: (_) => _onPointerUpOrCancel(),
      onPointerCancel: (_) => _onPointerUpOrCancel(),
      child: ScaleTransition(scale: _scaleAnimation, child: widget.child),
    );
  }
}
