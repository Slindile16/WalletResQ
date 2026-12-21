import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_spacing.dart';

/// Renders the bespoke emerald-and-gold illustration for each onboarding slide.
///
/// Uses a single lightweight [AnimationController] for gentle floating and
/// sparkle motion, and renders statically when [reduceMotion] is `true`.
class OnboardingIllustration extends StatefulWidget {
  const OnboardingIllustration({
    super.key,
    required this.slideIndex,
    required this.reduceMotion,
    required this.height,
  });

  final int slideIndex;
  final bool reduceMotion;
  final double height;

  @override
  State<OnboardingIllustration> createState() => _OnboardingIllustrationState();
}

class _OnboardingIllustrationState extends State<OnboardingIllustration>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3600),
    );
    if (!widget.reduceMotion) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant OnboardingIllustration oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion == oldWidget.reduceMotion) {
      return;
    }
    if (widget.reduceMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: SizedBox(
        height: widget.height,
        width: double.infinity,
        child: widget.reduceMotion
            ? _buildIllustration(progress: 0.5)
            : AnimatedBuilder(
                animation: _controller,
                builder: (context, _) {
                  final progress = Curves.easeInOut.transform(
                    _controller.value,
                  );
                  return _buildIllustration(progress: progress);
                },
              ),
      ),
    );
  }

  Widget _buildIllustration({required double progress}) {
    final floatDy = (progress - 0.5) * 8.0;
    return switch (widget.slideIndex) {
      0 => _SlideOneWalletCards(floatDy: floatDy, sparkle: progress),
      1 => _SlideTwoDashboardPreview(floatDy: floatDy),
      2 => _SlideThreeFreeTrialShield(floatDy: floatDy, sparkle: progress),
      _ => _SlideFourControlShield(floatDy: floatDy, sparkle: progress),
    };
  }
}

class _SlideOneWalletCards extends StatelessWidget {
  const _SlideOneWalletCards({required this.floatDy, required this.sparkle});

  final double floatDy;
  final double sparkle;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 280,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _AmbientHalo(isDarkSurface: false, size: 210),
              Positioned(
                top: 18 - floatDy * 0.6,
                left: 24,
                child: _SubscriptionPillCard(
                  icon: Icons.play_circle_outline,
                  title: 'StreamBox',
                  subtitle: 'Monthly',
                  accentColor: AppColors.emerald,
                ),
              ),
              Positioned(
                top: 26 + floatDy * 0.6,
                right: 18,
                child: _SubscriptionPillCard(
                  icon: Icons.cloud_outlined,
                  title: 'CloudNote',
                  subtitle: 'Active',
                  accentColor: AppColors.accessibleGold,
                ),
              ),
              Positioned(
                bottom: 24 + floatDy * 0.4,
                child: Container(
                  width: 196,
                  height: 112,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.emerald, AppColors.deepEmerald],
                    ),
                    borderRadius: AppRadii.xlAll,
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.65),
                      width: 1.5,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepEmerald.withValues(alpha: 0.16),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        top: 14,
                        left: 18,
                        right: 18,
                        child: Container(
                          height: 10,
                          decoration: BoxDecoration(
                            color: AppColors.gold.withValues(alpha: 0.85),
                            borderRadius: AppRadii.pillAll,
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        top: 38,
                        bottom: 34,
                        child: Container(
                          width: 48,
                          decoration: BoxDecoration(
                            color: AppColors.deepEmerald,
                            borderRadius: const BorderRadius.horizontal(
                              left: Radius.circular(18),
                            ),
                            border: Border.all(color: AppColors.gold),
                          ),
                          child: const Center(
                            child: CircleAvatar(
                              radius: 6,
                              backgroundColor: AppColors.gold,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        left: 18,
                        bottom: 16,
                        child: Text(
                          'All tracked in one place',
                          style: Theme.of(context).textTheme.labelSmall
                              ?.copyWith(
                                color: AppColors.softCream.withValues(
                                  alpha: 0.9,
                                ),
                              ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 12,
                right: 92,
                child: _SparkleDot(size: 12, opacity: 0.45 + 0.55 * sparkle),
              ),
              Positioned(
                bottom: 22,
                left: 24,
                child: _SparkleDot(size: 10, opacity: 0.95 - 0.5 * sparkle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideTwoDashboardPreview extends StatelessWidget {
  const _SlideTwoDashboardPreview({required this.floatDy});

  final double floatDy;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Transform.translate(
          offset: Offset(0, floatDy * 0.6),
          child: Container(
            width: 300,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.white,
              borderRadius: AppRadii.xlAll,
              border: Border.all(
                color: AppColors.gold.withValues(alpha: 0.45),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: AppColors.deepEmerald.withValues(alpha: 0.12),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Text(
                        'Total Monthly Commitment',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.labelMedium?.copyWith(
                          color: AppColors.lightMutedText,
                        ),
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.goldContainerLight,
                        borderRadius: AppRadii.pillAll,
                      ),
                      child: Text(
                        'Sample',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.accessibleGold,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxs),
                Text(
                  'R 1,240',
                  style: textTheme.headlineMedium?.copyWith(
                    color: AppColors.deepEmerald,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                Row(
                  children: [
                    Expanded(
                      child: _MetricChip(
                        label: 'Upcoming deductions',
                        value: 'R 380',
                        accent: AppColors.accessibleGold,
                      ),
                    ),
                    const SizedBox(width: AppSpacing.xs),
                    Expanded(
                      child: _MetricChip(
                        label: 'Active plans',
                        value: '6 plans',
                        accent: AppColors.emerald,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  'Monthly spending breakdown',
                  style: textTheme.labelSmall?.copyWith(
                    color: AppColors.lightMutedText,
                  ),
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: AppRadii.pillAll,
                  child: Row(
                    children: [
                      Expanded(
                        flex: 5,
                        child: Container(
                          height: 8,
                          color: AppColors.deepEmerald,
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Container(height: 8, color: AppColors.emerald),
                      ),
                      Expanded(
                        flex: 2,
                        child: Container(height: 8, color: AppColors.gold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SlideThreeFreeTrialShield extends StatelessWidget {
  const _SlideThreeFreeTrialShield({
    required this.floatDy,
    required this.sparkle,
  });

  final double floatDy;
  final double sparkle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 286,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _AmbientHalo(isDarkSurface: false, size: 210),
              Positioned(
                top: 16 - floatDy * 0.5,
                left: 16,
                child: Container(
                  width: 164,
                  padding: const EdgeInsets.all(AppSpacing.sm),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: AppRadii.lgAll,
                    border: Border.all(color: AppColors.lightOutline),
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.deepEmerald.withValues(alpha: 0.10),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 16,
                            color: AppColors.deepEmerald,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Trial ends',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: textTheme.labelMedium?.copyWith(
                                color: AppColors.deepEmerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _CalendarDayCell(label: '13', isHighlighted: false),
                          _CalendarDayCell(label: '14', isHighlighted: true),
                          _CalendarDayCell(label: '15', isHighlighted: false),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 20 + floatDy * 0.6,
                right: 20,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: AppColors.deepEmerald,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.notifications_active_outlined,
                    color: AppColors.gold,
                    size: 24,
                  ),
                ),
              ),
              Positioned(
                right: 12,
                top: 84 + floatDy * 0.4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: const [
                    _ReminderTag(label: '48 hours'),
                    SizedBox(height: 6),
                    _ReminderTag(label: '24 hours'),
                  ],
                ),
              ),
              Positioned(
                left: 24,
                right: 24,
                bottom: 18 - floatDy * 0.3,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.sm,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.deepEmerald,
                    borderRadius: AppRadii.lgAll,
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.7),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.hourglass_bottom_rounded,
                        color: AppColors.gold,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      Expanded(
                        child: Text(
                          'Free trial · Decide before renewal',
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.softCream,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 72,
                left: 16,
                child: _SparkleDot(size: 10, opacity: 0.45 + 0.55 * sparkle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SlideFourControlShield extends StatelessWidget {
  const _SlideFourControlShield({required this.floatDy, required this.sparkle});

  final double floatDy;
  final double sparkle;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: SizedBox(
          width: 286,
          height: 224,
          child: Stack(
            alignment: Alignment.center,
            children: [
              _AmbientHalo(isDarkSurface: true, size: 224),
              Transform.translate(
                offset: Offset(0, floatDy * 0.5),
                child: Container(
                  width: 132,
                  height: 152,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [AppColors.emerald, Color(0xFF0A2E24)],
                    ),
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(24),
                      topRight: Radius.circular(24),
                      bottomLeft: Radius.circular(64),
                      bottomRight: Radius.circular(64),
                    ),
                    border: Border.all(color: AppColors.gold, width: 2.2),
                  ),
                  child: const Center(
                    child: Icon(
                      Icons.check_rounded,
                      color: AppColors.gold,
                      size: 60,
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 22 - floatDy * 0.6,
                left: 16,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurfaceElevated,
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.event_available_outlined,
                        color: AppColors.gold,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Renewal Fri',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.softCream,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                bottom: 20 + floatDy * 0.6,
                right: 14,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.sm,
                    vertical: AppSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.darkSurfaceElevated,
                    borderRadius: AppRadii.mdAll,
                    border: Border.all(
                      color: AppColors.gold.withValues(alpha: 0.6),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.notifications_none_rounded,
                        color: AppColors.gold,
                        size: 16,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Payment alert ready',
                        style: textTheme.labelSmall?.copyWith(
                          color: AppColors.softCream,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                top: 24,
                right: 34,
                child: _SparkleDot(size: 13, opacity: 0.45 + 0.55 * sparkle),
              ),
              Positioned(
                bottom: 42,
                left: 28,
                child: _SparkleDot(size: 10, opacity: 0.95 - 0.5 * sparkle),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AmbientHalo extends StatelessWidget {
  const _AmbientHalo({required this.isDarkSurface, required this.size});

  final bool isDarkSurface;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [
              AppColors.gold.withValues(alpha: isDarkSurface ? 0.22 : 0.20),
              AppColors.emerald.withValues(alpha: isDarkSurface ? 0.20 : 0.08),
              Colors.transparent,
            ],
            stops: const [0.0, 0.55, 1.0],
          ),
        ),
      ),
    );
  }
}

class _SubscriptionPillCard extends StatelessWidget {
  const _SubscriptionPillCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.accentColor,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: AppRadii.lgAll,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.45)),
        boxShadow: [
          BoxShadow(
            color: AppColors.deepEmerald.withValues(alpha: 0.10),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: accentColor),
          const SizedBox(width: 6),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                title,
                style: textTheme.labelMedium?.copyWith(
                  color: AppColors.deepEmerald,
                ),
              ),
              Text(
                subtitle,
                style: textTheme.labelSmall?.copyWith(
                  color: AppColors.lightMutedText,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.value,
    required this.accent,
  });

  final String label;
  final String value;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.softCream,
        borderRadius: AppRadii.mdAll,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: textTheme.labelSmall?.copyWith(
              color: AppColors.lightMutedText,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: textTheme.titleSmall?.copyWith(
              color: accent,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CalendarDayCell extends StatelessWidget {
  const _CalendarDayCell({required this.label, required this.isHighlighted});

  final String label;
  final bool isHighlighted;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 34,
      height: 30,
      decoration: BoxDecoration(
        color: isHighlighted ? AppColors.gold : AppColors.softCream,
        borderRadius: AppRadii.smAll,
      ),
      child: Center(
        child: Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
            color: AppColors.deepEmerald,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _ReminderTag extends StatelessWidget {
  const _ReminderTag({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.goldContainerLight,
        borderRadius: AppRadii.pillAll,
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.6)),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.accessibleGold,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _SparkleDot extends StatelessWidget {
  const _SparkleDot({required this.size, required this.opacity});

  final double size;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: opacity.clamp(0.15, 1.0),
      child: Icon(Icons.auto_awesome, size: size, color: AppColors.gold),
    );
  }
}
