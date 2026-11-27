import 'package:flutter/material.dart';

/// Centralized motion tokens and reduced-motion helpers for TaskFlow.
class AppMotion {
  const AppMotion._();

  // Durations
  static const Duration tapPress = Duration(milliseconds: 100);
  static const Duration tapRelease = Duration(milliseconds: 200);
  static const Duration entrance = Duration(milliseconds: 400);
  static const Duration stagger = Duration(milliseconds: 60);
  static const Duration profileRowStagger = Duration(milliseconds: 50);
  static const Duration progress = Duration(milliseconds: 900);
  static const Duration celebrateTask = Duration(milliseconds: 600);
  static const Duration celebrateDay = Duration(milliseconds: 1100);
  static const Duration undoComplete = Duration(milliseconds: 250);
  static const Duration exit = Duration(milliseconds: 220);
  static const Duration fast = Duration(milliseconds: 180);
  static const Duration medium = Duration(milliseconds: 250);
  static const Duration themeReveal = Duration(milliseconds: 600);
  static const Duration createdHighlight = Duration(milliseconds: 800);
  static const Duration checkmarkSwapHold = Duration(milliseconds: 1000);

  // Stagger caps
  static const int maxStaggerItems = 6;

  // Curves
  static const Curve tapPressCurve = Curves.easeOut;
  static const Curve tapReleaseCurve = Curves.easeOutBack;
  static const Curve entranceScaleCurve = Curves.easeOutBack;
  static const Curve entranceSlideCurve = Curves.easeOutCubic;
  static const Curve opacityCurve = Curves.easeOut;
  static const Curve progressCurve = Curves.easeInOutCubic;
  static const Curve celebrateCurve = Curves.elasticOut;
  static const Curve exitCurve = Curves.easeInCubic;

  // Scale & offset values
  static const double tapScale = 0.96;
  static const double heroInitialScale = 0.94;
  static const double celebrateRingPeakScale = 1.12;
  static const double checkPressScale = 0.8;
  static const double navSelectedScale = 1.2;
  static const double horizontalSlidePx = 16.0;
  static const double heroSlidePx = 32.0;

  /// Whether system reduced motion is enabled.
  static bool isReduced(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);

  /// Returns [Duration.zero] when reduced motion is active.
  static Duration durationOf(BuildContext context, Duration normal) =>
      isReduced(context) ? Duration.zero : normal;

  /// Returns [Duration.zero] for delays when reduced motion is active.
  static Duration delayOf(BuildContext context, Duration delay) =>
      isReduced(context) ? Duration.zero : delay;

  /// Computes a bounded stagger delay for sibling items.
  static Duration staggerDelay(
    BuildContext context,
    int index, {
    Duration base = Duration.zero,
    Duration step = stagger,
    int maxItems = maxStaggerItems,
  }) {
    if (isReduced(context)) return Duration.zero;
    final clampedIndex = index.clamp(0, maxItems - 1);
    return base + step * clampedIndex;
  }
}
