import 'package:material_ui/material_ui.dart';

import '../constants/app_branding.dart';

/// WalletResQ typography system using locally bundled Poppins and Inter fonts.
///
/// - Poppins: headings and prominent titles.
/// - Inter: body text, labels, buttons, and tabular financial values.
abstract final class AppTypography {
  static TextTheme buildTextTheme({
    required Color primaryText,
    required Color secondaryText,
  }) {
    return TextTheme(
      displayLarge: TextStyle(
        fontFamily: AppBranding.fontHeading,
        fontSize: 40,
        fontWeight: FontWeight.w700,
        height: 1.15,
        letterSpacing: -0.8,
        color: primaryText,
      ),
      displayMedium: TextStyle(
        fontFamily: AppBranding.fontHeading,
        fontSize: 34,
        fontWeight: FontWeight.w700,
        height: 1.18,
        letterSpacing: -0.6,
        color: primaryText,
      ),
      displaySmall: TextStyle(
        fontFamily: AppBranding.fontHeading,
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.4,
        color: primaryText,
      ),
      headlineLarge: TextStyle(
        fontFamily: AppBranding.fontHeading,
        fontSize: 24,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.3,
        color: primaryText,
      ),
      headlineMedium: TextStyle(
        fontFamily: AppBranding.fontHeading,
        fontSize: 22,
        fontWeight: FontWeight.w600,
        height: 1.28,
        letterSpacing: -0.2,
        color: primaryText,
      ),
      headlineSmall: TextStyle(
        fontFamily: AppBranding.fontHeading,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.32,
        color: primaryText,
      ),
      titleLarge: TextStyle(
        fontFamily: AppBranding.fontHeading,
        fontSize: 18,
        fontWeight: FontWeight.w600,
        height: 1.32,
        color: primaryText,
      ),
      titleMedium: TextStyle(
        fontFamily: AppBranding.fontHeading,
        fontSize: 16,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0.1,
        color: primaryText,
      ),
      titleSmall: TextStyle(
        fontFamily: AppBranding.fontBody,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.4,
        letterSpacing: 0.1,
        color: primaryText,
      ),
      bodyLarge: TextStyle(
        fontFamily: AppBranding.fontBody,
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.5,
        color: primaryText,
      ),
      bodyMedium: TextStyle(
        fontFamily: AppBranding.fontBody,
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.48,
        color: primaryText,
      ),
      bodySmall: TextStyle(
        fontFamily: AppBranding.fontBody,
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: secondaryText,
      ),
      labelLarge: TextStyle(
        fontFamily: AppBranding.fontBody,
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0.1,
        color: primaryText,
      ),
      labelMedium: TextStyle(
        fontFamily: AppBranding.fontBody,
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.32,
        letterSpacing: 0.25,
        color: secondaryText,
      ),
      labelSmall: TextStyle(
        fontFamily: AppBranding.fontBody,
        fontSize: 11,
        fontWeight: FontWeight.w500,
        height: 1.3,
        letterSpacing: 0.35,
        color: secondaryText,
      ),
    );
  }

  /// Inter style with tabular figures so monetary amounts align vertically.
  static TextStyle financialValue({
    required double fontSize,
    required Color color,
    FontWeight fontWeight = FontWeight.w700,
    double letterSpacing = -0.25,
  }) {
    return TextStyle(
      fontFamily: AppBranding.fontBody,
      fontSize: fontSize,
      fontWeight: fontWeight,
      letterSpacing: letterSpacing,
      color: color,
      fontFeatures: const [FontFeature.tabularFigures()],
    );
  }
}
