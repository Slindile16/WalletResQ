import 'package:material_ui/material_ui.dart';

/// Official WalletResQ brand, surface, and functional colour palette.
abstract final class AppColors {
  // Approved brand colours
  static const deepEmerald = Color(0xFF0E3B2E);
  static const emerald = Color(0xFF1F6B56);
  static const gold = Color(0xFFD4AF37);
  static const softCream = Color(0xFFF6F3E7);
  static const white = Color(0xFFFFFFFF);
  static const deepCharcoal = Color(0xFF172B25);

  // Accessible gold for text and icons on light backgrounds.
  static const accessibleGold = Color(0xFF856510);

  // Supporting light-mode neutrals derived from the cream/emerald palette.
  static const lightSurfaceVariant = Color(0xFFEDE8D5);
  static const lightSurfaceHigh = Color(0xFFE6E0CA);
  static const lightOutline = Color(0xFFD5CFB8);
  static const lightOutlineVariant = Color(0xFFE4DFCC);
  static const lightMutedText = Color(0xFF4A5F58);

  // Supporting dark-mode emerald surfaces and outlines.
  static const darkSurface = Color(0xFF194D3D);
  static const darkSurfaceElevated = Color(0xFF215D4A);
  static const darkSurfaceHighest = Color(0xFF286C56);
  static const darkOutline = Color(0xFF2D6E59);
  static const darkOutlineVariant = Color(0xFF205443);
  static const darkMutedText = Color(0xFFC4D4CD);

  // Approved functional colours
  static const success = Color(0xFF22C55E);
  static const warning = Color(0xFFF59E0B);
  static const alert = Color(0xFFDC2626);
  static const info = Color(0xFF2563EB);

  // Accessible text/icon tones for functional badges on light backgrounds.
  static const successTextLight = Color(0xFF15803D);
  static const warningTextLight = Color(0xFFB45309);
  static const alertTextLight = Color(0xFFB91C1C);
  static const infoTextLight = Color(0xFF1D4ED8);

  // Soft containers for light mode.
  static const successContainerLight = Color(0xFFDCFCE7);
  static const warningContainerLight = Color(0xFFFEF3C7);
  static const alertContainerLight = Color(0xFFFEE2E2);
  static const infoContainerLight = Color(0xFFDBEAFE);
  static const goldContainerLight = Color(0xFFF6ECC8);

  // Soft containers for dark mode.
  static const successContainerDark = Color(0xFF14422D);
  static const warningContainerDark = Color(0xFF4A3712);
  static const alertContainerDark = Color(0xFF4B1E20);
  static const infoContainerDark = Color(0xFF173157);
  static const goldContainerDark = Color(0xFF3F3515);

  // Brighter foreground tones for functional badges on dark backgrounds.
  static const successTextDark = Color(0xFF86EFAC);
  static const warningTextDark = Color(0xFFFCD34D);
  static const alertTextDark = Color(0xFFFCA5A5);
  static const infoTextDark = Color(0xFF93C5FD);
  static const goldContainerTextDark = Color(0xFFF1D77A);
}
