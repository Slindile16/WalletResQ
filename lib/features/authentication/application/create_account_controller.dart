import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../domain/auth_repository.dart';
import '../domain/registration_validator.dart';

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => const UnconfiguredAuthRepository(),
);

class CreateAccountState {
  const CreateAccountState({
    this.isSubmitting = false,
    this.feedbackMessage,
    this.verificationEmail,
  });

  final bool isSubmitting;
  final String? feedbackMessage;
  final String? verificationEmail;

  CreateAccountState copyWith({
    bool? isSubmitting,
    String? feedbackMessage,
    String? verificationEmail,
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
    if (state.isSubmitting) {
      return;
    }

    // Revalidate all requirements inside the submission handler rather than
    // relying solely on button disabling.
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
        case RegistrationVerificationRequired(:final email):
          state = CreateAccountState(verificationEmail: email);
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
