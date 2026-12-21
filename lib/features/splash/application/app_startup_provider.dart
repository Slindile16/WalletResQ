import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Approved splash-screen loading messages.
abstract final class SplashMessages {
  static const String gettingReady = 'Getting things ready for you...';
  static const String organisingSubscriptions =
      'Organising your subscriptions...';
  static const String almostThere = "You're almost there...";
}

/// Whether genuine subscription discovery is currently running at startup.
///
/// Remains `false` until real email/receipt discovery is implemented and
/// actively running during initialization.
final isSubscriptionDiscoveryRunningProvider = Provider<bool>((ref) => false);

/// Ordered loading messages shown during genuine app initialization.
///
/// Only includes [SplashMessages.organisingSubscriptions] when
/// [isSubscriptionDiscoveryRunningProvider] is `true`.
final splashLoadingMessagesProvider = Provider<List<String>>((ref) {
  final isDiscovering = ref.watch(isSubscriptionDiscoveryRunningProvider);
  return [
    SplashMessages.gettingReady,
    if (isDiscovering) SplashMessages.organisingSubscriptions,
    SplashMessages.almostThere,
  ];
});

/// Tracks genuine application startup readiness.
///
/// Later phases (local database, secure session restore, preferences, and
/// backend initialization) will plug directly into this provider. No
/// artificial delay is added here.
final appStartupProvider = FutureProvider<void>((ref) async {
  // Currently no asynchronous startup work is required in Phase 1/2.
});
