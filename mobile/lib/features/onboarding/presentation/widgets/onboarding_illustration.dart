import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:mobile/core/theme/app_colors.dart';
import 'package:mobile/core/theme/app_motion.dart';
import 'package:mobile/core/widgets/entrance_motion.dart';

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

/// Renders the hero graphic by layering the illustration over the curved purple
/// gradient container with entrance, idle float, and swipe parallax support.
class OnboardingIllustration extends StatefulWidget {
  const OnboardingIllustration({
    required this.svgPath,
    this.imagePath,
    this.slideIndex,
    this.parallaxOffset = 0.0,
    this.isActive = true,
    super.key,
  });

  final String svgPath;
  final String? imagePath;
  final int? slideIndex;

  /// Signed page delta (`page - index`) used for swipe parallax.
  final double parallaxOffset;

  /// Controls whether the idle float animation is running.
  final bool isActive;

  static const List<HeroSlideConfig> configs = [
    // Slide 0: Onboard1 - Welcome to TaskFlow!
    HeroSlideConfig(
      containerLeft: 0.0,
      containerTop: -47.0,
      containerWidth: 595.0,
      containerHeight: 500.0,
      componentLeft: -128.177,
      componentTop: 117.102,
      componentWidth: 486.0,
      componentHeight: 455.0,
    ),
    // Slide 1: Onboard2 - Manage Stress Effectively
    HeroSlideConfig(
      containerLeft: 0.0,
      containerTop: -47.0,
      containerWidth: 595.0,
      containerHeight: 500.0,
      componentLeft: 0.0,
      componentTop: 91.881,
      componentWidth: 363.0,
      componentHeight: 641.0,
    ),
    // Slide 2: Onboard3 - Plan for Success
    HeroSlideConfig(
      containerLeft: 0.0,
      containerTop: -47.0,
      containerWidth: 595.0,
      containerHeight: 500.0,
      componentLeft: 53.0,
      componentTop: 109.0,
      componentWidth: 293.0,
      componentHeight: 409.0,
    ),
    // Slide 3: Onboard4 / Final - Navigate Your Work Journey
    HeroSlideConfig(
      containerLeft: 0.0,
      containerTop: -141.0,
      containerWidth: 595.0,
      containerHeight: 663.0,
      componentLeft: 10.0,
      componentTop: 96.418,
      componentWidth: 362.0,
      componentHeight: 551.0,
    ),
  ];

  @override
  State<OnboardingIllustration> createState() => _OnboardingIllustrationState();
}

class _OnboardingIllustrationState extends State<OnboardingIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3000),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _syncFloatState();
  }

  @override
  void didUpdateWidget(covariant OnboardingIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.isActive != widget.isActive) {
      _syncFloatState();
    }
  }

  void _syncFloatState() {
    final reduced = AppMotion.isReduced(context);
    if (widget.isActive && !reduced && TickerMode.valuesOf(context).enabled) {
      if (!_floatController.isAnimating) {
        _floatController.repeat(count: 10, reverse: true);
      }
    } else {
      if (_floatController.isAnimating) {
        _floatController.stop();
      }
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  int get _resolvedIndex {
    if (widget.slideIndex != null) return widget.slideIndex!;
    if (widget.svgPath.contains('1')) return 0;
    if (widget.svgPath.contains('2')) return 1;
    if (widget.svgPath.contains('3')) return 2;
    if (widget.svgPath.contains('4')) return 3;
    return 0;
  }

  String get _resolvedImagePath {
    if (widget.imagePath != null && widget.imagePath!.isNotEmpty) {
      return widget.imagePath!;
    }
    return widget.svgPath.replaceAll('.svg', '.png');
  }

  @override
  Widget build(BuildContext context) {
    final index = _resolvedIndex.clamp(0, OnboardingIllustration.configs.length - 1);
    final config = OnboardingIllustration.configs[index];
    final reduced = AppMotion.isReduced(context);

    return LayoutBuilder(
      builder: (context, constraints) {
        final screenWidth = constraints.maxWidth;
        final scale = screenWidth / 390.0;
        final parallaxShift = reduced ? 0.0 : widget.parallaxOffset * 34.0;

        return ClipRect(
          child: SizedBox(
            width: constraints.maxWidth,
            height: constraints.maxHeight,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                // Background purple gradient container (0ms fade + 100ms 40px slide up)
                Positioned(
                  left: (config.containerLeft * scale) + parallaxShift * 0.4,
                  top: config.containerTop * scale,
                  width: config.containerWidth * scale,
                  height: config.containerHeight * scale,
                  child: EntranceMotion(
                    delay: const Duration(milliseconds: 100),
                    slideOffset: const Offset(0, 40),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(88.0 * scale),
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          stops: [0.189, 1.0],
                          colors: [
                            AppColors.primaryGradientStart,
                            Colors.white,
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                // Foreground component (220ms slide from bottom-right + scale 0.92 -> 1 + 6px idle float)
                Positioned(
                  left: (config.componentLeft * scale) + parallaxShift,
                  top: config.componentTop * scale,
                  width: config.componentWidth * scale,
                  height: config.componentHeight * scale,
                  child: AnimatedBuilder(
                    animation: _floatController,
                    builder: (context, child) {
                      final floatY = reduced || !widget.isActive
                          ? 0.0
                          : math.sin(_floatController.value * math.pi) * -6.0;
                      return Transform.translate(
                        offset: Offset(0, floatY),
                        child: child,
                      );
                    },
                    child: EntranceMotion(
                      delay: const Duration(milliseconds: 220),
                      slideOffset: const Offset(18, 24),
                      initialScale: 0.92,
                      scaleCurve: AppMotion.entranceScaleCurve,
                      child: Image.asset(
                        _resolvedImagePath,
                        width: config.componentWidth * scale,
                        height: config.componentHeight * scale,
                        fit: BoxFit.contain,
                        filterQuality: FilterQuality.medium,
                        errorBuilder: (context, error, stackTrace) {
                          return SvgPicture.asset(
                            widget.svgPath,
                            width: config.componentWidth * scale,
                            height: config.componentHeight * scale,
                            fit: BoxFit.contain,
                          );
                        },
                      ),
                    ),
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
