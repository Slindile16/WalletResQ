import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Semantic brand and status colours exposed via [ThemeExtension].
@immutable
class AppSemanticColors extends ThemeExtension<AppSemanticColors> {
  const AppSemanticColors({
    required this.success,
    required this.onSuccess,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.warning,
    required this.onWarning,
    required this.warningContainer,
    required this.onWarningContainer,
    required this.alert,
    required this.onAlert,
    required this.alertContainer,
    required this.onAlertContainer,
    required this.info,
    required this.onInfo,
    required this.infoContainer,
    required this.onInfoContainer,
    required this.goldAccent,
    required this.onGoldAccent,
    required this.goldContainer,
    required this.onGoldContainer,
    required this.luxuryGold,
    required this.deepEmerald,
  });

  final Color success;
  final Color onSuccess;
  final Color successContainer;
  final Color onSuccessContainer;

  final Color warning;
  final Color onWarning;
  final Color warningContainer;
  final Color onWarningContainer;

  final Color alert;
  final Color onAlert;
  final Color alertContainer;
  final Color onAlertContainer;

  final Color info;
  final Color onInfo;
  final Color infoContainer;
  final Color onInfoContainer;

  /// Accessible gold for text/icons on the active brightness surface.
  final Color goldAccent;
  final Color onGoldAccent;
  final Color goldContainer;
  final Color onGoldContainer;

  /// Exact luxury gold (#D4AF37) for dark emerald surfaces and brand marks.
  final Color luxuryGold;
  final Color deepEmerald;

  static const light = AppSemanticColors(
    success: AppColors.success,
    onSuccess: AppColors.deepCharcoal,
    successContainer: AppColors.successContainerLight,
    onSuccessContainer: AppColors.successTextLight,
    warning: AppColors.warning,
    onWarning: AppColors.deepCharcoal,
    warningContainer: AppColors.warningContainerLight,
    onWarningContainer: AppColors.warningTextLight,
    alert: AppColors.alert,
    onAlert: AppColors.white,
    alertContainer: AppColors.alertContainerLight,
    onAlertContainer: AppColors.alertTextLight,
    info: AppColors.info,
    onInfo: AppColors.white,
    infoContainer: AppColors.infoContainerLight,
    onInfoContainer: AppColors.infoTextLight,
    goldAccent: AppColors.accessibleGold,
    onGoldAccent: AppColors.white,
    goldContainer: AppColors.goldContainerLight,
    onGoldContainer: AppColors.accessibleGold,
    luxuryGold: AppColors.gold,
    deepEmerald: AppColors.deepEmerald,
  );

  static const dark = AppSemanticColors(
    success: AppColors.success,
    onSuccess: AppColors.deepCharcoal,
    successContainer: AppColors.successContainerDark,
    onSuccessContainer: AppColors.successTextDark,
    warning: AppColors.warning,
    onWarning: AppColors.deepCharcoal,
    warningContainer: AppColors.warningContainerDark,
    onWarningContainer: AppColors.warningTextDark,
    alert: AppColors.alert,
    onAlert: AppColors.white,
    alertContainer: AppColors.alertContainerDark,
    onAlertContainer: AppColors.alertTextDark,
    info: AppColors.info,
    onInfo: AppColors.white,
    infoContainer: AppColors.infoContainerDark,
    onInfoContainer: AppColors.infoTextDark,
    goldAccent: AppColors.gold,
    onGoldAccent: AppColors.deepCharcoal,
    goldContainer: AppColors.goldContainerDark,
    onGoldContainer: AppColors.goldContainerTextDark,
    luxuryGold: AppColors.gold,
    deepEmerald: AppColors.deepEmerald,
  );

  @override
  AppSemanticColors copyWith({
    Color? success,
    Color? onSuccess,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? warning,
    Color? onWarning,
    Color? warningContainer,
    Color? onWarningContainer,
    Color? alert,
    Color? onAlert,
    Color? alertContainer,
    Color? onAlertContainer,
    Color? info,
    Color? onInfo,
    Color? infoContainer,
    Color? onInfoContainer,
    Color? goldAccent,
    Color? onGoldAccent,
    Color? goldContainer,
    Color? onGoldContainer,
    Color? luxuryGold,
    Color? deepEmerald,
  }) {
    return AppSemanticColors(
      success: success ?? this.success,
      onSuccess: onSuccess ?? this.onSuccess,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      warning: warning ?? this.warning,
      onWarning: onWarning ?? this.onWarning,
      warningContainer: warningContainer ?? this.warningContainer,
      onWarningContainer: onWarningContainer ?? this.onWarningContainer,
      alert: alert ?? this.alert,
      onAlert: onAlert ?? this.onAlert,
      alertContainer: alertContainer ?? this.alertContainer,
      onAlertContainer: onAlertContainer ?? this.onAlertContainer,
      info: info ?? this.info,
      onInfo: onInfo ?? this.onInfo,
      infoContainer: infoContainer ?? this.infoContainer,
      onInfoContainer: onInfoContainer ?? this.onInfoContainer,
      goldAccent: goldAccent ?? this.goldAccent,
      onGoldAccent: onGoldAccent ?? this.onGoldAccent,
      goldContainer: goldContainer ?? this.goldContainer,
      onGoldContainer: onGoldContainer ?? this.onGoldContainer,
      luxuryGold: luxuryGold ?? this.luxuryGold,
      deepEmerald: deepEmerald ?? this.deepEmerald,
    );
  }

  @override
  AppSemanticColors lerp(
    covariant ThemeExtension<AppSemanticColors>? other,
    double t,
  ) {
    if (other is! AppSemanticColors) {
      return this;
    }

    return AppSemanticColors(
      success: Color.lerp(success, other.success, t)!,
      onSuccess: Color.lerp(onSuccess, other.onSuccess, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      warning: Color.lerp(warning, other.warning, t)!,
      onWarning: Color.lerp(onWarning, other.onWarning, t)!,
      warningContainer: Color.lerp(
        warningContainer,
        other.warningContainer,
        t,
      )!,
      onWarningContainer: Color.lerp(
        onWarningContainer,
        other.onWarningContainer,
        t,
      )!,
      alert: Color.lerp(alert, other.alert, t)!,
      onAlert: Color.lerp(onAlert, other.onAlert, t)!,
      alertContainer: Color.lerp(alertContainer, other.alertContainer, t)!,
      onAlertContainer: Color.lerp(
        onAlertContainer,
        other.onAlertContainer,
        t,
      )!,
      info: Color.lerp(info, other.info, t)!,
      onInfo: Color.lerp(onInfo, other.onInfo, t)!,
      infoContainer: Color.lerp(infoContainer, other.infoContainer, t)!,
      onInfoContainer: Color.lerp(onInfoContainer, other.onInfoContainer, t)!,
      goldAccent: Color.lerp(goldAccent, other.goldAccent, t)!,
      onGoldAccent: Color.lerp(onGoldAccent, other.onGoldAccent, t)!,
      goldContainer: Color.lerp(goldContainer, other.goldContainer, t)!,
      onGoldContainer: Color.lerp(onGoldContainer, other.onGoldContainer, t)!,
      luxuryGold: Color.lerp(luxuryGold, other.luxuryGold, t)!,
      deepEmerald: Color.lerp(deepEmerald, other.deepEmerald, t)!,
    );
  }
}

extension AppSemanticColorsX on BuildContext {
  AppSemanticColors get semanticColors =>
      Theme.of(this).extension<AppSemanticColors>() ?? AppSemanticColors.light;
}
