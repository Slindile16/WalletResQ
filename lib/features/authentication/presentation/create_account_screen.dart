import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/constants/app_branding.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_semantic_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../application/create_account_controller.dart';
import '../domain/registration_validator.dart';
import 'widgets/password_requirements_card.dart';

/// Approved WalletResQ Create Account screen.
class CreateAccountScreen extends ConsumerStatefulWidget {
  const CreateAccountScreen({super.key});

  @override
  ConsumerState<CreateAccountScreen> createState() =>
      _CreateAccountScreenState();
}

class _CreateAccountScreenState extends ConsumerState<CreateAccountScreen> {
  static const double _logoCornerRadiusRatio = 0.282;

  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  late final TapGestureRecognizer _termsRecognizer;
  late final TapGestureRecognizer _privacyRecognizer;

  bool _acceptedTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirmPassword = true;

  @override
  void initState() {
    super.initState();
    _termsRecognizer = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.terms);
    _privacyRecognizer = TapGestureRecognizer()
      ..onTap = () => context.push(AppRoutes.privacy);

    for (final controller in [
      _fullNameController,
      _emailController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      controller.addListener(_onFormChanged);
    }
  }

  @override
  void dispose() {
    for (final controller in [
      _fullNameController,
      _emailController,
      _passwordController,
      _confirmPasswordController,
    ]) {
      controller.removeListener(_onFormChanged);
      controller.dispose();
    }
    _termsRecognizer.dispose();
    _privacyRecognizer.dispose();
    super.dispose();
  }

  void _onFormChanged() {
    ref.read(createAccountControllerProvider.notifier).clearFeedback();
    setState(() {});
  }

  bool get _canSubmit => RegistrationValidation.canSubmit(
    fullName: _fullNameController.text,
    email: _emailController.text,
    password: _passwordController.text,
    confirmPassword: _confirmPasswordController.text,
    acceptedTerms: _acceptedTerms,
  );

  Future<void> _handleSubmit() async {
    final controller = ref.read(createAccountControllerProvider.notifier);
    final currentState = ref.read(createAccountControllerProvider);
    if (currentState.isSubmitting) {
      return;
    }

    final formValid = _formKey.currentState?.validate() ?? false;
    if (!formValid || !_canSubmit) {
      return;
    }

    await controller.submit(
      fullName: _fullNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      confirmPassword: _confirmPasswordController.text,
      acceptedTerms: _acceptedTerms,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final semantic = context.semanticColors;
    final isDark = theme.brightness == Brightness.dark;
    final authState = ref.watch(createAccountControllerProvider);

    ref.listen<CreateAccountState>(createAccountControllerProvider, (
      previous,
      next,
    ) {
      if (next.verificationEmail != null &&
          next.verificationUserId != null &&
          previous?.verificationEmail != next.verificationEmail) {
        context.push(
          AppRoutes.emailVerification,
          extra: {
            'email': next.verificationEmail!,
            'userId': next.verificationUserId!,
            'codeSent': next.verificationCodeSent,
            'message': next.feedbackMessage,
          },
        );
      }
    });

    final buttonEnabled = _canSubmit && !authState.isSubmitting;
    final linkColor = isDark ? AppColors.gold : AppColors.deepEmerald;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: AppSpacing.screenPaddingAll,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Form(
                key: _formKey,
                autovalidateMode: AutovalidateMode.onUserInteraction,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        if (context.canPop())
                          IconButton(
                            onPressed: authState.isSubmitting
                                ? null
                                : () => context.pop(),
                            icon: const Icon(Icons.arrow_back_rounded),
                            tooltip: 'Back',
                          ),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(
                            40 * _logoCornerRadiusRatio,
                          ),
                          child: Image.asset(
                            AppBranding.logoAssetPath,
                            width: 40,
                            height: 40,
                            fit: BoxFit.contain,
                            filterQuality: FilterQuality.high,
                          ),
                        ),
                        const SizedBox(width: AppSpacing.xs),
                        Text(
                          AppBranding.appName,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: isDark
                                ? AppColors.softCream
                                : AppColors.deepEmerald,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    Text(
                      'Create your account',
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: isDark
                            ? AppColors.softCream
                            : AppColors.deepEmerald,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      'Track, anticipate and protect your subscriptions — no bank access required.',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xl),
                    TextFormField(
                      key: const Key('createAccount_fullNameField'),
                      controller: _fullNameController,
                      enabled: !authState.isSubmitting,
                      textInputAction: TextInputAction.next,
                      textCapitalization: TextCapitalization.words,
                      autofillHints: const [AutofillHints.name],
                      decoration: const InputDecoration(
                        labelText: 'Full name',
                        hintText: 'e.g. Slindile Mthimunye',
                        prefixIcon: Icon(Icons.person_outline_rounded),
                      ),
                      validator: (value) =>
                          RegistrationValidation.validateFullName(value ?? ''),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('createAccount_emailField'),
                      controller: _emailController,
                      enabled: !authState.isSubmitting,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Email address',
                        hintText: 'you@example.com',
                        prefixIcon: Icon(Icons.mail_outline_rounded),
                      ),
                      validator: (value) =>
                          RegistrationValidation.validateEmail(value ?? ''),
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('createAccount_passwordField'),
                      controller: _passwordController,
                      enabled: !authState.isSubmitting,
                      obscureText: _obscurePassword,
                      textInputAction: TextInputAction.next,
                      autofillHints: const [AutofillHints.newPassword],
                      decoration: InputDecoration(
                        labelText: 'Password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          key: const Key('createAccount_passwordVisibility'),
                          onPressed: () => setState(
                            () => _obscurePassword = !_obscurePassword,
                          ),
                          tooltip: _obscurePassword
                              ? 'Show password'
                              : 'Hide password',
                          icon: Icon(
                            _obscurePassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) =>
                          RegistrationValidation.validatePassword(value ?? ''),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    PasswordRequirementsCard(
                      password: _passwordController.text,
                    ),
                    const SizedBox(height: AppSpacing.md),
                    TextFormField(
                      key: const Key('createAccount_confirmPasswordField'),
                      controller: _confirmPasswordController,
                      enabled: !authState.isSubmitting,
                      obscureText: _obscureConfirmPassword,
                      textInputAction: TextInputAction.done,
                      decoration: InputDecoration(
                        labelText: 'Confirm password',
                        prefixIcon: const Icon(Icons.lock_outline_rounded),
                        suffixIcon: IconButton(
                          key: const Key(
                            'createAccount_confirmPasswordVisibility',
                          ),
                          onPressed: () => setState(
                            () => _obscureConfirmPassword =
                                !_obscureConfirmPassword,
                          ),
                          tooltip: _obscureConfirmPassword
                              ? 'Show confirm password'
                              : 'Hide confirm password',
                          icon: Icon(
                            _obscureConfirmPassword
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined,
                          ),
                        ),
                      ),
                      validator: (value) =>
                          RegistrationValidation.validateConfirmPassword(
                            _passwordController.text,
                            value ?? '',
                          ),
                      onFieldSubmitted: (_) {
                        if (buttonEnabled) {
                          _handleSubmit();
                        }
                      },
                    ),
                    const SizedBox(height: AppSpacing.md),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Checkbox(
                          key: const Key('createAccount_termsCheckbox'),
                          value: _acceptedTerms,
                          onChanged: authState.isSubmitting
                              ? null
                              : (value) {
                                  ref
                                      .read(
                                        createAccountControllerProvider
                                            .notifier,
                                      )
                                      .clearFeedback();
                                  setState(
                                    () => _acceptedTerms = value ?? false,
                                  );
                                },
                        ),
                        Expanded(
                          child: Padding(
                            padding: const EdgeInsets.only(top: 10),
                            child: Text.rich(
                              TextSpan(
                                text: 'I agree to the ',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                                children: [
                                  TextSpan(
                                    text: 'Terms of Service',
                                    recognizer: _termsRecognizer,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: linkColor,
                                      decoration: TextDecoration.underline,
                                      decorationColor: linkColor,
                                    ),
                                  ),
                                  const TextSpan(text: ' and '),
                                  TextSpan(
                                    text: 'Privacy Policy',
                                    recognizer: _privacyRecognizer,
                                    style: theme.textTheme.labelLarge?.copyWith(
                                      color: linkColor,
                                      decoration: TextDecoration.underline,
                                      decorationColor: linkColor,
                                    ),
                                  ),
                                  const TextSpan(text: '.'),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (authState.feedbackMessage != null) ...[
                      const SizedBox(height: AppSpacing.md),
                      Container(
                        padding: const EdgeInsets.all(AppSpacing.sm),
                        decoration: BoxDecoration(
                          color: semantic.infoContainer,
                          borderRadius: AppRadii.mdAll,
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(
                              Icons.info_outline_rounded,
                              size: 18,
                              color: semantic.onInfoContainer,
                            ),
                            const SizedBox(width: AppSpacing.xs),
                            Expanded(
                              child: Text(
                                authState.feedbackMessage!,
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: semantic.onInfoContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    const SizedBox(height: AppSpacing.lg),
                    FilledButton(
                      key: const Key('createAccount_submitButton'),
                      onPressed: buttonEnabled ? _handleSubmit : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: isDark
                            ? AppColors.gold
                            : AppColors.deepEmerald,
                        foregroundColor: isDark
                            ? AppColors.deepCharcoal
                            : AppColors.softCream,
                      ),
                      child: authState.isSubmitting
                          ? SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: isDark
                                    ? AppColors.deepCharcoal
                                    : AppColors.softCream,
                              ),
                            )
                          : const Text('Create Account'),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Center(
                      child: TextButton(
                        onPressed: authState.isSubmitting
                            ? null
                            : () => context.pushReplacement(AppRoutes.signIn),
                        child: Text.rich(
                          TextSpan(
                            text: 'Already have an account? ',
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                            children: [
                              TextSpan(
                                text: 'Sign in',
                                style: theme.textTheme.labelLarge?.copyWith(
                                  color: linkColor,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
