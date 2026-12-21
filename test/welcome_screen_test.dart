import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:walletresq/app/walletresq_app.dart';
import 'package:walletresq/core/theme/app_colors.dart';
import 'package:walletresq/core/theme/app_theme.dart';
import 'package:walletresq/core/theme/theme_mode_provider.dart';
import 'package:walletresq/features/onboarding/presentation/onboarding_screen.dart';
import 'package:walletresq/features/onboarding/presentation/welcome_screen.dart';
import 'package:walletresq/features/onboarding/presentation/widgets/welcome_illustration.dart';

void main() {
  testWidgets('WelcomeScreen displays exact approved copy and illustration', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const WelcomeScreen()),
    );
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Take control of your subscriptions.'), findsOneWidget);
    expect(
      find.text(
        "Know what's due, avoid unwanted charges and stay ahead of every payment.",
      ),
      findsOneWidget,
    );
    expect(find.text('Get started'), findsOneWidget);
    expect(
      find.text('Already have an account? Sign in', findRichText: true),
      findsOneWidget,
    );
    expect(find.text('No bank access required.'), findsOneWidget);

    expect(find.byType(WelcomeIllustration), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(WelcomeIllustration),
        matching: find.byType(CustomPaint),
      ),
      findsOneWidget,
    );
  });

  testWidgets(
    'WelcomeScreen renders Soft Cream in light and Deep Emerald in dark',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const WelcomeScreen()),
      );
      await tester.pump();

      final lightScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(
        lightScaffold.backgroundColor ?? AppTheme.light.scaffoldBackgroundColor,
        AppColors.softCream,
      );

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.dark, home: const WelcomeScreen()),
      );
      await tester.pump();

      final darkScaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(
        darkScaffold.backgroundColor ?? AppTheme.dark.scaffoldBackgroundColor,
        AppColors.deepEmerald,
      );
    },
  );

  testWidgets(
    'WelcomeScreen navigates to onboarding on Get started and sign-in on Sign in',
    (tester) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            themeModeProvider.overrideWith(_LightThemeModeNotifier.new),
          ],
          child: const WalletResQApp(),
        ),
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(find.byType(WelcomeScreen), findsOneWidget);

      await tester.tap(find.text('Get started'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(OnboardingScreen), findsOneWidget);

      Navigator.of(tester.element(find.byType(OnboardingScreen))).pop();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(WelcomeScreen), findsOneWidget);

      await tester.tap(
        find.text('Already have an account? Sign in', findRichText: true),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.text('Sign in'), findsWidgets);
    },
  );

  testWidgets('WelcomeScreen respects reduced-motion accessibility setting', (
    tester,
  ) async {
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(disableAnimations: true),
        child: MaterialApp(theme: AppTheme.light, home: const WelcomeScreen()),
      ),
    );
    await tester.pump();

    final illustration = tester.widget<WelcomeIllustration>(
      find.byType(WelcomeIllustration),
    );
    expect(illustration.reduceMotion, isTrue);

    expect(
      find.descendant(
        of: find.byType(WelcomeIllustration),
        matching: find.byType(AnimatedBuilder),
      ),
      findsNothing,
    );
  });

  testWidgets(
    'WelcomeScreen adapts cleanly to small phone screens without overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const WelcomeScreen()),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.text('Take control of your subscriptions.'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('No bank access required.'), findsOneWidget);
    },
  );
}

class _LightThemeModeNotifier extends ThemeModeNotifier {
  @override
  ThemeMode build() => ThemeMode.light;
}
