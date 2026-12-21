import 'package:flutter/material.dart';

import 'app_colors.dart';

abstract final class AppTheme {
  static ThemeData get light {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.light,
      primary: AppColors.emerald,
      onPrimary: AppColors.white,
      secondary: AppColors.accessibleGold,
      onSecondary: AppColors.deepCharcoal,
      surface: AppColors.white,
      onSurface: AppColors.deepCharcoal,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.softCream,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.softCream,
        foregroundColor: AppColors.deepEmerald,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: AppColors.white,
        elevation: 1,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  static ThemeData get dark {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.emerald,
      brightness: Brightness.dark,
      primary: AppColors.emerald,
      onPrimary: AppColors.white,
      secondary: AppColors.gold,
      onSecondary: AppColors.deepCharcoal,
      surface: const Color(0xFF194D3D),
      onSurface: AppColors.softCream,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.deepEmerald,
      appBarTheme: const AppBarTheme(
        backgroundColor: AppColors.deepEmerald,
        foregroundColor: AppColors.softCream,
        centerTitle: false,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        color: const Color(0xFF194D3D),
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }
}
