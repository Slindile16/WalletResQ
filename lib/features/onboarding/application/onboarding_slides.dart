import '../domain/onboarding_slide.dart';

/// Approved four-slide WalletResQ onboarding content.
abstract final class OnboardingSlides {
  static const List<OnboardingSlideData> all = [
    OnboardingSlideData(
      index: 0,
      title: 'All your subscriptions, together.',
      description: 'Discover and organise your subscriptions in one place. Connect your email or add them manually — no bank access required.',
      isDarkSurface: false,
    ),
    OnboardingSlideData(
      index: 1,
      title: 'See the bigger picture.',
      description: "Understand your monthly subscription costs, see what's coming up, and know how much of your money is already committed.",
      isDarkSurface: false,
    ),
    OnboardingSlideData(
      index: 2,
      title: "Free trials shouldn't catch you by surprise.",
      description: "Get timely reminders before your free trials end, so you can decide whether to keep or cancel before you're charged.",
      isDarkSurface: false,
    ),
    OnboardingSlideData(
      index: 3,
      title: 'Your money. Your timing. Your control.',
      description: 'Stay prepared for upcoming renewals with helpful reminders and payment alerts. Take control before unexpected charges take you by surprise.',
      isDarkSurface: true,
    ),
  ];
}
