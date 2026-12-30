import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_branding.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/app_startup_provider.dart';
import 'widgets/gold_shimmer_loader.dart';
import 'widgets/splash_loading_message.dart';

/// Approved Option A splash screen.
///
/// Renders the full approved logo asset on Deep Emerald (#0E3B2E) with a
/// subtle gold ambient glow and a slim gold pill shimmer loader — without
/// duplicating the wordmark, tagline, or philosophy baked into the artwork.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  // Matched to the measured rounded-corner contour of walletresq_logo.jpg
  // (~28.7% circular corner) and kept slightly conservative so the outer
  // emerald highlight rim is never clipped.
  static const double _logoCornerRadiusRatio = 0.282;

  late final AnimationController _entranceController;
  late final Animation<double> _fadeAnimation;
  late final Animation<double> _scaleAnimation;

  bool _hasNavigated = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _entranceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _entranceController,
      curve: Curves.easeOut,
    );
    _scaleAnimation = Tween<double>(begin: 0.95, end: 1.0).animate(
      CurvedAnimation(parent: _entranceController, curve: Curves.easeOutCubic),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) {
        return;
      }
      final startupState = ref.read(appStartupProvider);
      if (startupState.hasValue) {
        _navigateNext();
      }
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final disableAnimations = MediaQuery.disableAnimationsOf(context);
    _reduceMotion = disableAnimations;
    if (disableAnimations) {
      _entranceController.value = 1.0;
    } else if (_entranceController.status == AnimationStatus.dismissed) {
      _entranceController.forward();
    }
  }

  @override
  void dispose() {
    _entranceController.dispose();
    super.dispose();
  }

  void _navigateNext() {
    if (!mounted || _hasNavigated) {
      return;
    }
    _hasNavigated = true;
    context.go(AppRoutes.welcome);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<AsyncValue<void>>(appStartupProvider, (previous, next) {
      if (next.hasValue) {
        WidgetsBinding.instance.addPostFrameCallback((_) => _navigateNext());
      }
    });

    final shortestSide = MediaQuery.sizeOf(context).shortestSide;
    final logoSize = (shortestSide * 0.56).clamp(180.0, 260.0);
    final glowSize = logoSize * 1.45;
    final loadingMessages = ref.watch(splashLoadingMessagesProvider);

    final logoArtwork = Semantics(
      image: true,
      label: '${AppBranding.appName}. ${AppBranding.tagline}',
      child: SizedBox(
        width: logoSize,
        height: logoSize,
        child: AspectRatio(
          aspectRatio: 1,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(
              logoSize * _logoCornerRadiusRatio,
            ),
            child: Image.asset(
              AppBranding.logoAssetPath,
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
            ),
          ),
        ),
      ),
    );

    final animatedLogo = _reduceMotion
        ? logoArtwork
        : FadeTransition(
            opacity: _fadeAnimation,
            child: ScaleTransition(scale: _scaleAnimation, child: logoArtwork),
          );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: AppColors.deepEmerald,
        systemNavigationBarIconBrightness: Brightness.light,
      ),
      child: Scaffold(
        backgroundColor: AppColors.deepEmerald,
        body: SafeArea(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Stack(
                  alignment: Alignment.center,
                  children: [
                    IgnorePointer(
                      child: Container(
                        width: glowSize,
                        height: glowSize,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: RadialGradient(
                            colors: [
                              AppColors.gold.withValues(alpha: 0.14),
                              AppColors.gold.withValues(alpha: 0.05),
                              AppColors.gold.withValues(alpha: 0.0),
                            ],
                            stops: const [0.0, 0.48, 1.0],
                          ),
                        ),
                      ),
                    ),
                    animatedLogo,
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),
                GoldShimmerLoader(reduceMotion: _reduceMotion),
                const SizedBox(height: AppSpacing.md),
                SplashLoadingMessage(
                  messages: loadingMessages,
                  reduceMotion: _reduceMotion,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
