import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:walletresq/app/walletresq_app.dart';
import 'package:walletresq/core/constants/app_branding.dart';
import 'package:walletresq/core/theme/app_colors.dart';
import 'package:walletresq/core/theme/app_theme.dart';
import 'package:walletresq/core/theme/theme_mode_provider.dart';
import 'package:walletresq/features/authentication/presentation/create_account_screen.dart';
import 'package:walletresq/features/onboarding/presentation/onboarding_screen.dart';
import 'package:walletresq/features/onboarding/presentation/welcome_screen.dart';
import 'package:walletresq/features/onboarding/presentation/widgets/onboarding_illustration.dart';

void main() {
  testWidgets(
    'OnboardingScreen advances via Next, updates progress dots, and renders exact copy',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const OnboardingScreen()),
      );
      await tester.pump(const Duration(milliseconds: 200));

      // Top WalletResQ logo uses bundled asset.
      final logoImage = tester.widget<Image>(find.byType(Image));
      expect(
        (logoImage.image as AssetImage).assetName,
        AppBranding.logoAssetPath,
      );

      // Slide 1
      expect(find.text('All your subscriptions, together.'), findsOneWidget);
      expect(
        find.text(
          'Discover and organise your subscriptions in one place. Connect your email or add them manually — no bank access required.',
        ),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Slide 1 of 4'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);

      final slide1Container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first,
      );
      expect(
        (slide1Container.decoration as BoxDecoration).color,
        AppColors.softCream,
      );

      // Slide 2
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('See the bigger picture.'), findsOneWidget);
      expect(find.text('Total Monthly Commitment'), findsOneWidget);
      expect(find.bySemanticsLabel('Slide 2 of 4'), findsOneWidget);

      // Slide 3
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text("Free trials shouldn't catch you by surprise."),
        findsOneWidget,
      );
      expect(find.text('48 hours'), findsOneWidget);
      expect(find.text('24 hours'), findsOneWidget);
      expect(find.bySemanticsLabel('Slide 3 of 4'), findsOneWidget);

      // Slide 4
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(
        find.text('Your money. Your timing. Your control.'),
        findsOneWidget,
      );
      expect(find.bySemanticsLabel('Slide 4 of 4'), findsOneWidget);
      expect(find.text('Get started'), findsOneWidget);
      expect(find.text('Next'), findsNothing);
      expect(find.text('Skip'), findsNothing);

      final slide4Container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer).first,
      );
      expect(
        (slide4Container.decoration as BoxDecoration).color,
        AppColors.deepEmerald,
      );
    },
  );

  testWidgets(
    'OnboardingScreen supports swiping left and right between slides',
    (tester) async {
      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const OnboardingScreen()),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(find.text('All your subscriptions, together.'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(-400, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('See the bigger picture.'), findsOneWidget);

      await tester.drag(find.byType(PageView), const Offset(400, 0));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text('All your subscriptions, together.'), findsOneWidget);
    },
  );

  testWidgets('Skip jumps directly to Slide 4', (tester) async {
    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const OnboardingScreen()),
    );
    await tester.pump(const Duration(milliseconds: 200));

    await tester.tap(find.text('Skip'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Your money. Your timing. Your control.'), findsOneWidget);
    expect(find.text('Get started'), findsOneWidget);
    expect(find.bySemanticsLabel('Slide 4 of 4'), findsOneWidget);
  });

  testWidgets(
    'Get started navigates to Create Account without leaving onboarding on back stack',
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

      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      await tester.tap(find.text('Get started'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(CreateAccountScreen), findsOneWidget);

      // Back from Create Account returns cleanly to WelcomeScreen, not Onboarding.
      await tester.pageBack();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pump(const Duration(milliseconds: 350));
      expect(find.byType(WelcomeScreen), findsOneWidget);
      expect(find.byType(OnboardingScreen), findsNothing);
    },
  );

  testWidgets(
    'OnboardingScreen respects reduced-motion accessibility setting',
    (tester) async {
      await tester.pumpWidget(
        MediaQuery(
          data: const MediaQueryData(disableAnimations: true),
          child: MaterialApp(
            theme: AppTheme.light,
            home: const OnboardingScreen(),
          ),
        ),
      );
      await tester.pump();

      final illustration = tester.widget<OnboardingIllustration>(
        find.byType(OnboardingIllustration),
      );
      expect(illustration.reduceMotion, isTrue);

      expect(
        find.descendant(
          of: find.byType(OnboardingIllustration),
          matching: find.byType(AnimatedBuilder),
        ),
        findsNothing,
      );

      await tester.tap(find.text('Skip'));
      await tester.pumpAndSettle();
      expect(
        find.text('Your money. Your timing. Your control.'),
        findsOneWidget,
      );
    },
  );

  testWidgets(
    'OnboardingScreen fits small phone screens without layout overflow',
    (tester) async {
      tester.view.physicalSize = const Size(320, 568);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        MaterialApp(theme: AppTheme.light, home: const OnboardingScreen()),
      );
      await tester.pump(const Duration(milliseconds: 200));

      expect(tester.takeException(), isNull);
      expect(find.text('All your subscriptions, together.'), findsOneWidget);

      await tester.tap(find.text('Skip'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));

      expect(tester.takeException(), isNull);
      expect(
        find.text('Your money. Your timing. Your control.'),
        findsOneWidget,
      );
    },
  );
}

class _LightThemeModeNotifier extends ThemeModeNotifier {
  @override
  ThemeMode build() => ThemeMode.light;
}
