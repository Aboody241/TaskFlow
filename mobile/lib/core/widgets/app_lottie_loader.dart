import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';

/// Displays the shared TaskFlow loading Lottie animation while honoring
/// reduced-motion settings.
class AppLottieLoader extends StatelessWidget {
  const AppLottieLoader({this.size = 130, super.key});

  final double size;

  static const String assetPath = 'assets/lotties/loadin.json';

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
          repeat: !reduced,
          animate: !reduced,
          errorBuilder: (_, _, _) => Center(
            child: SizedBox(
              width: (size * 0.35).clamp(20.0, 40.0),
              height: (size * 0.35).clamp(20.0, 40.0),
              child: const CircularProgressIndicator(color: AppColors.primary),
            ),
          ),
        ),
      ),
    );
  }
}

