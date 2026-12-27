import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/appwrite_providers.dart';
import '../data/appwrite_auth_repository.dart';
import '../domain/auth_repository.dart';
import '../domain/registration_validator.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AppwriteAuthRepository(ref.watch(appwriteAccountProvider));
});

class CreateAccountState {
  const CreateAccountState({
    this.isSubmitting = false,
    this.feedbackMessage,
    this.verificationEmail,
    this.verificationUserId,
    this.verificationCodeSent = false,
  });

  final bool isSubmitting;
  final String? feedbackMessage;
  final String? verificationEmail;
  final String? verificationUserId;
  final bool verificationCodeSent;

  CreateAccountState copyWith({
    bool? isSubmitting,
    String? feedbackMessage,
    String? verificationEmail,
    String? verificationUserId,
    bool? verificationCodeSent,
    bool clearFeedback = false,
  }) {
    return CreateAccountState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      feedbackMessage: clearFeedback
          ? null
          : (feedbackMessage ?? this.feedbackMessage),
      verificationEmail: clearFeedback
          ? null
          : (verificationEmail ?? this.verificationEmail),
      verificationUserId: clearFeedback
          ? null
          : (verificationUserId ?? this.verificationUserId),
      verificationCodeSent: verificationCodeSent ?? this.verificationCodeSent,
    );
  }
}

class CreateAccountController extends Notifier<CreateAccountState> {
  @override
  CreateAccountState build() => const CreateAccountState();

  Future<void> submit({
    required String fullName,
    required String email,
    required String password,
    required String confirmPassword,
    required bool acceptedTerms,
  }) async {
    if (state.isSubmitting) return;

    final isValid = RegistrationValidation.canSubmit(
      fullName: fullName,
      email: email,
      password: password,
      confirmPassword: confirmPassword,
      acceptedTerms: acceptedTerms,
    );
    if (!isValid) {
      state = state.copyWith(
        feedbackMessage: 'Please complete all required fields to continue.',
      );
      return;
    }

    state = const CreateAccountState(isSubmitting: true);
    try {
      final result = await ref
          .read(authRepositoryProvider)
          .createAccount(
            fullName: fullName.trim(),
            email: email.trim(),
            password: password,
            acceptedTerms: acceptedTerms,
          );
      switch (result) {
        case RegistrationBackendUnavailable(:final message):
          state = CreateAccountState(feedbackMessage: message);
        case RegistrationVerificationRequired(
          :final email,
          :final userId,
          :final codeSent,
          :final message,
        ):
          state = CreateAccountState(
            verificationEmail: email,
            verificationUserId: userId,
            verificationCodeSent: codeSent,
            feedbackMessage: message,
          );
      }
    } catch (_) {
      state = const CreateAccountState(
        feedbackMessage:
            'Unable to complete registration right now. Please try again.',
      );
    }
  }

  void clearFeedback() {
    if (state.feedbackMessage != null || state.verificationEmail != null) {
      state = state.copyWith(clearFeedback: true);
    }
  }
}

final createAccountControllerProvider =
    NotifierProvider.autoDispose<CreateAccountController, CreateAccountState>(
      CreateAccountController.new,
    );
