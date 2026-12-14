import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Displays the shared TaskFlow empty-state Lottie animation once on entry
/// while honoring reduced-motion settings.
class AppLottieEmpty extends StatelessWidget {
  const AppLottieEmpty({
    this.size = 160,
    this.fallbackIcon = Icons.inbox_outlined,
    super.key,
  });

  final double size;
  final IconData fallbackIcon;

  static const String assetPath = 'assets/lotties/emptystatus.json';

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.isReduced(context);

    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size,
        child: Lottie.asset(
          assetPath,
          width: size,
          height: size,
          fit: BoxFit.contain,
          repeat: false,
          animate: !reduced,
          errorBuilder: (_, _, _) => Icon(
            fallbackIcon,
            size: size * 0.5,
            color: AppColors.primary,
          ),
        ),
      ),
    );
  }
}

