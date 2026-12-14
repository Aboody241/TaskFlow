import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Non-interactive balloon-confetti Lottie overlay played once whenever
/// [trigger] increments (e.g. when all tasks in a project are finished).
class CelebrationOverlay extends StatefulWidget {
  const CelebrationOverlay({
    required this.trigger,
    super.key,
  });

  final int trigger;

  static const String assetPath =
      'assets/lotties/Celebration balloon confetti animation.json';

  @override
  State<CelebrationOverlay> createState() => _CelebrationOverlayState();
}

class _CelebrationOverlayState extends State<CelebrationOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _isVisible = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this)
      ..addStatusListener((status) {
        if (status == AnimationStatus.completed && mounted) {
          setState(() => _isVisible = false);
        }
      });
  }

  @override
  void didUpdateWidget(covariant CelebrationOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger > oldWidget.trigger) {
      _startCelebration();
    }
  }

  void _startCelebration() {
    if (AppMotion.isReduced(context)) return;
    HapticFeedback.mediumImpact();
    setState(() => _isVisible = true);
    if (_controller.duration != null) {
      _controller.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isVisible || AppMotion.isReduced(context)) {
      return const SizedBox.shrink();
    }

    return Positioned.fill(
      child: IgnorePointer(
        child: RepaintBoundary(
          child: Center(
            child: Lottie.asset(
              CelebrationOverlay.assetPath,
              controller: _controller,
              fit: BoxFit.contain,
              repeat: false,
              onLoaded: (composition) {
                if (!mounted) return;
                _controller.duration = composition.duration;
                _controller.forward(from: 0);
              },
              errorBuilder: (_, _, _) => const SizedBox.shrink(),
            ),
          ),
        ),
      ),
    );
  }
}

