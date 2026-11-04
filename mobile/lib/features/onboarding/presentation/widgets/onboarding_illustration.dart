import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/core/theme/app_colors.dart';

/// Renders the hero graphic by layering the SVG component over a curved purple gradient container
/// matching the Figma design reference (Onboard1.png).
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({required this.svgPath, super.key});

  final String svgPath;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final totalHeight = constraints.maxHeight;
        // Background container extends down through the hero area
        final containerHeight = (totalHeight * 0.88).clamp(200.0, 453.0);

        return Stack(
          alignment: Alignment.topCenter,
          clipBehavior: Clip.none,
          children: [
            // Background purple gradient container from Figma design
            Positioned(
              top: 0,
              left: 16,
              right: 0,
              height: containerHeight,
              child: Container(
                decoration: const BoxDecoration(
                  borderRadius: BorderRadius.only(
                    bottomLeft: Radius.circular(88),
                    bottomRight: Radius.circular(88),
                  ),
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0.189, 1.0],
                    colors: [AppColors.primaryGradientStart, Colors.white],
                  ),
                ),
              ),
            ),
            // Foreground SVG component placed over the container
            Positioned.fill(
              child: Padding(
                padding: const EdgeInsets.only(
                  top: 24.0,
                  bottom: 8.0,
                  left: 8.0,
                  right: 8.0,
                ),
                child: SvgPicture.asset(
                  svgPath,
                  fit: BoxFit.contain,
                  alignment: Alignment.center,
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}
