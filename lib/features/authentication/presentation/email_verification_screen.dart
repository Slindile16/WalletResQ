import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../application/create_account_controller.dart';
import '../../../core/routing/app_router.dart';
import '../../../core/constants/app_branding.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_radii.dart';
import '../../../core/theme/app_spacing.dart';

/// Six-digit email verification using Appwrite's email OTP flow.
class EmailVerificationScreen extends ConsumerStatefulWidget {
  const EmailVerificationScreen({
    super.key,
    required this.email,
    this.userId = '',
    this.codeSent = false,
    this.initialMessage,
  });

  final String email;
  final String userId;
  final bool codeSent;
  final String? initialMessage;

  @override
  ConsumerState<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState
    extends ConsumerState<EmailVerificationScreen> {
  final _codeController = TextEditingController();
  final _codeFocusNode = FocusNode();

  bool _isLoading = false;
  bool _isVerified = false;
  String? _feedbackMessage;
  bool _isError = false;

  @override
  void initState() {
    super.initState();

    _feedbackMessage =
        widget.initialMessage ??
        (widget.codeSent
            ? 'A verification code has been sent to your email.'
            : null);

    _isError = widget.initialMessage != null;
    _codeFocusNode.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  void dispose() {
    _codeFocusNode.removeListener(_handleFocusChange);
    _codeController.dispose();
    _codeFocusNode.dispose();
    super.dispose();
  }

  Future<void> _verifyCode() async {
    if (_isLoading ||
        widget.userId.isEmpty ||
        _codeController.text.length != 6) {
      return;
    }

    setState(() {
      _isLoading = true;
      _feedbackMessage = null;
      _isError = false;
    });

    try {
      await ref
          .read(authRepositoryProvider)
          .verifyEmail(userId: widget.userId, code: _codeController.text);

      if (!mounted) return;

      setState(() {
        _isVerified = true;
        _feedbackMessage = 'Your email address has been verified.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _feedbackMessage = _verificationError(error);
        _isError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _resendCode() async {
    if (_isLoading || widget.userId.isEmpty) return;

    setState(() {
      _isLoading = true;
      _feedbackMessage = null;
      _isError = false;
    });

    try {
      await ref.read(authRepositoryProvider).resendVerificationCode();

      if (!mounted) return;

      setState(() {
        _feedbackMessage = 'A new verification code has been sent.';
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _feedbackMessage = _verificationError(error);
        _isError = true;
      });
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  String _verificationError(Object error) {
    final message = error.toString().toLowerCase();

    if (message.contains('invalid') || message.contains('token')) {
      return 'That code is invalid or has expired. Please check it or request a new code.';
    }

    if (message.contains('rate limit')) {
      return 'Too many attempts. Please wait a moment before trying again.';
    }

    return 'We could not complete that request. Please try again.';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    final accent = isDark ? AppColors.gold : AppColors.deepEmerald;
    final email = widget.email.trim();

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: AppSpacing.screenPaddingAll,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      IconButton(
                        tooltip: 'Back',
                        onPressed: () => Navigator.of(context).maybePop(),
                        icon: const Icon(Icons.arrow_back_rounded),
                      ),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: Image.asset(
                          AppBranding.logoAssetPath,
                          width: 40,
                          height: 40,
                          fit: BoxFit.contain,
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
                  const SizedBox(height: AppSpacing.xl),
                  Center(
                    child: Container(
                      width: 132,
                      height: 132,
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkSurfaceElevated
                            : const Color(0xFFDDECE5),
                        shape: BoxShape.circle,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Icon(
                            Icons.mark_email_unread_rounded,
                            size: 76,
                            color: accent,
                          ),
                          Positioned(
                            right: 15,
                            bottom: 18,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: AppColors.gold,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.deepEmerald
                                      : AppColors.softCream,
                                  width: 3,
                                ),
                              ),
                              child: const Icon(
                                Icons.shield_rounded,
                                size: 19,
                                color: AppColors.deepEmerald,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'Verify your email address',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineLarge?.copyWith(
                      color: isDark
                          ? AppColors.softCream
                          : AppColors.deepEmerald,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    "We'll send a verification code to your email address. "
                    'Enter it below to continue setting up your account.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (email.isNotEmpty)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.md,
                        vertical: AppSpacing.sm,
                      ),
                      decoration: BoxDecoration(
                        color: colors.surface,
                        borderRadius: AppRadii.mdAll,
                        border: Border.all(color: colors.outlineVariant),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.mail_outline_rounded,
                            size: 18,
                            color: accent,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                          Flexible(
                            child: Text(
                              email,
                              textAlign: TextAlign.center,
                              style: theme.textTheme.labelLarge,
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    Text(
                      'No email address was provided. Return to account creation '
                      'and try again.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.error,
                      ),
                    ),
                  const SizedBox(height: AppSpacing.xl),
                  Text(
                    'ENTER YOUR 6-DIGIT CODE',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                      letterSpacing: 1.1,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Semantics(
                    label: 'Six-digit email verification code',
                    textField: true,
                    child: GestureDetector(
                      onTap: _codeFocusNode.requestFocus,
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: List.generate(6, (index) {
                              final code = _codeController.text;
                              final digit = index < code.length
                                  ? code[index]
                                  : '';
                              final isFocused =
                                  _codeFocusNode.hasFocus &&
                                  index == code.length.clamp(0, 5);

                              return Container(
                                width: 46,
                                height: 58,
                                alignment: Alignment.center,
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius: AppRadii.mdAll,
                                  border: Border.all(
                                    color: isFocused
                                        ? accent
                                        : colors.outlineVariant,
                                    width: isFocused ? 1.8 : 1,
                                  ),
                                ),
                                child: Text(
                                  digit,
                                  style: theme.textTheme.headlineSmall
                                      ?.copyWith(
                                        color: colors.onSurface,
                                        fontWeight: FontWeight.w700,
                                      ),
                                ),
                              );
                            }),
                          ),
                          Positioned.fill(
                            child: Opacity(
                              opacity: 0.02,
                              child: TextField(
                                key: const Key('emailVerification_codeField'),
                                controller: _codeController,
                                focusNode: _codeFocusNode,
                                keyboardType: TextInputType.number,
                                textInputAction: TextInputAction.done,
                                autofillHints: const [
                                  AutofillHints.oneTimeCode,
                                ],
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                  LengthLimitingTextInputFormatter(6),
                                ],
                                maxLength: 6,
                                showCursor: false,
                                decoration: const InputDecoration(
                                  counterText: '',
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  contentPadding: EdgeInsets.zero,
                                ),
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  FilledButton(
                    onPressed:
                        email.isNotEmpty &&
                            widget.userId.isNotEmpty &&
                            _codeController.text.length == 6 &&
                            !_isLoading &&
                            !_isVerified
                        ? _verifyCode
                        : null,
                    child: _isLoading
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : Text(_isVerified ? 'Email verified' : 'Verify email'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed:
                        email.isNotEmpty &&
                            widget.userId.isNotEmpty &&
                            !_isLoading &&
                            !_isVerified
                        ? _resendCode
                        : null,
                    child: const Text('Resend code'),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  if (_feedbackMessage != null)
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: _isError
                            ? colors.errorContainer
                            : (isDark
                                  ? AppColors.infoContainerDark
                                  : AppColors.infoContainerLight),
                        borderRadius: AppRadii.mdAll,
                      ),
                      child: Text(
                        _feedbackMessage!,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: _isError
                              ? colors.onErrorContainer
                              : (isDark
                                    ? AppColors.infoTextDark
                                    : AppColors.infoTextLight),
                        ),
                      ),
                    ),
                  if (_isVerified) ...[
                    const SizedBox(height: AppSpacing.md),
                    FilledButton(
                      onPressed: () => context.go(AppRoutes.signIn),
                      child: const Text('Continue to sign in'),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.md),
                  Center(
                    child: TextButton(
                      onPressed: () => Navigator.of(context).maybePop(),
                      child: const Text('Change email address'),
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
