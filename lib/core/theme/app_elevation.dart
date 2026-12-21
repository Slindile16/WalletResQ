import 'package:flutter/widgets.dart';

import 'app_colors.dart';

/// Elevation and subtle shadow tokens for WalletResQ surfaces.
abstract final class AppElevation {
  static const double none = 0;
  static const double subtle = 1;
  static const double card = 2;
  static const double floating = 4;
  static const double modal = 8;

  static const List<BoxShadow> cardLight = [
    BoxShadow(color: Color(0x120E3B2E), blurRadius: 16, offset: Offset(0, 6)),
    BoxShadow(color: Color(0x080E3B2E), blurRadius: 4, offset: Offset(0, 1)),
  ];

  static const List<BoxShadow> floatingLight = [
    BoxShadow(color: Color(0x1A0E3B2E), blurRadius: 24, offset: Offset(0, 10)),
  ];

  static const List<BoxShadow> noneShadow = [];

  static List<BoxShadow> cardFor(Brightness brightness) =>
      brightness == Brightness.dark ? noneShadow : cardLight;

  static List<BoxShadow> floatingFor(Brightness brightness) =>
      brightness == Brightness.dark ? noneShadow : floatingLight;

  /// Subtle gold highlight ring for featured protection cards on dark surfaces.
  static List<BoxShadow> goldGlow = [
    BoxShadow(
      color: AppColors.gold.withValues(alpha: 0.18),
      blurRadius: 18,
      offset: const Offset(0, 6),
    ),
  ];
}
