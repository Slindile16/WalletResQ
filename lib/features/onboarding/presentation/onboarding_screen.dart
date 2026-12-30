import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_branding.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/onboarding_slides.dart';
import '../domain/onboarding_slide.dart';
import 'widgets/onboarding_illustration.dart';
import 'widgets/onboarding_progress_dots.dart';

/// Four-slide WalletResQ onboarding flow.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  static const double _logoCornerRadiusRatio = 0.282;

  late final PageController _pageController;
  int _currentIndex = 0;

  List<OnboardingSlideData> get _slides => OnboardingSlides.all;
  bool get _isLastSlide => _currentIndex == _slides.length - 1;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToSlide(int index, {required bool reduceMotion}) async {
    if (index < 0 || index >= _slides.length) {
      return;
    }
    if (reduceMotion) {
      _pageController.jumpToPage(index);
      return;
    }
    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  void _onSkip(bool reduceMotion) {
    _goToSlide(_slides.length - 1, reduceMotion: reduceMotion);
  }

  void _onPrimaryAction(bool reduceMotion) {
    if (_isLastSlide) {
      context.pushReplacement(AppRoutes.createAccount);
      return;
    }
    _goToSlide(_currentIndex + 1, reduceMotion: reduceMotion);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final currentSlide = _slides[_currentIndex];
    final isDarkSurface = currentSlide.isDarkSurface;

    final backgroundColor = isDarkSurface
        ? AppColors.deepEmerald
        : AppColors.softCream;
    final headingColor = isDarkSurface
        ? AppColors.softCream
        : AppColors.deepEmerald;
    final skipColor = isDarkSurface ? AppColors.gold : AppColors.deepEmerald;

    final buttonBackground = isDarkSurface
        ? AppColors.gold
        : AppColors.deepEmerald;
    final buttonForeground = isDarkSurface
        ? AppColors.deepCharcoal
        : AppColors.softCream;

    final transitionDuration = reduceMotion
        ? Duration.zero
        : const Duration(milliseconds: 320);

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDarkSurface
            ? Brightness.light
            : Brightness.dark,
        statusBarBrightness: isDarkSurface ? Brightness.dark : Brightness.light,
        systemNavigationBarColor: backgroundColor,
        systemNavigationBarIconBrightness: isDarkSurface
            ? Brightness.light
            : Brightness.dark,
      ),
      child: AnimatedContainer(
        duration: transitionDuration,
        curve: Curves.easeOut,
        color: backgroundColor,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.xs,
                      ),
                      child: SizedBox(
                        height: 48,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Semantics(
                                    image: true,
                                    label: AppBranding.appName,
                                    child: ClipRRect(
                                      borderRadius: BorderRadius.circular(
                                        40 * _logoCornerRadiusRatio,
                                      ),
                                      child: Image.asset(
                                        AppBranding.logoAssetPath,
                                        width: 40,
                                        height: 40,
                                        fit: BoxFit.contain,
                                        filterQuality: FilterQuality.high,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: AppSpacing.xs),
                                  Flexible(
                                    child: Text(
                                      AppBranding.appName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: theme.textTheme.titleMedium
                                          ?.copyWith(
                                            color: headingColor,
                                            fontWeight: FontWeight.w700,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            if (!_isLastSlide)
                              TextButton(
                                onPressed: () => _onSkip(reduceMotion),
                                style: TextButton.styleFrom(
                                  foregroundColor: skipColor,
                                  minimumSize: const Size(64, 48),
                                ),
                                child: const Text('Skip'),
                              )
                            else
                              const SizedBox(width: 64),
                          ],
                        ),
                      ),
                    ),
                    Expanded(
                      child: PageView.builder(
                        controller: _pageController,
                        itemCount: _slides.length,
                        onPageChanged: (index) {
                          setState(() => _currentIndex = index);
                        },
                        itemBuilder: (context, index) {
                          final slide = _slides[index];
                          final slideHeadingColor = slide.isDarkSurface
                              ? AppColors.softCream
                              : AppColors.deepEmerald;
                          final slideBodyColor = slide.isDarkSurface
                              ? AppColors.softCream.withValues(alpha: 0.88)
                              : AppColors.deepCharcoal;

                          return LayoutBuilder(
                            builder: (context, constraints) {
                              final illustrationHeight =
                                  (constraints.maxHeight * 0.48).clamp(
                                    150.0,
                                    250.0,
                                  );

                              return SingleChildScrollView(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.lg,
                                  vertical: AppSpacing.xs,
                                ),
                                child: ConstrainedBox(
                                  constraints: BoxConstraints(
                                    minHeight:
                                        (constraints.maxHeight -
                                                AppSpacing.xs * 2)
                                            .clamp(0.0, double.infinity),
                                  ),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      OnboardingIllustration(
                                        slideIndex: slide.index,
                                        reduceMotion: reduceMotion,
                                        height: illustrationHeight,
                                      ),
                                      const SizedBox(height: AppSpacing.lg),
                                      Text(
                                        slide.title,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.headlineLarge
                                            ?.copyWith(
                                              color: slideHeadingColor,
                                            ),
                                      ),
                                      const SizedBox(height: AppSpacing.sm),
                                      Text(
                                        slide.description,
                                        textAlign: TextAlign.center,
                                        style: theme.textTheme.bodyLarge
                                            ?.copyWith(color: slideBodyColor),
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            },
                          );
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.lg,
                        AppSpacing.sm,
                        AppSpacing.lg,
                        AppSpacing.lg,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          OnboardingProgressDots(
                            count: _slides.length,
                            currentIndex: _currentIndex,
                            isDarkSurface: isDarkSurface,
                            reduceMotion: reduceMotion,
                          ),
                          const SizedBox(height: AppSpacing.lg),
                          FilledButton(
                            onPressed: () => _onPrimaryAction(reduceMotion),
                            style: FilledButton.styleFrom(
                              backgroundColor: buttonBackground,
                              foregroundColor: buttonForeground,
                            ),
                            child: Text(_isLastSlide ? 'Get started' : 'Next'),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
