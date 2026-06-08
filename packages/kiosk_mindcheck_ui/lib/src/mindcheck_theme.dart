import 'package:flutter/material.dart';

import 'mindcheck_colors.dart';

abstract final class MindCheckTheme {
  static ThemeData light() {
    return ThemeData(
      useMaterial3: true,
      scaffoldBackgroundColor: MindCheckColors.background,
      colorScheme: ColorScheme.fromSeed(
        seedColor: MindCheckColors.accent,
        primary: MindCheckColors.accent,
        onPrimary: Colors.white,
        surface: MindCheckColors.surface,
        onSurface: MindCheckColors.textPrimary,
      ),
      textTheme: const TextTheme(
        headlineLarge: TextStyle(
          color: MindCheckColors.textPrimary,
          fontWeight: FontWeight.bold,
        ),
        headlineMedium: TextStyle(
          color: MindCheckColors.textPrimary,
          fontWeight: FontWeight.w600,
        ),
        bodyLarge: TextStyle(color: MindCheckColors.textPrimary),
        bodyMedium: TextStyle(color: MindCheckColors.textPrimary),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: MindCheckColors.background,
        foregroundColor: MindCheckColors.textPrimary,
        elevation: 0,
      ),
    );
  }
}
