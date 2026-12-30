import 'package:material_ui/material_ui.dart';

/// Immutable content model for a single WalletResQ onboarding slide.
@immutable
class OnboardingSlideData {
  const OnboardingSlideData({
    required this.index,
    required this.title,
    required this.description,
    required this.isDarkSurface,
  });

  final int index;
  final String title;
  final String description;
  final bool isDarkSurface;
}
