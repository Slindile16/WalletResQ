import 'package:material_ui/material_ui.dart';

import '../constants/app_branding.dart';
import 'app_colors.dart';
import 'app_elevation.dart';
import 'app_radii.dart';
import 'app_semantic_colors.dart';
import 'app_spacing.dart';
import 'app_typography.dart';

abstract final class AppTheme {
  static ThemeData get light {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.emerald,
      onPrimary: AppColors.white,
      primaryContainer: Color(0xFFD5EBE3),
      onPrimaryContainer: AppColors.deepEmerald,
      secondary: AppColors.accessibleGold,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.goldContainerLight,
      onSecondaryContainer: AppColors.accessibleGold,
      tertiary: AppColors.deepEmerald,
      onTertiary: AppColors.white,
      tertiaryContainer: Color(0xFFCDE2DA),
      onTertiaryContainer: AppColors.deepEmerald,
      error: AppColors.alert,
      onError: AppColors.white,
      errorContainer: AppColors.alertContainerLight,
      onErrorContainer: AppColors.alertTextLight,
      surface: AppColors.white,
      onSurface: AppColors.deepCharcoal,
      onSurfaceVariant: AppColors.lightMutedText,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.softCream,
      surfaceContainer: AppColors.lightSurfaceVariant,
      surfaceContainerHigh: AppColors.lightSurfaceHigh,
      surfaceContainerHighest: Color(0xFFDDD7BF),
      outline: AppColors.lightOutline,
      outlineVariant: AppColors.lightOutlineVariant,
      shadow: Color(0xFF0E3B2E),
      scrim: Color(0xFF000000),
      inverseSurface: AppColors.deepEmerald,
      onInverseSurface: AppColors.softCream,
      inversePrimary: AppColors.gold,
    );

    return _buildTheme(
      scheme: scheme,
      semanticColors: AppSemanticColors.light,
      scaffoldBackground: AppColors.softCream,
      cardColor: AppColors.white,
      appBarForeground: AppColors.deepEmerald,
      inputFillColor: AppColors.white,
      navBarBackground: AppColors.white,
      navIndicatorColor: const Color(0xFFD5EBE3),
      cardElevation: AppElevation.subtle,
    );
  }

  static ThemeData get dark {
    const scheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.emerald,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.darkSurfaceElevated,
      onPrimaryContainer: AppColors.softCream,
      secondary: AppColors.gold,
      onSecondary: AppColors.deepCharcoal,
      secondaryContainer: AppColors.goldContainerDark,
      onSecondaryContainer: AppColors.goldContainerTextDark,
      tertiary: AppColors.gold,
      onTertiary: AppColors.deepCharcoal,
      tertiaryContainer: AppColors.darkSurfaceHighest,
      onTertiaryContainer: AppColors.softCream,
      error: AppColors.alert,
      onError: AppColors.white,
      errorContainer: AppColors.alertContainerDark,
      onErrorContainer: AppColors.alertTextDark,
      surface: AppColors.darkSurface,
      onSurface: AppColors.softCream,
      onSurfaceVariant: AppColors.darkMutedText,
      surfaceContainerLowest: Color(0xFF0A2E24),
      surfaceContainerLow: AppColors.deepEmerald,
      surfaceContainer: AppColors.darkSurface,
      surfaceContainerHigh: AppColors.darkSurfaceElevated,
      surfaceContainerHighest: AppColors.darkSurfaceHighest,
      outline: AppColors.darkOutline,
      outlineVariant: AppColors.darkOutlineVariant,
      shadow: Color(0xFF000000),
      scrim: Color(0xFF000000),
      inverseSurface: AppColors.softCream,
      onInverseSurface: AppColors.deepCharcoal,
      inversePrimary: AppColors.emerald,
    );

    return _buildTheme(
      scheme: scheme,
      semanticColors: AppSemanticColors.dark,
      scaffoldBackground: AppColors.deepEmerald,
      cardColor: AppColors.darkSurface,
      appBarForeground: AppColors.softCream,
      inputFillColor: AppColors.darkSurface,
      navBarBackground: const Color(0xFF0B3126),
      navIndicatorColor: AppColors.darkSurfaceElevated,
      cardElevation: AppElevation.none,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme scheme,
    required AppSemanticColors semanticColors,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color appBarForeground,
    required Color inputFillColor,
    required Color navBarBackground,
    required Color navIndicatorColor,
    required double cardElevation,
  }) {
    final textTheme = AppTypography.buildTextTheme(
      primaryText: scheme.onSurface,
      secondaryText: scheme.onSurfaceVariant,
    );
    final isDark = scheme.brightness == Brightness.dark;

    return ThemeData(
      useMaterial3: true,
      fontFamily: AppBranding.fontBody,
      colorScheme: scheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: scaffoldBackground,
      extensions: [semanticColors],
      appBarTheme: AppBarTheme(
        backgroundColor: scaffoldBackground,
        foregroundColor: appBarForeground,
        surfaceTintColor: Colors.transparent,
        centerTitle: false,
        elevation: AppElevation.none,
        scrolledUnderElevation: AppElevation.none,
        titleTextStyle: textTheme.titleLarge?.copyWith(color: appBarForeground),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: cardElevation,
        shadowColor: scheme.shadow.withValues(alpha: 0.14),
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadii.card,
          side: BorderSide(
            color: isDark ? scheme.outlineVariant : Colors.transparent,
          ),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: isDark ? AppColors.gold : AppColors.emerald,
          foregroundColor: isDark ? AppColors.deepCharcoal : AppColors.white,
          disabledBackgroundColor: scheme.outlineVariant,
          disabledForegroundColor: scheme.onSurfaceVariant,
          padding: AppSpacing.buttonPadding,
          minimumSize: const Size(0, 52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: isDark
              ? AppColors.darkSurfaceElevated
              : AppColors.white,
          foregroundColor: isDark ? AppColors.softCream : AppColors.deepEmerald,
          elevation: isDark ? AppElevation.none : AppElevation.subtle,
          padding: AppSpacing.buttonPadding,
          minimumSize: const Size(0, 52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: isDark ? AppColors.gold : AppColors.emerald,
          side: BorderSide(
            color: isDark ? AppColors.gold : AppColors.emerald,
            width: 1.25,
          ),
          padding: AppSpacing.buttonPadding,
          minimumSize: const Size(0, 52),
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.button),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: isDark ? AppColors.gold : AppColors.emerald,
          shape: const RoundedRectangleBorder(borderRadius: AppRadii.mdAll),
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFillColor,
        contentPadding: AppSpacing.inputContentPadding,
        hintStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        labelStyle: textTheme.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        border: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: scheme.outline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: scheme.outline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(
            color: isDark ? AppColors.gold : AppColors.emerald,
            width: 1.8,
          ),
        ),
        errorBorder: const OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.alert),
        ),
        focusedErrorBorder: const OutlineInputBorder(
          borderRadius: AppRadii.input,
          borderSide: BorderSide(color: AppColors.alert, width: 1.8),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: navBarBackground,
        surfaceTintColor: Colors.transparent,
        indicatorColor: navIndicatorColor,
        elevation: isDark ? AppElevation.none : AppElevation.card,
        height: 72,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected
                ? (isDark ? AppColors.gold : AppColors.deepEmerald)
                : scheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? (isDark ? AppColors.gold : AppColors.deepEmerald)
                : scheme.onSurfaceVariant,
          );
        }),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.surfaceContainer,
        selectedColor: isDark
            ? AppColors.goldContainerDark
            : const Color(0xFFD5EBE3),
        labelStyle: textTheme.labelMedium,
        secondaryLabelStyle: textTheme.labelMedium?.copyWith(
          color: isDark
              ? AppColors.goldContainerTextDark
              : AppColors.deepEmerald,
        ),
        side: BorderSide(color: scheme.outlineVariant),
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.chip),
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.xs,
        ),
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: isDark
            ? AppColors.darkSurfaceElevated
            : AppColors.deepEmerald,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: AppColors.softCream,
        ),
        actionTextColor: AppColors.gold,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.lgAll),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.modal,
        shape: const RoundedRectangleBorder(borderRadius: AppRadii.xxlAll),
        titleTextStyle: textTheme.headlineSmall,
        contentTextStyle: textTheme.bodyMedium,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: cardColor,
        surfaceTintColor: Colors.transparent,
        elevation: AppElevation.modal,
        shape: const RoundedRectangleBorder(
          borderRadius: AppRadii.bottomSheetTop,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? AppColors.deepCharcoal : AppColors.white;
          }
          return scheme.onSurfaceVariant;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return isDark ? AppColors.gold : AppColors.emerald;
          }
          return scheme.surfaceContainerHigh;
        }),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: isDark ? AppColors.gold : AppColors.emerald,
        linearTrackColor: scheme.surfaceContainerHigh,
        circularTrackColor: scheme.surfaceContainerHigh,
      ),
    );
  }
}
