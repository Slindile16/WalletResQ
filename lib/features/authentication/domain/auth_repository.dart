/// Outcome returned by [AuthRepository.createAccount].
sealed class RegistrationResult {
  const RegistrationResult();
}

class RegistrationBackendUnavailable extends RegistrationResult {
  const RegistrationBackendUnavailable(this.message);
  final String message;
}

/// Account and authenticated session exist; [codeSent] reports OTP delivery.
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

class AuthException implements Exception {
  const AuthException(this.message);
  final String message;
}

abstract interface class AuthRepository {
  Future<void> signIn({required String email, required String password});
  Future<RegistrationResult> createAccount({
    required String fullName,
    required String email,
    required String password,
    required bool acceptedTerms,
  });
  Future<void> verifyEmail({required String userId, required String code});
  Future<void> resendVerificationCode();
}

class UnconfiguredAuthRepository implements AuthRepository {
  const UnconfiguredAuthRepository();

  @override
  Future<void> signIn({required String email, required String password}) async {
    throw const AuthException(
      'Authentication is not configured. Please try again later.',
    );
  }

  @override
  Future<RegistrationResult> createAccount({
    required String fullName,
    required String email,
    required String password,
    required bool acceptedTerms,
  }) async => const RegistrationBackendUnavailable(
    'Authentication is not configured. Please try again later.',
  );

  @override
  Future<void> verifyEmail({
    required String userId,
    required String code,
  }) async {
    throw StateError('Authentication is not configured.');
  }

  @override
  Future<void> resendVerificationCode() async {
    throw StateError('Authentication is not configured.');
  }
}
