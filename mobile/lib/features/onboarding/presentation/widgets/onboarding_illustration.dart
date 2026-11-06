import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/core/theme/app_colors.dart';

/// Configuration for hero container and SVG component placement per Figma design.
class HeroSlideConfig {
  const HeroSlideConfig({
    required this.containerLeft,
    required this.containerTop,
    required this.containerWidth,
    required this.containerHeight,
    required this.componentLeft,
    required this.componentTop,
    required this.componentWidth,
    required this.componentHeight,
  });

  final double containerLeft;
  final double containerTop;
  final double containerWidth;
  final double containerHeight;
  final double componentLeft;
  final double componentTop;
  final double componentWidth;
  final double componentHeight;
}

/// Renders the hero graphic by layering the SVG component over the exact curved purple
/// gradient container matching the Figma design reference (Onboard1.png, Onboard2.png, Onboard3.png).
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    required this.svgPath,
    this.imagePath,
    this.slideIndex,
    super.key,
  });

  final String svgPath;
  final String? imagePath;
  final int? slideIndex;

  static const List<HeroSlideConfig> configs = [
    // Slide 0: Onboard1 - Welcome to Workmate!
    HeroSlideConfig(
      containerLeft: 16.0,
      containerTop: -47.0,
      containerWidth: 579.0,
      containerHeight: 500.0,
      componentLeft: -128.177,
      componentTop: 117.102,
      componentWidth: 486.0,
      componentHeight: 455.0,
    ),
    // Slide 1: Onboard2 - Manage Stress Effectively
    HeroSlideConfig(
      containerLeft: 16.0,
      containerTop: -47.0,
      containerWidth: 579.0,
      containerHeight: 500.0,
      componentLeft: 0.0,
      componentTop: 91.881,
      componentWidth: 363.0,
      componentHeight: 641.0,
    ),
    // Slide 2: Onboard3 - Plan for Success
    HeroSlideConfig(
      containerLeft: 16.0,
      containerTop: -47.0,
      containerWidth: 579.0,
      containerHeight: 500.0,
      componentLeft: 53.0,
      componentTop: 109.0,
      componentWidth: 293.0,
      componentHeight: 409.0,
    ),
    // Slide 3: Onboard4 / Final - Navigate Your Work Journey
    HeroSlideConfig(
      containerLeft: 16.0,
      containerTop: -141.0,
      containerWidth: 579.0,
      containerHeight: 663.0,
      componentLeft: 10.0,
      componentTop: 96.418,
      componentWidth: 362.0,
      componentHeight: 551.0,
    ),
  ];

  int get _resolvedIndex {
    if (slideIndex != null) return slideIndex!;
    if (svgPath.contains('1')) return 0;
    if (svgPath.contains('2')) return 1;
    if (svgPath.contains('3')) return 2;
    if (svgPath.contains('4')) return 3;
    return 0;
  }

  String get _resolvedImagePath {
    if (imagePath != null && imagePath!.isNotEmpty) return imagePath!;
    return svgPath.replaceAll('.svg', '.png');
  }

  @override
  Widget build(BuildContext context) {
    final index = _resolvedIndex.clamp(0, configs.length - 1);
    final config = configs[index];

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        // Figma artboard is 390 pt wide. Scale proportionally to device width.
        final scale = screenWidth / 390.0;

        return ClipRect(
          child: SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Background purple gradient container from Figma design
                Positioned(
                  left: config.containerLeft * scale,
                  top: config.containerTop * scale,
                  width: config.containerWidth * scale,
                  height: config.containerHeight * scale,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(88.0 * scale),
                      gradient: const LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        stops: [0.189, 1.0],
                        colors: [AppColors.primaryGradientStart, Colors.white],
                      ),
                    ),
                  ),
                ),
                // Foreground component placed over the container (pre-rendered GPU texture for 120 FPS performance)
                Positioned(
                  left: config.componentLeft * scale,
                  top: config.componentTop * scale,
                  width: config.componentWidth * scale,
                  height: config.componentHeight * scale,
                  child: Image.asset(
                    _resolvedImagePath,
                    width: config.componentWidth * scale,
                    height: config.componentHeight * scale,
                    fit: BoxFit.contain,
                    filterQuality: FilterQuality.medium,
                    errorBuilder: (context, error, stackTrace) {
                      return SvgPicture.asset(
                        svgPath,
                        width: config.componentWidth * scale,
                        height: config.componentHeight * scale,
                        fit: BoxFit.contain,
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
