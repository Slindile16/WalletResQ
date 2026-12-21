import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';

/// Animated emerald-and-gold wallet, shield-check, and notification bell
/// illustration for the Welcome screen.
///
/// Respects [reduceMotion] by rendering a clean static composition without
/// continuous animations.
class WelcomeIllustration extends StatefulWidget {
  const WelcomeIllustration({
    super.key,
    required this.reduceMotion,
    this.size = 240,
  });

  final bool reduceMotion;
  final double size;

  @override
  State<WelcomeIllustration> createState() => _WelcomeIllustrationState();
}

class _WelcomeIllustrationState extends State<WelcomeIllustration>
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
  void didUpdateWidget(covariant WelcomeIllustration oldWidget) {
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
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Semantics(
      image: true,
      label: 'Emerald and gold wallet protected by a checked shield and notification bell',
      child: RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: widget.reduceMotion
              ? CustomPaint(
                  painter: _WelcomeIllustrationPainter(
                    floatProgress: 0.5,
                    sparkleProgress: 0.7,
                    isDark: isDark,
                  ),
                )
              : AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) {
                    final eased = Curves.easeInOut.transform(_controller.value);
                    return CustomPaint(
                      painter: _WelcomeIllustrationPainter(
                        floatProgress: eased,
                        sparkleProgress: eased,
                        isDark: isDark,
                      ),
                    );
                  },
                ),
        ),
      ),
    );
  }
}

class _WelcomeIllustrationPainter extends CustomPainter {
  const _WelcomeIllustrationPainter({
    required this.floatProgress,
    required this.sparkleProgress,
    required this.isDark,
  });

  final double floatProgress;
  final double sparkleProgress;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final center = Offset(w * 0.5, h * 0.52);

    // Gentle vertical float (-5px to +5px scaled to widget size).
    final floatOffset = (floatProgress - 0.5) * (h * 0.042);

    // 1. Soft ambient halo behind the illustration.
    final haloRadius = w * 0.46;
    final haloPaint = Paint()
      ..shader = RadialGradient(
        colors: isDark
            ? [
                AppColors.gold.withValues(alpha: 0.20),
                AppColors.emerald.withValues(alpha: 0.24),
                Colors.transparent,
              ]
            : [
                AppColors.gold.withValues(alpha: 0.24),
                AppColors.emerald.withValues(alpha: 0.10),
                Colors.transparent,
              ],
        stops: const [0.0, 0.55, 1.0],
      ).createShader(Rect.fromCircle(center: center, radius: haloRadius));
    canvas.drawCircle(center, haloRadius, haloPaint);

    // Subtle concentric orbital ring.
    final ringPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = AppColors.gold.withValues(alpha: isDark ? 0.26 : 0.34);
    canvas.drawCircle(center, w * 0.37, ringPaint);

    canvas.save();
    canvas.translate(0, floatOffset);

    // 2. Soft ground shadow (only noticeable in light mode).
    // Uses a radial gradient instead of MaskFilter.blur for fast GPU painting.
    if (!isDark) {
      final shadowRect = Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.79 - floatOffset * 0.6),
        width: w * 0.56,
        height: h * 0.08,
      );
      final shadowPaint = Paint()
        ..shader = RadialGradient(
          colors: [
            AppColors.deepEmerald.withValues(alpha: 0.14),
            AppColors.deepEmerald.withValues(alpha: 0.0),
          ],
        ).createShader(shadowRect);
      canvas.drawOval(shadowRect, shadowPaint);
    }

    // 3. Gold cards peeking from the top of the wallet.
    _drawCards(canvas, size);

    // 4. Emerald stitched wallet body & gold clasp.
    _drawWallet(canvas, size);

    // 5. Shield with checkmark (top-left accent).
    _drawShieldBadge(canvas, size, floatOffset * 0.35);

    // 6. Notification bell (top-right accent).
    _drawNotificationBell(canvas, size, -floatOffset * 0.35);

    canvas.restore();

    // 7. Subtle twinkling gold sparkles.
    _drawSparkle(
      canvas,
      Offset(w * 0.17, h * 0.27),
      w * 0.036,
      0.45 + 0.55 * sparkleProgress,
    );
    _drawSparkle(
      canvas,
      Offset(w * 0.84, h * 0.50),
      w * 0.030,
      0.95 - 0.50 * sparkleProgress,
    );
    _drawSparkle(
      canvas,
      Offset(w * 0.23, h * 0.72),
      w * 0.024,
      0.35 + 0.55 * (1 - sparkleProgress),
    );
    _drawSparkle(
      canvas,
      Offset(w * 0.74, h * 0.19),
      w * 0.022,
      0.40 + 0.50 * sparkleProgress,
    );
  }

  void _drawCards(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final backCardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.27, h * 0.33, w * 0.44, h * 0.22),
      Radius.circular(w * 0.045),
    );
    canvas.save();
    canvas.translate(w * 0.49, h * 0.44);
    canvas.rotate(-0.08);
    canvas.translate(-w * 0.49, -h * 0.44);
    final backCardPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFE7C766), AppColors.gold],
      ).createShader(backCardRect.outerRect);
    canvas.drawRRect(backCardRect, backCardPaint);
    canvas.restore();

    final frontCardRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(w * 0.31, h * 0.36, w * 0.42, h * 0.20),
      Radius.circular(w * 0.045),
    );
    canvas.save();
    canvas.translate(w * 0.52, h * 0.46);
    canvas.rotate(0.05);
    canvas.translate(-w * 0.52, -h * 0.46);
    final frontCardPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF3D97E), AppColors.gold, Color(0xFFB68E1E)],
      ).createShader(frontCardRect.outerRect);
    canvas.drawRRect(frontCardRect, frontCardPaint);
    canvas.restore();
  }

  void _drawWallet(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final walletRect = Rect.fromLTWH(w * 0.22, h * 0.42, w * 0.56, h * 0.32);
    final walletRRect = RRect.fromRectAndRadius(
      walletRect,
      Radius.circular(w * 0.075),
    );

    final walletPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [AppColors.emerald, AppColors.deepEmerald],
      ).createShader(walletRect);
    canvas.drawRRect(walletRRect, walletPaint);

    // Subtle gold edge highlight for separation in both light and dark modes.
    final borderPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.6
      ..color = AppColors.gold.withValues(alpha: isDark ? 0.65 : 0.45);
    canvas.drawRRect(walletRRect, borderPaint);

    // Dashed stitching line along the wallet perimeter.
    final stitchRect = RRect.fromRectAndRadius(
      walletRect.deflate(w * 0.025),
      Radius.circular(w * 0.055),
    );
    _drawDashedRRect(
      canvas,
      stitchRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.1
        ..color = AppColors.softCream.withValues(alpha: 0.38),
    );

    // Wallet clasp flap on the right side.
    final claspRect = Rect.fromLTWH(w * 0.62, h * 0.525, w * 0.19, h * 0.11);
    final claspRRect = RRect.fromRectAndRadius(
      claspRect,
      Radius.circular(w * 0.055),
    );
    final claspPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF247B63), AppColors.deepEmerald],
      ).createShader(claspRect);
    canvas.drawRRect(claspRRect, claspPaint);
    canvas.drawRRect(
      claspRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.gold.withValues(alpha: 0.75),
    );

    // Gold snap button on the clasp.
    final snapCenter = Offset(w * 0.685, h * 0.58);
    canvas.drawCircle(
      snapCenter,
      w * 0.026,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0xFFF6E299), AppColors.gold, Color(0xFFA88218)],
        ).createShader(Rect.fromCircle(center: snapCenter, radius: w * 0.026)),
    );
  }

  void _drawShieldBadge(Canvas canvas, Size size, double extraOffset) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.31;
    final cy = h * 0.28 + extraOffset;
    final sw = w * 0.17;
    final sh = h * 0.20;

    final shieldPath = Path()
      ..moveTo(cx, cy - sh * 0.50)
      ..lineTo(cx + sw * 0.48, cy - sh * 0.33)
      ..quadraticBezierTo(cx + sw * 0.50, cy + sh * 0.16, cx, cy + sh * 0.50)
      ..quadraticBezierTo(
        cx - sw * 0.50,
        cy + sh * 0.16,
        cx - sw * 0.48,
        cy - sh * 0.33,
      )
      ..close();

    final shieldPaint = Paint()
      ..shader =
          const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.deepEmerald, AppColors.emerald],
          ).createShader(
            Rect.fromCenter(center: Offset(cx, cy), width: sw, height: sh),
          );
    canvas.drawPath(shieldPath, shieldPaint);

    final shieldBorder = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.gold;
    canvas.drawPath(shieldPath, shieldBorder);

    // Gold checkmark inside the shield.
    final checkPath = Path()
      ..moveTo(cx - sw * 0.19, cy + sh * 0.01)
      ..lineTo(cx - sw * 0.04, cy + sh * 0.15)
      ..lineTo(cx + sw * 0.22, cy - sh * 0.13);
    final checkPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = AppColors.gold;
    canvas.drawPath(checkPath, checkPaint);
  }

  void _drawNotificationBell(Canvas canvas, Size size, double extraOffset) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.72;
    final cy = h * 0.27 + extraOffset;
    final bw = w * 0.13;

    // Subtle emerald backing disc so the gold bell reads crisply on cream & emerald.
    canvas.drawCircle(
      Offset(cx, cy),
      bw * 0.85,
      Paint()..color = isDark ? AppColors.darkSurface : AppColors.deepEmerald,
    );
    canvas.drawCircle(
      Offset(cx, cy),
      bw * 0.85,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = AppColors.gold.withValues(alpha: 0.55),
    );

    // Bell dome.
    final bellPath = Path()
      ..moveTo(cx - bw * 0.42, cy + bw * 0.24)
      ..quadraticBezierTo(
        cx - bw * 0.34,
        cy + bw * 0.10,
        cx - bw * 0.32,
        cy - bw * 0.12,
      )
      ..arcToPoint(
        Offset(cx + bw * 0.32, cy - bw * 0.12),
        radius: Radius.circular(bw * 0.33),
      )
      ..quadraticBezierTo(
        cx + bw * 0.34,
        cy + bw * 0.10,
        cx + bw * 0.42,
        cy + bw * 0.24,
      )
      ..close();

    final bellPaint = Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xFFF6E299), AppColors.gold, Color(0xFFB68E1E)],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: bw * 0.5));
    canvas.drawPath(bellPath, bellPaint);

    // Bell clapper.
    canvas.drawCircle(
      Offset(cx, cy + bw * 0.34),
      bw * 0.11,
      Paint()..color = AppColors.gold,
    );

    // Tiny top ring arcs.
    final arcPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round
      ..color = AppColors.gold;
    canvas.drawLine(
      Offset(cx, cy - bw * 0.52),
      Offset(cx, cy - bw * 0.62),
      arcPaint,
    );
    canvas.drawLine(
      Offset(cx - bw * 0.28, cy - bw * 0.46),
      Offset(cx - bw * 0.38, cy - bw * 0.54),
      arcPaint,
    );
    canvas.drawLine(
      Offset(cx + bw * 0.28, cy - bw * 0.46),
      Offset(cx + bw * 0.38, cy - bw * 0.54),
      arcPaint,
    );
  }

  void _drawSparkle(
    Canvas canvas,
    Offset center,
    double radius,
    double opacity,
  ) {
    final path = Path()
      ..moveTo(center.dx, center.dy - radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx + radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy + radius)
      ..quadraticBezierTo(center.dx, center.dy, center.dx - radius, center.dy)
      ..quadraticBezierTo(center.dx, center.dy, center.dx, center.dy - radius)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = AppColors.gold.withValues(alpha: opacity.clamp(0.15, 1.0)),
    );
  }

  static RRect? _cachedStitchRRect;
  static Path? _cachedStitchPath;

  void _drawDashedRRect(Canvas canvas, RRect rrect, Paint paint) {
    if (_cachedStitchRRect != rrect || _cachedStitchPath == null) {
      final source = Path()..addRRect(rrect);
      final dashed = Path();
      for (final metric in source.computeMetrics()) {
        const dashLength = 5.0;
        const gapLength = 4.0;
        var distance = 0.0;
        while (distance < metric.length) {
          final end = math.min(distance + dashLength, metric.length);
          dashed.addPath(metric.extractPath(distance, end), Offset.zero);
          distance += dashLength + gapLength;
        }
      }
      _cachedStitchRRect = rrect;
      _cachedStitchPath = dashed;
    }
    canvas.drawPath(_cachedStitchPath!, paint);
  }

  @override
  bool shouldRepaint(covariant _WelcomeIllustrationPainter oldDelegate) {
    return oldDelegate.floatProgress != floatProgress ||
        oldDelegate.sparkleProgress != sparkleProgress ||
        oldDelegate.isDark != isDark;
  }
}
