import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';

/// Displays calm, centred Luxury Gold (#D4AF37) loading messages beneath the
/// splash screen's gold shimmer indicator.
///
/// - Rotates through [messages] while genuine initialization is still pending.
/// - Respects [reduceMotion] by showing a single static message with no timer
///   or fade transition.
class SplashLoadingMessage extends StatefulWidget {
  const SplashLoadingMessage({
    super.key,
    required this.messages,
    required this.reduceMotion,
    this.rotationInterval = const Duration(milliseconds: 2200),
  });

  final List<String> messages;
  final bool reduceMotion;
  final Duration rotationInterval;

  @override
  State<SplashLoadingMessage> createState() => _SplashLoadingMessageState();
}

class _SplashLoadingMessageState extends State<SplashLoadingMessage> {
  Timer? _timer;
  int _currentIndex = 0;

  bool get _canRotate => !widget.reduceMotion && widget.messages.length > 1;

  @override
  void initState() {
    super.initState();
    _syncTimer();
  }

  @override
  void didUpdateWidget(covariant SplashLoadingMessage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_currentIndex >= widget.messages.length) {
      _currentIndex = 0;
    }
    if (oldWidget.reduceMotion != widget.reduceMotion ||
        oldWidget.rotationInterval != widget.rotationInterval ||
        oldWidget.messages.length != widget.messages.length) {
      _syncTimer();
    }
  }

  void _syncTimer() {
    _timer?.cancel();
    _timer = null;

    if (!_canRotate) {
      if (widget.reduceMotion && _currentIndex != 0) {
        _currentIndex = 0;
      }
      return;
    }

    _timer = Timer.periodic(widget.rotationInterval, (_) {
      if (!mounted || !_canRotate) {
        return;
      }
      setState(() {
        _currentIndex = (_currentIndex + 1) % widget.messages.length;
      });
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.messages.isEmpty) {
      return const SizedBox.shrink();
    }

    final safeIndex = widget.reduceMotion
        ? 0
        : _currentIndex.clamp(0, widget.messages.length - 1);
    final message = widget.messages[safeIndex];

    final textStyle = Theme.of(context).textTheme.bodyMedium?.copyWith(
      color: AppColors.gold,
      fontWeight: FontWeight.w500,
      letterSpacing: 0.2,
      height: 1.4,
    );

    final textWidget = Text(
      message,
      key: ValueKey<String>(message),
      textAlign: TextAlign.center,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: textStyle,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 42),
        child: Center(
          child: widget.reduceMotion
              ? textWidget
              : AnimatedSwitcher(
                  duration: const Duration(milliseconds: 450),
                  switchInCurve: Curves.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) =>
                      FadeTransition(opacity: animation, child: child),
                  child: textWidget,
                ),
        ),
      ),
    );
  }
}
