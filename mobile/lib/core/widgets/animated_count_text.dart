import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Displays an integer counter where the old value exits upward and the new
/// value enters from below.
class AnimatedCountText extends StatelessWidget {
  const AnimatedCountText({
    required this.count,
    this.suffix = '',
    this.style,
    super.key,
  });

  final int count;
  final String suffix;
  final TextStyle? style;

  @override
  Widget build(BuildContext context) {
    final text = '$count$suffix';
    if (AppMotion.isReduced(context)) {
      return Text(text, style: style);
    }

    return ClipRect(
      child: AnimatedSwitcher(
        duration: AppMotion.medium,
        switchInCurve: AppMotion.entranceSlideCurve,
        switchOutCurve: AppMotion.exitCurve,
        transitionBuilder: (child, animation) {
          final isIncoming = child.key == ValueKey<String>(text);
          final offsetTween = isIncoming
              ? Tween<Offset>(begin: const Offset(0, 0.75), end: Offset.zero)
              : Tween<Offset>(begin: const Offset(0, -0.75), end: Offset.zero);
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: AppMotion.opacityCurve,
            ),
            child: SlideTransition(
              position: offsetTween.animate(animation),
              child: child,
            ),
          );
        },
        child: Text(text, key: ValueKey<String>(text), style: style),
      ),
    );
  }
}
