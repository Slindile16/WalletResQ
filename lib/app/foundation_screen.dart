import 'package:material_ui/material_ui.dart';

import '../core/constants/app_branding.dart';
import '../core/theme/app_radii.dart';
import '../core/theme/app_semantic_colors.dart';
import '../core/theme/app_spacing.dart';

/// Temporary Phase 1 foundation screen verifying design tokens and themes.
///
/// The approved animated splash screen will be built in Phase 2.
class FoundationScreen extends StatelessWidget {
  const FoundationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.semanticColors;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: AppSpacing.screenPaddingAll,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    AppBranding.appName,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: theme.brightness == Brightness.dark
                          ? semantic.luxuryGold
                          : colors.tertiary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppBranding.philosophyDisplay,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: semantic.goldAccent,
                      letterSpacing: 1.4,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    AppBranding.tagline,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Card(
                    child: Padding(
                      padding: AppSpacing.cardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Phase 1 Foundation Ready',
                            style: theme.textTheme.titleMedium,
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            'Design tokens, local typography, semantic colours, '
                            'Riverpod, and GoRouter are wired up.',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Wrap(
                            spacing: AppSpacing.xs,
                            runSpacing: AppSpacing.xs,
                            children: [
                              _StatusBadge(
                                label: 'Success',
                                background: semantic.successContainer,
                                foreground: semantic.onSuccessContainer,
                              ),
                              _StatusBadge(
                                label: 'Warning',
                                background: semantic.warningContainer,
                                foreground: semantic.onWarningContainer,
                              ),
                              _StatusBadge(
                                label: 'Alert',
                                background: semantic.alertContainer,
                                foreground: semantic.onAlertContainer,
                              ),
                              _StatusBadge(
                                label: 'Info',
                                background: semantic.infoContainer,
                                foreground: semantic.onInfoContainer,
                              ),
                              _StatusBadge(
                                label: 'Gold',
                                background: semantic.goldContainer,
                                foreground: semantic.onGoldContainer,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs + 2,
      ),
      decoration: BoxDecoration(color: background, borderRadius: AppRadii.chip),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelMedium
            ?.copyWith(color: foreground),
      ),
    );
  }
}
