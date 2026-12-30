import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/authentication/presentation/create_account_screen.dart';
import '../../features/authentication/presentation/email_verification_screen.dart';
import '../../features/email_intelligence/presentation/email_import_screen.dart';
import '../../features/email_intelligence/presentation/gmail_connection_screen.dart';
import '../../features/home/presentation/home_screen.dart';
import '../../features/subscriptions/presentation/subscription_management_screen.dart';
import '../../features/authentication/presentation/sign_in_screen.dart';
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
  static const String home = '/home';
  static const String emailVerification = '/email-verification';
  static const String emailImport = '/email-import';
  static const String gmailConnection = '/gmail-connection';
  static const String subscriptions = '/subscriptions';
  static const String terms = '/terms';
  static const String privacy = '/privacy';
}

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
        builder: (context, state) => const CreateAccountScreen(),
      ),
      GoRoute(
        path: AppRoutes.signIn,
        name: 'signIn',
        builder: (context, state) => const SignInScreen(),
      ),
      GoRoute(
        path: AppRoutes.home,
        name: 'home',
        builder: (context, state) => const HomeScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailVerification,
        name: 'emailVerification',
        builder: (context, state) {
          final extra = state.extra;
          final args = extra is Map<String, Object?>
              ? extra
              : const <String, Object?>{};
          return EmailVerificationScreen(
            email: args['email'] as String? ?? '',
            userId: args['userId'] as String? ?? '',
            codeSent: args['codeSent'] as bool? ?? false,
            initialMessage: args['message'] as String?,
          );
        },
      ),
      GoRoute(
        path: AppRoutes.subscriptions,
        name: 'subscriptions',
        builder: (context, state) => const SubscriptionManagementScreen(),
      ),
      GoRoute(
        path: AppRoutes.emailImport,
        name: 'emailImport',
        builder: (context, state) => const EmailImportScreen(),
      ),
      GoRoute(
        path: AppRoutes.gmailConnection,
        name: 'gmailConnection',
        builder: (context, state) => const GmailConnectionScreen(),
      ),
      GoRoute(
        path: AppRoutes.terms,
        name: 'terms',
        builder: (context, state) => const RoutePlaceholderScreen(
          title: 'Terms of Service',
          message: 'WalletResQ Terms of Service will be published here.',
        ),
      ),
      GoRoute(
        path: AppRoutes.privacy,
        name: 'privacy',
        builder: (context, state) => const RoutePlaceholderScreen(
          title: 'Privacy Policy',
          message: 'WalletResQ Privacy Policy will be published here.',
        ),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
