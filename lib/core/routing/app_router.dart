import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/foundation_screen.dart';

abstract final class AppRoutes {
  static const String foundation = '/';
}

/// Simple root router provider. Feature routes will be added incrementally
/// as splash, onboarding, authentication, and main app shells are built.
final appRouterProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: AppRoutes.foundation,
    routes: [
      GoRoute(
        path: AppRoutes.foundation,
        name: 'foundation',
        builder: (context, state) => const FoundationScreen(),
      ),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});
