import 'package:flutter/material.dart';

/// Semantic colors used throughout TaskFlow.
class AppColors {
  const AppColors._();

  // Brand palette
  static const Color primary = Color(0xFF2563EB); // Royal Blue
  static const Color primaryDark = Color(0xFF3B82F6);
  static const Color secondary = Color(0xFF64748B); // Slate
  static const Color backgroundLight = Color(0xFFF8FAFC);
  static const Color surfaceLight = Color(0xFFFFFFFF);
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
}

