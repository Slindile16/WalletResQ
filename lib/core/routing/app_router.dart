import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/presentation/onboarding_screen.dart';
import '../../features/onboarding/presentation/welcome_screen.dart';
import '../../features/splash/presentation/splash_screen.dart';
import '../../shared/widgets/route_placeholder_screen.dart';

abstract final class AppRoutes {
  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String onboarding = '/onboarding';
  static const String createAccount = '/create-account';
  static const String signIn = '/sign-in';
}

/// Simple root router provider. Feature routes will be added incrementally
/// as authentication and main app shells are built.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.splash,
    routes: [
      GoRoute(
        path: AppRoutes.splash,
        name: 'splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: AppRoutes.welcome,
        name: 'welcome',
        builder: (context, state) => const WelcomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.onboarding,
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: AppRoutes.createAccount,
        name: 'createAccount',
        builder: (context, state) => const RoutePlaceholderScreen(
          title: 'Create account',
          message: 'Account creation will be implemented in the next Phase 2 milestone.',
        ),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        name: 'signIn',
        builder: (context, state) => const RoutePlaceholderScreen(
          title: 'Sign in',
          message: 'Authentication and sign-in will be implemented in the next Phase 2 milestone.',
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
