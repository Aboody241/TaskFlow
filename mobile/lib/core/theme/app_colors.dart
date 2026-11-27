import 'package:flutter/material.dart';

/// Semantic colors used throughout TaskFlow.
class AppColors {
  const AppColors._();

  // Brand palette (from design system)
  static const Color primary = Color(0xFF5F33E1); // Vivid Royal Purple / Accent
  static const Color primaryGradientStart = Color(
    0xFF7A5AF8,
  ); // Gradient top / Figma accent
  static const Color primaryDark = Color(0xFF4B23C8);
  static const Color secondary = Color(0xFF6E6A7C); // Slate
  static const Color textPrimary = Color(0xFF101828); // Deep dark
  static const Color textSecondary = Color(0xFF475467); // Muted slate gray
  static const Color indicatorActive = Color(0xFF7A5AF8); // Active pill bar
  static const Color indicatorInactive = Color(0xFFEBE9FE); // Inactive pill bar
  static const Color backgroundLight = Color(0xFFFFFFFF);
  static const Color surfaceLight = Color(0xFFEFF0F7);
  static const Color backgroundDark = Color(0xFF0F172A);
  static const Color surfaceDark = Color(0xFF1E293B);

  // Status semantic colors
  static const Color statusTodo = Color(0xFF64748B); // Slate
  static const Color statusInProgress = Color(0xFFD97706); // Amber
  static const Color statusCompleted = Color(0xFF16A34A); // Emerald

  // Priority semantic colors
  static const Color priorityLow = Color(0xFF0284C7); // Sky
  static const Color priorityMedium = Color(0xFFD97706); // Amber
  static const Color priorityHigh = Color(0xFFDC2626); // Crimson

  // Dashboard & Profile card tints
  static const Color cardBlue = Color(0xFFEBF5FF);
  static const Color cardPeach = Color(0xFFFFF2EB);
  static const Color cardPurple = Color(0xFFF4F0FF);
  static const Color cardNeutral = Color(0xFFF6F7FB);
  static const Color badgePurple = Color(0xFFECE7FE);

  // Dark mode equivalents
  static const Color textPrimaryDark = Color(0xFFF8FAFC);
  static const Color textSecondaryDark = Color(0xFF94A3B8);
  static const Color cardNeutralDark = Color(0xFF1E293B);
  static const Color borderDark = Color(0xFF334155);
  static const Color cardBlueDark = Color(0xFF172554);
  static const Color cardPeachDark = Color(0xFF2E1E1A);
  static const Color cardPurpleDark = Color(0xFF241B3A);
  static const Color badgePurpleDark = Color(0xFF2E2252);

  static bool isDark(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark;

  static Color textPrimaryOf(BuildContext context) =>
      isDark(context) ? textPrimaryDark : textPrimary;

  static Color textSecondaryOf(BuildContext context) =>
      isDark(context) ? textSecondaryDark : textSecondary;

  static Color surfaceOf(BuildContext context) =>
      isDark(context) ? surfaceDark : backgroundLight;

  static Color cardNeutralOf(BuildContext context) =>
      isDark(context) ? cardNeutralDark : cardNeutral;

  static Color borderOf(BuildContext context) =>
      isDark(context) ? borderDark : Colors.grey.shade200;

  static Color cardBlueOf(BuildContext context) =>
      isDark(context) ? cardBlueDark : cardBlue;

  static Color cardPeachOf(BuildContext context) =>
      isDark(context) ? cardPeachDark : cardPeach;

  static Color cardPurpleOf(BuildContext context) =>
      isDark(context) ? cardPurpleDark : cardPurple;

  static Color badgePurpleOf(BuildContext context) =>
      isDark(context) ? badgePurpleDark : badgePurple;
}
