import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';

/// Four-step progress indicator for the onboarding flow.
class OnboardingProgressDots extends StatelessWidget {
  const OnboardingProgressDots({
    super.key,
    required this.count,
    required this.currentIndex,
    required this.isDarkSurface,
    required this.reduceMotion,
  });

  final int count;
  final int currentIndex;
  final bool isDarkSurface;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final activeColor = isDarkSurface ? AppColors.gold : AppColors.deepEmerald;
    final inactiveColor = isDarkSurface
        ? AppColors.softCream.withValues(alpha: 0.28)
        : AppColors.deepEmerald.withValues(alpha: 0.20);

    return Semantics(
      label: 'Slide ${currentIndex + 1} of $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: List.generate(count, (index) {
          final isActive = index == currentIndex;
          return AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 250),
            curve: Curves.easeOutCubic,
            margin: const EdgeInsets.symmetric(horizontal: AppSpacing.xxs),
            width: isActive ? 24 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: isActive ? activeColor : inactiveColor,
              borderRadius: AppRadii.pillAll,
            ),
          );
        }),
      ),
    );
  }
}
