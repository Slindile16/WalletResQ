import 'package:flutter/widgets.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';

/// Slim Luxury Gold (#D4AF37) pill shimmer loader for the splash screen.
///
/// Respects reduced-motion preferences by displaying a calm static gold bar.
class GoldShimmerLoader extends StatefulWidget {
  const GoldShimmerLoader({
    super.key,
    this.width = 112,
    this.height = 4,
    required this.reduceMotion,
  });

  final double width;
  final double height;
  final bool reduceMotion;

  @override
  State<GoldShimmerLoader> createState() => _GoldShimmerLoaderState();
}

class _GoldShimmerLoaderState extends State<GoldShimmerLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );
    if (!widget.reduceMotion) {
      _controller.repeat();
    }
  }

  @override
  void didUpdateWidget(covariant GoldShimmerLoader oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.reduceMotion == oldWidget.reduceMotion) {
      return;
    }
    if (widget.reduceMotion) {
      _controller.stop();
      _controller.value = 0.5;
    } else {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final trackColor = AppColors.gold.withValues(alpha: 0.20);

    return Semantics(
      label: 'Loading WalletResQ',
      child: ClipRRect(
        borderRadius: AppRadii.pillAll,
        child: SizedBox(
          width: widget.width,
          height: widget.height,
          child: widget.reduceMotion
              ? ColoredBox(
                  color: trackColor,
                  child: FractionallySizedBox(
                    alignment: Alignment.center,
                    widthFactor: 0.55,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.gold.withValues(alpha: 0.85),
                        borderRadius: AppRadii.pillAll,
                      ),
                    ),
                  ),
                )
              : ColoredBox(
                  color: trackColor,
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) {
                      final slide =
                          Curves.easeInOut.transform(_controller.value) * 2.4 -
                          1.2;
                      return FractionallySizedBox(
                        alignment: Alignment(slide, 0),
                        widthFactor: 0.45,
                        child: Container(
                          decoration: BoxDecoration(
                            borderRadius: AppRadii.pillAll,
                            gradient: LinearGradient(
                              colors: [
                                AppColors.gold.withValues(alpha: 0.0),
                                AppColors.gold,
                                const Color(0xFFF3D97E),
                                AppColors.gold,
                                AppColors.gold.withValues(alpha: 0.0),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
        ),
      ),
    );
  }
}
