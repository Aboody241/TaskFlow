import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

/// Horizontal pill indicator matching Figma onboarding pagination bars.
class OnboardingPageIndicator extends StatelessWidget {
  const OnboardingPageIndicator({
    required this.currentIndex,
    this.totalCount = 3,
    super.key,
  });

  final int currentIndex;
  final int totalCount;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(totalCount, (index) {
        final isActive = index == currentIndex;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeInOut,
          margin: const EdgeInsets.symmetric(horizontal: 2.0),
          height: 4.0,
          width: 20.0,
          decoration: BoxDecoration(
            color: isActive
                ? AppColors.indicatorActive
                : AppColors.indicatorInactive,
            borderRadius: BorderRadius.circular(2.0),
          ),
        );
      }),
    );
  }
}
