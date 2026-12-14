import 'dart:ui' show lerpDouble;

import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

/// Horizontal pill indicator matching Figma onboarding pagination bars.
/// Stretches and interpolates color smoothly with swipe progress.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    required this.currentIndex,
    this.pageOffset,
    this.totalCount = 3,
    super.key,
  });

  final int currentIndex;
  final double? pageOffset;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    final effectiveOffset = (pageOffset ?? currentIndex.toDouble()).clamp(
      0.0,
      (totalCount - 1).toDouble(),
    );

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalCount, (index) {
        final distance = (effectiveOffset - index).abs().clamp(0.0, 1.0);
        final activeFraction = 1.0 - distance;
        final width = lerpDouble(20.0, 32.0, activeFraction)!;
        final color = Color.lerp(
          AppColors.indicatorInactive,
          AppColors.indicatorActive,
          activeFraction,
        )!;

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 2.5),
          height: 4.0,
          width: width,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2.0),
          ),
        );
      }),
    );
  }
}
