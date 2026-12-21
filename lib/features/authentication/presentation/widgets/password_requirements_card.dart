import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_radii.dart';
import '../../../../core/theme/app_semantic_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../domain/registration_validator.dart';

/// Displays live password strength and individual requirement feedback beneath
/// the password input field.
class PasswordRequirementsCard extends StatelessWidget {
  const PasswordRequirementsCard({super.key, required this.password});

  final String password;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.semanticColors;
    final result = RegistrationValidation.evaluatePassword(password);

    final (strengthLabel, strengthColor) = switch (result.satisfiedCount) {
      0 => ('Not set', colors.onSurfaceVariant),
      1 => ('Weak', semantic.alert),
      2 => ('Fair', semantic.warning),
      _ => ('Strong', semantic.success),
    };

    return Container(
      padding: const EdgeInsets.all(AppSpacing.sm),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: AppRadii.mdAll,
        border: Border.all(color: colors.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Password strength',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(
                password.isEmpty ? 'Enter a password' : strengthLabel,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: password.isEmpty
                      ? colors.onSurfaceVariant
                      : strengthColor,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: List.generate(3, (index) {
              final active =
                  password.isNotEmpty && index < result.satisfiedCount;
              return Expanded(
                child: Container(
                  height: 5,
                  margin: EdgeInsets.only(right: index < 2 ? 6 : 0),
                  decoration: BoxDecoration(
                    color: active ? strengthColor : colors.outlineVariant,
                    borderRadius: AppRadii.pillAll,
                  ),
                ),
              );
            }),
          ),
          const SizedBox(height: AppSpacing.sm),
          _RequirementRow(
            label: 'At least 12 characters',
            satisfied: result.hasMinLength,
          ),
          const SizedBox(height: 6),
          _RequirementRow(
            label: 'At least one digit (0–9)',
            satisfied: result.hasDigit,
          ),
          const SizedBox(height: 6),
          _RequirementRow(
            label: 'At least one special character (e.g. ! @ # \$ % & *)',
            satisfied: result.hasSpecialChar,
          ),
        ],
      ),
    );
  }
}

class _RequirementRow extends StatelessWidget {
  const _RequirementRow({required this.label, required this.satisfied});

  final String label;
  final bool satisfied;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.semanticColors;
    final isDark = theme.brightness == Brightness.dark;

    final activeColor = isDark
        ? AppColors.successTextDark
        : AppColors.successTextLight;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          satisfied
              ? Icons.check_circle_rounded
              : Icons.radio_button_unchecked_rounded,
          size: 16,
          color: satisfied ? semantic.success : colors.onSurfaceVariant,
        ),
        const SizedBox(width: AppSpacing.xs),
        Expanded(
          child: Text(
            label,
            style: theme.textTheme.bodySmall?.copyWith(
              color: satisfied ? activeColor : colors.onSurfaceVariant,
              fontWeight: satisfied ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
