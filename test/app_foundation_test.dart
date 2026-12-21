import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:walletresq/app/walletresq_app.dart';
import 'package:walletresq/core/constants/app_branding.dart';
import 'package:walletresq/core/theme/app_colors.dart';
import 'package:walletresq/core/theme/app_semantic_colors.dart';
import 'package:walletresq/core/theme/app_theme.dart';
import 'package:walletresq/core/theme/app_typography.dart';
import 'package:walletresq/core/theme/theme_mode_provider.dart';
import 'package:walletresq/features/splash/application/app_startup_provider.dart';
import 'package:walletresq/features/splash/presentation/splash_screen.dart';

void main() {
  testWidgets('WalletResQApp renders SplashScreen via GoRouter', (
    tester,
  ) async {
    final startupCompleter = Completer<void>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appStartupProvider.overrideWith((ref) => startupCompleter.future),
        ],
        child: const WalletResQApp(),
      ),
    );
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.byType(SplashScreen), findsOneWidget);
    startupCompleter.complete();
    await tester.pump();
  });

  testWidgets('themeModeProvider switches between light and dark modes', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: const WalletResQApp(),
      ),
    );
    await tester.pump();

    expect(container.read(themeModeProvider), ThemeMode.system);

    container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.dark);
    await tester.pump();

    final darkApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(darkApp.themeMode, ThemeMode.dark);

    container.read(themeModeProvider.notifier).setThemeMode(ThemeMode.light);
    await tester.pump();

    final lightApp = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(lightApp.themeMode, ThemeMode.light);
  });

  test(
    'AppTheme exposes approved semantic colours and local font families',
    () {
      final lightSemantic = AppTheme.light.extension<AppSemanticColors>();
      final darkSemantic = AppTheme.dark.extension<AppSemanticColors>();

      expect(lightSemantic, isNotNull);
      expect(darkSemantic, isNotNull);

      expect(lightSemantic!.success, AppColors.success);
      expect(lightSemantic.warning, AppColors.warning);
      expect(lightSemantic.alert, AppColors.alert);
      expect(lightSemantic.info, AppColors.info);
      expect(lightSemantic.goldAccent, AppColors.accessibleGold);
      expect(lightSemantic.luxuryGold, AppColors.gold);
      expect(lightSemantic.deepEmerald, AppColors.deepEmerald);

      expect(darkSemantic!.goldAccent, AppColors.gold);
      expect(darkSemantic.luxuryGold, AppColors.gold);

      expect(
        AppTheme.light.textTheme.headlineMedium?.fontFamily,
        AppBranding.fontHeading,
      );
      expect(
        AppTheme.light.textTheme.bodyMedium?.fontFamily,
        AppBranding.fontBody,
      );
      expect(
        AppTypography.financialValue(
          fontSize: 20,
          color: AppColors.deepCharcoal,
        ).fontFamily,
        AppBranding.fontBody,
      );
    },
  );
}
