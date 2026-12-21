import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../core/routing/app_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_semantic_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import 'widgets/welcome_illustration.dart';

/// Approved Welcome screen introducing WalletResQ before onboarding or sign-in.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.semanticColors;
    final isDark = theme.brightness == Brightness.dark;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final headlineColor = isDark ? AppColors.softCream : AppColors.deepEmerald;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final illustrationSize = (constraints.maxHeight * 0.32).clamp(
              168.0,
              244.0,
            );

            return SingleChildScrollView(
              padding: AppSpacing.screenPaddingAll,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: (constraints.maxHeight - AppSpacing.lg * 2).clamp(
                    0.0,
                    double.infinity,
                  ),
                ),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const SizedBox(height: AppSpacing.md),
                        Center(
                          child: WelcomeIllustration(
                            reduceMotion: reduceMotion,
                            size: illustrationSize,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              'Take control of your subscriptions.',
                              textAlign: TextAlign.center,
                              style: theme.textTheme.displaySmall?.copyWith(
                                color: headlineColor,
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Text(
                              "Know what's due, avoid unwanted charges and stay ahead of every payment.",
                              textAlign: TextAlign.center,
                              style: theme.textTheme.bodyLarge?.copyWith(
                                color: colors.onSurfaceVariant,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.xxl),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            FilledButton(
                              onPressed: () =>
                                  context.push(AppRoutes.onboarding),
                              style: FilledButton.styleFrom(
                                backgroundColor: isDark
                                    ? AppColors.gold
                                    : AppColors.deepEmerald,
                                foregroundColor: isDark
                                    ? AppColors.deepCharcoal
                                    : AppColors.white,
                              ),
                              child: const Text('Get started'),
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            Center(
                              child: TextButton(
                                onPressed: () => context.push(AppRoutes.signIn),
                                child: Text.rich(
                                  TextSpan(
                                    text: 'Already have an account? ',
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: colors.onSurfaceVariant,
                                    ),
                                    children: [
                                      TextSpan(
                                        text: 'Sign in',
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: isDark
                                                  ? AppColors.gold
                                                  : AppColors.deepEmerald,
                                              fontWeight: FontWeight.w700,
                                            ),
                                      ),
                                    ],
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.md),
                            Center(
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: AppSpacing.md,
                                  vertical: AppSpacing.xs,
                                ),
                                decoration: BoxDecoration(
                                  color: semantic.goldContainer.withValues(
                                    alpha: isDark ? 0.55 : 0.7,
                                  ),
                                  borderRadius: AppRadii.chip,
                                  border: Border.all(
                                    color: AppColors.gold.withValues(
                                      alpha: isDark ? 0.35 : 0.4,
                                    ),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_user_outlined,
                                      size: 16,
                                      color: semantic.goldAccent,
                                    ),
                                    const SizedBox(width: AppSpacing.xs),
                                    Flexible(
                                      child: Text(
                                        'No bank access required.',
                                        style: theme.textTheme.labelMedium
                                            ?.copyWith(
                                              color: semantic.onGoldContainer,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: AppSpacing.xs),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
