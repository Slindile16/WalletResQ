/// Outcome returned by [AuthRepository.createAccount].
sealed class RegistrationResult {
  const RegistrationResult();
}

/// Registration could not create an account.
class RegistrationFailed extends RegistrationResult {
  const RegistrationFailed(this.message);
  final String message;
}

/// The account exists and the user has an authenticated session.
/// [codeSent] indicates whether the initial verification email was sent.
class RegistrationVerificationRequired extends RegistrationResult {
  const RegistrationVerificationRequired({
    required this.email,
    required this.userId,
    required this.codeSent,
    this.message,
  });

  final String email;
  final String userId;
  final bool codeSent;
  final String? message;
}

/// Contract for authentication operations.
abstract interface class AuthRepository {
  Future<RegistrationResult> createAccount({
    required String fullName,
    required String email,
    required String password,
    required bool acceptedTerms,
  });

  Future<void> verifyEmail({
    required String userId,
    required String code,
  });

  Future<void> resendVerificationCode();
}
