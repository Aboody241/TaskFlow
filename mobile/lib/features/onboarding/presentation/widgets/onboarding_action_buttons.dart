import 'package:flutter/material.dart';
import 'package:mobile/core/theme/app_colors.dart';

/// Reusable primary (gradient filled) and secondary (outline) pill buttons.
class OnboardingActionButtons extends StatelessWidget {
  const OnboardingActionButtons({
    required this.primaryText,
    required this.secondaryText,
    required this.onPrimaryTap,
    required this.onSecondaryTap,
    super.key,
  });

  final String primaryText;
  final String secondaryText;
  final VoidCallback onPrimaryTap;
  final VoidCallback onSecondaryTap;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: 52,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppColors.primaryGradientStart, AppColors.primary],
            ),
            borderRadius: BorderRadius.circular(26),
          ),
          child: ElevatedButton(
            onPressed: onPrimaryTap,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              foregroundColor: Colors.white,
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            child: Text(primaryText),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 52,
          child: OutlinedButton(
            onPressed: onSecondaryTap,
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primaryGradientStart,
              backgroundColor: Colors.transparent,
              side: const BorderSide(
                color: AppColors.primaryGradientStart,
                width: 1.5,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(26),
              ),
              textStyle: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w600,
                letterSpacing: 0.2,
              ),
            ),
            child: Text(secondaryText),
          ),
        ),
      ],
    );
  }
}
