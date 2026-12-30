import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:walletresq/app/walletresq_app.dart';
import 'package:walletresq/core/constants/app_branding.dart';
import 'package:walletresq/core/theme/app_colors.dart';
import 'package:walletresq/features/onboarding/presentation/welcome_screen.dart';
import 'package:walletresq/features/splash/application/app_startup_provider.dart';
import 'package:walletresq/features/splash/presentation/splash_screen.dart';
import 'package:walletresq/features/splash/presentation/widgets/gold_shimmer_loader.dart';
import 'package:walletresq/features/splash/presentation/widgets/splash_loading_message.dart';

void main() {
  testWidgets(
    'SplashScreen renders approved logo, gold shimmer loader, and gold loading message',
    (tester) async {
      final startupCompleter = Completer<void>();

      tester.view.physicalSize = const Size(393, 852);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appStartupProvider.overrideWith((ref) => startupCompleter.future),
          ],
          child: const WalletResQApp(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 500));

      final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
      expect(scaffold.backgroundColor, AppColors.deepEmerald);

      final image = tester.widget<Image>(find.byType(Image));
      expect(image.image, isA<AssetImage>());
      expect((image.image as AssetImage).assetName, AppBranding.logoAssetPath);
      expect(image.fit, BoxFit.contain);

      final imageSize = tester.getSize(find.byType(Image));
      expect(imageSize.width, closeTo(imageSize.height, 0.1));
      expect(imageSize.width, closeTo(220.0, 2.0));

      // No duplicate text rendered over/below the full logo artwork.
      expect(find.text(AppBranding.appName), findsNothing);
      expect(find.text(AppBranding.philosophyDisplay), findsNothing);
      expect(find.text(AppBranding.tagline), findsNothing);

      final loader = tester.widget<GoldShimmerLoader>(
        find.byType(GoldShimmerLoader),
      );
      expect(loader.reduceMotion, isFalse);

      // Loading message uses Luxury Gold (#D4AF37) and Inter font.
      expect(find.text(SplashMessages.gettingReady), findsOneWidget);
      final messageText = tester.widget<Text>(
        find.text(SplashMessages.gettingReady),
      );
      expect(messageText.style?.color, AppColors.gold);
      expect(messageText.style?.fontFamily, AppBranding.fontBody);

      // Message rotates to "You're almost there..." without showing discovery text.
      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(SplashMessages.almostThere), findsOneWidget);
      expect(find.text(SplashMessages.organisingSubscriptions), findsNothing);

      startupCompleter.complete();
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byType(WelcomeScreen), findsOneWidget);
    },
  );

  testWidgets(
    'SplashScreen includes subscription discovery message only when discovery is running',
    (tester) async {
      final startupCompleter = Completer<void>();

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            appStartupProvider.overrideWith((ref) => startupCompleter.future),
            isSubscriptionDiscoveryRunningProvider.overrideWith((ref) => true),
          ],
          child: const WalletResQApp(),
        ),
      );
      await tester.pump();

      expect(find.text(SplashMessages.gettingReady), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(SplashMessages.organisingSubscriptions), findsOneWidget);

      await tester.pump(const Duration(milliseconds: 2300));
      await tester.pump(const Duration(milliseconds: 500));
      expect(find.text(SplashMessages.almostThere), findsOneWidget);

      startupCompleter.complete();
      await tester.pump();
    },
  );

  testWidgets('SplashScreen respects reduced-motion accessibility setting', (
    tester,
  ) async {
    final startupCompleter = Completer<void>();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appStartupProvider.overrideWith((ref) => startupCompleter.future),
        ],
        child: const MediaQuery(
          data: MediaQueryData(disableAnimations: true),
          child: WalletResQApp(),
        ),
      ),
    );
    await tester.pump();

    expect(find.byType(SplashScreen), findsOneWidget);
    final loader = tester.widget<GoldShimmerLoader>(
      find.byType(GoldShimmerLoader),
    );
    expect(loader.reduceMotion, isTrue);

    // Static message without AnimatedSwitcher when reduced motion is enabled.
    expect(find.text(SplashMessages.gettingReady), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(SplashLoadingMessage),
        matching: find.byType(AnimatedSwitcher),
      ),
      findsNothing,
    );

    // Does not rotate when reduced motion is enabled.
    await tester.pump(const Duration(milliseconds: 3000));
    expect(find.text(SplashMessages.gettingReady), findsOneWidget);
    expect(find.text(SplashMessages.almostThere), findsNothing);

    // No entrance ScaleTransition or FadeTransition wraps the logo when
    // reduced motion is enabled.
    final logoScaleWrapper = find.descendant(
      of: find.byType(SplashScreen),
      matching: find.ancestor(
        of: find.byType(Image),
        matching: find.byType(ScaleTransition),
      ),
    );
    expect(logoScaleWrapper, findsNothing);

    final logoFadeWrapper = find.descendant(
      of: find.byType(SplashScreen),
      matching: find.ancestor(
        of: find.byType(Image),
        matching: find.byType(FadeTransition),
      ),
    );
    expect(logoFadeWrapper, findsNothing);

    startupCompleter.complete();
    await tester.pumpAndSettle();
    expect(find.byType(WelcomeScreen), findsOneWidget);
  });
}
